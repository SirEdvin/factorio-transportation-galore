local net = require('railway-postal-service.network')
local cargo = require('railway-postal-service.cargo')
local track = require('railway-postal-service.track')
local ui = {}
local ev = defines.events
local function text(key,...) return {'tg-postal.'..key,...} end
local function row(parent) return parent.add{type='flow',direction='horizontal'} end
local function label(parent, caption) return parent.add{type='label',caption=caption} end
local function button(parent, key, i)
  return parent.add{type='button',caption=text(key),tags={action=key,index=i}}
end
local function allowed(player, action)
  return player.controller_type~=defines.controllers.spectator and
    (not player.permission_group or player.permission_group.allows_action(defines.input_action[action]))
end
ui.allowed = allowed

function ui.close(player)
  local views = storage.postal.views
  local v = views[player.index]
  views[player.index] = nil
  if v and v.root.valid then v.root.destroy() end
end

local function choices(parent, list, selected, title)
  local names = {text('none')}
  for _, item in ipairs(list) do names[#names+1] = item.name end
  local line = row(parent)
  label(line,text(title))
  return line.add{type='drop-down',items=names,selected_index=selected and selected.id+1 or 1}
end

local function panel(player,n)
  ui.close(player)
  local e, scope = n.entity, n.scope
  if not e.valid or e.force~=player.force then return end
  local companion = e.type=='fluid-wagon'
  local spec = {type='frame',name='tg_postal',direction='vertical',caption=text('title')}
  if not companion then
    local gui = e.type=='locomotive' and defines.relative_gui_type.train_gui or defines.relative_gui_type.container_gui
    spec.anchor = {gui=gui,position=defines.relative_gui_position.right,name=e.name}
  end
  local frame = (companion and player.gui.screen or player.gui.relative).add(spec)
  local v = {root=frame,node=n,scope=scope,force=player.force.index,revision=n.revision,
    opened=companion and frame or e}
  storage.postal.views[player.index] = v
  if not storage.postal.enabled then label(frame,text('off')) end
  if n.rack then
    v.route = choices(frame,scope.routes,n.route,'route')
    for side=1,3,2 do
      if n.sides[side] then
        local header = row(frame)
        label(header,text(side==1 and 'right' or 'left'))
        if script.feature_flags.quality then label(header,prototypes.quality[n.sides[side]].localised_name) end
        button(header,'remove',side)
        for i=side,side+1 do
          local line = row(frame)
          local slot, addr = n.slots[i], n.mail[i]
          if addr and slot.valid_for_read then
            local name = slot.prototype.localised_name
            local icon = line.add{type='sprite-button',sprite='item/'..slot.name,number=slot.count,enabled=false,
              tooltip=script.feature_flags.quality and {'',name,' · ',slot.quality.localised_name} or name}
            icon.style.size = 36
            local problem = net.problem(n,addr)
            label(line,problem and text(problem,addr.name) or addr.name)
            -- Native spoilage can change a slot before our next reconciliation tick.
            local take = button(line,'take',i)
            take.tags = {action='take',index=i,item=slot.name,count=slot.count,quality=slot.quality.name}
          else label(line,text('empty',i-side+1)) end
        end
      end
    end
    label(frame,text('empty-slot'))
  else
    v.mode = frame.add{type='switch',left_label_caption=text('send'),right_label_caption=text('receive'),
      switch_state=n.mode=='send' and 'left' or 'right'}
    v.address = choices(frame,scope.addresses,n.address,'address')
    local line = row(frame)
    label(line,text('filter'))
    v.filter = line.add{type='choose-elem-button',elem_type='item',item=n.filter}
    v.green = frame.add{type='checkbox',caption=text('green'),state=n.green or false}
    label(frame,text('red'))
    if prototypes.entity['elevated-straight-rail'] then
      v.high = frame.add{type='checkbox',caption=text('high'),state=n.high}
    end
  end
  local line = row(frame)
  button(line,'apply').enabled = storage.postal.enabled
  button(line,'refresh')
  button(line,'manage')
  if companion then
    button(line,'close')
    player.opened = frame
    frame.force_auto_center()
  end
end

local function manager(player, surface, route)
  ui.close(player)
  player.opened = nil
  local frame = player.gui.screen.add{type='frame',name='tg_postal_manager',caption=text('title'),direction='vertical'}
  local scope = net.scope(player.force,surface)
  local v = {root=frame,scope=scope,force=player.force.index,surfaces={},editing=route,names={},members={}}
  storage.postal.views[player.index] = v
  local line = row(frame)
  local names, selected = {},1
  for _, s in pairs(game.surfaces) do
    names[#names+1],v.surfaces[#names+1] = s.name,s
    if s==surface then selected=#names end
  end
  v.surface = line.add{type='drop-down',items=names,selected_index=selected}
  button(line,'refresh'); button(line,'close')
  if prototypes.entity['elevated-straight-rail'] then
    v.high = frame.add{type='checkbox',caption=text('next-high'),state=storage.postal.elevated[player.index] or false}
  end
  local add = row(frame)
  v.new = add.add{type='textfield',text=''}
  button(add,'new-address'); button(add,'new-route')
  local scroll = frame.add{type='scroll-pane',direction='vertical'}
  scroll.style.maximal_height = 375
  scroll.style.minimal_width = 530
  for _, kind in ipairs{'routes','addresses'} do
    label(scroll,text(kind)).style = 'heading_2_label'
    v.names[kind] = {}
    for id, item in ipairs(scope[kind]) do
      local r = row(scroll)
      v.names[kind][id] = r.add{type='textfield',text=item.name}
      button(r,'rename',id).tags = {action='rename',index=id,kind=kind}
      label(r,text(kind..'-count',item.count))
      if kind=='routes' then button(r,'edit',id)
      elseif route then
        v.members[id] = r.add{type='checkbox',caption=text('covered'),state=route.members[id] or false}
      end
    end
  end
  if route then
    local save = row(frame)
    label(save,text('editing',route.name))
    button(save,'save')
  end
  player.opened = frame
  frame.force_auto_center()
end

local function valid_view(event)
  local player, el = game.get_player(event.player_index), event.element
  local v = storage.postal.views[event.player_index]
  if not v or not el or not el.valid or not v.root.valid or v.force~=player.force.index
    or v.scope.force~=player.force or not v.scope.surface.valid or not allowed(player,'gui_click') then return end
  while el and el~=v.root do el=el.parent end
  if el~=v.root then return end
  if v.node then
    local n=v.node
    if not n.entity.valid or v.opened~=player.opened or n.entity.force~=player.force
      or storage.postal.nodes[n.id]~=n or n.scope~=v.scope then return end
  elseif player.opened~=v.root then return end
  return v,player
end

local function edit(player,v,tags)
  local scope, action, i = v.scope, tags.action, tags.index
  if action=='close' then ui.close(player); return end
  local surface = scope.surface
  if action=='refresh' then manager(player,surface,v.editing); return end
  if action=='edit' then manager(player,surface,scope.routes[i]); return end
  if not storage.postal.enabled or not allowed(player,'paste_entity_settings') then return end
  if action=='save' then
    for id, box in pairs(v.members) do v.editing.members[id]=box.state or nil end
  elseif action=='new-address' or action=='new-route' or action=='rename' then
    local kind = tags.kind or (action=='new-address' and 'addresses' or 'routes')
    local list = scope[kind]
    local name = (i and v.names[kind][i] or v.new).text:match('^%s*(.-)%s*$')
    if not net.valid(name) or net.named(list,name) then player.print(text('bad-name')); return end
    if i then list[i].name=name
    else
      local entry = net.add(list,name)
      if kind=='routes' then v.editing=entry end
    end
  else return end
  net.refresh(scope)
  track.listen()
  manager(player,surface,v.editing)
end

script.on_event(ev.on_gui_click,function(event)
  local v,player = valid_view(event)
  if not v then return end
  local tags = event.element.tags
  if not tags.action then return end
  if not v.node then edit(player,v,tags); return end
  local n = v.node
  if tags.action=='manage' then manager(player,v.scope.surface,n.route); return end
  if tags.action=='refresh' then panel(player,n); return end
  if tags.action=='close' then ui.close(player); return end
  -- A native locomotive window enters remote view even when opened beside the engine.
  local character = player.character
  if not character or player.physical_surface~=n.entity.surface or not character.can_reach_entity(n.entity)
    or (player.controller_type==defines.controllers.remote and n.entity.type~='locomotive')
    or not n.entity.operable or not allowed(player,'open_gui') then
    player.print(text('reach')); return
  end
  if tags.action=='remove' and n.rack then
    if not allowed(player,'begin_mining') or not allowed(player,'inventory_transfer') or not allowed(player,'stack_transfer')
      or v.revision~=n.revision or not ui.detach(n,tags.index,character.get_main_inventory()) then
      player.print(text('remove-refused'))
    elseif next(n.sides) then panel(player,n) end
    return
  elseif tags.action=='take' and n.rack then
    if not allowed(player,'inventory_transfer') or not allowed(player,'stack_transfer')
      or not cargo.retrieve(player,n,tags,v.revision) then player.print(text('refused')) end
  elseif tags.action=='apply' and storage.postal.enabled and allowed(player,'paste_entity_settings') then
    if n.rack then
      net.assign(n,v.scope.routes[v.route.selected_index-1])
      net.warn(n)
    else
      local addr = v.scope.addresses[v.address.selected_index-1]
      local high = v.high and v.high.state or false
      local target = track.target(n.entity,high)
      if not target then player.print(text('no-rail')); return end
      net.assign(n,{mode=v.mode.switch_state=='left' and 'send' or 'receive',address=addr and addr.name,
        green=v.green.state,high=high,filter=v.filter.elem_value})
      track.place(n,target)
      net.refresh(v.scope)
    end
  end
  track.listen()
  panel(player,n)
end)
script.on_event(ev.on_gui_selection_state_changed,function(event)
  local v,player = valid_view(event)
  if v and v.surface==event.element then
    local surface = v.surfaces[v.surface.selected_index]
    if surface and surface.valid then manager(player,surface) end
  end
end)
script.on_event(ev.on_gui_checked_state_changed,function(event)
  local v,player = valid_view(event)
  if v and not v.node and v.high==event.element then storage.postal.elevated[player.index]=v.high.state or nil end
end)
script.on_event(ev.on_lua_shortcut,function(event)
  if event.prototype_name=='tg-postal-manager' then
    local p = game.get_player(event.player_index)
    if allowed(p,'open_gui') then manager(p,p.surface) end
  end
end)
script.on_event('tg-open-postal-rack',function(event)
  local player = game.get_player(event.player_index)
  local e = player.selected
  if event.in_gui or player.opened or not player.is_cursor_empty() or not e or e.type~='fluid-wagon'
    or not e.operable or not allowed(player,'open_gui') then return end
  local n = storage.postal.nodes[e.unit_number]
  if n then panel(player,n) end
end)
script.on_event(ev.on_gui_opened,function(event)
  local e = event.entity
  local n = e and e.valid and storage.postal.nodes[e.unit_number]
  if n and e.type~='fluid-wagon' then panel(game.get_player(event.player_index),n) end
end)
script.on_event(ev.on_gui_closed,function(event)
  local v = storage.postal.views[event.player_index]
  if v and (v.node or v.root==event.element) then ui.close(game.get_player(event.player_index)) end
end)
script.on_event({ev.on_player_joined_game,ev.on_player_changed_force},function(event)
  local player = game.get_player(event.player_index)
  ui.close(player)
  for _,w in pairs(storage.postal.alerts) do net.alert(w,player) end
end)
script.on_event({ev.on_player_left_game,ev.on_player_died,ev.on_player_changed_surface},function(event)
  ui.close(game.get_player(event.player_index))
end)
script.on_event(ev.on_player_removed,function(event)
  storage.postal.views[event.player_index],storage.postal.elevated[event.player_index]=nil,nil
end)
return ui
