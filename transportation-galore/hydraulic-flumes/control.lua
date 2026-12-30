local cfg=require('hydraulic-flumes.settings')
local net=require('hydraulic-flumes.network')
local traffic=require('hydraulic-flumes.traffic')
local cargo=require('hydraulic-flumes.cargo')
local view=require('hydraulic-flumes.display')
local circuit=require('hydraulic-flumes.circuit')
local ui=require('hydraulic-flumes.gui')
local enabled=settings.startup['tg-enable-hydraulic-flumes'].value
local ev=defines.events
local roles={}
roles['tg-flume-advanced-pump']='pump'
for _,role in ipairs{'pump','channel','sluice','entrance','exit'} do roles['tg-flume-'..role]=role end
local private={['tg-flume-float']=true,['tg-flume-motor']=true,['tg-flume-reserve']=true,['tg-flume-salvage']=true}
private['tg-flume-port']=true
private['tg-flume-inlet']=true
local listen,watching,viewing
local function beat()
  local state=storage.flumes
  traffic.move()
  local expired=state.expiry[game.tick]
  if expired then
    state.expiry[game.tick]=nil
    for _,b in pairs(expired) do
      if b.box.valid then
        local g=b.owner.group
        view.boat(b.owner,true)
        circuit.changed(g,b)
        circuit.flush(g)
      end
    end
  end
  for _,g in pairs(state.pumps) do
    if game.tick>=g.due then
      g.due=game.tick+g.period
      if not g.report_only and net.pulse(g) then traffic.step(g) else circuit.flush(g) end
    end
  end
  listen()
end
listen=function()
  local state=storage.flumes
  if not state then return end
  local p=enabled and (next(state.pumps)~=nil or next(state.expiry)~=nil or next(state.moving)~=nil)
  if watching~=p then watching=p; script.on_nth_tick(2,p and beat or nil) end
  local open=state.views and (next(state.views)~=nil or state.inspected and next(state.inspected)~=nil)
  if open~=viewing then
    viewing=open
    script.on_nth_tick(12,open and function() ui.refresh();listen() end or nil)
  end
end

-- A tank flips to keep its pipe connected; its current must still follow the loop.
-- Containers only rotate. Save reflection on the stamp, never the source plan.
local function orient(n)
  local reverse=n.role=='pump' and n.reflected
  n.dir=(n.entity.direction/4+(reverse and 2 or 0))%4
  if n.role=='pump' then
    if not n.inlet or not n.inlet.valid then n.inlet=cargo.helper(n,'inlet',n.entity.direction)
    else n.inlet.direction=n.entity.direction end
  end
end
local function transform(role,tags)
  if role=='channel' then
    local c=cfg.read({role=role},tags.tg_flume)
    if c.side then c.side=(-c.side)%4;tags.tg_flume=c end
  elseif role=='pump' or role=='sluice' then
    tags.tg_flume_reflected=not tags.tg_flume_reflected
  end
end
local function build(event)
  local e=event.destination or event.entity
  local state,id=storage.flumes,e.unit_number
  if event.source and private[event.source.name] then e.destroy(); return end
  local flip=event.name==ev.on_built_entity and state.reflections[event.player_index]==event.tick
  if e.type=='entity-ghost' and roles[e.ghost_name] then
    if flip then
      local tags=e.tags or {}
      transform(roles[e.ghost_name],tags)
      e.tags=tags
    end
    return
  end
  local role=roles[e.name]
  if not role or state.nodes[id] then return end
  local n={id=id,role=role,entity=e,surface=e.surface,force=e.force,
    x=e.position.x,y=e.position.y,fill=0,art={},reg=script.register_on_object_destroyed(e)}
  local source=event.source and state.nodes[event.source.unit_number]
  local tags=event.tags or {}
  if flip then transform(role,tags) end
  if role=='pump' or role=='sluice' then n.reflected=source and source.reflected or tags.tg_flume_reflected==true end
  orient(n)
  local tag=tags.tg_flume
  n.cfg=cfg.restore(n,source and source.cfg or tag)
  e.operable=enabled
  if role=='pump' then
    n.advanced=e.name=='tg-flume-advanced-pump'
    cargo.reserve(n)
    circuit.bind(n,cargo.helper)
    local mode=source and source.mode or type(tag)=='table' and tag.mode or tag
    n.mode=mode=='lubricant' and 'lubricant' or 'water'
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
  if n.force.valid and n.surface.valid then
    local key=net.key(n,n.x,n.y)
    if state.grid[key]==n then state.grid[key]=nil end
  end
  view.clear(n)
  for index,v in pairs(state.views) do if v.node==n then ui.close(index) end end
  if n.motor then
    circuit.remove(n)
    if n.inlet and n.inlet.valid then n.inlet.destroy() end
    if n.motor.valid then n.motor.destroy() end
  end
  if n.surface.valid then
    cargo.rescue(n,buffer,(n.reserve or not buffer and not relocating) and n.inv)
    if n.reserve and n.reserve.valid then n.reserve.destroy() end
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
  if event.name==ev.on_player_flipped_entity and n.role=='channel' then
    -- A native container flip can reverse the entity. Only the banks move here.
    e.direction=n.dir*4
    return ui.flip(game.get_player(event.player_index),n)
  end
  if event.name==ev.script_raised_teleported then
    remove(n,nil,true); build(event); return
  end
  orient(n)
  net.rebuild({n})
end
local function configure()
  storage.flumes=storage.flumes or {nodes={},regs={},moving={},pumps={}}
  local state=storage.flumes
  for index in pairs(state.views or {}) do ui.close(index) end
  state.views,state.reflections,state.inspected={},{},{}
  state.enabled,state.grid,state.pumps=enabled,{},{}
  state.expiry={}
  for id,n in pairs(state.nodes) do
    if n.entity.valid then
      n.blocked=nil
      n.force=n.entity.force
      n.entity.operable=enabled
      orient(n)
      -- Pumps predating manual targets retain the fleet on surviving seats.
      if n.motor and not n.cfg then
        local count=0
        for _,seat in ipairs(n.group.nodes) do
          if seat.boat and (not seat.entity or seat.entity.valid) then count=count+1 end
        end
        n.cfg={target=count}
      end
      n.cfg=cfg.restore(n,n.cfg)
      if n.motor then cargo.reserve(n);circuit.bind(n,cargo.helper) end
      if n.motor and n.mode==nil then n.mode='water' end
      state.grid[net.key(n,n.x,n.y)]=n
      if n.motor and not n.motor.valid then n.motor=cargo.helper(n,'motor'); n.motor.energy=0 end
      if n.span then for _,seat in ipairs(n.span) do seat.force=n.force end end
    else
      state.nodes[id],state.regs[n.reg]=nil,nil
      circuit.remove(n)
      if n.inlet and n.inlet.valid then n.inlet.destroy() end
      if n.surface.valid then
        cargo.rescue(n,nil,n.reserve and n.inv)
        if n.reserve and n.reserve.valid then n.reserve.destroy() end
        if n.span then net.discard(n) end
      end
    end
  end
  net.rebuild(state.nodes)
  for _,force in pairs(game.forces) do
    local tech=force.technologies['tg-hydraulic-flumes']
    tech.enabled=enabled
    local pump=force.technologies['tg-flume-pump-engineering']
    pump.enabled=enabled
    local steel=force.technologies['tg-steel-flume-crates']
    steel.enabled=enabled
    force.technologies['tg-flume-lubricant'].enabled=enabled
    for name in pairs(roles) do
      local unlock=name=='tg-flume-advanced-pump' and pump or tech
      force.recipes[name].enabled=enabled and unlock.researched
    end
    force.recipes['tg-flume-crate'].enabled=enabled and tech.researched
    force.recipes['tg-flume-steel-crate'].enabled=enabled and steel.researched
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
    if event==ev.on_built_entity then
      for name,role in pairs(roles) do
        if role~='entrance' and role~='exit' then filters[#filters+1]={filter='ghost_name',name=name} end
      end
    end
  end
  script.on_event(event,function(data)
    if filtered then
      local e=data.source or data.entity
      if not e.valid then return end
      local ghost=event==ev.on_built_entity and e.type=='entity-ghost' and roles[e.ghost_name]
      if roles[e.name] or private[e.name] or ghost then fn(data); listen(); return end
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
register(ev.on_pre_build,function(event)
  storage.flumes.reflections[event.player_index]=event.flip_horizontal~=event.flip_vertical and event.tick or nil
end)
register(ev.on_player_rotated_entity,changed)
register(ev.on_player_flipped_entity,changed)
register(ev.on_object_destroyed,function(event) remove(storage.flumes.regs[event.registration_number]) end)
register(ev.on_forces_merged,configure)
for _,event in ipairs{ev.on_research_finished,ev.on_research_reversed} do
  register(event,function(data)
    local name=data.research.name
    if name~='tg-flume-pump-engineering' and name~='tg-flume-lubricant' then return end
    local pumps={}
    for _,n in pairs(storage.flumes.nodes) do
      if n.motor and n.force==data.research.force then pumps[n.id]=n end
    end
    net.rebuild(pumps)
  end)
end
register(ev.on_entity_settings_pasted,function(event)
  local a,b=event.source,event.destination
  if not enabled or not a.valid or not b.valid or a.force~=b.force then return end
  local nodes=storage.flumes.nodes
  local src,dst=nodes[a.unit_number],nodes[b.unit_number]
  if not src or not dst or src.role~=dst.role then return end
  if src.motor then net.select(dst,src.mode);circuit.bind(dst,cargo.helper) end
  dst.cfg=cfg.read(dst,src.cfg)
  if dst.motor then circuit.flush(dst.group) end
  view.section(dst)
end)
register(ev.on_selected_entity_changed,function(event) ui.inspect(event.player_index) end)
register(ev.on_gui_opened,ui.open)
for _,event in ipairs{ev.on_gui_click,ev.on_gui_checked_state_changed,ev.on_gui_switch_state_changed,
    ev.on_gui_selection_state_changed,ev.on_gui_elem_changed,ev.on_gui_text_changed,ev.on_gui_confirmed,ev.on_gui_value_changed} do
  register(event,ui.edit)
end
register(ev.on_player_changed_position,ui.moved)
register(ev.on_gui_closed,ui.closed)
for _,event in ipairs{ev.on_player_changed_force,ev.on_player_changed_surface,
    ev.on_player_left_game,ev.on_player_removed,ev.on_player_died} do
  register(event,function(data) ui.close(data.player_index) end)
end
local function blueprint(e,plan,index)
  local n=e.unit_number and storage.flumes.nodes[e.unit_number]
  if n and n.reflected then plan.set_blueprint_entity_tag(index,'tg_flume_reflected',true) end
  if n and (n.motor or n.cfg.side) then
    local tag=cfg.read(n,n.cfg)
    tag.mode=n.mode
    plan.set_blueprint_entity_tag(index,'tg_flume',tag)
  end
end
return {configure=configure,load=listen,blueprint=blueprint}
