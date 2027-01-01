local window=require('machine-window')
local selector=require('circuit-selector')
local picker=require('value-picker')
local cfg=require('factory-organism.settings')
local circuit=require('factory-organism.circuit')
local ev=defines.events
local panel={}
local labels={'growth-points','transfer-points','machines','stores','served'}
local function text(key,...) return {'tg-organism.'..key,...} end
local function status(c)
  if c.marked then return 'marked','red' end
  if not c.awake then return 'disabled','red' end
  for id in pairs(c.active) do
    if c.nodes[id].branch.mode=='starve' then return 'low-transfer','yellow' end
  end
  if c.served>0 then return 'working','green' end
  if c.tip and c.expanding then
    if c.growth<1 and c.tip.steps>=c.tip.paid*60 then return 'low-growth','yellow' end
    return 'growing','green'
  end
  return 'waiting','yellow'
end
function panel.status(c)
  local label,color=status(c)
  if c.label~=label then
    c.label=label;c.color=color
    c.entity.custom_status={label=text(label),diode=defines.entity_status_diode[color]}
  end
end
local function close(index)
  local views=storage.organism.views
  local v=views[index]
  if not v then return end
  views[index]=nil;v.c.viewers=v.c.viewers-1;picker.dismiss(v)
  local p=game.get_player(index)
  if v.root.valid then
    if p and p.opened==v.root then p.opened=nil end
    v.root.destroy()
  end
end
function panel.remove(c)
  for i,v in pairs(storage.organism.views) do if v.c==c then close(i) end end
end
local function check(parent,title,state,hint)
  return parent.add{type='checkbox',caption=title,style='caption_checkbox',state=state,tooltip=hint}
end
local function row(parent,title,hint)
  local r=parent.add{type='flow'};r.style.vertical_align='center';r.style.horizontally_stretchable=true
  r.add{type='label',caption=title,tooltip=hint}
  r.add{type='empty-widget'}.style.horizontally_stretchable=true
  return r
end
local function gate(input,name,caption,q)
  local gate={box=check(input,caption,q.enabled,text(name..'-hint'))}
  local r=input.add{type='flow'};r.style.vertical_align='center'
  gate.left=r.add{type='choose-elem-button',elem_type='signal'};gate.left.elem_value=q.left
  gate.op=r.add{type='drop-down',items=selector.ops,selected_index=q.op};gate.op.style.width=64
  gate.right=picker.slot(r,name,q.right)
  return gate
end
local function build(p,v)
  local c,root=v.c,v.root
  local x=c.cfg
  local main=root.add{type='frame',name='main',direction='vertical'}
  v.close=window.title(main,root,c.entity.localised_name)
  local panes=main.add{type='flow'};panes.style.horizontal_spacing=12
  local inv=p.get_main_inventory()
  if inv then
    local bag=window.body(panes,426);bag.style.vertically_stretchable=true
    bag.add{type='label',caption={'gui.character'}}
    local scroll=bag.add{type='scroll-pane'};scroll.style.maximal_height=420
    local field=scroll.add{type='inventory',slots_per_row=10};field.inventory=inv
  end
  local side=panes.add{type='flow',direction='vertical'}
  local wrap=window.body(side,402)
  side.style.vertically_stretchable=true;wrap.style.vertically_stretchable=true
  local body=wrap.add{type='flow',direction='vertical'};body.style.vertical_spacing=7
  body.style.horizontally_stretchable=true
  local state=body.add{type='flow'};state.style.vertical_align='center'
  v.diode=state.add{type='sprite',style='status_image'};v.status=state.add{type='label'}
  local e=c.entity
  local camera=body.add{type='camera',position={e.position.x,e.position.y-.36},surface_index=e.surface.index,zoom=.82*p.display_scale}
  camera.style.size={378,198};camera.ignored_by_interaction=true
  camera.tooltip={'entity-description.'..cfg.name}
  body.add{type='line'}
  v.counts={}
  for i,label in ipairs(labels) do
    if i==3 then body.add{type='line'} end
    local r=row(body,text(label),text(label..'-hint'));v.counts[i]=r.add{type='label',style='bold_label'}
  end
  body.add{type='line'}
  v.target=row(body,text('target'),text('target-hint')).add{type='label',style='bold_label'}
  v.progress=body.add{type='progressbar',value=0};v.progress.style.horizontally_stretchable=true
  local controls
  v.circuit,controls=window.circuit(root,252)
  v.input=selector.header(controls,'input',x)
  local input=window.group(controls,'input');input.style.vertical_spacing=4
  v.run=gate(input,'run',text('run'),x.run);v.expand=gate(input,'expand',text('expand'),x.expand)
  v.output=selector.header(controls,'output',x)
  local out=window.group(controls,'output');out.style.vertical_spacing=2
  v.report=check(out,text('report'),x.report,text('report-hint'))
  v.signals={}
  for i,label in ipairs(labels) do
    local r=row(out,text(label),text(label..'-hint'));local b=r.add{type='choose-elem-button',elem_type='signal'}
    b.elem_value=x.signals[i];v.signals[i]=b
  end
  root.auto_center=true
end
local function amount(n) return string.format('%.3f',n):gsub('0+$',''):gsub('%.$','') end
local function choices(v)
  local x=v.c.cfg
  for _,key in ipairs{'input','output'} do
    for _,color in ipairs{'red','green'} do v[key][color].state=x[key..'_'..color] end
  end
  for _,key in ipairs{'run','expand'} do
    local g,q=v[key],x[key]
    g.box.state=q.enabled;g.left.elem_value=q.left;g.op.selected_index=q.op
    g.left.enabled=q.enabled;g.right.enabled=q.enabled;g.op.enabled=q.enabled
    picker.show(g.right,q.right)
  end
  v.report.state=x.report
  for i,b in ipairs(v.signals) do b.enabled=x.report;b.elem_value=x.signals[i] end
end
function panel.changed(c)
  c.published=nil
  for _,v in pairs(storage.organism.views) do
    if v.c==c and v.root.valid then picker.dismiss(v);choices(v) end
  end
end
local function inspect(v)
  local c=v.c;local t=c.tip
  v.status.caption=text(c.label or 'waiting')
  v.diode.sprite=c.color=='green' and 'utility/status_working' or c.color=='red' and 'utility/status_not_working' or 'utility/status_yellow'
  for i,n in ipairs(circuit.readings(c)) do
    local value=amount(n):gsub('^(%d+)(%d%d%d)','%1,%2')
    v.counts[i].caption=value..(i==1 and ' / 200' or i==2 and ' / 10,000' or '')
  end
  local reason=not c.awake and text('dormant') or not c.expanding and text('paused') or not t and text('no-target')
  local target=t and t.target.entity.valid and t.target.entity.localised_name
  v.target.caption=target and reason and {'',target,'  ·  ',reason} or target or reason or text('searching')
  v.progress.value=t and math.min(1,t.steps/(60*t.length)) or 0
  v.progress.tooltip=t and text('span',string.format('%.1f',t.steps/60),string.format('%.1f',t.length)) or ''
  v.progress.visible=t~=nil
  if v.circuit.visible~=c.wired then
    v.circuit.visible=c.wired;v.root.force_auto_center()
    if not c.wired then picker.dismiss(v) end
  end
  if c.wired then
    selector.update(v.input,c.net.input_red,c.net.input_green)
    selector.update(v.output,c.net.output_red,c.net.output_green)
  end
end
local function allowed(p,c)
  return cfg.enabled and p and p.connected and c.entity.valid and c.entity.operable and c.entity.force==p.force
    and p.surface==c.entity.surface and p.can_reach_entity(c.entity)
    and (not p.permission_group or p.permission_group.allows_action(defines.input_action.paste_entity_settings))
end
local function open(event)
  local p=game.get_player(event.player_index);local e=event.entity
  if not e or not e.valid or e.name~=cfg.name then return end
  local c=storage.organism.cores[e.unit_number];p.opened=nil;close(p.index)
  if not c or not allowed(p,c) then return end
  local root=p.gui.screen.add{type='frame',style='invisible_frame',name='tg_organism',direction='horizontal'}
  root.style.vertical_align='top'
  local v={c=c,root=root};storage.organism.views[p.index]=v
  c.viewers=c.viewers+1
  c.wired=circuit.connected(c)
  build(p,v);choices(v);inspect(v);p.opened=root
end
function panel.refresh()
  for i,v in pairs(storage.organism.views) do
    local p=game.get_player(i)
    if not v.root.valid or not allowed(p,v.c) then close(i)
    else
      if v.resume and not p.opened then p.opened=v.root;v.resume=nil end
      if p.opened~=v.root then close(i)
      elseif v.circuit.visible~=v.c.wired or game.tick%5==0 then inspect(v) end
    end
  end
end
local function edit(event)
  local v=storage.organism.views[event.player_index]
  local e=event.element
  if not v or not e or not e.valid or not e.enabled then return end
  local p=game.get_player(event.player_index);local c=v.c;local x=c.cfg
  if not v.root.valid or p.opened~=v.root or not allowed(p,c) then close(p.index);return end
  if e==v.close then close(p.index);return end
  if not v.circuit.visible or not circuit.connected(c) then return end
  if v.picker then
    local d=v.picker;local value=picker.edit(d,event)
    if value==nil then return end
    picker.dismiss(v)
    if value~=false then x[d.owner.name].right=value;panel.changed(c) end
    return
  end
  if event.name==ev.on_gui_click then
    if e==v.run.right or e==v.expand.right then
      v.picker=picker.open(p,e,x[e.name].right,'signal');v.root.enabled=false
    end
    return
  elseif event.name==ev.on_gui_checked_state_changed then
    if e==v.report then x.report=e.state end
    for _,k in ipairs{'input','output'} do if e.parent==v[k] then x[k..'_'..e.name]=e.state end end
    for _,k in ipairs{'run','expand'} do if e==v[k].box then x[k].enabled=e.state end end
  elseif event.name==ev.on_gui_elem_changed then
    local value=selector.signal(e.elem_value)
    for i,b in ipairs(v.signals) do if b==e then x.signals[i]=value end end
    for _,k in ipairs{'run','expand'} do if e==v[k].left then x[k].left=value end end
  elseif event.name==ev.on_gui_selection_state_changed then
    for _,k in ipairs{'run','expand'} do if e==v[k].op then x[k].op=e.selected_index end end
  else return end
  panel.changed(c)
end
function panel.register(listen)
  listen(ev.on_gui_opened,open)
  listen(ev.on_gui_closed,function(event)
    local v=storage.organism.views[event.player_index]
    if not v or event.element~=v.root then return end
    if v.picker then picker.dismiss(v);v.resume=true else close(event.player_index) end
  end)
  for _,id in ipairs{ev.on_gui_click,ev.on_gui_checked_state_changed,ev.on_gui_elem_changed,ev.on_gui_selection_state_changed,
    ev.on_gui_text_changed,ev.on_gui_confirmed,ev.on_gui_value_changed} do listen(id,edit) end
  for _,id in ipairs{ev.on_player_left_game,ev.on_player_removed,ev.on_player_died,ev.on_player_changed_force,ev.on_player_changed_surface} do
    listen(id,function(event) close(event.player_index) end)
  end
end
return panel
