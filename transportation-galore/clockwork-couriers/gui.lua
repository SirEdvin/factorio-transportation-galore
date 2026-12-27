local cfg=require('clockwork-couriers.settings')
local display=require('clockwork-couriers.display')
local net=require('clockwork-couriers.network')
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
local function filter(parent,f)
  local quality=script.feature_flags.quality
  local item=parent.add{type='choose-elem-button',elem_type=quality and 'item-with-quality' or 'item'}
  if f then item.elem_value=quality and {name=f.name,quality=f.quality or 'normal'} or f.name end
  if not quality then return {item=item} end
  local op=list(parent,cfg.ops,f and f.comparator,true)
  op.set_item(1,text('any'))
  op.style.width=86
  return {item=item,op=op}
end
local function read_filter(f)
  local item=f.item.elem_value
  if not item then return end
  if not f.op then return {name=item} end
  item.comparator=cfg.ops[f.op.selected_index]
  return item
end

local function junction(v,c)
  v.sort=check(v.root,'sort',c.sort)
  v.exits={}
  for i,exit in ipairs(c.exits) do
    local line=row(v.root)
    label(line,cfg.directions[cfg.direction(v.node.entity,i)+1]).style.width=55
    v.exits[i]={rule=list(line,cfg.rules,exit.rule),filter=filter(line,exit.filter)}
  end
  v.circuit=v.root.add{type='flow',direction='vertical'}
  label(v.circuit,'condition')
  for i,r in ipairs(v.exits) do
    local line=row(v.circuit)
    local exit=c.exits[i]
    label(line,cfg.directions[cfg.direction(v.node.entity,i)+1]).style.width=55
    r.gated=check(line,'gate-label',exit.gate~=nil)
    r.signal=signal(line,exit.gate or 'A')
    r.positive=check(line,'positive',exit.positive)
  end
end

local function station(v,c)
  local n,frame=v.node,v.root
  local line=row(frame)
  label(line,'departure')
  v.heading=list(line,cfg.directions,cfg.directions[v.dir/4+1])
  v.pass=check(frame,'pass',c.pass)
  if n.winder then
    v.mode=list(frame,cfg.modes,c.mode)
    v.energy=frame.add{type='label',caption=text('energy',n.kj,2*n.spring/1000)}
  else
    line=row(frame)
    label(line,'filter')
    v.filter=filter(line,c.filter)
    line=row(frame)
    label(line,n.role=='loader' and 'minimum' or 'target')
    v.limit=line.add{type='textfield',numeric=true,allow_negative=false,allow_decimal=false,text=c.full and '' or tostring(c.limit)}
    v.limit.style.width=100
    v.notice=frame.add{type='label',caption=''}
  end
  v.circuit=frame.add{type='flow',direction='vertical'}
  frame=v.circuit
  if n.winder then
    v.commands=check(frame,'wire',c.commands)
    v.commands.tooltip=text('commands')
  end
  label(frame,'reports')
  v.outputs,v.signals={},{}
  line=row(frame)
  for _,key in ipairs{'cargo','fleet'} do v.outputs[key]=check(line,key,c[key]) end
  local grid=frame.add{type='table',column_count=2}
  for _,keys in ipairs{cfg.local_keys,cfg.fleet_keys} do
    for _,key in ipairs(keys) do
      if n.winder or (key~='flywheel' and key~='reserve') then
        local pair=row(grid)
        v.signals[key]=signal(pair,c.signals[key])
        if keys==cfg.local_keys then v.outputs[key]=check(pair,key,c[key]) else label(pair,key) end
      end
    end
  end
end

local function accessible(p,v)
  local n=v.node
  return v.root.valid and storage.couriers.enabled and storage.couriers.nodes[n.id]==n
    and ui.allowed(p,n.entity,'open_gui') and n.entity.force==v.force and n.entity.surface==v.surface
    and p.opened==(n.inv and n.entity or v.root)
end
local function stale(v)
  local n=v.node
  return v.original~=n.cfg or v.dir~=n.entity.direction or v.mirror~=n.entity.mirroring
end
local function populate(v)
  local n=v.node
  v.dir,v.mirror,v.original=n.entity.direction,n.entity.mirroring,n.cfg
  v.editing=nil
  v.root.clear()
  if n.inv then station(v,n.cfg) else junction(v,n.cfg) end
  v.circuit.visible=cfg.wired(n)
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
  local args={type='frame',name='tg_beetle',direction='vertical',caption=e.localised_name}
  if n.inv then args.anchor={gui=defines.relative_gui_type.container_gui,
    position=defines.relative_gui_position.right,name=e.name} end
  local v={node=n,root=parent.add(args),force=e.force,surface=e.surface}
  storage.couriers.views[p.index]=v
  populate(v)
  if not n.inv then v.root.auto_center=true;p.opened=v.root end
end
function ui.refresh()
  for index,v in pairs(storage.couriers.views) do
    local p=game.get_player(index)
    if not accessible(p,v) then ui.close(p)
    elseif stale(v) then populate(v);p.print(text('stale'))
    else v.circuit.visible=cfg.wired(v.node) end
  end
end

local function commit(v,e)
  local n=v.node
  local c=cfg.read(n,n.cfg)
  if e==v.limit then
    local value=tonumber(e.text)
    local loader=n.role=='loader'
    if loader and e.text=='' then c.full=true
    elseif not value or value%1~=0 or value<(loader and 1 or 0) or value>(loader and 48 or 2147483647) then
      e.text=c.full and '' or tostring(c.limit)
      v.notice.caption=text('invalid')
      return false
    else
      c.limit=value
      if loader then c.full=false end
    end
    v.notice.caption=''
  elseif e==v.sort then c.sort=e.state
  elseif e==v.heading then
    n.entity.direction=(e.selected_index-1)*4
    v.dir=n.entity.direction
  elseif e==v.pass then c.pass=e.state
  elseif e==v.mode then c.mode=cfg.modes[e.selected_index]
  elseif e==v.commands then c.commands=e.state
  elseif v.filter and (e==v.filter.item or e==v.filter.op) then c.filter=read_filter(v.filter)
  elseif v.exits then
    for i,r in ipairs(v.exits) do
      local exit=c.exits[i]
      if e==r.rule then exit.rule=cfg.rules[e.selected_index]
      elseif e==r.filter.item or e==r.filter.op then exit.filter=read_filter(r.filter)
      elseif e==r.gated or e==r.signal or e==r.positive then
        exit.gate=r.gated.state and letters[r.signal.selected_index] or nil
        exit.positive=r.positive.state
      end
    end
  else
    for k,elem in pairs(v.outputs) do if e==elem then c[k]=elem.state end end
    for k,elem in pairs(v.signals) do if e==elem then c.signals[k]=letters[elem.selected_index] end end
  end
  n.cfg=cfg.read(n,c)
  v.original=n.cfg
  display.station(n)
  net.update(n)
  return true
end
function ui.edit(event)
  local v=storage.couriers.views[event.player_index]
  if not v then return end
  local p,e=game.get_player(event.player_index),event.element
  if not accessible(p,v) or not ui.allowed(p,v.node.entity,'paste_entity_settings') then return ui.close(p) end
  if stale(v) then populate(v);p.print(text('stale'));return end
  if not e or not e.valid or not e.enabled then return end
  local parent=e.parent
  while parent and parent~=v.root do
    if parent==v.circuit and not cfg.wired(v.node) then populate(v);return end
    parent=parent.parent
  end
  if not parent then return end
  local ev=defines.events
  if event.name==ev.on_gui_text_changed then
    if e==v.limit then v.editing=true;v.notice.caption=text('pending') end
    return
  end
  if v.editing and (e~=v.limit or event.name==ev.on_gui_confirmed) then
    v.editing=nil
    commit(v,v.limit)
  end
  if event.name~=ev.on_gui_click and event.name~=ev.on_gui_confirmed then commit(v,e) end
  return v.node
end
return ui
