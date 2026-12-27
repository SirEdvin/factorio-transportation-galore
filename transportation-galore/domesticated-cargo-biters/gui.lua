local plans=require('domesticated-cargo-biters.plans')
local net=require('domesticated-cargo-biters.network')
local workers=require('domesticated-cargo-biters.workers')
local cargo=require('domesticated-cargo-biters.custody')
local ui={}
local function allowed(p,action)
  return p.controller_type~=defines.controllers.spectator and
    (not p.permission_group or p.permission_group.allows_action(defines.input_action[action]))
end
local function access(p,n)
  return storage.colony.enabled and net.live(n) and p.surface==n.surface and p.force==n.force
    and allowed(p,'build') and p.force.technologies['tg-cargo-biters'].researched
end
local function text(k,...) return {'tg-biter.'..k,...} end
local function clear(v)
  if v then for _,draw in ipairs(v.art) do draw.destroy() end end
end
local function overlay(p,n,v)
  local ink={.025,.018,.012,.92}
  local function socket(node,r,color)
    for _,paint in ipairs{ink,color} do
      table.insert(v.art,rendering.draw_circle{surface=n.surface,players={p},target=node.entity,
        radius=r,filled=true,color=paint})
      r=r-.075
    end
  end
  for id,edge in pairs(n.edges) do
    local z=storage.colony.nodes[id]
    if z and z.entity.valid then
      local color=edge.fault and {1,.16,.03} or {.23,1,.69}
      for _,paint in ipairs{ink,color} do
        table.insert(v.art,rendering.draw_line{surface=n.surface,from=n.entity,to=z.entity,players={p},
          width=paint==ink and 7 or 3,color=paint})
      end
      socket(z,.18,color)
      if edge.fault then
        table.insert(v.art,rendering.draw_text{text='×',surface=n.surface,players={p},scale=2,color=color,
          target={(n.x+z.x)/2,(n.y+z.y)/2},alignment='center',vertical_alignment='middle'})
      end
    end
  end
  socket(n,.25,{1,.72,.1})
end
function ui.cancel(p)
  clear(storage.colony.first[p.index]); storage.colony.first[p.index]=nil
end
function ui.link(event,inspect)
  if event.item~='tg-biter-link' then return end
  local c,p=storage.colony,game.get_player(event.player_index)
  local n=#event.entities==1 and c.nodes[event.entities[1].unit_number]
  local prev=c.first[p.index]
  ui.cancel(p)
  if not n or not access(p,n) or not allowed(p,'select_area') then return end
  if inspect then
    local v={art={}}
    overlay(p,n,v)
    for _,obj in ipairs(v.art) do obj.time_to_live=300 end
    return
  end
  if not prev then
    local v={art={},node=n}
    c.first[p.index]=v
    overlay(p,n,v)
    table.insert(v.art,rendering.draw_circle{surface=n.surface,target=n.entity,radius=n.half+.3,width=5,players={p},color={1,.72,.1}})
    p.print(text('next'))
  elseif prev.node~=n and access(p,prev.node) then
    local edge=n.edges[prev.node.id]
    if edge then net.unlink(n,prev.node); p.print(text('unlinked'))
    else net.link(n,prev.node); p.print(text('linked')) end
    workers.changed()
  end
end
function ui.close(p)
  local v=storage.colony.views[p.index]
  if v then
    clear(v)
    if v.root.valid then v.root.destroy() end
    storage.colony.views[p.index]=nil
  end
end
local function station(n)
  if not net.live(n) then return text('missing') end
  return text(n.role,n.x,n.y)
end
local function render(v,rows)
  v.list.clear();v.rows={}
  for i,row in ipairs(rows) do
    local line=v.list.add{type='flow',direction='horizontal'}
    local n=storage.colony.nodes[row.id]
    local entry={id=row.id,role=row.role}
    v.rows[i]=entry
    local label=line.add{type='label',caption=station(n)}
    label.style.width=153
    if row.role~='trough' then
      local quality=script.feature_flags.quality
      entry.item=line.add{type='choose-elem-button',elem_type=quality and 'item-with-quality' or 'item'}
      if row.item then entry.item.elem_value=quality and row.item or row.item.name end
      entry.amount=line.add{type='textfield',numeric=true,allow_negative=false,allow_decimal=false,text=tostring(row.amount or 1)}
      entry.amount.style.width=67
    end
    entry.up=line.add{type='button',caption='↑',tooltip=text('up')}
    entry.up.style.width=34;entry.up.enabled=i>1
    entry.remove=line.add{type='sprite-button',sprite='utility/trash',tooltip=text('remove')}
  end
end
local function draft(v)
  local rows={}
  for i,entry in ipairs(v.rows) do
    local item=entry.item and entry.item.elem_value
    if type(item)=='string' then item={name=item,quality='normal'} end
    rows[i]={id=entry.id,role=entry.role,item=item,amount=entry.amount and tonumber(entry.amount.text) or 0}
  end
  return rows
end
local function editor(n,v)
  v.route,v.repeat_route=n.route,n.route_enabled
  local root=v.root
  root.add{type='line'}
  v.enabled=root.add{type='checkbox',name='repeat_route',state=n.route_enabled or false,caption=text('repeat-route'),tooltip=text('route-help')}
  v.list=root.add{type='scroll-pane',name='stops',direction='vertical'}
  v.list.style.maximal_height=270
  render(v,n.route or {})
  local labels={}
  v.choices={}
  for _,node in ipairs(n.group.all) do
    if node.role~='nest' and node.role~='vent' and net.live(node) then
      v.choices[#v.choices+1]=node
      labels[#labels+1]=station(node)
    end
  end
  local line=root.add{type='flow'}
  if #labels>0 then
    v.choice=line.add{type='drop-down',items=labels,selected_index=1}
    v.add=line.add{type='button',caption=text('add')}
  end
end
local function route_click(v,p,button)
  local n=v.node
  if button==v.add then
    local target=v.choices[v.choice.selected_index]
    if not net.live(target) or target.group~=n.group then p.print(text('invalid'));return end
    local rows=draft(v)
    rows[#rows+1]={id=target.id,role=target.role,item=target.cfg.item,amount=target.cfg.target}
    render(v,rows);v.list.scroll_to_bottom();return true
  else
    for i,entry in ipairs(v.rows) do
      if button==entry.up or button==entry.remove then
        local rows=draft(v)
        if button==entry.remove then table.remove(rows,i)
        elseif i>1 then rows[i-1],rows[i]=rows[i],rows[i-1] end
        render(v,rows);return true
      end
    end
  end
end
function ui.open(p,n)
  ui.close(p)
  if not n or not access(p,n) or not allowed(p,'open_gui') then return end
  local root=p.gui.relative.add{type='frame',name='tg_colony',caption=n.entity.localised_name,direction='vertical',
    anchor={gui=defines.relative_gui_type.container_gui,position=defines.relative_gui_position.right,name=n.entity.name}}
  local cfg=n.cfg
  local v={art={},node=n,root=root,cfg=cfg,group=n.group,buttons={}}
  storage.colony.views[p.index]=v
  overlay(p,n,v)
  local function check(k)
    v[k]=root.add{type='checkbox',name=k,state=cfg[k],caption=text(k),tooltip=text(k..'-help')}
  end
  local function value(k,label)
    local line=root.add{type='flow'}
    line.add{type='label',caption=text(label),tooltip=text(label..'-help')}
    v[k]=line.add{type='textfield',numeric=true,allow_negative=false,allow_decimal=false,text=tostring(cfg[k])}
    v[k].style.width=90
  end
  if n.role=='nest' then root.add{type='label',caption=text('count',n.population,#n.sleepers)} end
  if n.role=='unloader' then
    local quality=script.feature_flags.quality
    v.item=root.add{type='choose-elem-button',elem_type=quality and 'item-with-quality' or 'item',tooltip=text('stock-help')}
    if cfg.item then v.item.elem_value=quality and cfg.item or cfg.item.name end
  end
  if n.role=='trough' then root.add{type='label',caption=text('food')}
  elseif n.role~='vent' then
    if n.role=='loader' then value('wait','wait')
    else value('target',n.role=='nest' and 'population' or 'stock') end
    check('disabled')
    check('gate')
    v.gate.visible=net.connected(n)
    if n.role=='loader' then check('emergency');v.emergency.visible=v.gate.visible end
    v.notice=root.add{type='label',name='notice',caption=''}
    v.notice.style.single_line=false;v.notice.style.maximal_width=350
    if n.role=='nest' then editor(n,v) end
  end
  root.add{type='label',caption=text('apron')}
  for id,edge in pairs(n.edges) do
    local z=storage.colony.nodes[id]
    if edge.fault and not edge.trial then
      local button=root.add{type='button',caption=text('trial',z.x,z.y),tooltip=text(edge.fault,z.x,z.y)}
      v.buttons[#v.buttons+1]={button=button,edge=edge,id=id}
    end
  end
end
local function current(p,v)
  local n=v.node
  if not v.root.valid or not access(p,n) or not allowed(p,'open_gui') or p.opened~=n.entity or
      (p.controller_type~=defines.controllers.remote and not p.can_reach_entity(n.entity)) then
    ui.close(p);return false
  end
  if v.cfg~=n.cfg or v.route~=n.route or v.repeat_route~=n.route_enabled or v.group~=n.group then
    ui.open(p,n);return false
  end
  return true
end
function ui.refresh()
  for index,v in pairs(storage.colony.views) do
    if current(game.get_player(index),v) and v.gate then
      v.gate.visible=net.connected(v.node)
      if v.emergency then v.emergency.visible=v.gate.visible end
    end
  end
end

local function save_route(v)
  local n,rows=v.node,draft(v)
  if (#rows>0 or v.enabled.state) and not plans.valid(n,rows) then
    v.enabled.state=n.route_enabled or false
    v.notice.caption=text('invalid')
    return
  end
  n.route,n.route_enabled=#rows>0 and rows or nil,v.enabled.state
  v.route,v.repeat_route=n.route,n.route_enabled
  v.notice.caption=''
  plans.check(n);net.wake(n)
end
local function commit(v,e)
  local n=v.node
  local cfg=plans.settings(n.role,n.cfg)
  if e==v.wait or e==v.target then
    local amount=tonumber(e.text)
    local limit=v.wait and 3600 or n.role=='nest' and 8 or 1000000
    if not amount or amount>limit or amount<0 or amount%1~=0 then
      e.text=tostring(cfg.wait or cfg.target);v.notice.caption=text('limit',limit);return
    end
    if v.wait then cfg.wait=amount else cfg.target=amount end
  elseif e==v.item then
    local item=e.elem_value
    cfg.item=type(item)=='string' and {name=item,quality='normal'} or item
  elseif e==v.disabled or e==v.gate or e==v.emergency then
    if e~=v.disabled and not net.connected(n) then e.state=cfg[e.name];return end
    cfg[e.name]=e.state
  else
    if v.rows then
      if e==v.enabled and not e.state then
        -- Even a broken blueprint can stop repeating without losing unresolved rows.
        n.route_enabled,v.repeat_route=false,false
        plans.check(n);net.wake(n);return
      end
      save_route(v)
    end
    return
  end
  n.cfg=plans.settings(n.role,cfg);v.cfg=n.cfg
  v.notice.caption=''
  net.wake(n)
end
function ui.edit(event)
  local c,p=storage.colony,game.get_player(event.player_index)
  local v=c.views[p.index]
  if not v or not current(p,v) then return end
  local n,e,ev=v.node,event.element,defines.events
  if not e or not e.valid or not e.enabled then return end
  local parent=e.parent
  while parent and parent~=v.root do parent=parent.parent end
  if not parent then return end
  if not allowed(p,'paste_entity_settings') or not allowed(p,'gui_click') then ui.close(p);return end
  if event.name==ev.on_gui_text_changed then
    v.editing=e;v.notice.caption=text('pending');return
  end
  if v.editing and (e~=v.editing or event.name==ev.on_gui_confirmed) then
    commit(v,v.editing);v.editing=nil
  end
  if event.name==ev.on_gui_checked_state_changed or event.name==ev.on_gui_elem_changed then
    commit(v,e);return
  end
  if event.name~=ev.on_gui_click then return end
  if v.rows and route_click(v,p,e) then save_route(v);return end
  for _,entry in ipairs(v.buttons) do
    if event.element==entry.button and n.edges[entry.id]==entry.edge and access(p,c.nodes[entry.id]) then
      net.retry(entry.edge); ui.open(p,n); return
    end
  end
end
function ui.rescue(event)
  local p,c=game.get_player(event.player_index),storage.colony
  if p.controller_type==defines.controllers.remote or not allowed(p,'begin_mining') or not allowed(p,'inventory_transfer') then return end
  local inv=p.get_main_inventory()
  if not inv then return end
  local w=p.selected and c.workers[p.selected.unit_number]
  if w and w.entity.force==p.force and p.can_reach_entity(w.entity) and not w.leg then
    workers.recover(w,false,inv); return
  end
  for _,o in pairs(c.salvage) do
    local e=o.entity
    if o.hidden and e.valid and e.force==p.force and e.surface==p.surface and
        net.distance(event.cursor_position,e.position)<2 and p.can_reach_entity(e) then cargo.expose(o,inv); return end
  end
end
return ui
