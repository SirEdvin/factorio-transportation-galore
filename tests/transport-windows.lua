-- Graphical client: click each centered building; press Escape after TG_CLOSE.
local check=require('profile')
local red=defines.wire_connector_id.circuit_red
local views={
  {'fast-inserter'}, {'roboport'}, {'tg-brigade-crane','tg_crane'},
  {'tg-flume-pump','tg_flume'}, {'tg-flume-channel','tg_flume'},
  {'tg-beetle-loader','tg_beetle','tg-beetle.reports'},
  {'tg-biter-provider'}, {'tg-biter-requester'}, {'tg-biter-nest','tg_colony','tg-biter.breed'},
  {'tg-quantum-exchange-chamber','tg_quantum','tg-q.wire'},
  {'tg-postal-station','tg_postal','tg-postal.green'}, {'tg-mag-station','tg_mag'},
  {'tg-beetle-junction','tg_beetle'}
}
local scene=require('courier-scene')
scene.prepare(158,24,function(f)
  -- Unlock controls before a player joins, not over the review captures.
  f.technologies['circuit-network'].researched=true
  f.technologies['tg-cargo-biters'].researched=true
end)
local function setup(p)
  check()
  p.opened=nil;p.zoom=1
  local f,s=p.force,p.surface
  local function at(name,x,y,d)
    return (assert(s.create_entity{name=name,position={x,y},force=f,direction=d or 0,raise_built=true},name))
  end
  storage.rows={}
  for i,spec in ipairs(views) do
    local x=12*i-6
    if spec[2]=='tg_postal' then x=x+1;at('straight-rail',x,1,4) end
    local e
    local pole=at('medium-electric-pole',x+3.5,4.5)
    if spec[2]=='tg_postal' then
      local ghost=assert(s.create_entity{name='entity-ghost',inner_name=spec[1],position={x,4},force=f,
        direction=0,tags={tg_postal={mode='receive',address='Wall',high=false}}})
      local _
      _,e=ghost.revive{raise_revive=true};assert(e)
      storage.receiver=e
    elseif spec[1]=='tg-flume-pump' then
      local template=assert(s.create_entity{name='entity-ghost',inner_name=spec[1],position={x,4},force=f,
        tags={tg_flume={target=3,wired=true}}})
      local _
      _,e=template.revive{raise_revive=true};assert(e)
      local bus=at('constant-combinator',x+4.5,6.5)
      bus.get_or_create_control_behavior().get_section(1).set_slot(1,{value={type='virtual',name='signal-T',quality='normal'},min=12})
      assert(bus.get_wire_connector(red,true).connect_to(pole.get_wire_connector(red,true)))
    elseif spec[1]=='tg-beetle-junction' then
      e=scene.put('junction',x,4,4,f,{exits={
        {{name='iron-plate'},{name='copper-plate'},[5]={name='steel-plate'}},
        {{name='coal'}},{{name='iron-gear-wheel'},{name='electronic-circuit'}}}})
    else e=at(spec[1],x,4) end
    storage.rows[i]={e=e,pole=pole}
  end
  storage.index=1
  log('TG_SCALE '..p.display_scale..' '..serpent.line(p.display_resolution))
end
local function root(p,name)
  local a,b=p.gui.relative[name],p.gui.screen[name]
  assert(not (a and b),'duplicate '..name)
  return a or b
end
local function visible(element,key,shown)
  local count,found=0,false
  local function walk(e,active)
    active=active and e.visible
    if e.type=='label' or e.type=='checkbox' or e.type=='button' then
      local c=e.caption
      if type(c)=='table' and c[1]==key then count=count+1;found=active end
      if type(c)=='table' then assert(not c[1]:match('%.apply$') and not c[1]:match('%.save$')) end
    end
    for _,child in pairs(e.children) do walk(child,active) end
  end
  walk(element,true)
  assert(count==1,key..' '..count);assert(found==shown,key..' visibility')
end
-- Reuse the same chest and address after the wire cycle. Exercise the native
-- chooser, including Escape with a selection and closing the chest itself.
local function receiver(p,t)
  local e=storage.receiver
  local step=storage.mail
  local function advance(key) storage.mail=key;log('TG_MAIL '..key) end
  if not step then
    assert(p.teleport({e.position.x,e.position.y+4}));p.zoom=1
    p.opened=e;advance('select');return
  end
  local panel=root(p,'tg_postal')
  if step=='close' and not p.opened then
    assert(not panel);p.opened=e;advance('reopen');return
  end
  if step=='check' and not p.opened then p.opened=e;return end
  if not panel then return end
  local cfg=panel.body.settings
  assert(cfg.mode.switch_state=='right' and cfg.destination.selected_index==2 and cfg.destination.items[2]=='Wall')
  local slot=cfg.accept.receive_filter
  assert(slot.type=='choose-elem-button' and slot.elem_type=='item' and slot.parent.visible)
  if step=='select' and slot.elem_value=='iron-plate' then
    storage.slot=slot;advance('cancel')
  elseif step=='cancel' and storage.clicked then
    assert(storage.slot==slot and slot.elem_value=='iron-plate')
    if t>storage.clicked+45 then advance('close') end
  elseif step=='reopen' then
    assert(slot.elem_value=='iron-plate' and not storage.slot.valid)
    game.take_screenshot{player=p,show_gui=true,force_render=true,path='mail-filter.png'}
    advance('clear')
  elseif step=='clear' and not slot.elem_value then
    p.opened=nil;advance('check')
  elseif step=='check' and p.opened==e then
    assert(not slot.elem_value);p.opened=nil
    storage.done=true;log('TG_DELIVERED windows')
  end
end
script.on_event(defines.events.on_gui_click,function(event)
  if storage.mail=='cancel' and event.element==storage.slot then storage.clicked=event.tick end
end)
script.on_event(defines.events.on_tick,function(event)
  local t,p=event.tick,game.connected_players[1]
  if not p or t<12 or storage.done then return end
  if not storage.rows then setup(p) end
  local i=storage.index
  local row,spec=storage.rows[i],views[i]
  if not row then return receiver(p,t) end
  local e,name,key=row.e,spec[2],spec[3]
  if not row.ready then
    assert(p.teleport({e.position.x,e.position.y+4}));p.zoom=1
    assert(p.can_reach_entity(e))
    row.ready=t;log('TG_OPEN '..i..' '..e.name);return
  end
  if row.close then
    if not p.opened and t>row.close+5 then
      if name then assert(not root(p,name),'orphan '..name) end
      assert(p.is_cursor_empty());storage.index=i+1
    end
    return
  end
  if not row.start then
    if not p.opened then return end
    if name then row.panel=assert(root(p,name),name) else assert(p.opened==e) end
    row.start=t
  end
  local age=t-row.start
  if name then assert(row.panel.valid and root(p,name)==row.panel,name..' replaced') end
  if age==50 or age==150 or age==250 then
    local state=age==50 and 'local' or age==150 and 'wired' or 'detached'
    if key then visible(row.panel,key,age==150)
    elseif name=='tg_flume' or name=='tg_crane' then assert(row.panel.panels.circuit.visible==(age==150)) end
    if e.name=='tg-flume-pump' then
      local main=row.panel.panels.main
      assert(main.fluids.water.toggled and not main.fluids.lubricant.toggled)
      assert(main.fleet.target.enabled==(age~=150) and main.fleet.target.caption==(age==150 and '12' or '3'),state)
    elseif e.name=='tg-beetle-junction' then
      local rows=row.panel.body.children
      assert(#rows==4 and #rows[1].slots.children==5)
      local last=rows[1].slots.slot5
      if script.feature_flags.quality then assert(last.sprite=='item/steel-plate')
      else assert(last.elem_value=='steel-plate') end
    end
    game.take_screenshot{player=p,show_gui=true,force_render=true,path=e.name..'-'..state..'.png'}
    log('TG_VIEW '..i..' '..state)
  elseif age==75 or age==175 then
    local a,b=e.get_wire_connector(red,true),row.pole.get_wire_connector(red,true)
    if age==75 then assert(a.connect_to(b)) else assert(a.disconnect_from(b)) end
  elseif age==275 then row.close=t;log('TG_CLOSE '..i) end
end)
