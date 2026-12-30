local window=require('machine-window')
local cfg=require('clockwork-couriers.settings')
local display=require('clockwork-couriers.display')
local net=require('clockwork-couriers.network')
local picker=require('value-picker')
local text=display.text
local ui={}
local letters={}
for i=65,90 do letters[#letters+1]=string.char(i) end

function ui.allowed(p,e,action)
  return e.valid and p.force==e.force and p.surface==e.surface and not e.to_be_deconstructed()
    and p.controller_type~=defines.controllers.spectator
    and (p.controller_type==defines.controllers.remote or p.can_reach_entity(e))
    and (not p.permission_group or p.permission_group.allows_action(defines.input_action[action]))
end
function ui.close(p)
  local v=storage.couriers.views[p.index]
  storage.couriers.views[p.index]=nil
  if v then picker.dismiss(v) end
  if v and v.root.valid then v.root.destroy() end
end
local function row(parent) return parent.add{type='flow',direction='horizontal'} end
local function label(parent,key) return parent.add{type='label',caption=text(key)} end
local function check(parent,key,on) return parent.add{type='checkbox',caption=text(key),state=on or false} end
local function list(parent,keys,current,raw)
  local items={}
  for i,key in ipairs(keys) do items[i]=raw and key or text(key) end
  return parent.add{type='drop-down',items=items,selected_index=cfg.choice(keys,current)}
end
local function signal(parent,current)
  local elem=list(parent,letters,current,true)
  elem.style.width=65
  return elem
end
local function filter(parent,f,name)
  name=name or 'cargo_filter'
  if script.feature_flags.quality then return picker.slot(parent,name,f) end
  local item=parent.add{type='choose-elem-button',name=name,elem_type='item'}
  item.elem_value=f and f.name
  return item
end
local function amount(c)
  if c.limit==0 then return text('unlimited') end
  return tostring(c.limit)
end

local function refresh_exits(v)
  local n=v.node
  local live=cfg.live(n)
  for i,r in ipairs(v.exits) do
    local group=live and live[i]
    local slots=group or n.cfg.exits[i]
    local dir=cfg.direction(n.entity,i)+1
    local letter=cfg.compass[dir]
    r.label.caption=text(cfg.directions[dir])
    r.label.tooltip=group and text('group',letter,group.count) or live and text('channel',letter) or text('side')
    for j,e in ipairs(r.slots) do
      if group and v.picker and v.picker.owner==e then picker.dismiss(v) end
      if group or not e.enabled then
        e.enabled=not group
        if script.feature_flags.quality then picker.show(e,slots[j])
        else e.elem_value=slots[j] and slots[j].name end
      end
    end
  end
end
local function junction(v,c)
  v.close=window.title(v.root,v.root,v.node.entity.localised_name)
  local body=window.body(v.root,306)
  v.exits={}
  for i,exit in ipairs(c.exits) do
    local line=row(body)
    line.style.vertical_align='center'
    local r={label=label(line,'side'),slots={}}
    r.label.style.width=74
    local slots=line.add{type='table',name='slots',style='filter_slot_table',column_count=5}
    for j=1,5 do
      local e=filter(slots,exit[j],'slot'..j)
      e.tags={exit=i,slot=j}
      r.slots[j]=e
    end
    v.exits[i]=r
  end
  refresh_exits(v)
end

local function minimum(v)
  local c=v.node.cfg
  local offline=type(c.limit)=='table' and not v.circuit.visible
  v.override.state=not c.full
  v.override.tooltip=text(v.circuit.visible and 'minimum-wired' or 'minimum-help')
  v.limit.visible=not c.full and not offline
  v.full.visible=not v.limit.visible
  v.full.tooltip=offline and text('disconnected') or v.override.tooltip
  if v.limit.visible then picker.show(v.limit,c.limit) end
end

local function station(v,c)
  local n=v.node
  local p=game.get_player(v.root.player_index)
  local narrow=p.display_resolution.width/p.display_scale<1536
  local body=window.body(v.root,narrow and 190 or 270);body.style.padding=0
  local settings=window.group(body,'settings')
  local function line(parent)
    local f=row(parent);f.style.vertical_align='center';f.style.horizontally_stretchable=true
    return f
  end
  local function align(f) f.add{type='empty-widget'}.style.horizontally_stretchable=true end
  if n.winder then
    v.mode=list(settings,cfg.modes,c.mode)
    v.mode.style.horizontally_stretchable=true
    v.energy=settings.add{type='label',caption=text('energy',n.kj,2*n.spring/1000)}
  else
    local f=line(settings)
    label(f,'filter');align(f);v.filter=filter(f,c.filter)
    f=line(settings)
    if n.role=='loader' then
      v.override=check(f,'minimum',not c.full);align(f)
      v.full=label(f,'full-load');v.full.style.font='default-bold'
      v.limit=picker.slot(f,'threshold')
    else
      label(f,'target');align(f)
      v.limit=f.add{type='button',name='threshold',caption=amount(c),tooltip=text('target-help')}
      v.limit.style.width=96;v.limit.style.padding=0
    end
  end
  if n.role~='loader' then v.pass=check(settings,n.winder and 'partial-charge' or 'partial-drop',c.pass) end
  v.circuit=body.add{type='flow',direction='vertical',visible=cfg.wired(n)}
  v.circuit.style.horizontally_stretchable=true
  if v.override then minimum(v) end
  window.header(v.circuit,text('reports'),true)
  local signals=window.group(v.circuit,'signals');signals.style.vertical_spacing=3
  if n.winder then
    v.commands=check(signals,'wire',c.commands)
    v.commands.tooltip=text('commands')
  end
  v.outputs,v.signals={},{}
  v.outputs.cargo=check(signals,'cargo',c.cargo)
  for _,key in ipairs(cfg.local_keys) do
    if n.winder or (key~='flywheel' and key~='reserve') then
      local f=line(signals)
      v.outputs[key]=check(f,key,c[key]);align(f)
      v.signals[key]=signal(f,c.signals[key])
    end
  end
  signals.add{type='line'}
  v.outputs.fleet=check(signals,'fleet',c.fleet)
  v.fleet=signals.add{type='flow',direction='vertical',visible=c.fleet}
  v.fleet.style.horizontally_stretchable=true
  for _,key in ipairs(cfg.fleet_keys) do
    local f=line(v.fleet)
    label(f,key);align(f);v.signals[key]=signal(f,c.signals[key])
  end
end

local function accessible(p,v)
  local n=v.node
  return v.root.valid and storage.couriers.enabled and storage.couriers.nodes[n.id]==n
    and ui.allowed(p,n.entity,'open_gui') and n.entity.force==v.force and n.entity.surface==v.surface
    and (p.opened==(n.inv and n.entity or v.root) or v.resume and not p.opened)
end
local function stale(v)
  local n=v.node
  return v.original~=n.cfg or v.dir~=n.entity.direction or v.mirror~=n.entity.mirroring
end
local function populate(v)
  local n=v.node
  v.dir,v.mirror,v.original=n.entity.direction,n.entity.mirroring,n.cfg
  picker.dismiss(v)
  v.root.clear()
  if n.inv then station(v,n.cfg)
  else junction(v,n.cfg) end
end
function ui.open(p,n)
  if not n or not n.cfg or n.role=='arrow' or not storage.couriers.enabled or not ui.allowed(p,n.entity,'open_gui') then return end
  ui.close(p)
  local e=n.entity
  if n.inv then
    -- The shortcut raises on_gui_opened synchronously. Only that event builds the panel.
    if p.opened~=e then p.opened=e;return end
  else p.opened=nil end
  local parent=n.inv and p.gui.relative or p.gui.screen
  local args={type='frame',name='tg_beetle',direction='vertical'}
  args.caption=n.inv and text(n.winder and 'winding' or n.role) or nil
  if n.inv then args.anchor={gui=defines.relative_gui_type.container_gui,
    position=defines.relative_gui_position.right,name=e.name} end
  local v={node=n,root=parent.add(args),force=e.force,surface=e.surface}
  storage.couriers.views[p.index]=v
  populate(v)
  if not n.inv then v.root.auto_center=true;p.opened=v.root end
end
function ui.closed(p,event)
  local v=storage.couriers.views[p.index]
  if v and v.picker and event.name==defines.events.on_gui_closed then
    picker.dismiss(v)
    v.resume=true
  else ui.close(p) end
end
function ui.refresh()
  for index,v in pairs(storage.couriers.views) do
    local p=game.get_player(index)
    if not accessible(p,v) then ui.close(p)
    elseif v.resume then
      v.resume=nil
      if p.opened_gui_type==defines.gui_type.none then p.opened=v.node.inv and v.node.entity or v.root end
    elseif stale(v) then populate(v);p.print(text('stale'))
    elseif v.exits then refresh_exits(v)
    else
      local wired=cfg.wired(v.node)
      if v.circuit.visible~=wired then
        v.circuit.visible=wired
        if v.override then
          if v.picker and v.picker.owner==v.limit then picker.dismiss(v) end
          minimum(v)
        end
      end
    end
  end
end

local function commit(v,e,value)
  local n=v.node
  local c=cfg.read(n,n.cfg)
  if e==v.limit then
    c.limit=value
    if v.override then c.full,c.pass=value==nil,false
    else e.caption=amount(c) end
  elseif e==v.pass then c.pass=e.state
  elseif e==v.mode then c.mode=cfg.modes[e.selected_index]
  elseif e==v.commands then c.commands=e.state
  elseif e==v.filter then c.filter=value
  elseif v.exits then
    local i,j=e.tags.exit,e.tags.slot
    local live=cfg.live(n)
    if not i or v.exits[i].slots[j]~=e or live and live[i] then return refresh_exits(v) end
    c.exits[i][j]=value
  else
    for k,elem in pairs(v.outputs) do if e==elem then c[k]=elem.state end end
    for k,elem in pairs(v.signals) do if e==elem then c.signals[k]=letters[elem.selected_index] end end
  end
  n.cfg=cfg.read(n,c)
  if v.fleet then v.fleet.visible=n.cfg.fleet end
  v.original=n.cfg
  display.station(n)
  net.update(n)
  if e==v.limit and v.override then minimum(v)
  elseif e.type=='sprite-button' then picker.show(e,value) end
  return n
end
function ui.edit(event)
  local v=storage.couriers.views[event.player_index]
  if not v then return end
  local p,e=game.get_player(event.player_index),event.element
  if v.resume or not accessible(p,v) or not ui.allowed(p,v.node.entity,'paste_entity_settings') then return ui.close(p) end
  if stale(v) then populate(v);p.print(text('stale'));return end
  if not e or not e.valid or not e.enabled then return end
  if v.picker then
    local d=v.picker
    if d.signal and not cfg.wired(v.node) then return picker.dismiss(v) end
    local value=picker.edit(d,event)
    if value==nil then return end
    picker.dismiss(v)
    if value~=false and d.owner.valid then return commit(v,d.owner,value) end
    return
  end
  local parent=e.parent
  while parent and parent~=v.root do
    if parent==v.circuit and not cfg.wired(v.node) then populate(v);return end
    parent=parent.parent
  end
  if not parent then return end
  if e==v.close then return ui.close(p) end
  local ev=defines.events
  local enable=e==v.override and event.name==ev.on_gui_checked_state_changed
  if enable then
    if not e.state then return commit(v,v.limit,nil) end
    -- Keep Full until a complete choice is accepted, even on Escape.
    e.state=false
    e=v.limit
  end
  if enable or event.name==ev.on_gui_click then
    local n=v.node
    local clear=event.button==defines.mouse_button_type.right
    if e==v.limit then
      if clear then return commit(v,e,not v.override and 0 or nil) end
      local mode=v.override and cfg.wired(n) and 'signal' or 'constant-only'
      v.picker=picker.open(p,e,n.cfg.limit or n.capacity,mode,v.override and {min=0,max=48} or nil)
    elseif e.type=='sprite-button' and (e==v.filter or e.tags.exit) then
      local f=n.cfg.filter
      if v.exits then
        refresh_exits(v)
        if not e.enabled then return end
        f=n.cfg.exits[e.tags.exit][e.tags.slot]
      end
      if clear then return commit(v,e,nil) end
      v.picker=picker.open(p,e,f,'filter',{ops=cfg.ops})
    end
    if v.picker then v.root.enabled=false end
  elseif event.name==ev.on_gui_elem_changed then
    return commit(v,e,e.elem_value and {name=e.elem_value})
  elseif event.name==ev.on_gui_checked_state_changed or event.name==ev.on_gui_selection_state_changed then
    return commit(v,e)
  end
end
return ui
