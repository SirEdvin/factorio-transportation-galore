local window=require('machine-window')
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

local function available(player,e)
  return e.valid and e.force==player.force and not e.to_be_deconstructed() and allowed(player,'open_gui')
end

local function refresh_wires()
  for index,v in pairs(storage.postal.views) do
    if v.circuit then
      local p,n = game.get_player(index),v.node
      if not v.root.valid or p.opened~=n.entity or not available(p,n.entity) then ui.close(p)
      else v.circuit.visible = track.wired(n.entity) end
    end
  end
end
function ui.listen()
  local views = storage.postal and storage.postal.views
  for _,v in pairs(views or {}) do
    if v.circuit then script.on_nth_tick(17,refresh_wires);return end
  end
  script.on_nth_tick(17,nil)
end
function ui.close(player)
  local views = storage.postal.views
  local v = views[player.index]
  views[player.index] = nil
  if v and v.root.valid then v.root.destroy() end
  if v and v.circuit then ui.listen() end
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
  if not available(player,e) then return end
  local companion = e.type=='fluid-wagon'
  local spec = {type='frame',name='tg_postal',direction='vertical',caption=text('title')}
  if not companion then
    local gui = e.type=='locomotive' and defines.relative_gui_type.train_gui or defines.relative_gui_type.container_gui
    spec.anchor = {gui=gui,position=defines.relative_gui_position.right,name=e.name}
  end
  local frame = (companion and player.gui.screen or player.gui.relative).add(spec)
  local v = {root=frame,node=n,scope=scope,force=player.force.index,revision=n.revision,settings_revision=n.settings_revision,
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
    frame.caption = text('routing')
    local narrow = player.display_resolution.width/player.display_scale<1536
    local body = window.body(frame,narrow and 190 or 270)
    body.style.padding = 0
    local settings = window.group(body,'settings')
    v.mode = settings.add{type='switch',name='mode',left_label_caption=text('send'),right_label_caption=text('receive'),
      switch_state=n.mode=='send' and 'left' or 'right'}
    label(settings,text('address'))
    local names = {text('none')}
    for _, addr in ipairs(scope.addresses) do names[#names+1] = addr.name end
    v.address = settings.add{type='drop-down',name='destination',items=names,selected_index=n.address and n.address.id+1 or 1}
    v.address.style.horizontally_stretchable = true
    v.address.tooltip = n.address and n.address.name or text('none')
    local line = settings.add{type='flow',name='accept'}
    line.style.horizontally_stretchable = true
    line.style.vertical_align = 'center'
    line.visible = n.mode=='receive'
    label(line,text('filter'))
    line.add{type='empty-widget'}.style.horizontally_stretchable = true
    v.filter = line.add{type='choose-elem-button',name='receive_filter',elem_type='item',item=n.filter,tooltip=text('filter-tip')}
    if prototypes.entity['elevated-straight-rail'] then
      v.high = settings.add{type='checkbox',caption=text('high'),state=n.high}
    end
    v.circuit = body.add{type='flow',direction='vertical',visible=track.wired(e)}
    v.circuit.style.horizontally_stretchable = true
    window.header(v.circuit,{'gui-arithmetic.input'},true)
    local input = window.group(v.circuit,'gate')
    v.green = input.add{type='checkbox',caption=text('green'),tooltip=text('wires'),state=n.green or false}
    label(input,text('red')).tooltip = text('wires')
    ui.listen()
  end
  local line = row(frame)
  local refresh = button(line,'refresh')
  local manage = button(line,'manage')
  if not n.rack then
    refresh.style.width = 70;refresh.style.padding = 0
    manage.style.width = 114;manage.style.padding = 0;manage.style.horizontally_stretchable = true
  end
  if companion then
    button(line,'close')
    player.opened = frame
    frame.force_auto_center()
  end
end

local function manager(player, surface, route)
  ui.close(player)
  player.opened = nil
  local frame = player.gui.screen.add{type='frame',name='tg_postal_manager',direction='vertical'}
  window.title(frame,frame,text('title')).tags={action='close'}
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
  v.surface.style.horizontally_stretchable = true
  button(line,'refresh')
  if prototypes.entity['elevated-straight-rail'] then
    v.high = frame.add{type='checkbox',caption=text('next-high'),state=storage.postal.elevated[player.index] or false}
  end
  local add = row(frame)
  add.style.top_margin = 6
  v.new = add.add{type='textfield',text=''}
  v.new.style.horizontally_stretchable = true
  button(add,'new-address'); button(add,'new-route')
  v.notice = label(frame,'')
  v.notice.style.single_line = false;v.notice.style.maximal_width = 530
  local scroll = frame.add{type='scroll-pane',direction='vertical'}
  scroll.style.maximal_height = 375
  scroll.style.minimal_width = 530
  for _, kind in ipairs{'routes','addresses'} do
    window.header(scroll,text(kind),kind=='addresses')
    if #scope[kind]==0 then label(scroll,text('empty-'..kind)) end
    v.names[kind] = {}
    for id, item in ipairs(scope[kind]) do
      local r = row(scroll)
      v.names[kind][id] = r.add{type='textfield',text=item.name,tooltip=text('rename'),
        tags={kind=kind,index=id,previous=item.name}}
      label(r,text(kind..'-count',item.count))
      if kind=='routes' then button(r,'edit',id)
      elseif route then
        v.members[id] = r.add{type='checkbox',caption=text('covered'),state=route.members[id] or false,
          tags={index=id,previous=route.members[id] or false}}
      end
    end
  end
  if route then
    v.coverage = label(frame,text('editing',route.name))
    v.coverage.style.maximal_width = 530;v.coverage.style.single_line = false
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
    if not available(player,n.entity) or v.opened~=player.opened
      or storage.postal.nodes[n.id]~=n or n.scope~=v.scope or n.entity.surface~=v.scope.surface then return end
  elseif player.opened~=v.root then return end
  return v,player
end

local function rename(v)
  local field = v.draft
  v.draft = nil
  local tags = field.tags
  local list = v.scope[tags.kind]
  local item = list[tags.index]
  local name = field.text:match('^%s*(.-)%s*$')
  if tags.previous~=item.name then v.notice.caption=text('changed')
  elseif name==item.name then v.notice.caption=''
  elseif not net.valid(name) or net.named(list,name) then v.notice.caption=text('bad-name')
  else
    item.name = name
    if item==v.editing then v.coverage.caption=text('editing',name) end
    net.refresh(v.scope)
    track.listen()
    v.notice.caption=''
  end
  tags.previous=item.name;field.tags=tags;field.text=item.name
end

local function edit(player,v,event)
  local e,scope = event.element,v.scope
  local tags = e.tags
  local action = event.name==ev.on_gui_click and tags.action
  local surface = scope.surface
  if action=='close' then ui.close(player);return end
  if e==v.surface and event.name==ev.on_gui_selection_state_changed then
    local selected = v.surfaces[e.selected_index]
    if selected and selected.valid then manager(player,selected) end
    return
  end
  if action=='refresh' then manager(player,surface,v.editing);return end
  if not storage.postal.enabled or not allowed(player,'paste_entity_settings') then
    manager(player,surface,v.editing);return
  end
  if v.draft and (e~=v.draft or event.name==ev.on_gui_confirmed) then rename(v) end
  if event.name==ev.on_gui_text_changed then
    if tags.kind then v.draft=e;v.notice.caption=text('rename') end
  elseif event.name==ev.on_gui_checked_state_changed then
    if v.high==e then storage.postal.elevated[player.index]=e.state or nil
    elseif v.editing and v.members[tags.index]==e then
      local members,id = v.editing.members,tags.index
      if (members[id] or false)~=tags.previous then manager(player,surface,v.editing);return end
      members[id]=e.state or nil
      tags.previous=e.state;e.tags=tags
      net.refresh(scope);track.listen()
    end
  elseif action=='edit' then manager(player,surface,scope.routes[tags.index])
  elseif action=='new-address' or action=='new-route' then
    local list = action=='new-address' and scope.addresses or scope.routes
    local name = v.new.text:match('^%s*(.-)%s*$')
    if not net.valid(name) or net.named(list,name) then v.notice.caption=text('bad-name');return end
    local entry = net.add(list,name)
    manager(player,surface,action=='new-route' and entry or v.editing)
  end
end

local function changed(event)
  local v,player = valid_view(event)
  if not v then return end
  if not v.node then edit(player,v,event);return end
  local el,tags = event.element,event.element.tags
  if event.name==ev.on_gui_click then
    if not tags.action then return end
  elseif el~=v.route and el~=v.mode and el~=v.high and el~=v.filter and el~=v.address and el~=v.green then return end
  local n = v.node
  if tags.action=='manage' then manager(player,v.scope.surface,n.route); return end
  if tags.action=='refresh' then panel(player,n); return end
  if tags.action=='close' then ui.close(player); return end
  -- A native locomotive window enters remote view even when opened beside the engine.
  local character = player.character
  if not character or player.physical_surface~=n.entity.surface or not character.can_reach_entity(n.entity)
    or (player.controller_type==defines.controllers.remote and n.entity.type~='locomotive')
    or not n.entity.operable or not allowed(player,'open_gui') then
    player.print(text('reach')); panel(player,n); return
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
  elseif not tags.action then
    if not storage.postal.enabled or not allowed(player,'paste_entity_settings') or v.settings_revision~=n.settings_revision then
      player.print(text('changed'));panel(player,n);return
    end
    if n.rack then
      net.assign(n,v.scope.routes[v.route.selected_index-1])
      net.warn(n)
      panel(player,n)
    else
      local cfg = net.export(n)
      if el==v.mode then cfg.mode=el.switch_state=='left' and 'send' or 'receive'
      elseif el==v.address then
        local addr = v.scope.addresses[el.selected_index-1]
        cfg.address=addr and addr.name
      elseif el==v.high then cfg.high=el.state
      elseif el==v.filter then cfg.filter=el.elem_value
      elseif el==v.green and track.wired(n.entity) then cfg.green=el.state
      else panel(player,n);return end
      local target = track.target(n.entity,cfg.high)
      if not target then player.print(text('no-rail'));panel(player,n);return end
      net.assign(n,cfg)
      v.filter.parent.visible = n.mode=='receive'
      v.address.tooltip = n.address and n.address.name or text('none')
      track.place(n,target)
      net.refresh(v.scope)
    end
    v.settings_revision=n.settings_revision
    track.listen();return
  end
  track.listen()
  panel(player,n)
end
script.on_event({ev.on_gui_click,ev.on_gui_checked_state_changed,ev.on_gui_selection_state_changed,
  ev.on_gui_switch_state_changed,ev.on_gui_elem_changed,ev.on_gui_confirmed,ev.on_gui_text_changed},changed)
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
  ui.listen()
end)
return ui
