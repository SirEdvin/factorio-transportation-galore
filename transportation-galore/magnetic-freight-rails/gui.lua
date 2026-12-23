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
function ui.clear_marks(n)
  if n.mark and n.mark.valid then n.mark.destroy() end
  if n.shoes and n.shoes.valid then n.shoes.destroy() end
  n.mark,n.shoes=nil,nil
end
local arrows={'↑','↗','→','↘','↓','↙','←','↖'}
function ui.mark(n)
  ui.clear_marks(n)
  if not storage.mag.enabled or not n.entity.valid then return end
  local c=n.cfg
  local label=arrows[n.ports[2].h+1]
  if n.inv then label=letters[c.address]..(c.receiver and ' ↓' or ' → '..letters[c.target])
  elseif n.role=='coil' then
    if c.brake then
      n.shoes=rendering.draw_sprite{sprite='tg-mag-shoes',target=n.entity,surface=n.surface,
        orientation=n.dir/16,render_layer='higher-object-above'}
    end
    label=label..(c.brake and '−' or '+')..c.speed
  elseif n.role=='branch' or n.role=='crossing' then label=label..arrows[n.ports[3].h+1] end
  local y=n.inv and .85 or c and -.97 or -.29
  n.mark=rendering.draw_text{text=label,surface=n.surface,target={entity=n.entity,offset={0,y}},
    only_in_alt_mode=true,alignment='center',color={1,.95,.77},scale=c and 1 or .82,scale_with_zoom=true}
end
local function erase(v)
  for _,o in pairs(v.overlay) do if o.valid then o.destroy() end end
  v.overlay={}
end
function ui.close(index)
  local v=storage.mag.views[index]
  if not v then return end
  storage.mag.views[index]=nil
  erase(v)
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
  erase(v)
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
  local function marker(e,caption,bad)
    table.insert(v.overlay,rendering.draw_text{surface=n.surface,players={v.index},target={entity=e,offset={0,-.52}},
      alignment='center',text=caption,color=bad and {1,.42,.3} or {.48,1,1},scale=.85,scale_with_zoom=true})
  end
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
    if reason then
      local distance=(s.start+(node.role=='coil' and s.len or 0))/1000
      marker(node.entity,text(reason),reason~='caught' and reason~='safe')
      report(v,'prediction',mass/1000,distance,text(reason),speed,stop)
      return
    end
    if s.limit or s.gate or node.role=='coil' or i%6==0 then
      marker(node.entity,text('speed',speed,s.limit or 120,stop))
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
  if not allowed(p,'open_gui') or n and (not n.cfg or not access(p,n)) then return end
  ui.close(p.index)
  if floating then p.opened=nil end
  local parent=floating and p.gui.screen or p.gui.relative
  local args={type='frame',name='tg_mag',caption=n and n.entity.localised_name or text('recover'),direction='vertical'}
  if not floating then args.anchor={gui=defines.relative_gui_type.container_gui,position=defines.relative_gui_position.right,name=n.entity.name} end
  local r=parent.add(args)
  local v={index=p.index,root=r,node=n,original=n and n.cfg,rev=n and n.rev,overlay={}}
  storage.mag.views[p.index]=v
  if not n then recovery(v,p)
  elseif n.inv then
    local line=row(r)
    v.mode=list(line,{text('loader'),text('receiver')},n.cfg.receiver and 2 or 1)
    label(line,text('address')); v.address=list(line,letters,n.cfg.address)
    label(line,text('target')); v.target=list(line,letters,n.cfg.target)
    v.apply=button(r,'apply')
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
  elseif n.role=='coil' then
    local line=row(r)
    v.mode=list(line,{text('boost'),text('brake')},n.cfg.brake and 2 or 1)
    v.speed=number(line,n.cfg.speed); label(line,text('range'))
    v.apply=button(r,'apply')
  else
    local grid=r.add{type='table',column_count=4}
    v.rules={}
    for i,c in ipairs(letters) do
      label(grid,c); v.rules[i]=list(grid,{text('unset'),text('ahead'),text('right')},n.cfg[i])
    end
    v.apply=button(r,'apply')
  end
  local line=row(r)
  if n then v.rescue=button(line,'recover') end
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
function ui.click(event)
  local v=storage.mag.views[event.player_index]
  local el=event.element
  if not v or not v.root.valid or not el.valid then return end
  local p=game.get_player(v.index)
  local n=v.node
  if el==v.close then ui.close(p.index); return end
  if not n then
    for id,row in pairs(v.claims) do
      if el==row.button and row.group[id]==row.owner and allowed(p,'inventory_transfer') then
        local b=row.owner
        if b.transfer or b.berth~=row.berth then return end
        local inv=C.destination(p,b)
        if not inv then p.print(text('local')); return end
        if row.group~=storage.mag.wrecks then
          if not b.park and not b.berth then return end
          T.retire(b,'salvage')
        end
        C.claim(p,storage.mag.wrecks[id],inv); ui.close(p.index); return
      end
    end
    return
  end
  if not access(p,n) or v.rev~=n.rev or v.original~=n.cfg then ui.close(p.index); return end
  if el==v.rescue then ui.open(p,nil,true); return end
  if el==v.out or el==v.back then preview(v,el==v.back); return end
  if el~=v.apply or not allowed(p,'paste_entity_settings') then return end
  local t={}
  if n.inv then t.receiver,t.address,t.target=v.mode.selected_index==2,v.address.selected_index,v.target.selected_index
  elseif v.speed then
    t.brake,t.speed=v.mode.selected_index==2,tonumber(v.speed.text)
    if not t.speed or t.speed>120 or not t.brake and t.speed==0 then p.print(text('range')); return end
  else for i,l in ipairs(v.rules) do t[i]=l.selected_index end end
  if not ui.update(n,t) then p.print(text('occupied')); return end
  ui.close(p.index)
end
return ui
