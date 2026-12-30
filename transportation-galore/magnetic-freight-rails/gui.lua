local C=require('magnetic-freight-rails.cargo')
local E=require('magnetic-freight-rails.energy')
local T=require('magnetic-freight-rails.traffic')
local path=require('magnetic-freight-rails.path')
local picker=require('value-picker')
local ui={}
local letters={'A','B','C','D','E','F','G','H'}
local function text(k,...) return {'tg-mag.'..k,...} end
local function allowed(p,action)
  return p.controller_type~=defines.controllers.spectator and
    (not p.permission_group or p.permission_group.allows_action(defines.input_action[action]))
end
local function access(p,n)
  return storage.mag.enabled and not n.removed and n.entity.valid and n.force==p.force and
    n.surface==p.surface and path.live(n) and (p.controller_type==defines.controllers.remote or p.can_reach_entity(n.entity))
end
function ui.can_open(p,n) return allowed(p,'open_gui') and access(p,n) end
function ui.clear_marks(n)
  if n.mark and n.mark.valid then n.mark.destroy() end
  if n.shoes and n.shoes.valid then n.shoes.destroy() end
  n.mark,n.shoes=nil,nil
end
local arrows={'↑','↗','→','↘','↓','↙','←','↖'}
function ui.mark(n)
  ui.clear_marks(n)
  if not storage.mag.enabled or not n.entity.valid then return end
  if n.inv then return end
  local direction=arrows[n.ports[2].h+1]
  local description
  if n.role=='coil' then
    local c=n.cfg
    if c.brake then
      n.shoes=rendering.draw_sprite{sprite='tg-mag-shoes',target=n.entity,surface=n.surface,
        orientation=n.dir/16,render_layer='higher-object-above'}
    end
    description=text('coil-setting',direction,text(c.brake and 'brake' or 'boost'),c.speed)
  else
    if n.role=='branch' or n.role=='crossing' then direction=direction..' '..arrows[n.ports[#n.ports].h+1] end
    description=text('outlet',direction)
  end
  n.entity.custom_status={label=description,diode=defines.entity_status_diode.green}
end
function ui.close(index)
  local v=storage.mag.views[index]
  if not v then return end
  picker.dismiss(v)
  storage.mag.views[index]=nil
  -- Pre-upgrade previews left per-player labels on the track.
  for _,o in pairs(v.overlay or {}) do if o.valid then o.destroy() end end
  if v.root.valid then v.root.destroy() end
end
local function label(r,s) return r.add{type='label',caption=s} end
local function button(r,k) return r.add{type='button',caption=text(k)} end
local function row(parent)
  local line=parent.add{type='flow'}
  line.style.vertical_align='center';line.style.horizontally_stretchable=true
  return line
end
local function spring(line)
  line.add{type='empty-widget'}.style.horizontally_stretchable=true
end
local function switch(line,left,right,state)
  return line.add{type='switch',switch_state=state and 'right' or 'left',
    left_label_caption=text(left),right_label_caption=text(right)}
end
local function list(r,items,index)
  local d=r.add{type='drop-down',items=items,selected_index=index}
  d.style.width=items==letters and 64 or 156
  return d
end
local function report(v,key,...)
  v.result.visible=key~=nil
  v.result.caption=key and text(key,...) or ''
  if key~='prediction' then v.steps.visible=false end
  v.result.style.font_color=key=='prediction' and {1,1,1} or {1,.72,.28}
end
local function size_grid(grid,narrow)
  grid.style.horizontal_spacing=narrow and 5 or 16
  grid.children[1].style.minimal_width=narrow and 36 or 102
  grid.children[2].style.minimal_width=narrow and 50 or 80
end
local function checkpoints(v)
  local grid=v.steps.add{type='table',column_count=3}
  grid.style.horizontally_stretchable=true
  grid.style.column_alignments[2]='right';grid.style.column_alignments[3]='right'
  grid.style.vertical_spacing=0
  local function header(key,help)
    local h=label(grid,text(key));h.style.font='default-bold';h.tooltip=text(help)
  end
  header('at','point-tip');header('units','speed-tip');header('brakes','brakes-tip')
  size_grid(grid,v.narrow)
  return grid
end
local function valid_sample(v,item)
  if item.name==C.shell then report(v,'bad-shell');return false end
  if v.amount<1 or v.amount>4*item.stack_size then report(v,'bad-count',4*item.stack_size);return false end
  return true
end
local function preview(v,back)
  v.steps.clear()
  v.steps.visible=false
  local n=v.node
  local source=n
  local address,home=n.cfg.target,nil
  local mass=n.docked and n.docked.inv.weight or 50000
  if back then
    mass=50000
    if n.cfg.receiver then
      if not n.docked then report(v,'origin'); return end
      address,home=n.docked.sender,n.docked.origin
    else
      local out,err=path.preview(n,address)
      if err then report(v,err); return end
      source,address,home=out[#out].n,n.cfg.address,n.id
    end
  elseif v.item.elem_value then
    local p=prototypes.item[v.item.elem_value]
    if not valid_sample(v,p) then return end
    mass=50000+p.weight*v.amount
  end
  local route,err=path.preview(source,address,home)
  if err then report(v,err); return end
  if route[1].n.role~='coil' or route[1].n.cfg.brake or route[1].n.cfg.speed==0 then report(v,'first'); return end
  local grid=checkpoints(v)
  local k,gate=0,1
  while not route[gate].gate do gate=gate+1 end
  local first=gate
  while first>1 and route[first-1].n.role=='coil' and route[first-1].n.cfg.brake do first=first-1 end
  for i,s in ipairs(route) do
    local node=s.n
    local reason
    local denied=v.denied.state and i>=first
    if denied and i==gate then reason='collision'
    elseif node.inv then reason=k>E.catch and 'overrun' or 'caught'
    elseif s.limit and k>E.target(mass,s.limit) then reason='overspeed'
    elseif node.role=='coil' then
      if node.cfg.brake then
        k=E.brake(mass,k,node.cfg.speed,denied and gate-i-1 or nil)
        if k==0 then reason=denied and 'safe' or route[i+1].n.inv and 'caught' or 'stopped' end
      else k=E.boost(mass,k,node.cfg.speed,E.cost(E.pulse)) end
    end
    local speed=E.speed(mass,k)/1000
    local stop=math.ceil(k/E.pulse)
    if reason or s.limit or s.gate or node.role=='coil' then
      local point=node.role=='coil' and text(node.cfg.brake and 'brake' or 'boost') or node.entity.localised_name
      local position=text('point',point,math.floor(node.x),math.floor(node.y))
      local name=label(grid,point)
      name.tooltip=position;name.style.maximal_width=102
      label(grid,text('speed',speed,s.limit or 120)).tooltip=position
      label(grid,tostring(stop)).tooltip=text('brakes-tip')
    end
    if reason then
      local distance=(s.start+(node.role=='coil' and s.len or 0))/1000
      v.steps.visible=true
      report(v,'prediction',mass/1000,distance,text(reason))
      return
    end
  end
end
local function recovery(v,p)
  local pane=v.root.add{type='scroll-pane'}
  pane.style.maximal_height=320
  v.claims={}
  for _,group in ipairs{storage.mag.wrecks,storage.mag.parked,storage.mag.shells} do
    for id,b in pairs(group) do
      if (group~=storage.mag.shells or b.berth) and b.box.valid and b.force==p.force and b.surface==p.surface then
        local line=row(pane)
        local reason=b.reason or 'docked'
        label(line,text('location',id,text(reason),math.floor(b.x),math.floor(b.y)))
        v.claims[id]={button=button(line,'claim'),owner=b,group=group,berth=b.berth}
      end
    end
  end
  if not next(v.claims) then label(pane,text('none')) end
end
local function heading(v)
  local n,r=v.node,v.root
  local bar=row(r)
  local caption=not n and text('recover') or n.inv and text('routing') or n.entity.localised_name
  local name=bar.add{type='label',style='frame_title',caption=caption}
  if v.floating then
    local space=bar.add{type='empty-widget',style='draggable_space'}
    name.drag_target=r;space.drag_target=r
    space.style.horizontally_stretchable=true;space.style.height=24
  else spring(bar) end
  if n then
    v.rescue=bar.add{type='sprite-button',style='frame_action_button',sprite='item/'..C.shell,tooltip=text('recover')}
  end
  if v.floating then
    v.close=bar.add{type='sprite-button',style='frame_action_button',sprite='utility/close',tooltip={'gui.close'}}
  end
end
local function section(body)
  local group=body.add{type='flow',direction='vertical'}
  group.style.padding=12;group.style.vertical_spacing=6;group.style.horizontally_stretchable=true
  return group
end
local function track(v,body)
  local n=v.node
  local group=section(body);group.name='track'
  body.style.width=396
  local camera=group.add{type='camera',position=n.entity.position,surface_index=n.surface.index,zoom=2}
  camera.style.size={372,126};camera.ignored_by_interaction=true
  if n.role=='coil' then
    local line=row(group)
    line.name='settings'
    v.mode=switch(line,'boost','brake',n.cfg.brake)
    spring(line);label(line,text('speed-label'))
    v.speed=picker.slot(line,'target_speed',n.cfg.speed);label(line,text('units'))
  else
    local grid=group.add{type='table',column_count=4}
    grid.style.horizontal_spacing=12;grid.style.vertical_spacing=4
    v.rules={}
    for i,c in ipairs(letters) do
      label(grid,c).style.font='default-bold'
      v.rules[i]=list(grid,{text('unset'),text('ahead'),text('right')},n.cfg[i])
    end
  end
end
local function station(v,body)
  local c=v.node.cfg
  local route=section(body)
  route.style.top_padding=8;route.style.bottom_padding=8;route.style.vertical_spacing=4
  v.mode=switch(route,'loader','receiver',c.receiver)
  local line=row(route)
  label(line,text('address'));spring(line);v.address=list(line,letters,c.address)
  if not c.receiver then
    line=row(route);label(line,text('target'));spring(line);v.target=list(line,letters,c.target)
  end
  local header=body.add{type='frame',style='repeated_subheader_frame'}
  header.style.horizontally_stretchable=true;header.style.left_padding=12
  header.add{type='label',style='heading_2_label',caption=text('forecast'),tooltip=text('assume')}
  local forecast=section(body);forecast.name='planner'
  forecast.style.top_padding=8;forecast.style.bottom_padding=8;forecast.style.vertical_spacing=4
  if not c.receiver then
    line=row(forecast)
    v.sample=label(line,text('sample'));v.sample.tooltip=text('hint');spring(line)
    v.item=line.add{type='choose-elem-button',name='sample',elem_type='item',tooltip=text('hint')}
    v.amount=50
    v.count=picker.slot(line,'quantity',v.amount)
    v.count.visible=false;v.count.enabled=false
  end
  v.denied=forecast.add{type='checkbox',name='blocked',caption=text('deny'),tooltip=text('deny-tip'),state=false}
  local actions=row(forecast)
  if not c.receiver then v.out=button(actions,'predict');v.out.style.padding=0 end
  v.back=button(actions,'return');v.back.style.padding=0;v.back.style.horizontally_stretchable=true
  v.result=forecast.add{type='label',name='forecast',visible=false}
  v.result.style.single_line=false;v.result.style.font='default-bold'
  v.result.style.top_margin=2
  v.steps=forecast.add{type='scroll-pane',name='checkpoints'}
  v.steps.style.maximal_height=106;v.steps.style.horizontally_stretchable=true
  v.steps.visible=false
end
-- The native circuit pane can stay open even after the last wire is removed.
local function fit(v,p)
  local narrow=p.display_resolution.width/p.display_scale<1536
  if v.narrow==narrow then return end
  v.narrow=narrow
  if v.steps.visible then size_grid(v.steps.children[1],narrow) end
  v.root.style.width=narrow and 212 or 332
  v.result.style.width=narrow and 162 or 282
  v.notice.style.maximal_width=narrow and 162 or 282
  if v.out then
    v.sample.caption=text(narrow and 'sample-short' or 'sample')
    v.out.caption=text(narrow and 'loaded-short' or 'predict')
    v.back.caption=text(narrow and 'return-short' or 'return')
    v.out.style.width=narrow and 80 or 138
    v.back.style.width=narrow and 80 or 138
  end
end
function ui.open(p,n,floating)
  if n and (not n.cfg or not ui.can_open(p,n)) or not n and not allowed(p,'open_gui') then return end
  local old=storage.mag.views[p.index]
  if old and old.resume and old.node==n and old.root.valid then return end
  ui.close(p.index)
  if floating then p.opened=nil end
  local parent=floating and p.gui.screen or p.gui.relative
  local args={type='frame',name='tg_mag',direction='vertical'}
  if not floating then args.anchor={gui=defines.relative_gui_type.container_gui,position=defines.relative_gui_position.right,name=n.entity.name} end
  local r=parent.add(args)
  local v={index=p.index,root=r,node=n,original=n and n.cfg,rev=n and n.rev,floating=floating}
  storage.mag.views[p.index]=v
  heading(v)
  if n then
    local body=r.add{type='frame',name='body',direction='vertical',style='inside_shallow_frame'}
    body.style.horizontally_stretchable=true
    if n.inv then station(v,body) else track(v,body) end
    v.notice=label(r,'');v.notice.visible=false;v.notice.style.single_line=false
    v.notice.style.maximal_width=372;v.notice.style.font_color={1,.72,.28}
    if n.inv then fit(v,p) end
  else recovery(v,p) end
  if floating then r.auto_center=true; p.opened=r end
end
function ui.update(n,t)
  local cfg=path.settings(n.role,t)
  if n.inv and (n.docked or n.lock) and (cfg.receiver~=n.cfg.receiver or cfg.address~=n.cfg.address) then return false end
  n.cfg=cfg
  C.watch(n)
  path.edit(n)
  ui.mark(n)
  return true
end
local ev=defines.events
local function sync(v,key)
  picker.dismiss(v)
  local n=v.node
  v.original,v.rev=n.cfg,n.rev
  if n.inv then
    v.mode.switch_state=n.cfg.receiver and 'right' or 'left'
    v.address.selected_index=n.cfg.address
    if v.target then v.target.selected_index=n.cfg.target end
    report(v)
  elseif v.speed then
    v.mode.switch_state=n.cfg.brake and 'right' or 'left'
    picker.show(v.speed,n.cfg.speed)
  else for i,l in ipairs(v.rules) do l.selected_index=n.cfg[i] end end
  v.notice.visible=key~=nil
  v.notice.caption=key and text(key) or ''
end
function ui.closed(event)
  local v=storage.mag.views[event.player_index]
  if v and v.picker and event.name==ev.on_gui_closed then
    picker.dismiss(v);v.resume=true
  else ui.close(event.player_index) end
end
function ui.refresh()
  for index,v in pairs(storage.mag.views) do
    local p,n=game.get_player(index),v.node
    if not p or not v.root.valid or not allowed(p,'open_gui') or n and not access(p,n) then ui.close(index)
    elseif v.resume then
      local owner=v.floating and v.root or n.entity
      if p.opened_gui_type==defines.gui_type.none then p.opened=owner end
      v.resume=nil
      if p.opened~=owner then ui.close(index) end
    elseif n and (v.rev~=n.rev or v.original~=n.cfg) then
      if n.inv and n.cfg.receiver~=v.original.receiver then ui.open(p,n,v.floating)
      else sync(v,'changed') end
    elseif n and n.inv then fit(v,p) end
  end
end
local function sample(v)
  local item=v.item.elem_value
  v.count.enabled=item~=nil and item~=C.shell
  v.count.visible=v.count.enabled
  if not item or valid_sample(v,prototypes.item[item]) then report(v) end
end
function ui.edit(event)
  local v=storage.mag.views[event.player_index]
  local el=event.element
  if not v or not v.root.valid or not el.valid then return end
  local p=game.get_player(v.index)
  local n=v.node
  if v.resume or p.opened~=(v.floating and v.root or n.entity) then return end
  local parent=el
  local owner=v.picker and v.picker.root or v.root
  while parent and parent~=owner do parent=parent.parent end
  if not parent then return end
  local click=event.name==ev.on_gui_click
  if click and el==v.close then ui.close(p.index); return end
  if not allowed(p,'open_gui') or not allowed(p,'gui_click') then ui.close(p.index); return end
  if not n then
    for id,row in pairs(v.claims) do
      if click and el==row.button and row.group[id]==row.owner and allowed(p,'inventory_transfer') then
        local b=row.owner
        if b.transfer or b.berth~=row.berth then return end
        local inv=C.destination(p,b)
        if not inv then p.print(text('local')); return end
        if row.group~=storage.mag.wrecks then
          if not b.park and not b.berth then return end
          T.retire(b,'salvage')
        end
        C.claim(p,storage.mag.wrecks[id],inv); ui.close(p.index); return true
      end
    end
    return
  end
  if not access(p,n) then ui.close(p.index); return end
  if v.rev~=n.rev or v.original~=n.cfg then ui.refresh(); return end
  if v.picker then
    local d=v.picker
    local value=picker.edit(d,event)
    if value==nil then return end
    picker.dismiss(v)
    if value==false then return end
    if d.owner==v.count then
      if d.item==v.item.elem_value then v.amount=value;picker.show(v.count,value) end
      sample(v);return
    end
    if not allowed(p,'paste_entity_settings') then sync(v,'changed');return end
    ui.update(n,{speed=value,brake=n.cfg.brake});sync(v);return true
  end
  if el==v.item and event.name==ev.on_gui_elem_changed then sample(v);return end
  if el==v.denied and event.name==ev.on_gui_checked_state_changed then report(v);return end
  if click then
    if el==v.speed then
      v.picker=picker.open(p,el,n.cfg.speed,'constant-only',{title=text('set-speed'),min=n.cfg.brake and 0 or 1,max=120})
    elseif el==v.count and el.enabled then
      local item=v.item.elem_value
      v.picker=picker.open(p,el,v.amount,'constant-only',{title=text('set-count',prototypes.item[item].localised_name),min=1,max=4*prototypes.item[item].stack_size})
      v.picker.item=item
    end
    if v.picker then v.root.enabled=false;return end
    if el==v.rescue then ui.open(p,nil,true)
    elseif el==v.out or el==v.back then preview(v,el==v.back) end
    return
  end
  if event.name~=ev.on_gui_selection_state_changed and event.name~=ev.on_gui_switch_state_changed then return end
  if not allowed(p,'paste_entity_settings') then sync(v,'changed'); return end
  local t={}
  if n.inv then
    t.receiver,t.address,t.target=v.mode.switch_state=='right',v.address.selected_index,v.target and v.target.selected_index or n.cfg.target
  elseif v.speed then
    t.brake,t.speed=v.mode.switch_state=='right',n.cfg.speed
    if not t.brake and t.speed==0 then
      sync(v,'range'); return
    end
  else for i,l in ipairs(v.rules) do t[i]=l.selected_index end end
  local rebuild=n.inv and n.cfg.receiver~=t.receiver
  if not ui.update(n,t) then sync(v,'occupied'); return end
  if rebuild then ui.open(p,n,v.floating) else sync(v) end
  return true
end
return ui
