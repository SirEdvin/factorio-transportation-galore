local on_tick=require('on-tick')
local path=require('magnetic-freight-rails.path')
local C=require('magnetic-freight-rails.cargo')
local T=require('magnetic-freight-rails.traffic')
local motion=require('magnetic-freight-rails.motion')
local ui=require('magnetic-freight-rails.gui')
local enabled=settings.startup['tg-enable-magnetic-freight-rails'].value
local ev=defines.events
local private={['tg-mag-feed']=true,['tg-mag-bank']=true,['tg-mag-launch']=true,
  ['tg-mag-hold']=true,['tg-mag-salvage']=true}
local listen,fast,slow
local function move()
  motion.step()
  listen()
end
local function service()
  local g=storage.mag
  if next(g.views) then ui.refresh() end
  if g.count>0 or next(g.power) then
    T.wake(true)
    T.service(g.stations[game.tick%3])
  end
  listen()
end
listen=function()
  local g=storage.mag
  if not g then return end
  local f=enabled and next(g.moving)~=nil
  local s=enabled and (g.count>0 or next(g.power)~=nil or next(g.views)~=nil)
  if f~=fast then fast=f; on_tick('magnetic',f and move or nil) end
  if s~=slow then slow=s; script.on_nth_tick(11,s and service or nil) end
end
local function build(event)
  local g,e=storage.mag,event.destination or event.entity
  if event.source and private[event.source.name] then e.destroy(); return end
  local role=path.names[e.name]
  if not role or g.nodes[e.unit_number] then return end
  local source=event.source and g.nodes[event.source.unit_number]
  local tag=source and source.cfg or event.tags and event.tags.tg_mag
  local n={id=e.unit_number,role=role,entity=e,surface=e.surface,force=e.force,dir=e.direction,rev=1,
    cfg=path.settings(role,tag),x=e.position.x,y=e.position.y}
  if role=='station' then
    n.inv=e.get_inventory(defines.inventory.chest)
    if event.source then n.inv.clear() end
  else e.operable=false end
  if not enabled and not event.relocating then
    C.stock(n); C.stock(n,event); e.destroy(); return
  end
  n.reg=script.register_on_object_destroyed(e)
  C.watch(n)
  g.nodes[n.id],g.regs[n.reg]=n,n
  path.edit(n)
  C.power(n)
  ui.mark(n)
  if not enabled then C.status(n,'off') end
end
local function remove(n,mined,moved)
  if not n or n.removed then return end
  local g=storage.mag
  n.removed=true
  g.nodes[n.id],g.regs[n.reg]=nil,nil
  ui.clear_marks(n)
  for _,key in ipairs{'feed','bank'} do
    if n[key] and n[key].valid then n[key].destroy() end
  end
  if n.inv then
    C.watch(n)
    -- Mining has already transferred public stock into the native result buffer.
    if not mined and not moved and n.surface.valid then C.stock(n) end
    if n.docked and n.docked.box.valid then T.retire(n.docked,'salvage') end
  end
  T.broken(n)
  path.edit(n,true)
end
local function changed(event)
  local e=event.entity
  if not e.valid or not path.names[e.name] then return end
  local n=storage.mag.nodes[e.unit_number]
  if not n then return end
  if event.name==ev.script_raised_teleported then
    local cfg=n.cfg
    remove(n,false,true)
    build{entity=e,tags={tg_mag=cfg},relocating=true}
    return
  end
  if n.dir~=e.direction then
    T.broken(n)
    n.rev,n.dir=n.rev+1,e.direction
  end
  path.edit(n)
  ui.mark(n)
end
local function configure()
  storage.mag=storage.mag or {nodes={},regs={},ports={},watchers={},stations={[0]={},{},{}},count=0,
    shells={},wrecks={},moving={},parked={},power={},views={}}
  local g=storage.mag
  g.enabled=enabled
  for index in pairs(g.views) do ui.close(index) end
  for _,group in ipairs{g.wrecks,g.shells} do
    for id,b in pairs(group) do
      if b.box.valid then
        b.force=b.box.force
        -- Older saves repeated the alert above the shell, even on a stationary wreck.
        if b.note and b.note.valid then b.note.destroy() end
        b.note=nil
        if b.on_deck==nil then C.draw(b) end
        if not enabled and group==g.shells then T.retire(b,'off',b.crushed) end
      else group[id],g.moving[id],g.parked[id],g.power[id]=nil,nil,nil,nil end
    end
  end
  for _,n in pairs(g.nodes) do
    if not n.entity.valid then remove(n)
    else
      n.force=n.entity.force
      path.edit(n)
      C.watch(n)
      if not enabled or not n.feed or not n.feed.valid or n.bank and not n.bank.valid then C.power(n) end
      if enabled then C.status(n,nil) else C.status(n,'off') end
      ui.mark(n)
    end
  end
  for _,force in pairs(game.forces) do
    local tech=force.technologies['tg-magnetic-freight-rails']
    tech.enabled=enabled
    for name in pairs(path.names) do force.recipes[name].enabled=enabled and tech.researched end
    force.recipes[C.shell].enabled=enabled and tech.researched
  end
  listen()
end
-- Preserve the chain of per-method filters, including the methods' dynamic tick handlers.
local function register(event,fn,filtered)
  local previous=script.get_event_handler(event)
  local filters
  if filtered then
    filters=script.get_event_filter(event) or {}
    for name in pairs(path.names) do filters[#filters+1]={filter='name',name=name} end
    if event==ev.on_entity_cloned then
      for name in pairs(private) do filters[#filters+1]={filter='name',name=name} end
    end
  end
  script.on_event(event,function(data)
    if filtered then
      local e=data.source or data.entity
      if not e.valid then return end
      if path.names[e.name] or private[e.name] then fn(data); T.wake(); listen(); return end
    end
    if previous then previous(data) end
    if not filtered then fn(data); T.wake(); listen() end
  end,filters)
end
for _,event in ipairs{ev.on_built_entity,ev.on_robot_built_entity,ev.on_space_platform_built_entity,
    ev.script_raised_built,ev.script_raised_revive,ev.on_entity_cloned} do register(event,build,true) end
for _,event in ipairs{ev.on_player_mined_entity,ev.on_robot_mined_entity,ev.on_space_platform_mined_entity,
    ev.script_raised_destroy,ev.on_entity_died} do
  register(event,function(data) remove(storage.mag.nodes[data.entity.unit_number],data.buffer) end,true)
end
for _,event in ipairs{ev.on_marked_for_deconstruction,ev.on_cancelled_deconstruction,ev.script_raised_teleported} do
  register(event,changed,true)
end
register(ev.on_player_rotated_entity,changed)
register(ev.on_player_flipped_entity,changed)
register(ev.on_object_destroyed,function(event) remove(storage.mag.regs[event.registration_number]) end)
register(ev.on_forces_merged,configure)
register(ev.on_entity_settings_pasted,function(event)
  local a,b=event.source,event.destination
  if enabled and a.valid and b.valid and a.name==b.name and a.force==b.force then
    local src,dst=storage.mag.nodes[a.unit_number],storage.mag.nodes[b.unit_number]
    if src and dst and src.cfg then ui.update(dst,src.cfg) end
  end
end)
register(ev.on_gui_opened,function(event)
  local e=event.entity
  local n=e and e.valid and storage.mag.nodes[e.unit_number]
  if n and n.inv then ui.open(game.get_player(event.player_index),n,false) end
end)
for _,event in ipairs{ev.on_gui_click,ev.on_gui_selection_state_changed,ev.on_gui_confirmed,ev.on_gui_text_changed,
    ev.on_gui_value_changed,ev.on_gui_elem_changed,ev.on_gui_switch_state_changed,ev.on_gui_checked_state_changed} do
  local previous=script.get_event_handler(event)
  script.on_event(event,function(data)
    if previous then previous(data) end
    if ui.edit(data) then T.wake(); listen() end
  end)
end
for _,event in ipairs{ev.on_gui_closed,ev.on_player_changed_force,ev.on_player_changed_surface,ev.on_player_left_game} do
  register(event,ui.closed)
end
script.on_event('tg-mag-panel',function(event)
  local p=game.get_player(event.player_index)
  local n=enabled and p.selected and storage.mag.nodes[p.selected.unit_number]
  if n and n.inv and ui.can_open(p,n) then p.opened=n.entity
  else ui.open(p,n and n.cfg and n or nil,true) end
  listen()
end)
local function blueprint(e,plan,index)
  local n=e.unit_number and storage.mag.nodes[e.unit_number]
  if n and n.cfg then plan.set_blueprint_entity_tag(index,'tg_mag',n.cfg) end
end
return {configure=configure,load=listen,blueprint=blueprint}
