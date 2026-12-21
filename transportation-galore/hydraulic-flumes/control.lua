local net=require('hydraulic-flumes.network')
local traffic=require('hydraulic-flumes.traffic')
local cargo=require('hydraulic-flumes.cargo')
local view=require('hydraulic-flumes.display')
local enabled=settings.startup['tg-enable-hydraulic-flumes'].value
local ev=defines.events
local roles={}
for _,role in ipairs{'pump','channel','loader','collector','sluice','entrance','exit'} do roles['tg-flume-'..role]=role end
local private={['tg-flume-float']=true,['tg-flume-motor']=true,['tg-flume-salvage']=true}
local listen,watching,moving
local function glide()
  if game.tick%15==0 then return end
  traffic.move()
  listen()
end
local function beat()
  local state=storage.flumes
  traffic.move()
  local expired=state.expiry[game.tick]
  if expired then
    state.expiry[game.tick]=nil
    for _,b in pairs(expired) do
      if b.box.valid then view.boat(b.owner,true) end
    end
  end
  for _,g in pairs(state.pumps) do
    if net.pulse(g) then traffic.step(g) end
  end
  listen()
end
listen=function()
  local state=storage.flumes
  if not state then return end
  local p=enabled and (next(state.pumps)~=nil or next(state.expiry)~=nil)
  local m=enabled and next(state.moving)~=nil
  if watching~=p then watching=p; script.on_nth_tick(15,p and beat or nil) end
  if moving~=m then moving=m; script.on_nth_tick(2,m and glide or nil) end
end

local function build(event)
  local e=event.destination or event.entity
  local state,id=storage.flumes,e.unit_number
  if event.source and private[event.source.name] then e.destroy(); return end
  local role=roles[e.name]
  if not role or state.nodes[id] then return end
  local n={id=id,role=role,entity=e,surface=e.surface,force=e.force,dir=e.direction/4,
    x=e.position.x,y=e.position.y,fill=0,art={},reg=script.register_on_object_destroyed(e)}
  if role=='loader' or role=='collector' then
    n.inv=e.get_inventory(defines.inventory.chest)
    if event.source then n.inv.clear() end
  else e.operable=false end
  if role=='pump' then
    n.motor=cargo.helper(n,'motor'); n.motor.energy=0
    if event.source then e.clear_fluid(1) end
  end
  if role=='entrance' then n.span={} end
  state.nodes[id],state.regs[n.reg],state.grid[net.key(n,n.x,n.y)]=n,n,n
  net.rebuild({n})
end
local function remove(n,buffer,relocating)
  if not n then return end
  local state=storage.flumes
  state.nodes[n.id],state.regs[n.reg]=nil,nil
  if n.force.valid and n.surface.valid then state.grid[net.key(n,n.x,n.y)]=nil end
  view.clear(n)
  if n.motor and n.motor.valid then n.motor.destroy() end
  if n.surface.valid then
    cargo.rescue(n,buffer,not buffer and not relocating and n.inv)
    if n.span then net.discard(n,buffer) end
    net.rebuild({n})
  else
    state.pumps[n.id]=nil
  end
end
local function changed(event)
  local e=event.entity
  if not e.valid or not roles[e.name] then return end
  local n=storage.flumes.nodes[e.unit_number]
  if not n then return end
  if event.name==ev.script_raised_teleported then
    remove(n,nil,true); build(event); return
  end
  n.dir=e.direction/4
  net.rebuild({n})
end
local function configure()
  storage.flumes=storage.flumes or {nodes={},regs={},moving={},pumps={}}
  local state=storage.flumes
  state.enabled,state.grid,state.pumps=enabled,{},{}
  state.expiry={}
  for id,n in pairs(state.nodes) do
    if n.entity.valid then
      n.force,n.dir=n.entity.force,n.entity.direction/4
      state.grid[net.key(n,n.x,n.y)]=n
      if n.motor and not n.motor.valid then n.motor=cargo.helper(n,'motor'); n.motor.energy=0 end
      if n.span then for _,seat in ipairs(n.span) do seat.force=n.force end end
    else
      state.nodes[id],state.regs[n.reg]=nil,nil
      if n.surface.valid then
        cargo.rescue(n)
        if n.span then net.discard(n) end
      end
    end
  end
  net.rebuild(state.nodes)
  for _,force in pairs(game.forces) do
    local tech=force.technologies['tg-hydraulic-flumes']
    tech.enabled=enabled
    for name in pairs(roles) do force.recipes[name].enabled=enabled and tech.researched end
    force.recipes['tg-flume-crate'].enabled=enabled and tech.researched
  end
  listen()
end

-- Compose with the other methods without widening their filtered dispatch.
local function register(event,fn,filtered)
  local previous=script.get_event_handler(event)
  local filters
  if filtered then
    filters=script.get_event_filter(event) or {}
    for name in pairs(roles) do filters[#filters+1]={filter='name',name=name} end
    for name in pairs(private) do filters[#filters+1]={filter='name',name=name} end
  end
  script.on_event(event,function(data)
    if filtered then
      local e=data.source or data.entity
      if not e.valid then return end
      if roles[e.name] or private[e.name] then fn(data); listen(); return end
    end
    if previous then previous(data) end
    if not filtered then fn(data); listen() end
  end,filters)
end
for _,event in ipairs{ev.on_built_entity,ev.on_robot_built_entity,ev.on_space_platform_built_entity,
    ev.script_raised_built,ev.script_raised_revive,ev.on_entity_cloned} do register(event,build,true) end
for _,event in ipairs{ev.on_player_mined_entity,ev.on_robot_mined_entity,ev.on_space_platform_mined_entity,
    ev.script_raised_destroy,ev.on_entity_died} do
  register(event,function(data)
    local e=data.entity
    if e.name=='tg-flume-salvage' and not data.buffer then
      cargo.rescue({surface=e.surface,force=e.force,x=e.position.x,y=e.position.y},nil,e.get_inventory(defines.inventory.chest))
    else remove(storage.flumes.nodes[e.unit_number],data.buffer) end
  end,true)
end
for _,event in ipairs{ev.on_marked_for_deconstruction,ev.on_cancelled_deconstruction,ev.script_raised_teleported} do
  register(event,changed,true)
end
register(ev.on_player_rotated_entity,changed)
register(ev.on_player_flipped_entity,changed)
register(ev.on_object_destroyed,function(event) remove(storage.flumes.regs[event.registration_number]) end)
register(ev.on_forces_merged,configure)
-- All public layout, orientation and wire data are native. No stock or turns in tags.
return {configure=configure,load=listen,blueprint=function() end}
