local cfg=require('factory-organism.settings')
local circuit=require('factory-organism.circuit')
local panel=require('factory-organism.panel')
local territory=require('factory-organism.territory')
local dispatch=require('factory-organism.dispatch')
local tendrils=require('factory-organism.tendrils')
local sprout=require('factory-organism.sprout')
local guides=require('factory-organism.guides')
local on_tick=require('on-tick')
local ev=defines.events
local running,wake
local function service(c,now,interval)
  if not c.awake then
    c.served=0
    if c.pose~=0 or next(c.active) or next(c.changing) then tendrils.stop(c) end
    return
  end
  -- Integrate integer rate-ticks; only enabled ticks belong to this window.
  -- An interval edit changes the deadline, never the earned rate or phase.
  c.elapsed=c.elapsed+1
  c.budget=c.budget+c.rate
  if c.elapsed>=interval and c.changed~=now then
    dispatch.run(c,c.budget/60)
    c.elapsed=0;c.budget=0
  end
end
local function tick(event)
  local state=storage.organism
  local interval=state.interval
  local i=1
  while i<=#state.order do
    local id=state.order[i]
    local c=state.cores[id]
    if not c.entity.valid then territory.remove(c)
    else
      circuit.evaluate(c)
      -- Dispatch already validates every member. Keep a one-second audit
      -- for dormant cores, longer intervals and unclaimed neighbours.
      local due=c.awake and c.elapsed+1>=interval and c.changed~=event.tick
      if not due and event.tick>=c.checked+60 then territory.audit(c) end
      if c.dirty or c.tip then territory.grow(c) end
      service(c,event.tick,interval)
      if next(c.changing) or c.pose~=0 then tendrils.tick(c,event.tick) end
      if c.tip or c.shoot or c.expanding and next(c.pending) or c.resting~=not c.awake then sprout.tick(c) end
      panel.status(c)
      circuit.publish(c)
      i=i+1
    end
  end
  if next(state.views) then panel.refresh() end
  if #state.order==0 then wake() end
end
wake=function()
  local state=storage.organism
  local need=cfg.enabled and state and next(state.cores)~=nil
  if need~=running then running=need;on_tick('organism',need and tick or nil) end
end
local function recipes(force)
  local tech=force.technologies[cfg.name]
  tech.enabled=cfg.enabled
  for branch,levels in pairs(cfg.levels) do
    for level=1,#levels-1 do force.technologies[cfg.tech(branch,level)].enabled=cfg.enabled end
  end
  force.recipes[cfg.name].enabled=cfg.enabled and tech.researched
end
local function configure()
  storage.organism=storage.organism or {cores={},registered={},owners={},order={}}
  storage.organism.views=storage.organism.views or {}
  storage.organism.guides=storage.organism.guides or {}
  storage.organism.interval=settings.global['tg-organism-interval'].value*60
  for _,force in pairs(game.forces) do recipes(force) end
  for _,core in pairs(storage.organism.cores) do
    panel.remove(core)
    core.ports=core.ports or {};core.net={}
    circuit.clear(core);core.cfg=circuit.settings(core.cfg);core.label=nil
    if core.entity.valid then core.entity.operable=cfg.enabled;core.entity.custom_status=nil end
    if not cfg.enabled then core.served=0;core.awake=false;core.expanding=false;tendrils.stop(core) end
    territory.rebuild(core)
    if core.entity.valid and not cfg.enabled then sprout.tick(core) end
  end
  wake()
end
local function plant(event)
  local e=event.destination or event.entity
  local state=storage.organism
  if not e.valid then return end
  if e.name~=cfg.name then territory.changed(e);return end
  if state.cores[e.unit_number] then return end
  local tags=event.tags and event.tags.tg_organism
  local src=event.source and state.cores[event.source.unit_number]
  if src then tags=src.cfg end
  local id=e.unit_number
  e.operable=cfg.enabled
  local core={entity=e,id=id,growth=100,transfer=5000,served=0,nodes={},frontier={},sources={},elapsed=0,budget=0,
    planted=game.tick,pattern=#state.order%3,active={},changing={},veins={},pending={},
    cfg=circuit.settings(tags),net={},ports={},wired=false,viewers=0}
  core.reg=script.register_on_object_destroyed(e)
  state.registered[core.reg]=id;state.cores[id]=core
  state.order[#state.order+1]=id;table.sort(state.order)
  territory.rebuild(core);wake()
end
local watched={}
for _,kind in ipairs(territory.kinds) do watched[kind]=true end
local function listen(event,fn,filtered)
  local previous=script.get_event_handler(event)
  local filters
  if filtered then
    filters=script.get_event_filter(event) or {}
    filters[#filters+1]={filter='name',name=cfg.name}
    for _,kind in ipairs(territory.kinds) do filters[#filters+1]={filter='type',type=kind} end
  end
  script.on_event(event,function(data)
    if filtered then
      local e=data.source or data.entity
      if not e.valid then return end
      if e.name==cfg.name or watched[e.type] and not e.name:match('^tg%-') then fn(data);return end
    end
    if previous then previous(data) end
    if not filtered then fn(data) end
  end,filters)
end
for _,event in ipairs{ev.on_built_entity,ev.on_robot_built_entity,ev.on_space_platform_built_entity,
    ev.script_raised_built,ev.script_raised_revive,ev.on_entity_cloned} do listen(event,plant,true) end
listen(ev.on_object_destroyed,function(event)
  territory.lost(event.registration_number);wake()
end)
for _,event in ipairs{ev.script_raised_teleported,ev.on_cancelled_deconstruction} do
  listen(event,function(data)
    local e,s=data.entity,storage.organism
    local c=s.cores[e.unit_number] or s.owners[e.unit_number]
    if c then territory.rebuild(c) end
    territory.changed(e)
  end,true)
end
for _,event in ipairs{ev.on_pre_surface_deleted,ev.on_pre_surface_cleared} do
  listen(event,function(data)
    for _,c in pairs(storage.organism.cores) do
      if c.surface==data.surface_index then territory.remove(c) end
    end
    wake()
  end)
end
local function research(force)
  local rate=cfg.rate(force,'metabolism')
  for _,c in pairs(storage.organism.cores) do
    if c.entity.valid and c.entity.force==force then c.rate=rate end
  end
end
for _,event in ipairs{ev.on_research_finished,ev.on_research_reversed} do
  listen(event,function(data)
    if data.research.name:match('^tg%-organism%-metabolism%-') then research(data.research.force) end
  end)
end
listen(ev.on_force_created,function(data) recipes(data.force) end)
listen(ev.on_technology_effects_reset,function(data) recipes(data.force);research(data.force) end)
listen(ev.on_forces_merged,configure)
listen(ev.on_entity_settings_pasted,function(event)
  local a,b=event.source,event.destination
  if not cfg.enabled or not a.valid or not b.valid or b.name~=cfg.name or a.force~=b.force then return end
  local cores=storage.organism.cores
  local src,dst=cores[a.unit_number],cores[b.unit_number]
  if src and dst then dst.cfg=circuit.settings(src.cfg);panel.changed(dst) end
end)
listen(ev.on_runtime_mod_setting_changed,function(data)
  if data.setting=='tg-organism-interval' then
    storage.organism.interval=settings.global[data.setting].value*60
    for _,c in pairs(storage.organism.cores) do c.changed=data.tick end
  end
end)
local function blueprint(e,plan,index)
  local core=e.name==cfg.name and storage.organism.cores[e.unit_number]
  if core then plan.set_blueprint_entity_tag(index,'tg_organism',core.cfg) end
end
panel.register(listen)
guides.register(listen)
return {configure=configure,blueprint=blueprint,load=wake}
