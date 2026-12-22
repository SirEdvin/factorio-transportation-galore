local ui={}
local gates={'G','H','J','K','M','N','Q','R','T','U','V','W','X','Y','Z'}
local function text(k,...) return {'tg-q.'..k,...} end
local function valid_number(x,max)
  return type(x)=='number' and x>=0 and x<=max and x%1==0
end
local function gate_index(value)
  for i,key in ipairs(gates) do if key==value then return i+1 end end
end
function ui.unlocked(force)
  local tech=force.technologies['tg-quantum-planetary']
  return tech and tech.researched
end
function ui.settings(t)
  if type(t)~='table' or not valid_number(t.frequency,9999) or not valid_number(t.mass or 0,1000)
    or t.item and (type(t.item)~='string' or not prototypes.item[t.item] or not valid_number(t.count,2147483647) or t.count==0)
    or t.gate and not gate_index(t.gate) then return end
  if t.planetary~=nil and type(t.planetary)~='boolean' then return end
  return {frequency=t.frequency,planetary=t.planetary or nil,mass=t.mass or 0,item=t.item or nil,count=t.item and t.count or 1,
    gate=t.gate or nil,remote=t.remote==true,contents=t.contents==true,flip=t.flip==true}
end
local function allowed(p,n)
  return storage.quantum.enabled and n.entity.valid and p.force==n.entity.force and p.surface==n.entity.surface
    and p.controller_type~=defines.controllers.spectator and p.opened==n.entity
    and (p.controller_type==defines.controllers.remote or p.can_reach_entity(n.entity))
    and (not p.permission_group or p.permission_group.allows_action(defines.input_action.paste_entity_settings))
end
function ui.close(index)
  local views=storage.quantum.views
  local v=views[index]
  if v and v.root.valid then v.root.destroy() end
  views[index]=nil
end
local function kg(mass) return string.format('%.3f',mass/1000) end
local function mj(value) return string.format('%.3f',value/1000000) end
local function refresh(v)
  local n=v.n
  local c=n.cfg
  local report={'',text(n.status or 'waiting')}
  local function line(s) report[#report+1]='\n'; report[#report+1]=s end
  if n.group then
    local sites={}
    for id,other in pairs(n.group.members) do
      local e=other.entity
      if id~=n.id and e.valid and e.force==n.entity.force and (c.planetary or e.surface==n.entity.surface) then
        local prefix=c.planetary and (e.surface.name..' ') or ''
        sites[#sites+1]=prefix..string.format('(%g, %g)',e.position.x,e.position.y)
      end
    end
    if #sites>0 then line(text('sites',table.concat(sites,', '))) end
  end
  if n.mass and n.bank and n.bank.valid then
    if c.item then line(text('check-item','[item='..c.item..']',n.count,c.count)) end
    line(text('check-mass',kg(n.mass),c.mass))
    if c.gate then line(text('check-wire',c.gate,n.signal)) end
    if n.ratio then line(text('ratio',string.format('%.2f',math.floor(n.ratio*10000)/100))) end
    line(text('power',mj(n.bank.energy),mj(n.credit),n.bill and mj(n.bill) or '—',n.percent))
  end
  v.info.caption=report
end
function ui.refresh()
  for index,v in pairs(storage.quantum.views) do
    if v.root.valid and v.cfg==v.n.cfg and allowed(game.get_player(index),v.n) then refresh(v)
    else ui.close(index) end
  end
end
function ui.open(p,n)
  ui.close(p.index)
  if not n or not allowed(p,n) then return end
  local c=n.cfg
  local root=p.gui.relative.add{type='frame',caption=text('title'),direction='vertical',
    anchor={gui=defines.relative_gui_type.container_gui,position=defines.relative_gui_position.right,name=n.entity.name}}
  local v={root=root,n=n,cfg=c}
  storage.quantum.views[p.index]=v
  local grid=root.add{type='table',column_count=2}
  local function label(k) grid.add{type='label',caption=text(k)} end
  local function number(parent,value)
    local field=parent.add{type='textfield',numeric=true,allow_negative=false,allow_decimal=false,text=tostring(value)}
    field.style.width=100
    return field
  end
  label('frequency'); v.frequency=number(grid,string.format('%04d',c.frequency))
  label('quantity')
  local row=grid.add{type='flow'}
  v.item=row.add{type='choose-elem-button',elem_type='item'}
  if c.item then v.item.elem_value=c.item end
  v.count=number(row,c.count)
  label('minimum'); v.mass=number(grid,c.mass)
  local options={text('none')}
  for _,key in ipairs(gates) do options[#options+1]=key..' > 0' end
  label('wire'); v.gate=grid.add{type='drop-down',items=options,selected_index=gate_index(c.gate) or 1}
  if c.planetary or ui.unlocked(n.entity.force) then
    v.planetary=root.add{type='checkbox',caption=text('planetary'),state=c.planetary or false}
  end
  for _,key in ipairs{'contents','remote','flip'} do
    v[key]=root.add{type='checkbox',caption=text(key),state=c[key]}
  end
  v.apply=root.add{type='button',caption=text('apply')}
  v.info=root.add{type='label',caption=''}
  v.info.style.single_line=false
  v.info.style.maximal_width=355
  refresh(v)
end
function ui.apply(event,update)
  local v=storage.quantum.views[event.player_index]
  if not v or not v.root.valid or event.element~=v.apply then return end
  local p=game.get_player(event.player_index)
  if not allowed(p,v.n) or v.cfg~=v.n.cfg then ui.close(p.index); return end
  local planetary=v.planetary and v.planetary.state
  if planetary and not ui.unlocked(p.force) then p.print(text('locked')); return end
  local cfg=ui.settings{frequency=tonumber(v.frequency.text),planetary=planetary,mass=tonumber(v.mass.text) or -1,
    item=v.item.elem_value,count=tonumber(v.count.text),gate=gates[v.gate.selected_index-1],
    contents=v.contents.state,remote=v.remote.state,flip=v.flip.state}
  if not cfg then p.print(text('invalid')); return end
  update(v.n,cfg)
  ui.open(p,v.n)
end
return ui
