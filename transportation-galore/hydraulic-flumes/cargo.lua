local view=require('hydraulic-flumes.display')
local contact=require('item-contact')
local wanted=require('item-demand')
local cfg=require('hydraulic-flumes.settings')
local circuit=require('hydraulic-flumes.circuit')
local cargo={}
local wood,steel='tg-flume-crate','tg-flume-steel-crate'
local capacity={[wood]=48,[steel]=96}
local chest=defines.inventory.chest

function cargo.helper(n,role,direction)
  local e=assert(n.surface.create_entity{name='tg-flume-'..role,position={n.x,n.y},force=n.entity.force,direction=direction,
    create_build_effect_smoke=false})
  e.operable,e.destructible,e.minable_flag=false,false,false
  return e
end

-- Never split an aging batch into more slots than the hold actually has.
local function batch(slot,limit)
  local p=slot.prototype
  local count=math.min(slot.count,p.stack_size,limit)
  if not p.spoil_result then return count end
  local seen={}
  while p and not seen[p.name] do
    if p.stack_size<count then return end
    seen[p.name]=true
    p=p.spoil_result
  end
  return count
end

function cargo.reserve(n)
  if not n.reserve or not n.reserve.valid then
    n.reserve=cargo.helper(n,'reserve')
    n.inv=n.reserve.get_inventory(chest)
    for i=1,#n.inv do
      assert(n.inv.set_filter(i,{name=i<=2 and wood or steel,quality='normal',comparator='>='}))
    end
  end
  n.reserve.operable=storage.flumes.enabled
end

-- Filters are editable. Only the stack itself identifies a carrier.
function cargo.stock(inv)
  local first,count=nil,0
  for i=1,#inv do
    local slot=inv[i]
    if slot.valid_for_read and capacity[slot.name] then
      first,count=first or slot,count+slot.count
    end
  end
  return first,count
end

function cargo.launch(n)
  local g=n.group
  if n.boat or g.free<=1 or not n.outputs[1] or n.outputs[1].boat or not n.inputs[1] or n.inputs[1].boat then return end
  if g.afloat>=g.target or (n.next_launch or 0)>g.pulse then return end
  local stock=cargo.stock(n.inv)
  if not stock then return end
  local box=cargo.helper(n,'float')
  local inv=box.get_inventory(chest)
  if not inv[1].transfer_stack(stock,1) then box.destroy();return end
  n.boat={box=box,id=box.unit_number,inv=inv,slot=inv[2]}
  n.next_launch=g.pulse+4
  g.free,g.afloat,g.dirty=g.free-1,g.afloat+1,true
  g.ready[n.id]=n
  view.boat(n)
end

function cargo.retire(n)
  local b,g=n.boat,n.group
  if not b or g.afloat<=g.target or b.slot.valid_for_read or b.paused or storage.flumes.moving[b.id] then return end
  if n.inv.transfer_from_stack(b.inv[1])~=1 then return end
  view.unschedule(b)
  b.box.destroy()
  n.boat,n.wait,g.ready[n.id]=nil,nil,nil
  g.free,g.afloat,g.dirty=g.free+1,g.afloat-1,true
  for _,a in pairs(n.inputs) do if a.boat and not a.fault then g.ready[a.id]=a end end
  view.status(n)
end

local dx,dy={[0]=0,1,0,-1},{[0]=-1,0,1,0}
local function matches(filters,deny,s)
  if not filters then return true end
  for _,f in pairs(filters) do
    if f.name==s.name and (not f.quality or s.quality.name==f.quality) then return not deny end
  end
  return deny
end
function cargo.service(n)
  local boat,c,g=n.boat,n.cfg,n.group
  local pick=c.service=='pickup'
  if pick==boat.slot.valid_for_read then return end
  if pick and (g.draining or n.pick_pump==g.pump.id and n.next_pick>g.pulse) then return end
  n.refused=false
  local d=cfg.side(n)
  local e,port,recipe,q=contact(n,{n.x+dx[d],n.y+dy[d]},pick)
  if not port then return end
  local filters=circuit.filters(n)
  if not pick then
    return matches(filters,c.deny,boat.slot) and wanted(e,port,boat.slot,recipe,q) and port.transfer_from_stack(boat.slot)>0
  end
  local limit=capacity[boat.inv[1].name]
  local last=port.supports_bar() and port.get_bar()-1 or #port
  for i=1,last do
    local s=port[i]
    if s.valid_for_read and not capacity[s.name] and matches(filters,c.deny,s) then
      local count=batch(s,limit)
      if count and boat.slot.transfer_stack(s,count) then break end
      n.refused=true
    end
  end
  if not boat.slot.valid_for_read then return end
  local slot=boat.slot
  limit=math.min(limit,slot.prototype.stack_size)
  -- Let the engine merge compatible stacks; don't average different spoil deadlines.
  if slot.count<limit and slot.spoil_tick==0 then
    for i=1,last do
      local s=port[i]
      if s.valid_for_read and s.name==slot.name and s.quality==slot.quality then
        slot.transfer_stack(s,math.min(s.count,limit-slot.count))
        if slot.count==limit then break end
      end
    end
  end
  n.pick_pump,n.next_pick=g.pump.id,g.pulse+4
  return true
end

-- Mining already owns the public chest. Transfer each remaining native stack only once.
function cargo.rescue(n,buffer,stock)
  local b=n.boat
  if b then
    storage.flumes.moving[b.id]=nil
    view.unschedule(b)
    if buffer then buffer.transfer_from_inventory(b.inv) end
  end
  if buffer and stock and stock.valid then buffer.transfer_from_inventory(stock) end
  if b and not b.inv.is_empty() or stock and stock.valid and not stock.is_empty() then
    local box=assert(n.surface.create_entity{name='tg-flume-salvage',position={n.x,n.y},force=n.force,
      create_build_effect_smoke=false})
    box.destructible=false
    local inv=box.get_inventory(chest)
    if b then inv.transfer_from_inventory(b.inv); assert(b.inv.is_empty()) end
    if stock and stock.valid then inv.transfer_from_inventory(stock); assert(stock.is_empty()) end
    box.force.print({'tg-flume.rescue',n.x,n.y,n.surface.name})
  end
  if b then b.box.destroy(); n.boat=nil end
end
return cargo
