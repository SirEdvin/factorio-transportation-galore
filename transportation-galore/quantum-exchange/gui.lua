local window=require('machine-window')
local picker=require('value-picker')
local io=require('quantum-exchange.io')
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
local function permitted(p,action)
  return not p.permission_group or p.permission_group.allows_action(defines.input_action[action])
end
local function allowed(p,n)
  return storage.quantum.enabled and n.entity.valid and not n.entity.to_be_deconstructed()
    and p.force==n.entity.force and p.surface==n.entity.surface
    and p.controller_type~=defines.controllers.spectator and permitted(p,'open_gui')
    and (p.controller_type==defines.controllers.remote or p.can_reach_entity(n.entity))
end
function ui.close(index)
  local views=storage.quantum.views
  local v=views[index]
  views[index]=nil
  if v then picker.dismiss(v) end
  if v and v.root.valid then
    local p=game.get_player(index)
    if p and p.opened==v.root then p.opened=nil end
    if v.root.valid then v.root.destroy() end
  end
end
local function kg(mass) return string.format('%.3f',mass/1000) end
local function mj(value) return string.format('%.3f',value/1000000) end
local function remaining(n)
  local seconds=math.ceil((n.recharge-game.tick)/60)
  return string.format('%d:%02d',math.floor(seconds/60),seconds%60)
end
local function refresh(v)
  local n=v.n
  local c=n.cfg
  local wired=io.wired(n)
  if v.circuit.visible~=wired then
    v.circuit.visible=wired
    -- Auto-centering may place a wide window beside the character and clip Output.
    local p=game.get_player(v.root.player_index)
    if wired and p.display_resolution.width/p.display_scale<1620 then
      v.root.auto_center=false
      local width=(v.player and 1124 or 686)*p.display_scale
      v.root.location={math.max(0,math.floor((p.display_resolution.width-width)/2)),math.floor(40*p.display_scale)}
    else
      v.root.auto_center=true;v.root.force_auto_center()
    end
  end
  v.planetary.visible=c.planetary or ui.unlocked(n.entity.force) or false
  v.contents.caption=text(c.flip and 'contents-green' or 'contents')
  v.remote.caption=text(c.flip and 'remote-red' or 'remote')
  v.notice.visible=v.notice.caption~=''
  v.status.caption=text(n.status or 'waiting')
  local report={''}
  local function line(s)
    if #report>1 then report[#report+1]='\n' end
    report[#report+1]=s
  end
  if n.group then
    local sites={}
    local peer
    for id,other in pairs(n.group.members) do
      local e=other.entity
      if id~=n.id and e.valid and e.force==n.entity.force and (c.planetary or e.surface==n.entity.surface) then
        if n.group.size==2 and e.surface.planet~=n.entity.surface.planet and not e.to_be_deconstructed()
          and not n.entity.to_be_deconstructed() then peer=other end
        local prefix=c.planetary and (e.surface.name..' ') or ''
        sites[#sites+1]=prefix..string.format('(%g, %g)',e.position.x,e.position.y)
      end
    end
    if #sites>0 then line(text('sites',table.concat(sites,', '))) end
    if c.planetary then
      local here,there=n.recharge or 0,peer and peer.recharge or 0
      if here==there and here>game.tick then line(text('both-wait',remaining(n)))
      else
        if here>game.tick then line(text(here>there and 'own-limit' or 'own-wait',remaining(n))) end
        if there>game.tick then line(text(there>here and 'peer-limit' or 'peer-wait',remaining(peer))) end
      end
    end
  end
  v.power.visible=n.mass~=nil and n.bank~=nil and n.bank.valid
  if v.power.visible then
    if c.item then line(text('check-item','[item='..c.item..']',n.count,c.count)) end
    line(text('check-mass',kg(n.mass)))
    if c.gate and v.circuit.visible then line(text('check-wire',c.gate,n.signal)) end
    if n.ratio then line(text('ratio',string.format('%.2f',math.floor(n.ratio*10000)/100))) end
    v.power.bank.caption=text('bank',mj(n.bank.energy))
    v.power.credit.caption=text('credit',mj(n.credit))
    v.power.cost.caption=n.bill and text('cost',mj(n.bill)) or text('no-cost')
    v.power.funded.caption=text('funded',n.percent)
  end
  v.info.caption=report
end
local function thresholds(v)
  local c=v.cfg
  picker.show(v.mass,c.mass)
  v.mass.tooltip=text('mass-tip',c.mass)
  v.item.elem_value=c.item
  picker.show(v.count,c.item and c.count or nil)
  v.count.enabled=c.item~=nil
  if not c.item then v.count.tooltip=text('choose-item') end
end
local function sync(v)
  picker.dismiss(v)
  local c=v.n.cfg
  v.cfg,v.editing=c,nil
  v.frequency.text=string.format('%04d',c.frequency)
  thresholds(v)
  v.planetary.state=c.planetary or false
  v.gate.selected_index=gate_index(c.gate) or 1
  for _,k in ipairs{'contents','remote','flip'} do v[k].state=c[k] end
  refresh(v)
end
local function current(p,v)
  if not v.root.valid or p.opened~=v.root or not allowed(p,v.n) then ui.close(p.index);return false end
  if v.cfg~=v.n.cfg then sync(v);v.notice.caption=text('changed');v.notice.visible=true;return false end
  return true
end
function ui.refresh()
  for index,v in pairs(storage.quantum.views) do
    local p=game.get_player(index)
    if v.resume then
      v.resume=nil
      if v.root.valid and allowed(p,v.n) and p.opened_gui_type==defines.gui_type.none then p.opened=v.root end
    end
    if current(p,v) then refresh(v) end
  end
end
-- The chest GUI's native broadcast would mix the two channels. Bind the real
-- inventories instead; Factorio still performs all mouse and modifier actions.
local function inventory(parent,inv,columns)
  local field=parent.add{type='inventory',slots_per_row=columns,handle_cursor_split=false,handle_cursor_transfer=false}
  field.inventory=inv
  return field
end
function ui.open(p,n)
  ui.close(p.index)
  if not n or not allowed(p,n) or p.opened~=n.entity then return end
  p.opened=nil
  local c=n.cfg
  local frame=p.gui.screen.add{type='frame',name='tg_quantum',style='invisible_frame',direction='horizontal'}
  frame.style.vertical_align='top'
  local v={root=frame,n=n,cfg=c}
  local main=frame.add{type='frame',direction='vertical'}
  v.close=window.title(main,frame,n.entity.localised_name)
  local panels=main.add{type='flow'};panels.style.horizontal_spacing=12
  local player=p.get_main_inventory()
  if player and p.controller_type~=defines.controllers.remote then
    local bag=panels.add{type='frame',direction='vertical',style='inside_shallow_frame'}
    bag.style.padding=12;bag.style.vertically_stretchable=true
    bag.add{type='label',caption={'gui.character'}}
    local scroll=bag.add{type='scroll-pane'};scroll.style.maximal_height=410
    v.player=inventory(scroll,player,10)
  end
  local body=window.body(panels,366);body.style.padding=0
  local stock=window.group(body,'cargo')
  v.status=stock.add{type='label',name='state_label'};v.status.style.font='default-bold'
  v.stock=inventory(stock,n.inv,8)
  v.stock.enabled=v.player~=nil
  local function line(parent,key)
    local row=parent.add{type='flow'};row.style.vertical_align='center'
    row.add{type='label',caption=text(key)}
    row.add{type='empty-widget'}.style.horizontally_stretchable=true
    return row
  end
  local row=line(stock,'frequency')
  v.frequency=row.add{type='textfield',name='frequency',numeric=true,allow_negative=false,allow_decimal=false,tooltip=text('frequency-tip')}
  v.frequency.style.width=84;v.frequency.style.horizontal_align='right'
  v.planetary=stock.add{type='checkbox',caption=text('planetary'),state=false}
  window.header(body,text('requirements'),true)
  local limits=window.group(body,'limits')
  row=line(limits,'quantity')
  v.item=row.add{type='choose-elem-button',name='sample',elem_type='item',tooltip=text('any-quality')}
  v.count=picker.slot(row,'count')
  row=line(limits,'minimum');v.mass=picker.slot(row,'mass')
  v.notice=limits.add{type='label',caption=''}
  v.notice.style.single_line=false;v.notice.style.maximal_width=334;v.notice.style.font_color={1,.72,.28}
  window.header(body,text('exchange'),true)
  local details=body.add{type='scroll-pane',horizontal_scroll_policy='never'}
  details.style.horizontally_stretchable=true;details.style.maximal_height=176
  local data=window.group(details,'readings')
  data.style.vertical_spacing=0
  v.info=data.add{type='label',name='report',caption=''}
  v.info.style.single_line=false;v.info.style.maximal_width=314
  v.power=data.add{type='table',column_count=2}
  v.power.style.horizontal_spacing=16;v.power.style.vertical_spacing=0
  for _,key in ipairs{'bank','credit','cost','funded'} do
    v.power.add{type='label',name=key}
  end
  local circuit,pane=window.circuit(frame,274);v.circuit=circuit;circuit.visible=false
  window.header(pane,{'gui-arithmetic.input'})
  row=line(window.group(pane,'input'),'wire')
  local options={text('none')}
  for _,key in ipairs(gates) do options[#options+1]=key..' > 0' end
  v.gate=row.add{type='drop-down',items=options};v.gate.style.width=96
  window.header(pane,{'gui-arithmetic.output'},true)
  local output=window.group(pane,'output')
  for _,key in ipairs{'contents','remote','flip'} do
    v[key]=output.add{type='checkbox',caption=text(key),state=c[key]}
  end
  storage.quantum.views[p.index]=v
  frame.auto_center=true
  sync(v)
  p.opened=frame
end
local actions=defines.inventory_actions
local function transfer(p,v,event)
  local a,field=event.action,event.element
  if not v.player or field~=v.player and field~=v.stock or not permitted(p,'gui_inventory_action') then return end
  if not v.player.inventory or v.player.inventory~=p.get_main_inventory() or not p.can_reach_entity(v.n.entity)
    or p.controller_type==defines.controllers.remote then ui.close(p.index);return end
  local inv=field.inventory
  if a==actions.cursor_transfer and permitted(p,'cursor_transfer') then p.cursor_transfer(inv,event.slot)
  elseif a==actions.cursor_split and permitted(p,'cursor_split') then p.cursor_split(inv,event.slot)
  elseif a==actions.stack_transfer or a==actions.stack_split or a==actions.inventory_transfer or a==actions.inventory_split then
    local name=a==actions.stack_transfer and 'stack_transfer' or a==actions.stack_split and 'stack_split'
      or a==actions.inventory_transfer and 'inventory_transfer' or 'inventory_split'
    if permitted(p,name) then
      p.stack_transfers{source_inventory=inv,index=event.slot,target=field==v.stock and p or v.n.inv,transfer_type=a}
    end
  end
end
local function commit(p,v,key,update,value)
  local field=v[key]
  local cfg=ui.settings(v.cfg)
  if key=='mass' or key=='count' then cfg[key]=value
  elseif key=='frequency' then
    cfg[key]=tonumber(field.text) or -1
    if #field.text>4 then cfg.frequency=-1 end
  elseif key=='item' then cfg.item=field.elem_value
  elseif key=='planetary' then cfg.planetary=field.state
  elseif io.wired(v.n) then
    if key=='gate' then cfg.gate=gates[field.selected_index-1] else cfg[key]=field.state end
  else sync(v);return end
  cfg=ui.settings(cfg)
  if not cfg or cfg.planetary and not ui.unlocked(p.force) then
    sync(v);v.notice.caption=text(cfg and 'locked' or 'invalid');return
  end
  if cfg[key]~=v.cfg[key] or v.n.block=='locked' then update(v.n,cfg) end
  v.cfg=v.n.cfg
  v.notice.caption=''
  if key=='item' or key=='mass' or key=='count' then thresholds(v) end
  if key=='frequency' then field.text=string.format('%04d',cfg.frequency) end
  refresh(v)
end
local ev=defines.events
function ui.closed(event)
  local v=storage.quantum.views[event.player_index]
  if v and v.picker and event.name==ev.on_gui_closed then
    picker.dismiss(v);v.resume=true
  else ui.close(event.player_index) end
end
function ui.edit(event,update)
  local i,e=event.player_index,event.element
  local v=storage.quantum.views[i]
  if not v or v.resume or not e or not e.valid then return end
  local p=game.get_player(i)
  if not current(p,v) then return end
  if v.picker then
    local d=v.picker
    if not permitted(p,'paste_entity_settings') then picker.dismiss(v);v.notice.caption=text('denied');return end
    local value=picker.edit(d,event)
    if value==nil then return end
    picker.dismiss(v)
    if value~=false and d.owner.valid then commit(p,v,d.owner.name,update,value) end
    return
  end
  local parent=e
  while parent and parent~=v.root do parent=parent.parent end
  if not parent then return end
  if e==v.close then ui.close(i);return end
  if not permitted(p,'paste_entity_settings') then
    if event.name~=ev.on_gui_inventory_action then sync(v);v.notice.caption=text('denied');return end
    v.editing=nil
  end
  if event.name==ev.on_gui_text_changed then
    v.editing=e==v.frequency and 'frequency' or nil
    v.notice.caption=text('pending');return
  end
  if not v.editing and event.name==ev.on_gui_confirmed and e==v.frequency and v.n.block=='locked' then
    commit(p,v,'frequency',update);return
  end
  if v.editing and (e~=v[v.editing] or event.name==ev.on_gui_confirmed) then
    local key=v.editing;v.editing=nil;commit(p,v,key,update)
  end
  if event.name==ev.on_gui_click and (e==v.mass or e==v.count and v.cfg.item) then
    local mass=e==v.mass
    v.picker=picker.open(p,e,v.cfg[e.name],'constant-only',{title=text(mass and 'set-mass' or 'set-count'),
      min=mass and 0 or 1,max=mass and 1000 or 2147483647})
    v.root.enabled=false
  elseif event.name==ev.on_gui_inventory_action then transfer(p,v,event)
  elseif event.name~=ev.on_gui_click then
    for _,k in ipairs{'item','planetary','gate','contents','remote','flip'} do
      if e==v[k] then commit(p,v,k,update);return end
    end
  end
end
return ui
