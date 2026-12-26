local resolve = require('mechanical-bucket-brigade.contact').resolve
local cfg = require('mechanical-bucket-brigade.settings')
local display = require('mechanical-bucket-brigade.display')
local ports = require('mechanical-bucket-brigade.ports')
local events = defines.events

local function allowed(p,key)
  return not p.permission_group or p.permission_group.allows_action(defines.input_action[key])
end
local function access(p,n)
  return n and storage.brigade.enabled and not n.buffer and ports.live(n) and p.force == n.entity.force
    and p.surface == n.entity.surface and p.controller_type ~= defines.controllers.spectator
    and allowed(p,'open_gui') and p.can_reach_entity(n.entity)
end
local function clear(index)
  local guides = storage.brigade.guides
  for _,o in pairs(guides[index] or {}) do if o.valid then o.destroy() end end
  guides[index] = nil
end
local function guide(p,n,settings)
  clear(p.index)
  local list = {}
  storage.brigade.guides[p.index] = list
  display.guide(n,settings,p,list)
end
local function close(index)
  clear(index)
  local views = storage.brigade.views
  local v = views[index]
  views[index] = nil
  if v and v.root.valid then v.root.destroy() end
end
local function selection(event)
  local p = game.get_player(event.player_index)
  if storage.brigade.views[p.index] then return end
  clear(p.index)
  local e = p.selected
  if not e or e.name ~= 'tg-brigade-arm' or e.force ~= p.force then return end
  local n = storage.brigade.nodes[e.unit_number]
  if n then guide(p,n,n.cfg) end
end
local function button(row,key,caption)
  return row.add{type='button',name=key,caption=caption or {'tg-brigade.'..key}}
end
local function grid(p,v)
  local root,n = v.root,v.n
  root.clear()
  guide(p,n,v.draft)
  for _,key in ipairs{'pick','drop'} do
    local row = root.add{type='flow'}
    local pos = v.draft[key] and cfg.tile(n,v.draft[key])
    local base = n.entity.position
    local value = pos and string.format('%+.1f, %+.1f',pos.x-base.x,pos.y-base.y) or {'tg-brigade.peer'}
    local b = button(row,key,{'tg-brigade.'..key,value})
    b.style.width = 219
    b.toggled = key == v.key
    button(row,'clear-'..key,{'tg-brigade.clear'}).enabled = pos ~= nil
  end
  root.add{type='label',caption={'tg-brigade.tiles'}}
  local map = root.add{type='table',column_count=12}
  map.style.horizontal_spacing=1;map.style.vertical_spacing=1
  for y=-5.5,5.5 do for x=-5.5,5.5 do
    local offset = cfg.offset(n,x,y)
    local label,tip = '',string.format('%+.1f, %+.1f',x,y)
    if offset then
      local e = resolve(n.entity,cfg.tile(n,offset),v.key=='pick')
      if e then label='•';tip={'',e.localised_name,'  ',tip} end
      for _,key in ipairs{'pick','drop'} do
        local t = v.draft[key]
        if t and t.f == offset.f and t.r == offset.r then label=key=='pick' and '○' or '□' end
      end
    elseif math.abs(x)<1 and math.abs(y)<1 then label='+' end
    local b = map.add{type='button',caption=label,enabled=offset~=nil,tooltip=tip,tags={x=x,y=y}}
    b.style.size=25;b.style.padding=0
  end end
end
local function filters(v)
  v.boxes={}
  v.root.add{type='label',caption={'tg-brigade.rules'}}
  for _,side in ipairs{'left','right'} do
    local row=v.root.add{type='flow'}
    row.add{type='label',caption={'tg-brigade.'..side}}.style.width=62
    local boxes={}
    v.boxes[side]=boxes
    for i=1,8 do
      local b=row.add{type='choose-elem-button',elem_type='signal'}
      local rule=v.draft[side] and v.draft[side][i]
      if rule and prototypes[rule.type][rule.name] then b.elem_value=rule end
      boxes[i]=b
    end
  end
end
local function show(p,v)
  if v.mode=='arm' then grid(p,v) else filters(v) end
  local row=v.root.add{type='flow'}
  button(row,'cancel');button(row,'apply')
  v.root.force_auto_center()
end
local function open(event)
  local p=game.get_player(event.player_index)
  if event.in_gui or p.opened or not p.is_cursor_empty() or not p.selected then return end
  local n=storage.brigade.nodes[p.selected.unit_number]
  if not access(p,n) or n.mode=='crane' then return end
  close(p.index)
  local root=p.gui.screen.add{type='frame',name='tg_brigade',caption=n.entity.localised_name,direction='vertical'}
  local v={root=root,n=n,mode=n.mode,original=n.cfg,dir=n.entity.direction,key='pick',draft=cfg.read(n.mode,n.cfg)}
  storage.brigade.views[p.index]=v
  show(p,v)
  p.opened=root
end
local function current(p,v)
  return access(p,v.n) and v.root.valid and p.opened==v.root and v.n.cfg==v.original
    and v.n.entity.direction==v.dir and v.mode==v.n.mode
end
local function click(event,apply)
  local v=storage.brigade.views[event.player_index]
  if not v then return end
  local p,e=game.get_player(event.player_index),event.element
  if not current(p,v) or not allowed(p,'gui_click') then return close(p.index) end
  if not e.valid or e.type~='button' or not e.enabled or not e.parent or e.parent.parent~=v.root then return end
  local key=e.name
  if key=='cancel' then return close(p.index) end
  if key=='apply' then
    if not allowed(p,'paste_entity_settings') then return close(p.index) end
    for side,boxes in pairs(v.boxes or {}) do
      local list={}
      for _,box in ipairs(boxes) do
        local value=box.elem_value
        if value then
          if value.type and value.type~='item' and value.type~='fluid' then return p.print({'tg-brigade.invalid'}) end
          list[#list+1]={type=value.type or 'item',name=value.name}
        end
      end
      v.draft[side]=list
    end
    apply(v.n,v.draft)
    return close(p.index)
  end
  if v.mode~='arm' then return end
  if key=='pick' or key=='drop' then v.key=key
  elseif key=='clear-pick' then v.draft.pick=nil
  elseif key=='clear-drop' then v.draft.drop=nil
  elseif e.tags.x then
    v.draft[v.key]=cfg.offset(v.n,e.tags.x,e.tags.y)
    v.key=v.key=='pick' and 'drop' or 'pick'
  else return end
  show(p,v)
end
local function also(event,fn)
  local previous=script.get_event_handler(event)
  script.on_event(event,function(data)
    if previous then previous(data) end
    fn(data)
  end)
end
return function(apply)
  script.on_event('tg-open-brigade',open)
  also(events.on_selected_entity_changed,selection)
  also(events.on_gui_click,function(event) click(event,apply) end)
  also(events.on_player_changed_position,function(event)
    local v=storage.brigade.views[event.player_index]
    if v and not current(game.get_player(event.player_index),v) then close(event.player_index) end
  end)
  for _,ev in ipairs{events.on_gui_closed,events.on_player_changed_surface,events.on_player_changed_force,
      events.on_player_left_game,events.on_player_removed,events.on_player_died} do
    also(ev,function(event) close(event.player_index) end)
  end
end
