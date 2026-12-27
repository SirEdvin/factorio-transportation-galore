local C=require('magnetic-freight-rails.cargo')
local E=require('magnetic-freight-rails.energy')
local T=require('magnetic-freight-rails.traffic')
local path=require('magnetic-freight-rails.path')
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
  storage.mag.views[index]=nil
  -- Pre-upgrade previews left per-player labels on the track.
  for _,o in pairs(v.overlay or {}) do if o.valid then o.destroy() end end
  if v.root.valid then v.root.destroy() end
end
local function label(r,s) return r.add{type='label',caption=s} end
local function button(r,k) return r.add{type='button',caption=text(k)} end
local function row(r) return r.add{type='flow',direction='horizontal'} end
local function list(r,items,index)
  local d=r.add{type='drop-down',items=items,selected_index=index}
  d.style.width=items==letters and 60 or 128
  return d
end
local function number(r,value)
  local f=r.add{type='textfield',numeric=true,allow_negative=false,allow_decimal=false,text=tostring(value)}
  f.style.width=85
  return f
end
local function report(v,key,...)
  v.result.caption=text(key,...)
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
    local count=tonumber(v.count.text)
    if not count or count<1 or count>4*p.stack_size or p.name==C.shell then report(v,'bad-count'); return end
    mass=50000+p.weight*count
  end
  local route,err=path.preview(source,address,home)
  if err then report(v,err); return end
  if route[1].n.role~='coil' or route[1].n.cfg.brake or route[1].n.cfg.speed==0 then report(v,'first'); return end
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
      label(v.steps,text('speed',point,math.floor(node.x),math.floor(node.y),speed,s.limit or 120,stop))
    end
    if reason then
      local distance=(s.start+(node.role=='coil' and s.len or 0))/1000
      v.steps.visible=true
      report(v,'prediction',mass/1000,distance,text(reason),speed,stop)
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
function ui.open(p,n,floating)
  if n and (not n.cfg or not ui.can_open(p,n)) or not n and not allowed(p,'open_gui') then return end
  ui.close(p.index)
  if floating then p.opened=nil end
  local parent=floating and p.gui.screen or p.gui.relative
  local args={type='frame',name='tg_mag',caption=n and n.entity.localised_name or text('recover'),direction='vertical'}
  if not floating then args.anchor={gui=defines.relative_gui_type.container_gui,position=defines.relative_gui_position.right,name=n.entity.name} end
  local r=parent.add(args)
  local v={index=p.index,root=r,node=n,original=n and n.cfg,rev=n and n.rev,floating=floating}
  storage.mag.views[p.index]=v
  if not n then recovery(v,p)
  elseif n.inv then
    local line=row(r)
    v.mode=list(line,{text('loader'),text('receiver')},n.cfg.receiver and 2 or 1)
    label(line,text('address')); v.address=list(line,letters,n.cfg.address)
    label(line,text('target')); v.target=list(line,letters,n.cfg.target)
    label(r,text('assume'))
    local opts=row(r)
    if not n.cfg.receiver then
      v.item=opts.add{type='choose-elem-button',elem_type='item'}
      v.count=number(opts,50)
      v.out=button(opts,'predict')
    end
    v.back=button(opts,'return')
    v.denied=r.add{type='checkbox',caption=text('deny'),state=false}
    v.result=label(r,text('hint'))
    v.result.style.single_line=false
    v.result.style.maximal_width=415
    v.steps=r.add{type='scroll-pane'}
    v.steps.style.maximal_height=112
    v.steps.visible=false
  elseif n.role=='coil' then
    local line=row(r)
    v.mode=list(line,{text('boost'),text('brake')},n.cfg.brake and 2 or 1)
    v.speed=number(line,n.cfg.speed); label(line,text('range'))
  else
    local grid=r.add{type='table',column_count=4}
    v.rules={}
    for i,c in ipairs(letters) do
      label(grid,c); v.rules[i]=list(grid,{text('unset'),text('ahead'),text('right')},n.cfg[i])
    end
  end
  local line=row(r)
  if n then
    v.rescue=button(line,'recover')
    v.notice=label(r,''); v.notice.style.single_line=false; v.notice.style.maximal_width=370
  end
  v.close=button(line,'close')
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
  local n=v.node
  v.original,v.rev=n.cfg,n.rev
  if n.inv then
    v.mode.selected_index=n.cfg.receiver and 2 or 1
    v.address.selected_index,v.target.selected_index=n.cfg.address,n.cfg.target
    v.steps.visible=false; report(v,'hint')
  elseif v.speed then
    v.mode.selected_index=n.cfg.brake and 2 or 1
    v.speed.text=tostring(n.cfg.speed)
  else for i,l in ipairs(v.rules) do l.selected_index=n.cfg[i] end end
  v.notice.caption=key and text(key) or ''
end
function ui.edit(event)
  local v=storage.mag.views[event.player_index]
  local el=event.element
  if not v or not v.root.valid or not el.valid then return end
  local p=game.get_player(v.index)
  local n=v.node
  local parent=el
  while parent and parent~=v.root do parent=parent.parent end
  if not parent or p.opened~=(v.floating and v.root or n.entity) then return end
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
  if v.rev~=n.rev or v.original~=n.cfg then sync(v,'changed'); return end
  if click then
    if el==v.rescue then ui.open(p,nil,true)
    elseif el==v.out or el==v.back then preview(v,el==v.back) end
    return
  end
  if event.name==ev.on_gui_text_changed then
    if el==v.speed then v.notice.caption=text('pending') end
    return
  end
  if event.name==ev.on_gui_confirmed and el~=v.speed then return end
  if not allowed(p,'paste_entity_settings') then sync(v,'changed'); return end
  local t={}
  if n.inv then
    t.receiver,t.address,t.target=v.mode.selected_index==2,v.address.selected_index,v.target.selected_index
  elseif v.speed then
    t.brake,t.speed=v.mode.selected_index==2,tonumber(v.speed.text)
    if not t.speed or t.speed%1~=0 or t.speed<0 or t.speed>120 or not t.brake and t.speed==0 then
      sync(v,'range'); return
    end
  else for i,l in ipairs(v.rules) do t[i]=l.selected_index end end
  local rebuild=n.inv and n.cfg.receiver~=t.receiver
  if not ui.update(n,t) then sync(v,'occupied'); return end
  if rebuild then ui.open(p,n,v.floating) else sync(v) end
  return true
end
return ui
