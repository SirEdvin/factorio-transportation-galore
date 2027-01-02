-- The physical inventory, never a count manifest, owns every stack.
local cargo={}
local slot=defines.inventory.chest
local function create(e,name,p,q)
  return e.surface.create_entity{name=name,position=p or e.position,force=e.force,quality=q or e.quality,
    create_build_effect_smoke=false,move_stuck_players=false}
end
local function empty(e)
  if e and e.valid and e.get_inventory(slot).is_empty() then e.destroy() end
end
-- Preflight the entire destination, then swap real stacks including barred slots.
function cargo.move(src,dst)
  if #src~=#dst or not dst.is_empty() then return false end
  for i=1,#src do
    if src[i].valid_for_read and not dst[i].swap_stack(src[i]) then
      for j=i-1,1,-1 do
        if dst[j].valid_for_read and not src[j].swap_stack(dst[j]) then return false end
      end
      return false
    end
  end
  return true
end
function cargo.depart(v)
  local e=v.entity
  local pack=create(e,'tg-mimic-pack')
  if not pack then return false end
  pack.destructible,pack.operable,pack.minable_flag=false,false,false
  local walker=create(e,'tg-mimic-walker')
  if not walker then empty(pack);return false end
  local bar=v.inv.get_bar()
  local inv=pack.get_inventory(slot)
  if not cargo.move(v.inv,inv) then
    walker.destroy();empty(pack)
    if pack.valid then v.remainder=pack end
    return false
  end
  walker.health=e.health
  local g=storage.mimics
  g.objects[e.unit_number],g.regs[v.reg]=nil,nil
  assert(e.destroy())
  v.bar,v.entity,v.pack,v.inv=bar,walker,pack,inv
  return true
end
function cargo.land(v,b)
  local w=v.entity
  local p=b.entity.position
  if math.abs(w.position.x-p.x)>=.5 or math.abs(w.position.y-p.y)>=.5 then return false end
  -- A placement check would collide with our own walker. Exclude only that unit.
  for _,e in pairs(w.surface.find_entities_filtered{area={{p.x-.35,p.y-.35},{p.x+.35,p.y+.35}},collision_mask={'player'}}) do
    if e~=w and e.type~='entity-ghost' then return false end
  end
  local e=create(w,'tg-cargo-mimic',p)
  if not e then return false end
  local inv=e.get_inventory(slot)
  if e.position.x~=p.x or e.position.y~=p.y or not cargo.move(v.inv,inv) then
    empty(e)
    if e.valid then e.operable,e.minable_flag=false,false;v.remainder=e end
    return false
  end
  inv.set_bar(v.bar);e.health=w.health
  local g=storage.mimics
  g.objects[w.unit_number],g.regs[v.reg],g.moving[w.unit_number]=nil,nil,nil
  assert(w.destroy());empty(v.pack)
  v.bar,v.entity,v.pack,v.inv=nil,e,nil,inv
  return true
end
local function recovery(e)
  local box=assert(create(e,'tg-mimic-salvage'))
  box.destructible=false
  box.custom_status={label={'tg-mimic.salvage'},diode=defines.entity_status_diode.yellow}
  return box
end
-- A destroyed unit has no native public inventory. Only debit what Factorio
-- actually placed. Keep every refused stack in a visible, mineable chest.
function cargo.drop(box)
  if not box.valid then return true end
  local inv=box.get_inventory(slot)
  for i=1,#inv do
    local s=inv[i]
    if s.valid_for_read then
      local left=s.count
      for _,drop in pairs(box.surface.spill_item_stack{position=box.position,stack=s,enable_looted=true,
          allow_belts=false,drop_full_stack=true,max_radius=3,use_start_position_on_failure=false}) do
        left=left-drop.stack.count
      end
      if left>0 then s.count=left elseif s.valid_for_read then s.clear() end
    end
  end
  if inv.is_empty() then box.destroy();return true end
end
function cargo.salvage(v,carrier,spill)
  local source=v.pack or v.entity
  if not source.valid or not v.inv.valid or not carrier and v.inv.is_empty() then return end
  local box=recovery(source)
  local inv=box.get_inventory(slot)
  for i=1,#v.inv do if v.inv[i].valid_for_read then assert(inv[i].swap_stack(v.inv[i])) end end
  if carrier then
    assert(inv[49].set_stack{name='tg-cargo-mimic',count=1,quality=source.quality.name,health=source.health/source.max_health})
  end
  if spill and not cargo.drop(box) then storage.mimics.recover[box.unit_number]=box end
end
function cargo.refund(e,event)
  local p=event.player_index and game.get_player(event.player_index)
  local function give(stack)
    local n=p and p.insert(stack) or 0
    if n==0 then
      local box=recovery(e)
      assert(box.get_inventory(slot)[1].set_stack(stack))
      if not cargo.drop(box) then storage.mimics.recover[box.unit_number]=box end
    end
  end
  if event.consumed_items then
    for i=1,#event.consumed_items do
      local s=event.consumed_items[i]
      if s.valid_for_read then give(s) end
    end
  elseif event.robot or event.platform then
    give{name=e.name,quality=e.quality.name,count=1,health=e.health/e.max_health}
  end
  if p then p.print({'tg-mimic.free'}) end
  e.destroy()
end
return cargo
