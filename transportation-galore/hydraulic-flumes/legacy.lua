-- Keep the old chest prototypes only as migration inputs. Shrinking them
-- in data stage would discard stock before this handler could see it.
local view=require('hydraulic-flumes.display')
local legacy={names={'tg-flume-loader','tg-flume-collector'}}
function legacy.station(e)
  local name=e.type=='entity-ghost' and e.ghost_name or e.name
  return name==legacy.names[1] or name==legacy.names[2]
end
function legacy.replace(e,pump)
  local s,p,d,f,q=e.surface,e.position,e.direction,e.force,e.quality
  if e.type=='entity-ghost' then
    assert(e.destroy())
    return assert(s.create_entity{name='entity-ghost',inner_name='tg-flume-channel',
      position=p,direction=d,force=f,quality=q})
  end
  local inv=e.get_inventory(defines.inventory.chest)
  local cache
  for i=1,#inv do
    local stack=inv[i]
    if stack.valid_for_read and pump and stack.name=='tg-flume-crate' then pump.inv.transfer_from_stack(stack) end
    if stack.valid_for_read then
      if not cache then
        local box=assert(s.create_entity{name='tg-flume-salvage',position=p,force=f})
        box.destructible=false
        cache=box.get_inventory(defines.inventory.chest)
      end
      assert(cache[i].swap_stack(stack))
    end
  end
  assert(inv.is_empty())
  local health,marked=e.health,e.to_be_deconstructed()
  assert(e.destroy())
  local channel=assert(s.create_entity{name='tg-flume-channel',position=p,direction=d,force=f,quality=q})
  channel.operable,channel.health=false,health
  if marked then channel.order_deconstruction(f) end
  f.print({'tg-flume.retarget',p.x,p.y,s.name})
  return channel
end
function legacy.upgrade(state)
  if state.converted then return end
  local old={}
  for _,n in pairs(state.nodes) do
    if n.entity.valid and legacy.station(n.entity) then old[#old+1]=n end
    if n.motor and n.entity.valid and not n.cfg then
      local count=0
      for _,seat in ipairs(n.group.nodes) do if seat.boat then count=count+1 end end
      n.cfg={target=count}
    end
  end
  for _,n in ipairs(old) do
    local g=n.group
    local pump=not g.conflict and g.pump
    view.clear(n)
    state.nodes[n.id],state.regs[n.reg]=nil,nil
    local channel=legacy.replace(n.entity,pump and pump.entity.valid and pump)
    n.entity,n.id,n.reg=channel,channel.unit_number,script.register_on_object_destroyed(channel)
    n.role,n.inv,n.next_launch,n.refused='channel',nil,nil,nil
    state.nodes[n.id],state.regs[n.reg]=n,n
  end
  for _,s in pairs(game.surfaces) do
    for _,ghost in pairs(s.find_entities_filtered{ghost_name=legacy.names}) do legacy.replace(ghost) end
  end
  state.converted=true
end
return legacy
