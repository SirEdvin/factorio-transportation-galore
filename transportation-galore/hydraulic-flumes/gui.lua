local net=require('hydraulic-flumes.network')
local view=require('hydraulic-flumes.display')
local cfg=require('hydraulic-flumes.settings')
local circuit=require('hydraulic-flumes.circuit')
local cargo=require('hydraulic-flumes.cargo')
local ui={}
local quality=script.feature_flags.quality
local services={'pass','pickup','delivery'}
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
function ui.close(index)
  local v=storage.flumes.views[index]
  if not v then return end
  storage.flumes.views[index]=nil
  local p=game.get_player(index)
  if p and v.reserve and v.reserve.valid and p.opened==v.reserve then p.opened=nil end
  if v.root.valid then v.root.destroy() end
end
local function current(p,v)
  local n=v.node
  return v.root.valid and access(p,n) and v.reserve==n.reserve and p.opened==(v.reserve or v.root)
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
local function number(parent,key,value,signed)
  local field=parent.add{type='textfield',name=key,numeric=true,allow_negative=signed,allow_decimal=false,text=tostring(value)}
  field.style.width=110
  return field
end
local function pump(v,left,right)
  local c=v.node.cfg
  v.fleet=label(left)
  v.draining=label(left,'draining')
  v.draining.style.single_line=false
  local row=left.add{type='flow',name='fleet'}
  label(row,'target');v.target=number(row,'target',c.target,false)
  v.stock=label(left);v.stock.name='stock'
  v.shortage=label(left,'shortage')
  left.add{type='line'}
  v.fluid=label(left);v.fill=label(left);v.rate=label(left)
  row=left.add{type='flow',name='fluids'}
  v.water=button(row,'water');v.lubricant=button(row,'lubricant')
  v.flush=button(left,'flush')
  row=right.add{type='flow',name='override'}
  v.wired=check(row,'wired',c.wired)
  v.read_fleet=check(right,'read_fleet',c.read_fleet)
  v.mapping={}
  for _,key in ipairs(cfg.signals) do
    if key~='input' then row=right.add{type='flow'} end
    local chooser=row.add{type='choose-elem-button',name=key,elem_type='signal'}
    chooser.elem_value=c[key];v.mapping[key]=chooser
    if key~='input' then label(row,key) end
  end
  v.read_cargo=check(right,'read_cargo',c.read_cargo)
  v.error=label(right);v.error.style.font_color={1,.72,.28}
  v.error.style.single_line=false;v.error.style.width=240
end
local function channel(v,left,right)
  local n,c=v.node,v.node.cfg
  local row=left.add{type='flow',name='service'}
  for _,k in ipairs(services) do
    local b=button(row,k);b.tooltip=text(k..'-tip');b.style.width=116
  end
  v.services=row
  row=left.add{type='flow'}
  label(row,'neighbor')
  local items={}
  for i,k in ipairs(cfg.directions) do items[i]=text(k) end
  v.side=row.add{type='drop-down',name='side',items=items,selected_index=cfg.side(n)+1}
  left.add{type='line'}
  row=left.add{type='flow'}
  v.use=check(row,'filter',c.use_filters);v.use.tooltip=text('filter-tip')
  v.deny=switch(row,'deny','allow','deny',c.deny)
  row=left.add{type='flow',name='slots'}
  v.slots,v.any={},{}
  for i=1,5 do
    local col=row.add{type='flow',direction='vertical'}
    v.slots[i]=col.add{type='choose-elem-button',name='slot'..i,elem_type=quality and 'item-with-quality' or 'item'}
    if quality then v.any[i]=check(col,'any',true);v.any[i].caption=text('all');v.any[i].tooltip=text('any') end
  end
  local gate=c.condition
  v.enable=check(right,'enable',c.enabled)
  v.source=switch(right,'source','constant','signal',gate and gate.right)
  row=right.add{type='flow',name='condition'}
  v.signal=row.add{type='choose-elem-button',name='signal',elem_type='signal'}
  local op=1
  if gate then
    v.signal.elem_value=gate.signal
    for i,k in ipairs(cfg.ops) do if k==gate.op then op=i end end
  end
  v.op=row.add{type='drop-down',name='op',items=cfg.ops,selected_index=op};v.op.style.width=68
  v.limit=number(row,'limit',gate and gate.limit or 0,true)
  v.right=row.add{type='choose-elem-button',name='right',elem_type='signal'}
  if gate and gate.right then v.right.elem_value=gate.right end
  v.permits=label(right)
  right.add{type='line'}
  v.set=check(right,'set',c.set_filters);v.set.tooltip=text('set-tip')
end
local function update(p,v)
  local n=v.node
  local c,g=n.cfg,n.group
  v.status.caption=n.entity.custom_status.label
  local r,b=circuit.networks(n)
  local connected=not not (r or b)
  v.circuit.visible=connected
  if connected then v.network.caption=text('connected',r or '—',b or '—') end
  if n.motor then
    local cap=math.max(0,g.capacity-1)
    local requested=circuit.request(n)
    v.fleet.caption=text('fleet',g.conflict and '—' or g.afloat,requested,cap)
    v.draining.visible=not g.conflict and g.afloat>math.min(requested,cap)
    local _,stock=cargo.stock(n.inv)
    v.stock.caption=text('stock',stock)
    v.shortage.visible=not g.conflict and g.afloat+stock<math.min(requested,cap)
    v.fill.visible=g.capacity>0
    v.fill.caption=text('fill',string.format('%.2f',g.capacity*4-g.need),g.capacity*4)
    v.target.enabled=not (connected and c.wired)
    v.fluid.caption=n.mode and text('mode',{'fluid-name.'..n.mode}) or text('select')
    v.rate.caption=text('rate',n.fault and 0 or 1)
    for _,mode in ipairs{'water','lubricant'} do
      local unlocked=mode=='water' or n.force.technologies['tg-flume-lubricant'].researched
      v[mode].enabled=unlocked and not g.mixed and (not g.fluid or g.fluid==mode) and n.mode~=mode
      v[mode].tooltip=not unlocked and text('research') or ''
    end
    v.flush.enabled=g.fluid~=nil and allowed(p,'flush_opened_entity_fluid_system')
  else
    for _,k in ipairs(services) do v.services[k].toggled=k==(c.service or 'pass') end
    local live=connected and c.set_filters or false
    v.use.enabled=not live
    v.use.state=live or c.use_filters or false
    if live or v.manual~=c.filters then
      local slots=live and circuit.filters(n) or c.filters or {}
      for i,e in ipairs(v.slots) do
        local f=slots[i]
        e.locked=live
        e.elem_value=f and (quality and {name=f.name,quality=f.quality or 'normal'} or f.name) or nil
        if quality then v.any[i].state=not (f and f.quality);v.any[i].enabled=not live end
      end
      v.manual=not live and c.filters
    end
    v.right.visible=v.source.switch_state=='right';v.limit.visible=not v.right.visible
    v.permits.caption=text(circuit.permits(n) and 'running' or 'blocked')
  end
end
function ui.refresh()
  for index,v in pairs(storage.flumes.views) do
    local p=game.get_player(index)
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
  local root=(n.motor and p.gui.relative or p.gui.screen).add(args)
  local v={node=n,root=root,reserve=n.reserve,original=n.cfg,direction=n.dir,mirror=e.mirroring,mode=n.mode,manual=false}
  -- The native character and chest panes already occupy about 880 GUI pixels.
  local narrow=n.motor and p.display_resolution.width/p.display_scale<1620
  local panels=root.add{type=narrow and 'scroll-pane' or 'flow',name='panels',direction=narrow and 'vertical' or 'horizontal'}
  if narrow then panels.style.maximal_height=math.floor(p.display_resolution.height/p.display_scale)-110 end
  local left=panels.add{type='frame',name='main',style='inside_shallow_frame',direction='vertical'}
  local right=panels.add{type='frame',name='circuit',style='inside_shallow_frame',direction='vertical'}
  v.circuit=right
  left.style.width=narrow and 340 or 400;right.style.width=narrow and 340 or 270
  left.style.padding=12;right.style.padding=12
  v.status=label(left)
  local preview=left.add{type='camera',position=e.position,surface_index=e.surface.index,zoom=1.6}
  preview.style.size=narrow and {312,72} or {372,126};preview.ignored_by_interaction=true
  label(right,'network').style.font='default-bold';v.network=label(right);right.add{type='line'}
  if n.motor then pump(v,left,right) else channel(v,left,right) end
  local bottom=root.add{type='flow'}
  v.pending=label(bottom);v.pending.style.font_color={1,.72,.28}
  if not n.motor then v.pending.style.width=252;v.pending.style.single_line=false;button(bottom,'close') end
  storage.flumes.views[p.index]=v
  update(p,v)
  if not n.motor then root.auto_center=true;p.opened=root end
end
function ui.moved(event)
  local v=storage.flumes.views[event.player_index]
  if v and not access(game.get_player(event.player_index),v.node) then ui.close(event.player_index) end
end
local function commit(v,e)
  local n=v.node
  local tag=cfg.read(n,n.cfg)
  if n.motor then
    if e==v.target then
      local value=tonumber(e.text)
      if not value or value<0 or value>2147483647 then return false end
      tag.target=value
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
    tag.side=tag.side or 3
    if e.parent==v.services then
      tag.service=e.name
      if e.name=='pass' then tag.service=nil end
    elseif e==v.side then
      local side=v.side.selected_index-1-n.dir
      tag.side=(v.mirror and -side or side)%4
    elseif e==v.use then tag.use_filters=e.state
    elseif e==v.deny then tag.deny=e.switch_state=='right'
    elseif e==v.set then tag.set_filters=e.state;v.manual=false
    elseif e.type=='choose-elem-button' and e~=v.signal and e~=v.right or e.name=='any' then
      if tag.set_filters and circuit.connected(n) then return false end
      tag.filters,tag.use_filters={},v.use.state
      for i,slot in ipairs(v.slots) do
        local f=slot.elem_value
        if f then
          tag.filters[i]={name=quality and f.name or f}
          if quality and not v.any[i].state then tag.filters[i].quality=f.quality or 'normal' end
        end
      end
    elseif e==v.enable and not e.state then tag.enabled=false
    else
      local gate={signal=v.signal.elem_value,op=cfg.ops[v.op.selected_index]}
      if v.source.switch_state=='right' then gate.right=v.right.elem_value else gate.limit=tonumber(v.limit.text) end
      tag.condition,tag.enabled=gate,v.enable.state
    end
  end
  local next_cfg=cfg.read(n,tag)
  if not n.motor and not next_cfg.side then return false end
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
  local parent=e.parent
  while parent and parent~=v.root do
    if parent==v.circuit and not circuit.connected(n) then return update(p,v) end
    parent=parent.parent
  end
  if not parent then return end
  if event.name==defines.events.on_gui_text_changed then
    v.editing=e
    v.pending.caption=text('pending')
    return
  end
  if v.editing and (e~=v.editing or event.name==defines.events.on_gui_confirmed) then
    if not allowed(p,'paste_entity_settings') then return ui.close(p.index) end
    local field=v.editing
    v.editing=nil
    local valid=field.enabled and (field~=v.limit or circuit.connected(n)) and commit(v,field)
    v.pending.caption=valid and '' or text('invalid')
    update(p,v)
    if not valid then return end
  end
  if event.name==defines.events.on_gui_confirmed or (event.name==defines.events.on_gui_click)~=(e.type=='button') then return end
  local k=e.name
  if k=='close' then return ui.close(p.index) end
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
    local valid=commit(v,e)
    if n.motor then return update(p,v) end
    if not valid then v.draft='gate'
    elseif e==v.target or e==v.enable or e==v.source or e==v.op or e==v.limit or e==v.signal or e==v.right then v.draft=nil end
    v.pending.caption=v.draft and text('pending') or ''
  end
  update(p,v)
end
return ui
