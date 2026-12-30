local window=require('machine-window')
local cfg=require('mechanical-bucket-brigade.settings')
local targets=require('mechanical-bucket-brigade.targets')
local picker=require('value-picker')
local selector=require('circuit-selector')
local events=defines.events
local ui={}
local function text(k,...) return {'tg-brigade.'..k,...} end
local function allowed(p,key)
  return not p.permission_group or p.permission_group.allows_action(defines.input_action[key])
end
local function access(p,n)
  return storage.brigade.enabled and storage.brigade.nodes[n.id]==n and cfg.live(n)
    and n.entity.force==p.force and n.entity.surface==p.surface and p.controller_type~=defines.controllers.spectator
    and allowed(p,'open_gui') and allowed(p,'gui_click') and allowed(p,'paste_entity_settings')
    and p.can_reach_entity(n.entity)
end
local function tool(p)
  local s=p and p.cursor_stack
  return s and s.valid_for_read and s.name==targets.tool
end
local function close(index)
  local b=storage.brigade
  local v=b.windows[index]
  b.windows[index]=nil
  if v then
    local p=game.get_player(index)
    if v.key and tool(p) then p.cursor_stack.clear() end
    picker.dismiss(v)
    if v.root.valid then v.root.destroy() end
    ui.listen()
  end
  targets.clear(index)
end
function ui.reset()
  local b=storage.brigade
  b.windows,b.previews=b.windows or {},b.previews or {}
  for i in pairs(b.windows) do close(i) end
  for i in pairs(b.previews) do targets.clear(i) end
end
function ui.removed(n)
  for i,v in pairs(storage.brigade.windows) do if v.n==n then close(i) end end
end
local function watch(v,point,key)
  if v.watch[point] then return end
  local e,peer=targets.get(v.n,point,key)
  v.watch[point]={key=key,e=e,c=peer and not peer.ghost and peer.cfg,dir=peer and e.direction,
    revision=peer and peer.ghost and (e.tags or {}).tg_brigade_revision}
end
local function current(p,v)
  if not p or not v.root.valid or not access(p,v.n) or v.n.cfg~=v.original or v.dir~=v.n.entity.direction
    or v.key and not allowed(p,'select_area') then return false end
  for point,w in pairs(v.watch) do
    local e,peer=targets.get(v.n,point,w.key)
    if e~=w.e or w.c and (not peer or peer.cfg~=w.c) or w.dir and e.direction~=w.dir then return false end
    if peer and (e.to_be_deconstructed() or peer.ghost and (e.tags or {}).tg_brigade_revision~=w.revision) then return false end
  end
  return true
end
local function rows(v)
  v.watch={}
  v.list.clear()
  for _,key in ipairs(cfg.roles) do
    for i,point in ipairs(v.n.cfg[key]) do
      watch(v,point,key)
      local q=cfg.tile(v.n,point)
      local e=v.watch[point].e
      local row=v.list.add{type='flow'}
      row.style.vertical_align='center'
      local role=row.add{type='label',caption=text(key)}
      role.style.width=80
      role.style.font_color=key=='take' and {.44,.92,.89} or {1,.77,.33}
      local label=row.add{type='label',caption=e and e.localised_name or text('waiting')}
      label.style.width=160
      label.style.single_line=true
      label.tooltip=label.caption
      row.add{type='label',caption=string.format('(%g, %g)',q.x,q.y)}.style.width=106
      row.add{type='sprite-button',sprite='utility/trash',style='tool_button',tooltip=text('remove'),tags={role=key,index=i}}
    end
  end
  if #v.list.children==0 then v.list.add{type='label',style='bold_label',caption=text('none')} end
end
local function check(parent,key,state)
  return parent.add{type='checkbox',name=key,state=state==true,caption=text(key)}
end
local function show_gate(v)
  local c=v.n.cfg
  local g=c.condition
  v.enable.state=c.enabled==true
  v.signal.elem_value=g and cfg.valid(g.signal) and g.signal or nil
  for i,op in ipairs(cfg.ops) do if op==(g and g.op or '>') then v.op.selected_index=i end end
  v.operand=g and (g.right or g.limit) or 0
  picker.show(v.right,(not g or not g.right or cfg.valid(g.right)) and v.operand or nil)
  v.gate_error.visible=false
end
local function update(v)
  local status=v.n.entity.custom_status
  v.status.visible=status~=nil and v.n.state~='crane' and v.n.state~='gated'
  if v.status.visible then v.status.caption=status.label end
  local red,green=cfg.networks(v.n)
  local wired=red~=nil or green~=nil
  if v.circuit.visible and not wired then show_gate(v) end
  if v.circuit.visible~=wired then
    v.circuit.visible=wired
    if not v.key then v.root.force_auto_center() end
  end
  v.condition.visible=v.enable.state
  if wired then selector.update(v.inputs,red,green) end
  local live=wired and v.set.state
  if v.picker and (v.picker.signal and not wired or not v.picker.signal and live) then picker.dismiss(v) end
  v.filters.visible=not live
  v.hint.visible=live
  v.deny.enabled=v.use.state
  for _,s in ipairs(v.slots) do s.enabled=v.use.state and not live end
end
local function panel(v)
  local c,root=v.n.cfg,v.root
  local panels=root.add{type='flow',name='panels'}
  local machine=panels.add{type='frame',name='main',direction='vertical'}
  v.close=window.title(machine,root,v.n.entity.localised_name)
  local main=window.body(machine,426)
  local pane
  v.circuit,pane=window.circuit(panels,272)
  v.inputs=selector.header(pane,'input',c)
  local circuit=window.group(pane,'controls')
  v.status=main.add{type='label'};v.status.style.single_line=false
  local preview=main.add{type='entity-preview'};preview.entity=v.n.entity
  preview.style.size={400,144};preview.style.bottom_margin=8
  local row=main.add{type='flow',name='connections'}
  for _,k in ipairs(cfg.roles) do row.add{type='button',name=k,caption=text('add-'..k)}.style.width=198 end
  v.list=main.add{type='scroll-pane',name='links',horizontal_scroll_policy='never'}
  v.list.style.maximal_height=112;v.list.style.top_margin=4;v.list.style.bottom_margin=6;v.list.style.horizontally_stretchable=true
  rows(v)
  main.add{type='line'}
  v.filters=main.add{type='flow',name='filters'}
  v.filters.style.vertical_align='center';v.filters.style.top_margin=6
  local policy=v.filters.add{type='flow',name='policy',direction='vertical'}
  v.use=check(policy,'use',c.use_filters);v.use.tooltip=text('manual')
  v.deny=policy.add{type='switch',name='deny',switch_state=c.deny and 'right' or 'left',
    left_label_caption=text('allow'),right_label_caption=text('deny')}
  v.filters.add{type='empty-widget'}.style.horizontally_stretchable=true
  row=v.filters.add{type='table',name='slots',style='filter_slot_table',column_count=5}
  v.slots={}
  for i=1,5 do
    v.slots[i]=picker.slot(row,'slot'..i,cfg.valid(c.filters[i]) and c.filters[i] or nil)
    v.slots[i].tags={slot=i}
  end
  v.hint=main.add{type='label',caption=text('overridden')};v.hint.style.single_line=false
  v.enable=check(circuit,'enable',c.enabled)
  row=circuit.add{type='flow',name='condition'};row.style.vertical_align='center'
  v.condition=row
  v.signal=row.add{type='choose-elem-button',name='signal',elem_type='signal'}
  v.op=row.add{type='drop-down',name='op',items=cfg.ops};v.op.style.width=68
  v.right=picker.slot(row,'right')
  v.gate_error=circuit.add{type='label',name='error',caption=text('gate-error')}
  v.gate_error.style.font_color={1,.72,.28}
  v.gate_error.style.single_line=false;v.gate_error.style.width=236;v.gate_error.visible=false
  show_gate(v)
  circuit.add{type='line'}
  v.set=check(circuit,'set',c.set_filters);v.set.tooltip=text('set-tip')
  update(v)
  root.auto_center=true
end
local function open(event)
  local e=event.entity
  if not e or not e.valid or e.name~=cfg.crane then return end
  local p=game.get_player(event.player_index)
  local n=storage.brigade.nodes[e.unit_number]
  p.opened=nil
  if not n or not p.is_cursor_empty() or not access(p,n) then return end
  close(p.index)
  local root=p.gui.screen.add{type='frame',name='tg_crane',style='invisible_frame',direction='vertical'}
  local v={n=n,root=root,original=n.cfg,dir=n.entity.direction,watch={}}
  storage.brigade.windows[p.index]=v
  panel(v);targets.preview(p,v);p.opened=root;ui.listen()
end
-- Publish a single edit, then watch the new revisions before notifying other windows.
local function save(v,c,apply,route)
  apply(v.n,c)
  v.original=v.n.cfg
  if route then rows(v) end
  update(v)
  if route then ui.nearby(v.n.entity.surface,v.n.entity.position) end
end
local function gate(v,apply)
  local c=cfg.read(v.n.cfg)
  c.enabled=v.enable.state
  local g={signal=v.signal.elem_value,op=cfg.ops[v.op.selected_index]}
  if type(v.operand)=='table' then g.right=v.operand else g.limit=v.operand end
  c.condition=g
  local parsed=cfg.read(c)
  v.gate_error.visible=c.enabled and not parsed.condition
  if parsed.condition then save(v,parsed,apply)
  elseif not c.enabled and v.n.cfg.enabled then
    c.condition=v.n.cfg.condition
    save(v,c,apply)
  end
end
local function edit(event,apply)
  local v=storage.brigade.windows[event.player_index]
  if not v or v.key then return end
  local p,e=game.get_player(event.player_index),event.element
  if not current(p,v) or p.opened~=v.root then return close(p.index) end
  if not e.valid or not e.enabled then return end
  local value
  if v.picker then
    local d=v.picker
    if not d.owner.valid or not d.owner.enabled then return picker.dismiss(v) end
    value=picker.edit(d,event)
    if value==nil then return end
    picker.dismiss(v)
    if value==false then return end
    e=d.owner
  end
  local root=e
  while root and root~=v.root do root=root.parent end
  if not root then return end
  if e==v.close then return close(p.index) end
  local red,green=cfg.networks(v.n)
  local wired=red or green
  if e==v.right then
    if not wired or not v.enable.state then return update(v) end
    if value==nil then
      v.picker=picker.open(p,e,v.operand,'signal');v.root.enabled=false
      return
    end
    v.operand=value;picker.show(e,value)
    return gate(v,apply)
  end
  local c=cfg.read(v.n.cfg)
  if event.name==events.on_gui_click then
    local i=e.tags.slot
    if i and e==v.slots[i] then
      if not c.use_filters or wired and c.set_filters then return update(v) end
      if value==nil and event.button~=defines.mouse_button_type.right then
        v.picker=picker.open(p,e,c.filters[i],'cargo');v.root.enabled=false
        return
      end
      if value and (value.type=='virtual' or not cfg.valid(value)) then return end
      c.filters[i]=value;picker.show(e,value)
      return save(v,cfg.read(c),apply)
    end
    if e.type=='sprite-button' and e.parent and e.parent.parent==v.list then
      table.remove(c[e.tags.role],e.tags.index)
      return save(v,c,apply,true)
    end
    if not cfg.opposite[e.name] or e.parent~=v.root.panels.main.body.connections then return end
    if not p.is_cursor_empty() or not allowed(p,'select_area') or not p.cursor_stack then return end
    v.key=e.name
    if not p.cursor_stack.set_stack{name=targets.tool,count=1} then v.key=nil;return end
    v.root.panels.visible=false
    v.root.auto_center=false;v.root.location={12,12}
    local hint=v.root.add{type='frame',name='hint',caption=text('choose-'..v.key)}
    hint.add{type='label',caption=text('reach')}
    return targets.preview(p,v)
  elseif e.parent==v.inputs then
    local key='input_'..e.name
    if not (e.name=='red' and red or e.name=='green' and green) then e.state=c[key]~=false;return end
    c[key]=e.state
  elseif e==v.set then
    if not wired then return end
    c.set_filters=v.set.state
  elseif e==v.signal or e==v.enable or e==v.op then
    if wired then gate(v,apply);update(v) end
    return
  elseif wired and c.set_filters then return
  elseif e==v.use then c.use_filters=v.use.state
  elseif e==v.deny then c.deny=v.deny.switch_state=='right'
  else return end
  save(v,c,apply)
end
local function back(p,v)
  v.key=nil
  if tool(p) then p.cursor_stack.clear() end
  v.root.hint.destroy()
  v.root.panels.visible=true
  rows(v);update(v);targets.preview(p,v);v.root.auto_center=true;v.root.force_auto_center()
  v.returning=true
end
local function refresh()
  for i,v in pairs(storage.brigade.windows) do
    local p=game.get_player(i)
    if not current(p,v) then
      close(i);if p then p.print(text('stale')) end
    elseif v.returning and (not p.opened or p.opened==v.root) then
      v.returning=nil;p.opened=v.root
    elseif p.opened~=v.root then close(i)
    elseif not v.key then update(v) end
  end
end
function ui.listen()
  local b=storage.brigade
  script.on_nth_tick(13,b and b.windows and next(b.windows) and refresh or nil)
end
local function select(event,apply)
  if event.item~=targets.tool then return end
  local p=game.get_player(event.player_index)
  local v=storage.brigade.windows[p.index]
  if not v or not v.key or not tool(p) or not current(p,v) or event.surface~=p.surface then return close(p.index) end
  local c=cfg.read(v.n.cfg)
  if not targets.toggle(v,event,c) then return p.print(text('invalid-target')) end
  save(v,c,apply,true)
end
function ui.nearby(surface,pos)
  for _,p in pairs(game.connected_players) do
    if p.surface==surface and math.abs(p.position.x-pos.x)<=36 and math.abs(p.position.y-pos.y)<=36 then
      local v=storage.brigade.windows[p.index]
      if not v or current(p,v) then targets.preview(p,v) else close(p.index) end
    end
  end
end
local function also(ev,fn)
  local old=script.get_event_handler(ev)
  script.on_event(ev,function(event) if old then old(event) end;fn(event) end)
end
function ui.register(apply)
  also(events.on_gui_opened,open)
  for _,ev in ipairs{events.on_gui_click,events.on_gui_checked_state_changed,events.on_gui_switch_state_changed,
    events.on_gui_selection_state_changed,events.on_gui_elem_changed,events.on_gui_text_changed,events.on_gui_confirmed,
    events.on_gui_value_changed} do
    also(ev,function(event) edit(event,apply) end)
  end
  also(events.on_player_selected_area,function(event) select(event,apply) end)
  also(events.on_gui_closed,function(event)
    local v=storage.brigade.windows[event.player_index]
    if not v or v.root~=event.element then return end
    local p=game.get_player(event.player_index)
    if v.picker and current(p,v) then picker.dismiss(v);v.returning=true
    elseif v.key and current(p,v) then back(p,v) else close(p.index) end
  end)
  for _,ev in ipairs{events.on_player_cursor_stack_changed,events.on_selected_entity_changed,events.on_player_changed_position} do
    also(ev,function(event)
      local p=game.get_player(event.player_index)
      local v=storage.brigade.windows[p.index]
      if v then
        if event.name==events.on_player_cursor_stack_changed and v.key and not tool(p) then
          if p.is_cursor_empty() and current(p,v) then back(p,v) else close(p.index) end
        end
      elseif event.name==events.on_player_cursor_stack_changed
        or event.name==events.on_selected_entity_changed and p.is_cursor_empty()
        or event.name==events.on_player_changed_position and not p.is_cursor_empty() then targets.preview(p) end
    end)
  end
  for _,ev in ipairs{events.on_player_changed_surface,events.on_player_changed_force,events.on_player_controller_changed,
    events.on_player_left_game,events.on_player_removed,events.on_player_died} do also(ev,function(event) close(event.player_index) end) end
end
return ui
