-- Place only player settings. The mod must create and own every inventory.
return function(s,f,x,y,d,role,settings)
  local name='tg-flume-'..(role or 'channel')
  local pos={x+.5,y+.5}
  if not settings then
    return assert(s.create_entity{name=name,position=pos,force=f,direction=d,raise_built=true})
  end
  local ghost=assert(s.create_entity{name='entity-ghost',inner_name=name,position=pos,force=f,
    direction=d,tags={tg_flume=settings}})
  local _,e=ghost.revive{raise_revive=true}
  assert(e and e.direction==d,name)
  if role=='pump' or role=='advanced-pump' then
    return e,assert(s.find_entity('tg-flume-reserve',e.position),'no reserve')
  end
  return e
end
