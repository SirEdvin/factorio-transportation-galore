local cfg=require('mechanical-bucket-brigade.settings')
local targets=require('mechanical-bucket-brigade.targets')
local ports=require('mechanical-bucket-brigade.ports')
local events=defines.events
local ui={}
local function text(k,...) return {'tg-brigade.'..k,...} end
local function allowed(p,key)
  return not p.permission_group or p.permission_group.allows_action(defines.input_action[key])
end
local function access(p,n)
  return storage.brigade.enabled and storage.brigade.nodes[n.id]==n and ports.live(n)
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
  v.list.clear()
  for _,key in ipairs(cfg.roles) do
    for i,point in ipairs(v.draft[key]) do
      watch(v,point,key)
      local q=cfg.tile(v.n,point)
      local e=v.watch[point].e
      local row=v.list.add{type='flow'}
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
  if #v.list.children==0 then v.list.add{type='label',caption=text('none')} end
end
local function check(parent,key,state)
  return parent.add{type='checkbox',name=key,state=state==true,caption=text(key)}
end
local function switch(parent,left,right,on)
  return parent.add{type='switch',switch_state=on and 'right' or 'left',left_label_caption=text(left),right_label_caption=text(right)}
end
local function slot(parent,value)
  local b=parent.add{type='choose-elem-button',elem_type='signal'}
  if cfg.valid(value) then b.elem_value=value end
  return b
end
local function update(v)
  local e=v.n.entity
  v.status.caption=e.custom_status and e.custom_status.label or text('crane')
  local function network(id)
    local w=e.get_wire_connector(id,false)
    return w and w.real_connection_count>0 and w.network_id or '—'
  end
  local ids=defines.wire_connector_id
  v.network.caption=text('wires',network(ids.circuit_red),network(ids.circuit_green))
  v.limit.visible=v.source.switch_state=='left';v.right.visible=not v.limit.visible
  v.use.enabled=not v.set.state
  v.deny.enabled=v.use.state and not v.set.state
  for _,s in ipairs(v.slots) do s.locked=not v.deny.enabled end
  v.hint.caption=text(v.set.state and 'overridden' or 'manual')
  v.state.caption=text(cfg.permits(v.n) and 'active' or 'gated')
end
local function panel(v)
  local c,root=v.draft,v.root
  local panels=root.add{type='flow',name='panels'}
  local main=panels.add{type='frame',name='main',style='inside_shallow_frame',direction='vertical'}
  local circuit=panels.add{type='frame',name='circuit',style='inside_shallow_frame',direction='vertical'}
  main.style.width=430;circuit.style.width=264
  main.style.padding=12;circuit.style.padding=12
  v.status=main.add{type='label'};v.status.style.single_line=false
  local preview=main.add{type='camera',position=v.n.entity.position,surface_index=v.n.entity.surface.index,zoom=1.35}
  preview.style.size={402,110};preview.ignored_by_interaction=true
  local row=main.add{type='flow',name='connections'}
  for _,k in ipairs(cfg.roles) do row.add{type='button',name=k,caption=text('add-'..k)}.style.width=198 end
  v.list=main.add{type='scroll-pane',horizontal_scroll_policy='never'}
  v.list.style.height=110;v.list.style.horizontally_stretchable=true
  rows(v)
  main.add{type='line'}
  row=main.add{type='flow'}
  v.use=check(row,'use',c.use_filters);v.deny=switch(row,'allow','deny',c.deny)
  row=main.add{type='flow'}
  v.slots={}
  for i=1,5 do v.slots[i]=slot(row,c.filters[i]) end
  v.hint=main.add{type='label'};v.hint.style.single_line=false
  circuit.add{type='label',caption=text('network')}.style.font='default-bold'
  v.network=circuit.add{type='label'};circuit.add{type='line'}
  local g=c.condition
  v.enable=check(circuit,'enable',c.enabled)
  v.source=switch(circuit,'constant','signal',g and g.right)
  row=circuit.add{type='flow'}
  v.signal=slot(row,g and g.signal)
  local op=6
  for i,name in ipairs(cfg.ops) do if g and g.op==name then op=i end end
  v.op=row.add{type='drop-down',items=cfg.ops,selected_index=op};v.op.style.width=64
  v.limit=row.add{type='textfield',numeric=true,allow_negative=true,allow_decimal=false,text=tostring(g and g.limit or 0)}
  v.limit.style.width=110
  v.right=slot(row,g and g.right)
  v.state=circuit.add{type='label'}
  circuit.add{type='line'}
  v.set=check(circuit,'set',c.set_filters);v.set.tooltip=text('set-tip')
  circuit.add{type='label',caption=text('set-tip')}.style.single_line=false
  row=root.add{type='flow',name='actions'}
  row.add{type='button',name='cancel',caption=text('cancel'),style='back_button'}
  row.add{type='empty-widget'}.style.horizontally_stretchable=true
  row.add{type='button',name='apply',caption=text('apply'),style='confirm_button'}
  row.style.horizontally_stretchable=true
  update(v)
  root.auto_center=true
end
local function open(event)
  local p=game.get_player(event.player_index)
  if event.in_gui or p.opened or not p.is_cursor_empty() or not p.selected or p.selected.name~=cfg.crane then return end
  local n=storage.brigade.nodes[p.selected.unit_number]
  if not n or not access(p,n) then return end
  close(p.index)
  local root=p.gui.screen.add{type='frame',name='tg_crane',caption=n.entity.localised_name,direction='vertical'}
  local v={n=n,root=root,original=n.cfg,draft=cfg.read('crane',n.cfg),dir=n.entity.direction,watch={}}
  storage.brigade.windows[p.index]=v
  panel(v);targets.preview(p,v);p.opened=root;ui.listen()
end
local function commit(p,v,apply)
  local c=v.draft
  c.use_filters,c.deny,c.set_filters=v.use.state,v.deny.switch_state=='right',v.set.state
  for i,b in ipairs(v.slots) do
    local s=b.elem_value
    if s and s.type and s.type~='item' and s.type~='fluid' then return p.print(text('invalid')) end
    if s or cfg.valid(c.filters[i]) then c.filters[i]=s end
  end
  c.enabled=v.enable.state
  local g={signal=v.signal.elem_value,op=cfg.ops[v.op.selected_index]}
  if v.source.switch_state=='right' then g.right=v.right.elem_value else g.limit=tonumber(v.limit.text) end
  c.condition=g.signal and g or nil
  local parsed=cfg.read('crane',c)
  if c.enabled and not parsed.enabled or c.condition and not parsed.condition then return p.print(text('gate-error')) end
  close(p.index)
  apply(v.n,parsed)
end
local function click(event,apply)
  local v=storage.brigade.windows[event.player_index]
  if not v or v.key then return end
  local p,e=game.get_player(event.player_index),event.element
  if not current(p,v) or p.opened~=v.root then return close(p.index) end
  if not e.valid or not e.enabled then return end
  if e==v.root.actions.cancel then return close(p.index) end
  if e==v.root.actions.apply then return commit(p,v,apply) end
  if e.type=='sprite-button' and e.parent and e.parent.parent==v.list then
    table.remove(v.draft[e.tags.role],e.tags.index);rows(v);targets.preview(p,v)
  elseif cfg.opposite[e.name] and e.parent==v.root.panels.main.connections then
    if not p.is_cursor_empty() or not allowed(p,'select_area') or not p.cursor_stack then return end
    v.key=e.name
    if not p.cursor_stack.set_stack{name=targets.tool,count=1} then v.key=nil;return end
    v.root.panels.visible=false;v.root.actions.visible=false
    v.root.auto_center=false;v.root.location={12,12}
    v.root.caption=text('choose-'..v.key)
    v.root.add{type='label',name='hint',caption=text('reach')}
    targets.preview(p,v)
  end
end
local function back(p,v)
  v.key=nil
  if tool(p) then p.cursor_stack.clear() end
  v.root.hint.destroy();v.root.caption=v.n.entity.localised_name
  v.root.panels.visible=true;v.root.actions.visible=true
  rows(v);targets.preview(p,v);v.root.auto_center=true;v.root.force_auto_center()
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
local function select(event)
  if event.item~=targets.tool then return end
  local p=game.get_player(event.player_index)
  local v=storage.brigade.windows[p.index]
  if not v or not v.key or not tool(p) or not current(p,v) or event.surface~=p.surface then return close(p.index) end
  if not targets.toggle(v,event) then return p.print(text('invalid-target')) end
  for _,point in ipairs(v.draft[v.key]) do watch(v,point,v.key) end
  targets.preview(p,v)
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
  also('tg-open-brigade',open)
  also(events.on_gui_click,function(event) click(event,apply) end)
  also(events.on_player_selected_area,select)
  also(events.on_gui_closed,function(event)
    local v=storage.brigade.windows[event.player_index]
    if not v or v.root~=event.element then return end
    local p=game.get_player(event.player_index)
    if v.key and current(p,v) then back(p,v) else close(p.index) end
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
