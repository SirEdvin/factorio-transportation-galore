local C={shell='tg-mag-shell'}
local chest=defines.inventory.chest
function C.helper(n,name)
  local e=assert(n.surface.create_entity{name='tg-mag-'..name,force=n.force,position={n.x,n.y},
    create_build_effect_smoke=false})
  e.minable_flag,e.destructible,e.operable=false,false,false
  return e
end
function C.power(n)
  if not n.inv and n.role~='coil' then return end
  for _,key in ipairs{'feed','bank'} do
    if n[key] and n[key].valid then n[key].destroy() end
    n[key]=nil
    if storage.mag.enabled and (not n.inv or key=='feed') then
      n[key]=C.helper(n,n.inv and 'launch' or key)
      n[key].energy=0
    end
  end
end
-- Empty receivers have no work until a shell docks.
function C.watch(n)
  if not n.inv then return end
  local g=storage.mag
  local bucket=g.stations[n.id%3]
  local needed=g.enabled and not n.removed and (not n.cfg.receiver or n.docked~=nil)
  if needed and not bucket[n.id] then bucket[n.id]=n; g.count=g.count+1
  elseif not needed and bucket[n.id] then bucket[n.id]=nil; g.count=g.count-1 end
end
local function cargo_item(b)
  for i=b.stock and 1 or 2,#b.inv do if b.inv[i].valid_for_read then return b.inv[i].name end end
end
local function anchor(b)
  -- The station deck sits higher than the guideway; keep the inventory on the ground.
  local lift=b.berth and 1 or b.transfer and b.transfer.lift
  return lift and {entity=b.box,offset={0,-.5*lift}} or b.box
end
function C.draw(b)
  local on_deck=b.transfer and b.transfer.lift or b.berth~=nil
  if not b.hull or not b.hull.valid then
    b.hull=rendering.draw_sprite{sprite='tg-mag-shell',target=anchor(b),surface=b.surface,render_layer='above-inserters'}
  end
  if b.on_deck~=on_deck then
    b.on_deck=on_deck
    b.hull.target=anchor(b)
    if b.icon and b.icon.valid then b.icon.target=anchor(b); b.icon.x_scale,b.icon.y_scale=.81,.81 end
  end
  -- A returning shell reverses on the deck, not in a single frame at launch.
  local t=b.transfer
  local turn=t and t.turn and t.turn*t.lift or 0
  b.hull.orientation=((b.h or 0)-turn)%8/8
  local item=cargo_item(b)
  if b.item~=item then
    if b.icon and b.icon.valid then b.icon.destroy() end
    b.item=item
    if item then
      b.icon=rendering.draw_sprite{sprite='item/'..item,target=anchor(b),surface=b.surface,
        render_layer='air-object',x_scale=.81,y_scale=.81}
    end
  end
end
function C.place(b)
  assert(b.box.teleport({b.x,b.y},nil,false,false))
  C.draw(b)
end
function C.status(n,key)
  if not n.entity.valid or key==n.reason then return end
  n.reason=key
  local d=defines.entity_status_diode
  n.entity.custom_status=key and {diode=key=='ready' and d.green or d.yellow,label={'tg-mag.'..key}} or nil
end
function C.label(b,reason)
  if b.reason==reason then return end
  if b.note and b.note.valid then b.note.destroy() end
  local icon={type='item',name=C.shell}
  if b.reason then
    b.force.remove_alert{type=defines.alert_type.custom,entity=b.box,message={'tg-mag.'..b.reason}}
  end
  b.reason=reason
  if reason then
    local message={'tg-mag.'..reason}
    b.force.add_custom_alert(b.box,icon,message,true)
    b.note=rendering.draw_text{text=message,surface=b.surface,forces={b.force},only_in_alt_mode=true,
      target={entity=b.box,offset={0,-1.62}},alignment='center',color={1,.84,.42},scale=.85,scale_with_zoom=true}
  end
end
-- Leave enough room for each stack's native spoil products, even at a full berth.
local function batch(slot)
  local p,count,seen=slot.prototype,slot.prototype.stack_size,{}
  while p and not seen[p.name] do
    seen[p.name]=true
    count=math.min(count,p.stack_size)
    p=p.spoil_result
  end
  return count
end
function C.load(n)
  local b=n.docked
  if not b then
    for i=1,#n.inv do
      local slot=n.inv[i]
      if slot.valid_for_read and slot.name==C.shell then
        local box=C.helper(n,'hold')
        local inv=box.get_inventory(chest)
        if not inv[1].transfer_stack(slot,1) then box.destroy(); return end
        b={id=box.unit_number,box=box,inv=inv,force=n.force,surface=n.surface,x=n.x,y=n.y,h=n.dir/2,
          berth=n,k=0,locks={}}
        n.docked=b
        storage.mag.shells[b.id]=b
        C.draw(b)
        break
      end
    end
  end
  if not b then return 'missing' end
  for i=1,#n.inv do
    local s=n.inv[i]
    if s.valid_for_read and s.name~=C.shell then
      for j=2,5 do
        local dst=b.inv[j]
        if s.valid_for_read and (not dst.valid_for_read or dst.name==s.name) then
          local room=batch(s)-(dst.valid_for_read and dst.count or 0)
          if room>0 then dst.transfer_stack(s,math.min(room,s.count)) end
        end
      end
    end
  end
  C.draw(b)
  if not b.item then b.since=nil; return 'stock' end
  b.since=b.since or game.tick
  if game.tick-b.since<120 then
    for i=2,5 do
      local s=b.inv[i]
      if not s.valid_for_read or s.count<s.prototype.stack_size then return 'loading' end
    end
  end
end
function C.unload(n)
  local b=n.docked
  if not b then return 'ready' end
  for i=2,5 do
    if b.inv[i].valid_for_read then n.inv.transfer_from_stack(b.inv[i]) end
  end
  C.draw(b)
  if b.item then return 'full' end
end
function C.salvage(b,reason,destroyed)
  local g=storage.mag
  g.shells[b.id]=nil
  if destroyed and b.inv[1].valid_for_read then b.inv[1].clear() end
  if b.inv.is_empty() then b.box.destroy(); return end
  g.wrecks[b.id]=b
  C.draw(b)
  b.destroyed=destroyed
  b.hull.color=destroyed and {.41,.29,.26} or {.9,.73,.55}
  C.label(b,reason)
  b.force.print({'tg-mag.found',{'tg-mag.'..reason},b.surface.name,math.floor(b.x),math.floor(b.y)})
end
function C.stock(n,refund)
  if refund or n.inv and n.inv.valid and not n.inv.is_empty() then
    local box=C.helper(n,'salvage')
    local inv=box.get_inventory(chest)
    if refund then
      if refund.consumed_items then
        for i=1,#refund.consumed_items do
          local s=refund.consumed_items[i]
          if s.valid_for_read then assert(inv.insert(s)==s.count) end
        end
      elseif refund.robot or refund.platform then
        local e=n.entity
        assert(inv.insert{name=e.name,quality=e.quality.name,health=e.health/e.max_health,count=1}==1)
      end
    else
      for i=1,#n.inv do if n.inv[i].valid_for_read then inv[i].transfer_stack(n.inv[i]) end end
      assert(n.inv.is_empty())
    end
    C.salvage({id=box.unit_number,stock=true,box=box,inv=inv,force=n.force,surface=n.surface,x=n.x,y=n.y},'salvage')
  end
end
function C.destination(p,b)
  if not b.box.valid or b.force~=p.force or p.surface~=b.surface then return end
  local platform=b.surface.platform
  if platform then
    local hub=platform.hub
    if hub and hub.valid and hub.force==p.force then return hub.get_inventory(defines.inventory.hub_main) end
  elseif p.character and p.controller_type==defines.controllers.character then return p.get_main_inventory() end
end
function C.claim(p,b,inv)
  if not b or not inv.valid then return end
  inv.transfer_from_inventory(b.inv)
  if b.inv.is_empty() then
    storage.mag.wrecks[b.id]=nil
    b.box.destroy()
  else C.draw(b); p.print({'tg-mag.space'}) end
end
return C
