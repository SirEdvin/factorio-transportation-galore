local view=require('hydraulic-flumes.display')
local cargo={}
local capacity={['tg-flume-crate']=48,['tg-flume-steel-crate']=96}
local chest=defines.inventory.chest

function cargo.helper(n,role)
  local e=assert(n.surface.create_entity{name='tg-flume-'..role,position={n.x,n.y},force=n.entity.force,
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

function cargo.load(n)
  if (n.next_launch or 0)>game.tick then return end
  local boat=n.boat
  if boat and boat.slot.valid_for_read then return end
  n.refused=false
  local empty=boat and boat.inv[1]
  if not empty then
    for i=1,#n.inv do
      local s=n.inv[i]
      if s.valid_for_read and capacity[s.name] then empty=s; break end
    end
    if not empty then return end
  end
  local limit=capacity[empty.name]
  local src,count
  for i=1,#n.inv do
    local s=n.inv[i]
    if s.valid_for_read and not capacity[s.name] then
      count=batch(s,limit)
      if count then src=s; break end
      n.refused=true
    end
  end
  if not src then return end
  if not boat then
    local box=cargo.helper(n,'float')
    local inv=box.get_inventory(chest)
    boat={box=box,id=box.unit_number,inv=inv,slot=inv[2]}
    if not inv[1].transfer_stack(empty,1) then box.destroy(); return end
  end
  boat.slot.transfer_stack(src,count)
  if not boat.slot.valid_for_read then
    n.refused=true
    if not n.boat then
      assert(empty.transfer_stack(boat.inv[1]))
      boat.box.destroy()
    end
    return
  end
  local slot=boat.slot
  limit=math.min(limit,slot.prototype.stack_size)
  -- Let the engine merge compatible stacks; don't average different spoil deadlines.
  if slot.count<limit and slot.spoil_tick==0 then
    for i=1,#n.inv do
      local s=n.inv[i]
      if s.valid_for_read and s.name==slot.name and s.quality==slot.quality then
        slot.transfer_stack(s,math.min(s.count,limit-slot.count))
        if slot.count==limit then break end
      end
    end
  end
  if not n.boat then n.group.free=n.group.free-1 end
  n.boat=boat
  n.next_launch=game.tick+4*n.group.period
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
