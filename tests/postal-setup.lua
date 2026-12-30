-- Loaded only in the warm fixture. Use a character for reach and a real kit stack.
remote.add_interface('tg-postal-test',{gate=function(e,connected,allowed)
  local n = assert(storage.postal.arms[e.unit_number])
  assert(n.green and track.wired(e)==connected and track.permitted(n)==allowed)
end,restrict=function(e,sender,car,restrict)
  local p=storage.postal
  local n,src,w=p.arms[e.unit_number],p.arms[sender.unit_number],p.nodes[car.unit_number]
  local addr,route=n.address,w.route
  assert(addr.name=='Wall' and src.address==addr and src.mode=='send' and not src.filter)
  assert(route.name=='Perimeter' and net.covered(w,addr) and n.mode=='receive')
  local cfg=net.export(n)
  if not restrict then assert(cfg.filter=='iron-plate' and not cargo.matches(n,w,1)) end
  cfg.filter=restrict and 'iron-plate' or nil
  net.assign(n,cfg)
  assert(n.address==addr and src.address==addr and w.route==route and net.covered(w,addr))
  if not restrict then assert(cargo.matches(n,w,1)) end
end,fit=function(e)
  local actor = assert(e.surface.create_entity{name='character',force=e.force,
    position={e.position.x,e.position.y-4}})
  local stack = actor.get_main_inventory()[1]
  local player = {controller_type=defines.controllers.character,force=actor.force,
    physical_surface=actor.surface,can_reach_entity=actor.can_reach_entity}
  local function install(dy)
    local point = {x=e.position.x,y=e.position.y+dy}
    assert(stack.set_stack{name=kit,count=1})
    local n = assert(fit(player,e,stack,point))
    assert(not stack.valid_for_read and n.slots.is_empty())
    return n
  end
  local n = install(.5)
  assert(not n.route and n.sides[1] and not n.sides[3])
  local route = net.named(n.scope.routes,'Perimeter') or net.add(n.scope.routes,'Perimeter')
  route.members[net.named(n.scope.addresses,'Wall').id] = true
  net.assign(n,route)
  assert(install(-1)==n and n.sides[3] and n.route==route)
  assert(n.scope==net.scope(e.force,e.surface) and n.route==route and route.members[net.named(n.scope.addresses,'Wall').id])
  assert(not net.named(net.scope(game.forces.enemy,e.surface).routes,'Perimeter'))
  actor.destroy()
  return n.rack
end})
