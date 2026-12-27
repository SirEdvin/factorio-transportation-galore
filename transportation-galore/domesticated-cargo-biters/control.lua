local net=require('domesticated-cargo-biters.network')
local plans=require('domesticated-cargo-biters.plans')
local market=require('domesticated-cargo-biters.market')
local workers=require('domesticated-cargo-biters.workers')
local cargo=require('domesticated-cargo-biters.custody')
local ui=require('domesticated-cargo-biters.gui')
local enabled=settings.startup['tg-enable-cargo-biters'].value
local ev=defines.events
local roles={}
for _,role in ipairs{'nest','trough','loader','unloader','vent'} do roles['tg-biter-'..role]=role end
local private={['tg-biter-wreck']=true,['tg-biter-cache']=true,['tg-cargo-biter']=true}
local listen,remove
local function tick(event)
  local c=storage.colony
  ui.refresh()
  local batch=c.due[event.tick]
  if batch then
    c.due[event.tick]=nil
    for ticket,o in pairs(batch) do
      if ticket==o.ticket and o.due==event.tick then
        o.due=nil
        if o.entrance then net.wake(o.entrance)
        elseif o.expiry then workers.expired(o.expiry)
        elseif o.a then net.retry(o)
        elseif o.home then workers.advance(o)
        elseif o.paid and net.live(o) then workers.hatch(o)
        else net.wake(o) end
      end
    end
  end
  for player,stamp in pairs(c.prints) do if stamp.tick<event.tick then c.prints[player]=nil end end
  for _,n in pairs(c.watch[event.tick/6%10+1]) do
    if not n.entity.valid then remove(n)
    elseif net.live(n) then workers.observe(n) end
  end
  local dirty=c.dirty
  c.dirty={}
  for _,g in pairs(dirty) do workers.dispatch(g) end
  listen()
end
local function maintain()
  local c=storage.colony
  for _,o in pairs(c.alerts) do
    local e=o.entity or o.a.entity
    if not e.valid or o.inv and c.salvage[o.id] and o.inv.is_empty() then net.alert(o)
    else e.force.add_custom_alert(e,{type='item',name='tg-biter-saddle'},o.alert,true) end
  end
  listen()
end
local function arrived(event)
  workers.arrived(event)
  listen()
end
local polling,orders,alerts
listen=function()
  local c=storage.colony
  if not c then return end
  local poll=enabled and (c.observed>0 or next(c.views)~=nil or next(c.due)~=nil or next(c.dirty)~=nil)
  local move=enabled and next(c.moving)~=nil
  local warn=next(c.alerts)~=nil
  if polling~=poll then polling=poll; script.on_nth_tick(6,poll and tick or nil) end
  if orders~=move then orders=move; script.on_event(ev.on_ai_command_completed,move and arrived or nil) end
  if alerts~=warn then alerts=warn; script.on_nth_tick(173,warn and maintain or nil) end
end
local function build(event)
  local e=event.destination or event.entity
  local c,id=storage.colony,e.unit_number
  if event.source and private[event.source.name] then e.destroy(); return end
  if e.type=='entity-ghost' then plans.place(e,event); return end
  local role=roles[e.name]
  if not role or c.nodes[id] then return end
  local half=role=='nest' and 1.5 or role=='vent' and .5 or 1
  local p=e.position
  local n={id=id,entity=e,force=e.force,surface=e.surface,x=p.x,y=p.y,half=half,role=role,
    point={x=p.x,y=p.y+half+.5},reg=script.register_on_object_destroyed(e),
    inv=e.get_inventory(defines.inventory.chest),edges={},parked={},stock={},since={},incoming={},promised={}}
  if role=='nest' then n.population,n.away,n.sleepers=0,{},{} end
  if role~='vent' then c.watch[id%10+1][id]=n; c.observed=c.observed+1 end
  local source=event.source and c.nodes[event.source.unit_number]
  if event.source and n.inv then n.inv.clear() end
  n.cfg=plans.settings(role,source and source.cfg)
  c.nodes[id],c.regs[n.reg]=n,n
  net.rebuild(n)
  if not source then plans.place(e,event,n) end
end
remove=function(n,buffer)
  local c=storage.colony
  c.nodes[n.id],c.regs[n.reg]=nil,nil
  if n.role~='vent' then c.watch[n.id%10+1][n.id]=nil; c.observed=c.observed-1 end
  if n.alert then net.alert(n) end
  local stock=not buffer and n.inv and n.inv.valid and n.inv or nil
  workers.evacuate(n,buffer,stock)
  for id in pairs(n.edges) do net.unlink(n,c.nodes[id]) end
  net.rebuild(n)
  workers.changed()
end
local function gone(o,buffer)
  if not o then return end
  if o.ghost then plans.forget(o)
  elseif o.home then workers.recover(o,true)
  elseif o.role then remove(o,buffer)
  else cargo.removed(o,buffer) end
end
local function mark(event)
  local c=storage.colony
  local n=c.nodes[event.entity.unit_number]
  if not n then return end
  if event.name==ev.script_raised_teleported then
    remove(n,n.inv); build(event); return
  end
  if not net.live(n) then workers.evacuate(n) end
  net.rebuild(n)
  if net.live(n) then for id in pairs(n.edges) do net.rebuild(n,c.nodes[id]) end end
  workers.changed()
end
local function configure()
  storage.colony=storage.colony or {version=2,nodes={},workers={},moving={},salvage={},regs={},ghosts={},
    sequence=0,observed=0,watch={{},{},{},{},{},{},{},{},{},{}},alerts={},due={},dirty={},views={},first={},prints={}}
  local c=storage.colony
  if c.version==1 then
    for _,w in pairs(c.workers) do market.migrate(w) end
    c.version=2
  end
  c.enabled=enabled
  for _,p in pairs(game.players) do ui.close(p); ui.cancel(p) end
  for _,n in pairs(c.nodes) do
    if n.entity.valid then n.force=n.entity.force end
  end
  if not enabled then
    for _,w in pairs(c.workers) do workers.recover(w,not w.entity.valid) end
  end
  for _,n in pairs(c.nodes) do
    if not n.entity.valid then remove(n)
    else
      n.cfg=plans.settings(n.role,n.cfg)
      if not enabled then
        workers.evacuate(n); net.alert(n)
        n.promised,n.incoming,n.since={},{},{}
      end
    end
  end
  if not enabled then
    c.due,c.dirty={},{}
    for _,n in pairs(c.nodes) do
      for _,edge in pairs(n.edges) do net.alert(edge); edge.due=nil end
    end
  else
    workers.changed()
    for _,n in pairs(c.nodes) do
      if n.group then n.group.routes={}; net.wake(n) end
      for _,edge in pairs(n.edges) do
        if edge.a==n and edge.fault and not edge.alert then net.alert(edge,edge.fault) end
      end
    end
  end
  for _,force in pairs(game.forces) do
    for _,id in ipairs{'tg-cargo-biters','tg-biter-capacity','tg-biter-culture'} do
      local tech=force.technologies[id]
      if tech then tech.enabled=enabled end
    end
    for _,role in ipairs{'nest','trough','loader','unloader','vent','feed','fish-feed','saddle','repair','culture'} do
      local recipe=force.recipes['tg-biter-'..role]
      if recipe then recipe.enabled=enabled and force.technologies[role=='culture' and 'tg-biter-culture' or 'tg-cargo-biters'].researched end
    end
  end
  listen()
end
-- Preserve the existing method filters and their unfiltered GUI/lifecycle handlers.
local function register(event,fn,filtered,ghosts)
  local previous=script.get_event_handler(event)
  local filters
  if filtered then
    filters=script.get_event_filter(event) or {}
    for name in pairs(roles) do
      filters[#filters+1]={filter='name',name=name}
      if ghosts then filters[#filters+1]={filter='ghost_name',name=name} end
    end
    for name in pairs(private) do filters[#filters+1]={filter='name',name=name} end
  end
  script.on_event(event,function(data)
    if filtered then
      local e=data.source or data.entity
      if not e.valid then return end
      if roles[e.name] or private[e.name] or ghosts and e.type=='entity-ghost' and roles[e.ghost_name] then
        fn(data); listen(); return
      end
    end
    if previous then previous(data) end
    if not filtered then fn(data); listen() end
  end,filters)
end
for _,event in ipairs{ev.on_built_entity,ev.on_robot_built_entity,ev.on_space_platform_built_entity,
    ev.script_raised_built,ev.script_raised_revive,ev.on_entity_cloned} do register(event,build,true,true) end
for _,event in ipairs{ev.on_player_mined_entity,ev.on_robot_mined_entity,ev.on_space_platform_mined_entity,
    ev.script_raised_destroy,ev.on_entity_died} do
  register(event,function(data)
    local c,id=storage.colony,data.entity.unit_number
    gone(c.nodes[id] or c.workers[id] or c.salvage[id],data.buffer)
  end,true)
end
register(ev.on_object_destroyed,function(event) gone(storage.colony.regs[event.registration_number]) end)
register(ev.on_forces_merged,configure)
for _,event in ipairs{ev.on_marked_for_deconstruction,ev.on_cancelled_deconstruction,ev.script_raised_teleported} do
  register(event,mark,true)
end
register(ev.on_pre_build,plans.start)
register(ev.on_blueprint_settings_pasted,function(event)
  local e=event.entity
  if not e.valid then return end
  if e.type=='entity-ghost' and roles[e.ghost_name] then plans.place(e,event)
  elseif roles[e.name] then plans.place(e,event,storage.colony.nodes[e.unit_number]) end
end)
register(ev.on_entity_settings_pasted,function(event)
  local a,b=event.source,event.destination
  if not (a.valid and b.valid and a.name==b.name and a.force==b.force) then return end
  local nodes=storage.colony.nodes
  local src,dst=nodes[a.unit_number],nodes[b.unit_number]
  if src and dst then dst.cfg=plans.settings(dst.role,src.cfg); net.wake(dst) end
end)
register(ev.on_player_selected_area,function(event) ui.link(event,false) end)
register(ev.on_player_alt_selected_area,function(event) ui.link(event,true) end)
register(ev.on_gui_opened,function(event)
  local e=event.entity
  if e and e.valid then ui.open(game.get_player(event.player_index),storage.colony.nodes[e.unit_number]) end
end)
for _,event in ipairs{ev.on_gui_click,ev.on_gui_elem_changed,ev.on_gui_checked_state_changed,
    ev.on_gui_text_changed,ev.on_gui_confirmed,ev.on_gui_selection_state_changed} do register(event,ui.edit) end
register(ev.on_player_cursor_stack_changed,function(event)
  if storage.colony.first[event.player_index] then ui.cancel(game.get_player(event.player_index)) end
end)
for _,event in ipairs{ev.on_gui_closed,ev.on_player_changed_force,ev.on_player_changed_surface,ev.on_player_left_game} do
  register(event,function(data)
    local p=game.get_player(data.player_index)
    ui.close(p); ui.cancel(p)
  end)
end
script.on_event('tg-biter-rescue',function(event) ui.rescue(event); listen() end)
return {configure=configure,load=listen,blueprint=plans.blueprint}
