local window=require('machine-window')
local picker=require('value-picker')
local selector=require('circuit-selector')
local route=require('cargo-mimics.route')
local signals=require('cargo-mimics.signals')
local ui={}
local ev=defines.events
local function text(k,...) return {'tg-mimic-window.'..k,...} end
local function row(parent)
  local r=parent.add{type='flow'};r.style.vertical_align='center';r.style.horizontal_spacing=4
  r.style.horizontally_stretchable=true;return r
end
local function stretch(e) e.style.horizontally_stretchable=true;return e end
local function space(r) stretch(r.add{type='empty-widget'}) end
local function label(r,s)
  local e=r.add{type='label',caption=s};e.style.single_line=true;e.style.maximal_width=312;return e
end
local function tag(key,i,j) return {action=key,i=i,j=j} end
local function button(r,key,i,j,caption)
  return r.add{type='button',caption=caption or text(key),tags=tag(key,i,j)}
end
local function tool(r,sprite,key,i,j)
  local e=r.add{type='sprite-button',style='tool_button',sprite='utility/'..sprite,tooltip=text(key),tags=tag(key,i,j)}
  e.style.size=26;e.style.padding=3;return e
end
local function order(r,i,j,n)
  tool(r,'hint_arrow_up','above',i,j).enabled=(j or i)>1
  tool(r,'hint_arrow_down','below',i,j).enabled=(j or i)<n
  tool(r,'trash','remove',i,j)
end
local function signal(r,key,value,i,j)
  local e=r.add{type='choose-elem-button',elem_type='signal',tags=tag(key,i,j)}
  e.elem_value=value;return e
end
local function comparison(r,c,i,j)
  signal(r,'left',c.left,i,j)
  local index=1
  for k,op in ipairs(selector.ops) do if c.op==op then index=k end end
  local op=r.add{type='drop-down',items=selector.ops,selected_index=index,tags=tag('op',i,j)};op.style.width=60
  local b=picker.slot(r,'right',c.right);b.tags=tag('right',i,j)
end
local function check(r,k,value)
  return r.add{type='checkbox',state=not not value,caption=text(k),tags=tag(k)}
end
local function circuit(parent,v)
  local cfg=v.b.cfg
  window.header(parent,{'gui-arithmetic.input'})
  local g=window.group(parent,'gate')
  check(g,'admit',cfg.gate)
  if cfg.gate then comparison(row(g),cfg.gate) end
  window.header(parent,{'gui-arithmetic.output'},true)
  g=window.group(parent,'reports')
  check(g,'contents',cfg.contents)
  local r=row(g);check(r,'id',cfg.id);space(r)
  if cfg.id then signal(r,'signal',cfg.id) end
end
local function instruction(v,parent,item,i,n)
  local box=stretch(parent.add{type='frame',direction='vertical',style='inside_shallow_frame'})
  box.style.padding=5
  local title=row(box)
  local number=label(title,tostring(i));number.style.font='default-bold';v.numbers[i]=number
  local dest=stretch(button(title,'destination',i,nil,item.name));dest.style.width=180;dest.tooltip=item.name
  space(title)
  if #item.conditions>0 then order(title,i,nil,n) else tool(title,'close','cancel',i) end
  for j,c in ipairs(item.conditions) do
    local line=row(box)
    if j>1 then
      local join=button(line,'join',i,j,text(c.join));join.style.width=48;join.style.padding=1
    end
    if c.station then
      local at=button(line,'negate',i,j,text(c.negate and 'away' or 'at'));at.style.width=66;at.style.padding=1
      local e=stretch(button(line,'station',i,j,c.station));e.style.width=98;e.tooltip=c.station
    else comparison(line,c,i,j) end
    space(line)
    if #item.conditions>1 then
      if not c.station and type(c.right)=='number' and #tostring(c.right)>4 then line=row(box);space(line) end
      order(line,i,j,#item.conditions)
    end
    if v.b and not c.station then
      local e=label(box,'');e.style.left_margin=6;e.style.font='default-small'
      v.values[#v.values+1]={label=e,c=c}
    end
  end
  local add=row(box)
  signal(add,'compare',nil,i).tooltip=text('compare')
  label(add,text('compare'));space(add)
  button(add,'location',i)
  if #item.conditions==0 then add.tooltip=text('new') end
  return box
end
local function status(v)
  local b,a=v.b,v.a
  if a then
    v.status.caption={'tg-mimic.'..a.status,a.display or a.target or ''}
    if b then
      local name,i=signals.winner(b,a.rows)
      v.priority.caption=i and text('priority',i,name) or text('none')
      v.priority.tooltip=v.priority.caption
      for k,l in pairs(v.numbers) do l.style.font_color=k==i and {0.4,1,.4} or {1,1,1} end
      for _,entry in ipairs(v.values) do
        local c=entry.c
        local left,right=signals.read(b,c.left,v.wired),signals.read(b,c.right,v.wired)
        entry.label.caption=left..' '..c.op..' '..right
        entry.label.style.font_color=selector.compare[c.op](left,right) and {.4,1,.4} or {.78,.78,.78}
      end
    end
  else
    v.status.caption=b.claim and {'tg-mimic.reserved'} or b.order and text('construction') or text(signals.open(b) and 'available' or 'closed')
  end
  v.status.tooltip=v.status.caption
end
local function populate(p,v,focus)
  local a,b=v.a,v.b
  picker.dismiss(v);v.root.clear()
  v.rows,v.cfg,v.wired,v.auto=a and a.rows,b and b.cfg,b and signals.wired(b),a and a.auto
  local main=v.root
  v.wide=v.native and p.display_resolution.width/p.display_scale>=1590
  if v.wide then
    v.panels=v.root.add{type='flow'};main=v.panels
  elseif not v.native then
    main=v.root.add{type='frame',direction='vertical'}
    v.close=window.title(main,v.root,v.entity.localised_name)
  end
  local body=window.body(main,348);body.style.padding=0
  local top=window.group(body,'summary');top.style.vertical_spacing=4
  if b then
    local line=row(top);local name=stretch(label(line,b.name));name.style.maximal_width=271;name.style.font='default-bold';name.tooltip=b.name
    tool(line,'rename_icon','rename')
  end
  v.status=label(top,'')
  v.status.visible=not v.native -- native chests already display entity status
  if not a then
    local preview=top.add{type='entity-preview'};preview.entity=b.entity;preview.style.size={324,144}
  else
    local actions=row(top)
    actions.add{type='switch',left_label_caption=text('manual'),right_label_caption=text('auto'),
      switch_state=a.auto and 'right' or 'left',tags=tag('mode')}
    space(actions)
    if b and not a.auto then
      local send=button(actions,a.manual and 'stop' or 'send');send.style.width=116;send.style.padding=2
    end
    if b then
      label(top,text('input',text(v.wired and 'network' or 'stock')))
      v.priority=label(top,'')
    end
    window.header(body,text('program')).tooltip=text('first')
    v.numbers,v.values={},{}
    local list=body.add{type='scroll-pane',horizontal_scroll_policy='never',vertical_scroll_policy='auto'}
    v.list=list
    list.style.width=348;list.style.maximal_height=math.min(400,math.floor(p.display_resolution.height/p.display_scale)-312)
    local items=stretch(list.add{type='flow',direction='vertical'});items.style.padding=4
    local count=#a.rows+(v.draft and 1 or 0)
    local selected
    for i=1,count do
      local box=instruction(v,items,a.rows[i] or v.draft,i,#a.rows)
      if i==focus then selected=box end
    end
    if not v.draft then stretch(button(items,'add')) end
    if selected then list.scroll_to_element(selected) end
  end
  if v.wired then
    if v.native and not v.wide then
      local header=window.header(body,nil,true)
      stretch(button(header,'circuit',nil,nil,{'gui-control-behavior.circuit-connection'})).toggled=v.expanded or false
      if v.expanded then
        v.list.style.maximal_height=math.max(100,math.floor(p.display_resolution.height/p.display_scale)-581)
        circuit(body,v)
      end
    else local _,pane=window.circuit(v.native and v.panels or v.root,276);circuit(pane,v) end
  end
  status(v)
end
local function permitted(p,e,action)
  return p and p.valid and e.valid and p.force==e.force and p.surface==e.surface and not e.to_be_deconstructed()
    and p.controller_type~=defines.controllers.spectator
    and (p.controller_type==defines.controllers.remote or p.can_reach_entity(e))
    and (not p.permission_group or p.permission_group.allows_action(defines.input_action[action]))
end
local function current(p,v)
  local g=storage.mimics
  return v.root.valid and permitted(p,v.entity,'open_gui') and (p.opened==(v.native or v.root) or v.resume and not p.opened)
    and (not v.b or v.b.entity.valid and g.bays[v.b.id]==v.b and v.b.visitor==v.a and v.b.entity.force==p.force)
    and (not v.a or g.visitors[v.a.id]==v.a and v.a.entity==v.entity and v.a.bay==v.b)
end
local function close(index)
  local v=storage.mimics.views[index]
  if not v then return end
  storage.mimics.views[index]=nil
  picker.dismiss(v)
  if v.root.valid then v.root.destroy() end
end
function ui.open(p,e)
  local g=storage.mimics
  local n=g.objects[e.unit_number]
  if not n or not permitted(p,e,'open_gui') then return end
  if n.visitor then p.opened=n.visitor.entity;return end
  local a=n.inv and n or nil
  local b=n.key and n or n.bay
  local native=a and b and e or nil
  local old=g.views[p.index]
  if old and old.entity==e and old.root.valid and p.opened==native then return end
  close(p.index)
  local root
  if native then
    root=p.gui.relative.add{type='frame',direction='vertical',name='tg_mimic',caption=text('visitor',a.id),
      anchor={gui=defines.relative_gui_type.container_gui,position=defines.relative_gui_position.right,name=e.name}}
  else
    p.opened=nil
    root=p.gui.screen.add{type='frame',style='invisible_frame',name='tg_mimic'}
  end
  local v={entity=e,a=a,b=b,native=native,root=root}
  g.views[p.index]=v;populate(p,v)
  if not native then root.auto_center=true;p.opened=root end
end
function ui.closed(event)
  local index=event.player_index;local v=storage.mimics.views[index]
  if not v then return end
  if event.name==ev.on_gui_closed and v.picker then
    picker.dismiss(v);v.resume=true
  else close(index) end
end
local function stale(v)
  return v.a and (v.a.rows~=v.rows or v.auto~=v.a.auto) or v.b and v.cfg~=v.b.cfg
end
function ui.refresh()
  for index,v in pairs(storage.mimics.views) do
    local p=game.get_player(index)
    if not current(p,v) then close(index)
    elseif v.resume then
      v.resume=nil;p.opened=v.native or v.root
    elseif stale(v) or v.b and v.wired~=signals.wired(v.b) then populate(p,v)
    elseif game.tick%5==0 then status(v) end
  end
end
local function names(d)
  d.list.clear();local q=d.field.text:lower();d.first=nil
  for _,name in ipairs(d.names) do
    if name:lower():find(q,1,true) then
      local e=button(d.list,'choice',nil,nil,name);e.style.width=302;e.tooltip=name
      e.tags={choice=name};d.first=d.first or name
    end
  end
end
local function dialog(p,v,t)
  local root=p.gui.screen.add{type='frame',direction='vertical'}
  local d={root=root,t=t};v.picker=d;v.root.enabled=false
  local title=t.action=='rename' and 'rename' or t.action=='remove' and (t.j and 'remove-condition' or 'confirm') or 'choose'
  d.cancel=window.title(root,root,text(title))
  local body=window.body(root,352)
  if t.action=='remove' then
    local r=row(body);d.back=button(r,'cancel');space(r);d.accept=button(r,'remove-now');d.accept.style='red_button'
  else
    local r=row(body);local rename=t.action=='rename'
    d.field=stretch(r.add{type='textfield',text=rename and v.b.name or '',tooltip=text(rename and 'rename' or 'search')})
    if rename then d.accept=tool(r,'check_mark','rename')
    else
      r.add{type='sprite',sprite='utility/search'}
      d.names={};local seen={}
      for _,b in pairs(storage.mimics.bays) do
        if b.entity.valid and b.surface==v.entity.surface and b.force==v.entity.force and not seen[b.name] then
          seen[b.name]=true;d.names[#d.names+1]=b.name
        end
      end
      table.sort(d.names)
      d.list=body.add{type='scroll-pane',horizontal_scroll_policy='never'};d.list.style.size={326,256};names(d)
    end
    d.field.focus();d.field.select_all()
  end
  root.auto_center=true
end
local function choice(d,event)
  local e=event.element
  if e==d.field and event.name==ev.on_gui_text_changed then
    if d.names then names(d) else d.accept.enabled=e.text:find('%S')~=nil end
  elseif e==d.field and event.name==ev.on_gui_confirmed or e==d.accept and event.name==ev.on_gui_click then
    if d.names then return d.first end
    if not d.field then return true end
    if d.field.text:find('%S') then return d.field.text end
  elseif event.name==ev.on_gui_click then
    if e==d.cancel or e==d.back then return false end
    if e.parent==d.list then return e.tags.choice end
  end
end
local function apply(p,v,t,value)
  local k,i,j=t.action,t.i,t.j
  local a,b=v.a,v.b
  if k=='send' then
    route.order(a,value)
  elseif k=='stop' then route.mode(a,false)
  elseif k=='mode' then route.mode(a,value)
  elseif k=='rename' then route.update(b,value,b.cfg)
  elseif k=='circuit' then v.expanded=not v.expanded
  elseif k=='add' then v.draft={name=value,conditions={}};i=#a.rows+1
  elseif k=='cancel' then v.draft=nil
  elseif not i then
    local cfg=signals.settings(b.cfg)
    if k=='admit' then cfg.gate=value and {left={type='virtual',name='signal-A'},op='>',right=0} or nil
    elseif k=='id' then cfg.id=value and {type='virtual',name='signal-T'} or nil
    elseif k=='contents' then cfg.contents=value
    elseif k=='signal' then cfg.id=value
    elseif cfg.gate then cfg.gate[k]=value end
    route.update(b,b.name,cfg)
  else
    local rows=signals.program(a.rows)
    local item=rows[i] or v.draft
    if not item then return end
    local list=item.conditions
    if k=='destination' then item.name=value
    elseif k=='location' then list[#list+1]={station=value}
    elseif k=='compare' then list[#list+1]={left=t.left,op='≥',right=value}
    elseif k=='remove' then table.remove(j and list or rows,j or i)
    elseif k=='above' or k=='below' then
      local group,index=j and list or rows,j or i
      local other=index+(k=='above' and -1 or 1)
      if not group[other] then return end
      group[index],group[other]=group[other],group[index]
      if j then
        -- AND/OR belongs to the gap, not the predicate moving across it.
        list[j].join,list[other].join=list[other].join,list[j].join
      else i=other end
    elseif k=='join' then list[j].join=list[j].join=='or' and 'and' or 'or'
    elseif k=='negate' then list[j].negate=not list[j].negate
    else list[j][k]=value end
    if item==v.draft and #list>0 then rows[i]=item;v.draft=nil end
    if item~=v.draft then route.program(a,rows) end
  end
  if current(p,v) then populate(p,v,i) else close(p.index) end
end
local function inside(e,root)
  while e and e~=root do e=e.parent end
  return e~=nil
end
function ui.edit(event)
  local v=storage.mimics.views[event.player_index]
  if not v then return end
  local p,e=game.get_player(event.player_index),event.element
  if not e or not e.valid or not e.enabled or v.resume then return end
  if not current(p,v) or not permitted(p,v.entity,'paste_entity_settings') then return close(p.index) end
  if stale(v) or v.b and v.wired~=signals.wired(v.b) then return populate(p,v) end
  if v.picker then
    local d=v.picker
    if not inside(e,d.root) then return end
    local value
    if d.owner then value=picker.edit(d,event) else value=choice(d,event) end
    if value==nil then return end
    picker.dismiss(v)
    if value~=false then apply(p,v,d.t,value) end
    return
  end
  if not inside(e,v.root) then return end
  if e==v.close then close(p.index);return end
  local t=e.tags;local k=t.action
  if not k then return end
  if event.name==ev.on_gui_checked_state_changed then return apply(p,v,t,e.state) end
  if event.name==ev.on_gui_switch_state_changed then return apply(p,v,t,e.switch_state=='right') end
  if event.name==ev.on_gui_selection_state_changed then return apply(p,v,t,selector.ops[e.selected_index]) end
  if event.name==ev.on_gui_elem_changed then
    local s=selector.signal(e.elem_value)
    if not s then return populate(p,v,t.i) end
    if k~='compare' then return apply(p,v,t,s) end
    t.left=s;e.elem_value=nil
  elseif event.name~=ev.on_gui_click or e.type=='choose-elem-button' or e.type=='drop-down' or e.type=='checkbox' or e.type=='switch' then return end
  if k=='compare' or k=='right' then
    local c=k=='right' and (t.i and v.rows[t.i].conditions[t.j] or v.cfg.gate)
    v.picker=picker.open(p,e,c and c.right or 1,'signal');v.picker.t=t;v.root.enabled=false
  elseif k=='add' or k=='rename' or k=='destination' or k=='send' or k=='station' or k=='location' or k=='remove' then dialog(p,v,t)
  else apply(p,v,t) end
end
return ui