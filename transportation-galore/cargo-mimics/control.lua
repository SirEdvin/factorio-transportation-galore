local commands=require('on-command-completed')
local on_tick=require('on-tick')
local route=require('cargo-mimics.route')
local cargo=require('cargo-mimics.cargo')
local signals=require('cargo-mimics.signals')
local ui=require('cargo-mimics.gui')
local enabled=settings.startup['tg-enable-cargo-mimics'].value
local ev=defines.events
local bay,chest='tg-mimic-bay','tg-cargo-mimic'
local names={[bay]=true,[chest]=true,['tg-mimic-walker']=true,['tg-mimic-pack']=true,
  ['tg-mimic-salvage']=true,['tg-mimic-port']=true}
local listen,running
local function tick()
  local g=storage.mimics
  if game.tick%120==0 then
    for id,box in pairs(g.recover) do if cargo.drop(box) then g.recover[id]=nil end end
  end
  if not enabled then listen();return end
  for _,v in pairs(g.moving) do route.step(v) end
  for _,b in pairs(g.report) do
    if b.entity.valid and b.visitor and b.visitor.entity.valid then signals.report(b) end
  end
  for _,v in pairs(g.observe) do route.evaluate(v) end
  if next(g.views) then ui.refresh() end
  listen()
end
listen=function()
  local g=storage.mimics
  if not g then return end
  local moving=enabled and next(g.moving)~=nil
  commands.listen('mimics',moving and route.completed or nil)
  local need=moving or next(g.recover)~=nil or enabled and (next(g.views)~=nil or next(g.observe)~=nil or next(g.report)~=nil)
  if need~=running then running=need;on_tick('mimics',need and tick or nil) end
end
local function retire(v,carrier,mined)
  local g=storage.mimics
  route.release(v);route.alert(v,false)
  if v.bay then v.bay.visitor=nil;route.free(v.bay) end
  if v.pack or not mined then cargo.salvage(v,carrier,v.pack and not mined) end
  if v.pack and v.pack.valid and v.inv.is_empty() then v.pack.destroy() end
  g.visitors[v.id],g.observe[v.id],g.moving[v.unit],g.objects[v.unit],g.regs[v.reg]=nil,nil,nil,nil,nil
end
local function remove(n,mined)
  if not n then return end
  local g=storage.mimics
  if n.ghost then
    if n.bay.order==n then n.bay.order=nil end
    g.regs[n.reg]=nil
  elseif n.key then
    local group=g.names[n.key];group[n.id]=nil
    if not next(group) then g.names[n.key]=nil end
    g.bays[n.id],g.regs[n.reg],g.objects[n.id],g.report[n.id]=nil,nil,nil,nil
    signals.clear(n)
    if n.order and n.order.ghost.valid then n.order.ghost.destroy() end
    if n.visitor then
      local v=n.visitor;retire(v,true)
      if v.entity.valid then v.entity.destroy() end
    end
  else retire(n,false,mined) end
end
local function host(e)
  local h=e.surface.find_entity(bay,e.position)
  local b=h and storage.mimics.bays[h.unit_number]
  if b and h.force==e.force and h.position.x==e.position.x and h.position.y==e.position.y
      and not h.to_be_deconstructed() and not b.visitor and not b.claim then return b end
end
local function order(b,ghost)
  local n={bay=b,ghost=ghost,reg=script.register_on_object_destroyed(ghost)}
  b.order,storage.mimics.regs[n.reg]=n,n
end
local function build(event)
  local e=event.destination or event.entity
  local g=storage.mimics
  local tag=event.tags and event.tags.tg_mimic
  if type(tag)~='table' then tag={} end
  if e.type=='entity-ghost' then
    if e.ghost_name==chest then
      local b=host(e)
      if not b or b.order then e.destroy() else order(b,e) end
    end
    return
  end
  if event.source then e.destroy();return end
  if g.objects[e.unit_number] then return end
  if not enabled then cargo.refund(e,event);return end
  if e.name==bay then
    local b={entity=e,id=e.unit_number,force=e.force,surface=e.surface,x=e.position.x,y=e.position.y}
    route.track(b);g.bays[b.id]=b
    local c=e.get_or_create_control_behavior();c.read_contents,c.read_empty_slots=false,false
    local name=type(tag.name)=='string' and tag.name:find('%S') and tag.name or ('Bay '..b.id)
    route.update(b,name,tag.cfg)
    if type(tag.visitor)=='table' then
      local ghost=e.surface.create_entity{name='entity-ghost',inner_name=chest,position=e.position,
        force=e.force,quality=tag.visitor.quality,tags={tg_mimic={rows=signals.program(tag.visitor.rows)}}}
      if ghost then order(b,ghost) end
    end
  elseif e.name==chest then
    local b=host(e)
    if not b then cargo.refund(e,event);return end
    if b.order then remove(b.order) end
    route.place(e,b,tag.rows)
  end
end
local function recipes(force)
  local t=force.technologies['tg-cargo-mimics']
  t.enabled=enabled
  for _,name in ipairs{bay,chest} do force.recipes[name].enabled=enabled and t.researched end
end
local function configure()
  storage.mimics=storage.mimics or {serial=0,bays={},visitors={},objects={},regs={},names={},moving={},observe={},report={},views={},recover={}}
  local g=storage.mimics
  if not enabled then
    for index in pairs(g.views) do ui.closed{player_index=index} end
  end
  for _,f in pairs(game.forces) do recipes(f) end
  for _,b in pairs(g.bays) do
    if b.entity.valid then
      b.force,b.surface=b.entity.force,b.entity.surface
      route.update(b,b.name,b.cfg)
    end
  end
  for _,v in pairs(g.visitors) do
    route.watch(v)
    if v.entity.valid and v.pack then
      if not enabled then
        route.release(v);route.alert(v,false)
        v.entity.commandable.set_command{type=defines.command.stop}
        v.entity.disabled_by_script,v.entity.minable_flag=true,true;v.due=0;v.failed=nil
        assert(v.pack.teleport(v.entity.position))
        v.status='off';v.entity.custom_status={label={'tg-mimic.off'},diode=defines.entity_status_diode.yellow}
      end
    end
  end
  listen()
end
local function register(event,fn,filtered,ghosts)
  local previous=script.get_event_handler(event)
  local filters
  if filtered then
    filters=script.get_event_filter(event) or {}
    for name in pairs(names) do filters[#filters+1]={filter='name',name=name} end
    if ghosts then filters[#filters+1]={filter='ghost_name',name=chest} end
  end
  script.on_event(event,function(data)
    if filtered then
      local e=data.source or data.entity
      if not e.valid then return end
      if names[e.name] or ghosts and e.type=='entity-ghost' and e.ghost_name==chest then
        fn(data);listen();return
      end
    end
    if previous then previous(data) end
    if not filtered and storage.mimics then fn(data);listen() end
  end,filters)
end
for _,event in ipairs{ev.on_built_entity,ev.on_robot_built_entity,ev.on_space_platform_built_entity,
    ev.script_raised_built,ev.script_raised_revive,ev.on_entity_cloned} do register(event,build,true,true) end
for _,event in ipairs{ev.on_player_mined_entity,ev.on_robot_mined_entity,ev.on_space_platform_mined_entity,
    ev.script_raised_destroy,ev.on_entity_died} do
  register(event,function(data) remove(storage.mimics.objects[data.entity.unit_number],data.buffer~=nil) end,true)
end
-- Once a player opens the recovery chest, leave it under manual control.
register(ev.on_gui_opened,function(data)
  local e=data.entity
  if e and e.valid and e.name=='tg-mimic-salvage' then storage.mimics.recover[e.unit_number]=nil end
  if enabled and e and e.valid and (e.name==bay or e.name==chest) then
    ui.open(game.get_player(data.player_index),e)
  end
end)
script.on_event('tg-open-mimic',function(event)
  local p=game.get_player(event.player_index)
  local e=p.selected
  if enabled and not event.in_gui and not p.opened and e and e.valid and e.name=='tg-mimic-walker' and p.is_cursor_empty() then
    ui.open(p,e);listen()
  end
end)
for _,event in ipairs{ev.on_gui_click,ev.on_gui_switch_state_changed,ev.on_gui_elem_changed,
    ev.on_gui_text_changed,ev.on_gui_confirmed,ev.on_gui_selection_state_changed,
    ev.on_gui_value_changed,ev.on_gui_checked_state_changed} do register(event,ui.edit) end
for _,event in ipairs{ev.on_gui_closed,ev.on_player_changed_force,ev.on_player_changed_surface,
    ev.on_player_left_game,ev.on_player_removed,ev.on_player_died} do register(event,ui.closed) end
register(ev.on_object_destroyed,function(event) remove(storage.mimics.regs[event.registration_number]) end)
register(ev.on_force_created,function(event) recipes(event.force) end)
register(ev.on_forces_merged,configure)
register(ev.on_marked_for_deconstruction,function(data)
  local e=data.entity
  local n=storage.mimics.objects[e.unit_number]
  if n and (n.claim or n.visitor or n.inv and not n.inv.is_empty()) then e.cancel_deconstruction(e.force) end
end,true)
-- Vanilla copies a chest's restriction bar before the post-paste event.
-- Restore it before an Automatic program can take the inventory on a trip.
register(ev.on_pre_entity_settings_pasted,function(event)
  local to=event.destination
  if to.valid and to.name==chest then
    local v=storage.mimics.objects[to.unit_number]
    if v then v.paste_bar=v.inv.get_bar() end
  end
end)
register(ev.on_entity_settings_pasted,function(event)
  local from,to=event.source,event.destination
  if not to.valid or (to.name~=bay and to.name~=chest) then return end
  local nodes=storage.mimics.objects
  local b=nodes[to.unit_number]
  if b and b.paste_bar then b.inv.set_bar(b.paste_bar);b.paste_bar=nil end
  if not enabled or not from.valid or from.force~=to.force or from.name~=to.name then return end
  local a=nodes[from.unit_number]
  if not a or not b then return end
  if from.name==chest then route.program(b,a.rows)
  elseif from.name==bay then route.update(b,a.name,a.cfg) end
end)
local function blueprint(e,plan,index,indices)
  local g=storage.mimics
  local n=g.objects[e.unit_number]
  if not n then return end
  if e.name==bay then
    local v=n.visitor
    local tag={name=n.name,cfg=n.cfg}
    if v and indices[v.unit] then tag.visitor={rows=v.rows,quality=v.entity.quality.name} end
    plan.set_blueprint_entity_tag(index,'tg_mimic',tag)
  elseif e.name==chest then plan.set_blueprint_entity_tag(index,'tg_mimic',{rows=n.rows}) end
end
return {configure=configure,load=listen,blueprint=blueprint}
