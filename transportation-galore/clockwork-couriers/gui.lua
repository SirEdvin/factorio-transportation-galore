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

local function junction(v,c,wired)
  v.sort=check(v.root,'sort',c.sort)
  v.exits={}
  if wired then label(v.root,'condition') end
  for i,exit in ipairs(c.exits) do
    local line=row(v.root)
    label(line,cfg.directions[cfg.direction(v.node.entity,i)+1]).style.width=55
    local r={rule=list(line,cfg.rules,exit.rule),filter=filter(line,exit.filter)}
    if wired then
      r.gated=check(line,'gate-label',exit.gate~=nil)
      r.signal=signal(line,exit.gate or 'A')
      r.positive=check(line,'positive',exit.positive)
    end
    v.exits[i]=r
  end
end

local function station(v,c,wired)
  local n,frame=v.node,v.root
  local line=row(frame)
  label(line,'departure')
  v.heading=list(line,cfg.directions,cfg.directions[v.dir/4+1])
  v.pass=check(frame,'pass',c.pass)
  if n.winder then
    v.mode=list(frame,wired and cfg.modes or {'wind','deploy','collect'},c.mode)
    if wired then label(frame,'commands') end
    v.energy=frame.add{type='label',caption=text('energy',n.kj,2*n.spring/1000)}
  else
    line=row(frame)
    label(line,'filter')
    v.filter=filter(line,c.filter)
    line=row(frame)
    label(line,n.role=='loader' and 'minimum' or 'target')
    v.limit=line.add{type='textfield',numeric=true,allow_negative=false,allow_decimal=false,text=c.full and '' or tostring(c.limit)}
    v.limit.style.width=100
  end
  if not wired then return end
  v.outputs,v.signals={},{}
  line=row(frame)
  for _,key in ipairs{'contents','cargo','fleet'} do v.outputs[key]=check(line,key,c[key]) end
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

function ui.open(p,n,floating)
  if not n or not n.cfg or n.role=='arrow' or not storage.couriers.enabled or not ui.allowed(p,n.entity,'open_gui') then return end
  ui.close(p)
  local e=n.entity
  if floating then p.opened=nil end
  local parent=floating and p.gui.screen or p.gui.relative
  local args={type='frame',name='tg_beetle',direction='vertical',caption=e.localised_name}
  if not floating then args.anchor={gui=defines.relative_gui_type.container_gui,
    position=defines.relative_gui_position.right,name=e.name} end
  local v={node=n,root=parent.add(args),dir=e.direction,mirror=e.mirroring,original=n.cfg}
  storage.couriers.views[p.index]=v
  if n.role=='junction' then junction(v,n.cfg,cfg.wired(n)) else station(v,n.cfg,cfg.wired(n)) end
  local line=row(v.root)
  v.apply=line.add{type='button',caption=text('apply'),style='confirm_button'}
  v.close=line.add{type='button',caption={'gui.cancel'}}
  if floating then v.root.auto_center=true; p.opened=v.root end
end
function ui.click(event)
  local v=storage.couriers.views[event.player_index]
  if not v or not v.root.valid or not event.element.valid then return end
  local p=game.get_player(event.player_index)
  if event.element==v.close then ui.close(p); return end
  if event.element~=v.apply then return end
  local n=v.node
  if not storage.couriers.enabled or not ui.allowed(p,n.entity,'paste_entity_settings') or
    v.original~=n.cfg or v.dir~=n.entity.direction or v.mirror~=n.entity.mirroring then
    ui.close(p); p.print(text('stale')); return
  end
  local c=cfg.read(n,n.cfg)
  if v.exits then
    c.sort=v.sort.state
    for i,r in ipairs(v.exits) do
      local e=c.exits[i]
      e.rule,e.filter=cfg.rules[r.rule.selected_index],read_filter(r.filter)
      if r.gated and cfg.wired(n) then
        e.gate=r.gated.state and letters[r.signal.selected_index] or nil
        e.positive=r.positive.state
      end
    end
  else
    c.pass=v.pass.state
    if v.mode then c.mode=cfg.modes[v.mode.selected_index]
    else
      c.filter,c.limit=read_filter(v.filter),tonumber(v.limit.text)
      if n.role=='loader' then c.full=v.limit.text=='' end
    end
    if v.outputs and cfg.wired(n) then
      for k,elem in pairs(v.outputs) do c[k]=elem.state end
      for k,elem in pairs(v.signals) do c.signals[k]=letters[elem.selected_index] end
    end
    n.entity.direction=(v.heading.selected_index-1)*4
  end
  n.cfg=cfg.read(n,c)
  display.station(n)
  net.update(n)
  ui.close(p)
  return n
end
return ui
