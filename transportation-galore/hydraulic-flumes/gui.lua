local window=require('machine-window')
local net=require('hydraulic-flumes.network')
local view=require('hydraulic-flumes.display')
local cfg=require('hydraulic-flumes.settings')
local circuit=require('hydraulic-flumes.circuit')
local cargo=require('hydraulic-flumes.cargo')
local ui={}
local picker=require('value-picker')
local selector=require('circuit-selector')
local function text(k,...) return {'tg-flume.'..k,...} end
local function allowed(p,action)
  return not p.permission_group or p.permission_group.allows_action(defines.input_action[action])
end
local function access(p,n)
  return storage.flumes.enabled and (n.motor or n.role=='channel') and n.live and n.entity.valid and n.entity.operable
    and n.entity.force==p.force and n.force==p.force and n.surface==p.surface and p.controller_type~=defines.controllers.spectator
    and allowed(p,'open_gui') and p.can_reach_entity(n.entity)
    and (not n.motor or n.reserve.valid and n.reserve.operable and n.reserve.force==p.force and n.inv.valid)
end
function ui.flip(p,n)
  if not access(p,n) or not allowed(p,'paste_entity_settings') then return end
  local tag=cfg.read(n,n.cfg)
  tag.side=4-tag.side
  n.cfg,n.refused=tag,nil
  view.section(n)
end
local dismiss=picker.dismiss
function ui.close(index)
  local v=storage.flumes.views[index]
  if not v then return end
  storage.flumes.views[index]=nil
  dismiss(v)
  local p=game.get_player(index)
  if p and v.reserve and v.reserve.valid and p.opened==v.reserve then p.opened=nil end
  if v.root.valid then v.root.destroy() end
end
function ui.closed(event)
  local v=storage.flumes.views[event.player_index]
  if not v or not v.picker then return ui.close(event.player_index) end
  dismiss(v)
  -- Escape closes the owner's GUI. Never reopen it inside on_gui_closed:
  -- another machine may be taking focus in the same tick.
  v.resume=true
end
local function current(p,v)
  local n=v.node
  return v.root.valid and access(p,n) and v.reserve==n.reserve and (p.opened==(v.reserve or v.root) or v.resume and not p.opened)
    and storage.flumes.nodes[n.id]==n
    and v.original==n.cfg and v.direction==n.dir and v.mirror==n.entity.mirroring and v.mode==n.mode
    and (not v.confirm or v.confirm==n.group)
end
local function label(parent,key)
  return parent.add{type='label',caption=key and text(key) or ''}
end
local function button(parent,key)
  return parent.add{type='button',name=key,caption=text(key)}
end
local function check(parent,key,state)
  return parent.add{type='checkbox',name=key,state=state==true,caption=text(key)}
end
local function switch(parent,key,a,b,right)
  return parent.add{type='switch',name=key,switch_state=right and 'right' or 'left',
    left_label_caption=text(a),right_label_caption=text(b)}
end
local function pump(v,left,right,narrow)
  local c=v.node.cfg
  local summary=left.add{type='flow',name='summary'}
  v.fleet=label(summary)
  summary.add{type='empty-widget'}.style.horizontally_stretchable=true
  v.stock=label(summary);v.stock.name='stock'
  v.draining=label(left,'draining')
  v.draining.style.single_line=false
  local row=left.add{type='flow',name='fleet'}
  row.style.vertical_align='center'
  v.target_label=label(row,'target');row.add{type='empty-widget'}.style.horizontally_stretchable=true
  v.target=picker.slot(row,'target',c.target)
  v.shortage=label(left,'shortage')
  left.add{type='line'}
  row=left.add{type='flow'}
  v.fluid=label(row);v.fluid.style.font='default-bold'
  row.add{type='empty-widget'}.style.horizontally_stretchable=true
  v.rate=label(row);v.fill=label(left)
  row=left.add{type='flow',name='fluids'}
  v.water=button(row,'water');v.lubricant=button(row,'lubricant')
  row.style.top_margin=6
  for _,b in ipairs{v.water,v.lubricant} do b.style.horizontally_stretchable=true end
  v.flush=button(left,'flush');v.flush.style.horizontally_stretchable=true
  v.inputs=selector.header(right,'input',c)
  row=right.add{type='flow',name='override'}
  row.style.padding={4,12};row.style.horizontally_stretchable=true
  v.wired=check(row,'wired',c.wired)
  row.add{type='empty-widget'}.style.horizontally_stretchable=true
  v.outputs=selector.header(right,'output',c)
  right=window.group(right,'reports')
  right.style.padding={6,12,8,12};right.style.vertical_spacing=4
  v.read_fleet=check(right,'read_fleet',c.read_fleet)
  v.mapping={}
  local reports=right.add{type='flow',direction=narrow and 'horizontal' or 'vertical'}
  if narrow then reports.style.horizontal_spacing=12 end
  for _,key in ipairs(cfg.signals) do
    if key~='input' then row=reports.add{type='flow'} end
    row.style.vertical_align='center'
    local chooser=row.add{type='choose-elem-button',name=key,elem_type='signal'}
    chooser.elem_value=c[key];v.mapping[key]=chooser
    if key~='input' then label(row,key);row.visible=c.read_fleet end
  end
  v.read_cargo=check(right,'read_cargo',c.read_cargo)
  v.error=label(right);v.error.style.font_color={1,.72,.28}
  v.error.style.single_line=false;v.error.style.width=240
end
local function show_gate(fields,gate)
  fields.enable.state=gate and gate.enabled or false
  fields.signal.elem_value=gate and gate.signal or nil
  for i,op in ipairs(cfg.ops) do
    if not gate or op==gate.op then fields.op.selected_index=i;break end
  end
  fields.operand=gate and (gate.right or gate.limit) or 0
  picker.show(fields.right,fields.operand)
  fields.pending=nil
end
local function channel(v,left,right)
  local c=v.node.cfg
  left.add{type='line'}
  local row=left.add{type='flow',name='filters'}
  row.style.vertical_align='center'
  row.style.top_margin=8
  local policy=row.add{type='flow',direction='vertical'}
  v.use=check(policy,'filter',c.use_filters);v.use.tooltip=text('filter-tip')
  v.deny=switch(policy,'deny','allow','deny',c.deny)
  row.add{type='empty-widget'}.style.horizontally_stretchable=true
  row=row.add{type='table',name='slots',style='filter_slot_table',column_count=5}
  v.slots={}
  for i=1,5 do
    v.slots[i]=script.feature_flags.quality and picker.slot(row,'slot'..i)
      or row.add{type='choose-elem-button',name='slot'..i,elem_type='item'}
    v.slots[i].tags={slot=i}
  end
  v.gates={}
  for _,k in ipairs(cfg.services) do
    local group=right.add{type='flow',direction='vertical',name=k}
    local f={enable=check(group,'enable',false)}
    f.enable.caption=text('enable',text(k))
    f.enable.tooltip=text('enable-tip',text(k))
    row=group.add{type='flow',name='condition'}
    f.condition=row
    row.style.vertical_align='center'
    f.signal=row.add{type='choose-elem-button',name='signal',elem_type='signal'}
    f.op=row.add{type='drop-down',name='op',items=cfg.ops};f.op.style.width=68
    f.right=picker.slot(row,'right')
    f.warning=label(group,'pending')
    show_gate(f,c.gates and c.gates[k])
    v.gates[k]=f
    right.add{type='line'}
  end
  v.set=check(right,'set',c.set_filters);v.set.tooltip=text('set-tip')
end
-- A rewire can replace the last network between refreshes, even if the
-- channel still looks connected when the player confirms the draft.
local function rewired(v,r,b)
  return (v.red or v.green) and not (r and r==v.red or b and b==v.green)
end
local function update(p,v)
  local n=v.node
  local c,g=n.cfg,n.group
  v.status.caption=text(n.reason)
  local r,b=circuit.networks(n)
  local reset=rewired(v,r,b)
  v.red,v.green=r,b
  local connected=not not (r or b)
  if v.circuit.visible~=connected then
    v.circuit.visible=connected
    if not n.motor then v.root.force_auto_center() end
  end
  if connected then
    selector.update(v.inputs,r,b)
    if v.outputs then selector.update(v.outputs,r,b) end
  end
  if n.motor then
    local cap=math.max(0,g.capacity-1)
    local requested=circuit.request(n)
    v.fleet.caption=text('fleet',g.conflict and '—' or g.afloat,cap)
    v.draining.visible=not g.conflict and g.afloat>math.min(requested,cap)
    local _,stock=cargo.stock(n.inv)
    v.stock.caption=text('stock',stock)
    v.shortage.visible=not g.conflict and g.afloat+stock<math.min(requested,cap)
    v.fill.visible=g.capacity>0
    v.fill.caption=text('fill',string.format('%.2f',g.capacity*4-g.need),g.capacity*4)
    v.target.enabled=not (connected and c.wired)
    v.target_label.caption=text(v.target.enabled and 'target' or 'signal-target')
    if not v.target.enabled then dismiss(v) end
    if v.target.caption~=tostring(requested) then picker.show(v.target,requested) end
    v.fluid.caption=n.mode and {'fluid-name.'..n.mode} or text('select')
    v.rate.caption=text('rate',n.fault and 0 or 1)
    for key,chooser in pairs(v.mapping) do
      if key~='input' then chooser.parent.visible=c.read_fleet end
    end
    for _,mode in ipairs{'water','lubricant'} do
      local unlocked=mode=='water' or n.force.technologies['tg-flume-lubricant'].researched
      v[mode].enabled=unlocked and not g.mixed and (not g.fluid or g.fluid==mode)
      v[mode].toggled=n.mode==mode
      v[mode].tooltip=not unlocked and text('research') or ''
    end
    v.flush.enabled=g.fluid~=nil and allowed(p,'flush_opened_entity_fluid_system')
  else
    for k,f in pairs(v.gates) do
      if (reset or not connected) and f.pending then show_gate(f,c.gates and c.gates[k]) end
      f.condition.visible=f.enable.state
      f.warning.visible=f.pending==true
    end
    local live=connected and c.set_filters or false
    v.use.enabled=not live
    v.use.state=live or c.use_filters or false
    v.deny.enabled=v.use.state
    if v.picker and (v.picker.signal and (reset or not connected) or not v.picker.signal and live) then dismiss(v) end
    if live or v.manual~=c.filters then
      local slots=live and circuit.filters(n) or c.filters or {}
      for i,e in ipairs(v.slots) do
        e.enabled=v.use.state and not live
        if e.type=='choose-elem-button' then
          e.locked=live
          e.elem_value=slots[i] and slots[i].name or nil
        else picker.show(e,slots[i]) end
      end
      v.manual=not live and c.filters
    end
  end
end
-- Only sample circuit conditions while the world tooltip is visible.
function ui.inspect(index)
  local state=storage.flumes
  local p=game.get_player(index)
  local e=state.enabled and p and p.connected and p.selected
  local n=e and e.name=='tg-flume-channel' and state.nodes[e.unit_number] or nil
  if not state.inspected then state.inspected={} end
  local old=state.inspected[index]
  if old~=n then
    state.inspected[index]=n
    if old and old.blocked then
      local shared=false
      for _,other in pairs(state.inspected) do if other==old then shared=true;break end end
      if not shared then old.blocked,old.reason=nil,nil;view.status(old) end
    end
  end
  if not n then return end
  local take,put=not circuit.permits(n,'pickup'),not circuit.permits(n,'delivery')
  local blocked=take and (put and 'both' or 'pickup') or put and 'delivery' or nil
  if blocked~=n.blocked then n.blocked,n.reason=blocked,nil;view.status(n) end
end
function ui.refresh()
  for index in pairs(storage.flumes.inspected or {}) do ui.inspect(index) end
  for index,v in pairs(storage.flumes.views) do
    local p=game.get_player(index)
    if v.resume and p and current(p,v) then
      v.resume=nil
      if not p.opened_gui_type or p.opened_gui_type==defines.gui_type.none then p.opened=v.reserve or v.root end
    end
    if p and current(p,v) then update(p,v) else ui.close(index) end
  end
end
function ui.open(event)
  local e=event.entity
  if not e or not e.valid then return end
  local n=storage.flumes.nodes[e.unit_number]
  if not n then return end
  local p=game.get_player(event.player_index)
  p.opened=nil
  if not p.is_cursor_empty() or not access(p,n) then return end
  ui.close(p.index)
  local args={type='frame',name='tg_flume',caption=e.localised_name,direction='vertical'}
  if n.motor then
    p.opened=n.reserve
    if p.opened~=n.reserve then return end
    args.anchor={gui=defines.relative_gui_type.container_gui,position=defines.relative_gui_position.right,name=n.reserve.name}
  end
  if not n.motor then args.caption=nil;args.style='invisible_frame' end
  local root=(n.motor and p.gui.relative or p.gui.screen).add(args)
  local v={node=n,root=root,reserve=n.reserve,original=n.cfg,direction=n.dir,mirror=e.mirroring,mode=n.mode,manual=false}
  -- The native character and chest panes already occupy about 880 GUI pixels.
  local narrow=n.motor and p.display_resolution.width/p.display_scale<1620
  local panels=root.add{type=narrow and 'scroll-pane' or 'flow',name='panels',direction=narrow and 'vertical' or 'horizontal'}
  if narrow then panels.style.maximal_height=math.floor(p.display_resolution.height/p.display_scale)-166 end
  local left,right
  if n.motor then
    left=panels.add{type='frame',name='main',style='inside_shallow_frame',direction='vertical'}
    right=panels.add{type='frame',name='circuit',style='inside_shallow_frame',direction='vertical'}
    v.circuit=right
    left.style.width=narrow and 340 or 400;right.style.width=narrow and 340 or 270
    left.style.padding=12;right.style.padding=0
  else
    local machine=panels.add{type='frame',name='main',direction='vertical'}
    v.close=window.title(machine,root,e.localised_name)
    left=window.body(machine,426)
    local pane
    v.circuit,pane=window.circuit(panels,272)
    v.inputs=selector.header(pane,'input',n.cfg)
    right=window.group(pane,'controls')
  end
  v.status=label(left)
  v.status.style.single_line=false;v.status.style.width=narrow and 312 or 372
  local preview=left.add{type='camera',position=e.position,surface_index=e.surface.index,zoom=n.motor and 1 or 1.6}
  preview.style.size=narrow and {312,88} or {n.motor and 372 or 400,144}
  preview.style.bottom_margin=8;preview.ignored_by_interaction=true
  if n.motor then pump(v,left,right,narrow) else channel(v,left,right) end
  storage.flumes.views[p.index]=v
  update(p,v)
  if not n.motor then root.auto_center=true;p.opened=root end
end
function ui.moved(event)
  local v=storage.flumes.views[event.player_index]
  if v and not access(game.get_player(event.player_index),v.node) then ui.close(event.player_index) end
end
local function gate_field(v,e)
  for k,f in pairs(v.gates) do
    if e==f.enable or e==f.signal or e==f.op or e==f.right then return f,k end
  end
end
local function commit(v,e,value)
  local n=v.node
  local edited
  local tag=cfg.read(n,n.cfg)
  if e.parent==v.inputs or v.outputs and e.parent==v.outputs then
    local red,green=circuit.networks(n)
    local key=(e.parent==v.inputs and 'input_' or 'output_')..e.name
    if not (e.name=='red' and red or e.name=='green' and green) then e.state=tag[key]~=false;return false end
    tag[key]=e.state
  elseif n.motor then
    if e==v.target then
      if not e.enabled or n.cfg.wired and circuit.connected(n) then return false end
      tag.target=value
      picker.show(e,value)
    else
      if v.mapping[e.name]==e then tag[e.name]=e.elem_value or false
      elseif e==v.wired or e==v.read_fleet or e==v.read_cargo then tag[e.name]=e.state
      else return false end
      if not cfg.pump(tag) then
        if v.mapping[e.name]==e then e.elem_value=n.cfg[e.name] else e.state=n.cfg[e.name] end
        v.error.caption=text('mapping-conflict')
        return false
      end
      v.error.caption=''
    end
  else
    if e==v.use then tag.use_filters=e.state
    elseif e==v.deny then tag.deny=e.switch_state=='right'
    elseif e==v.set then tag.set_filters=e.state;v.manual=false
    elseif e.tags.slot then
      if tag.set_filters and circuit.connected(n) then return false end
      if e.type=='choose-elem-button' and e.elem_value then value={name=e.elem_value} end
      tag.filters[e.tags.slot]=value
    else
      local f,key=gate_field(v,e)
      if not f then return false end
      edited=f
      if e==f.right then f.operand=value;picker.show(e,value) end
      if e==f.enable and not e.state then
        if tag.gates[key] then tag.gates[key].enabled=false end
        show_gate(f,tag.gates[key])
      else
        local gate={signal=f.signal.elem_value,op=cfg.ops[f.op.selected_index],enabled=f.enable.state}
        if type(f.operand)=='table' then gate.right=f.operand else gate.limit=f.operand end
        tag.gates[key]=gate
        f.pending=true
      end
    end
  end
  local next_cfg=cfg.read(n,tag)
  if not n.motor and not next_cfg.side then return false end
  if edited then edited.pending=nil end
  n.cfg,v.original=next_cfg,next_cfg
  if n.motor then circuit.flush(n.group) else n.refused=nil;view.section(n) end
  return true
end
function ui.edit(event)
  local v=storage.flumes.views[event.player_index]
  if not v then return end
  local p,n,e=game.get_player(event.player_index),v.node,event.element
  if not current(p,v) or not allowed(p,'gui_click') then return ui.close(p.index) end
  if not e or not e.valid or not e.enabled then return end
  if v.gates and rewired(v,circuit.networks(n)) then return update(p,v) end
  local value
  if v.picker then
    local d=v.picker
    if not allowed(p,'paste_entity_settings') then return ui.close(p.index) end
    if not d.owner.valid or not d.owner.enabled or d.signal and not circuit.connected(n) then return dismiss(v) end
    value=picker.edit(d,event)
    if value==nil then return end
    dismiss(v)
    if value==false then return end
    e=d.owner
  end
  local parent=e.parent
  while parent and parent~=v.root do
    if parent==v.circuit and not circuit.connected(n) then return update(p,v) end
    parent=parent.parent
  end
  if not parent then return end
  if e==v.close then return ui.close(p.index) end
  if value==nil and e.type=='sprite-button' and event.name==defines.events.on_gui_click then
    if not allowed(p,'paste_entity_settings') then return ui.close(p.index) end
    local slot=e.tags.slot
    if slot and event.button==defines.mouse_button_type.right then
      commit(v,e,nil);return update(p,v)
    end
    if e==v.target then v.picker=picker.open(p,e,n.cfg.target,'constant-only')
    elseif v.gates and e.name=='right' then
      local f=gate_field(v,e)
      if f and e==f.right then v.picker=picker.open(p,e,f.operand,'signal') end
    elseif slot and not (n.cfg.set_filters and circuit.connected(n)) then
      v.picker=picker.open(p,e,n.cfg.filters[slot],'filter')
    end
    if v.picker then v.root.enabled=false end
    return
  end
  if value==nil and (event.name==defines.events.on_gui_click)~=(e.type=='button') then return end
  local k=e.name
  if k=='flush' then
    if not allowed(p,'flush_opened_entity_fluid_system') then return end
    v.confirm=n.group;v.root.panels.visible=false
    local box=v.root.add{type='flow',name='warning',direction='vertical'}
    local warning=box.add{type='label',caption=text('warning',#n.group.nodes)}
    warning.style.single_line=false;warning.style.width=312
    local row=box.add{type='flow'};button(row,'cancel');button(row,'confirm')
  elseif k=='cancel' or k=='confirm' then
    if k=='confirm' and v.confirm==n.group and allowed(p,'flush_opened_entity_fluid_system') then net.flush(n) end
    v.root.warning.destroy();v.root.panels.visible=true;v.confirm=nil;v.mode=n.mode
  elseif not allowed(p,'paste_entity_settings') then return ui.close(p.index)
  elseif k=='water' or k=='lubricant' then net.select(n,k);v.mode=n.mode
  else
    commit(v,e,value)
  end
  update(p,v)
end
return ui
