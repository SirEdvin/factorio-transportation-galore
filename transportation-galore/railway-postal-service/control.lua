local net = require('railway-postal-service.network')
local display = require('railway-postal-service.display')
local cargo = require('railway-postal-service.cargo')
local track = require('railway-postal-service.track')
local ui = require('railway-postal-service.gui')
local enabled = settings.startup['tg-enable-railway-postal-service'].value
local ev = defines.events
local kit, arm = 'tg-postal-rack-kit','tg-postal-station'
local supported, vehicles = {}, {}
for _, name in ipairs(require('railway-postal-service.hosts')) do
  supported[name] = true
  vehicles[#vehicles+1] = {filter='name',name=name}
end

local function recipes(force)
  local tech = force.technologies['tg-railway-postal-service']
  tech.enabled = enabled
  force.recipes[arm].enabled = enabled and tech.researched
  force.recipes[kit].enabled = enabled and tech.researched
end

local function configure()
  storage.postal = storage.postal or {nodes={}, registrations={}, arms={}, wagons=0, scopes={},
    alerts={}, due={}, active={}, points={}, rails={}, salvage={}, elevated={}, views={}}
  local p = storage.postal
  for _, force in pairs(game.forces) do recipes(force) end
  for _, player in pairs(game.players) do ui.close(player) end
  local changed = p.enabled ~= enabled
  p.enabled = enabled
  for id, n in pairs(p.nodes) do
    if n.entity.valid then
      display.clear(n)
      if n.rack then cargo.update(n)
      else
        if changed then
          n.near = {}
          p.active[id] = enabled and n.remaining>0 and n or nil
        end
        display.pose(n,next(n.near)~=nil)
      end
    end
  end
  track.listen()
end

local function reject(e, event)
  local player = event.player_index and game.get_player(event.player_index)
  local box = cargo.helper(e)
  local inv = box.get_inventory(defines.inventory.chest)
  if event.consumed_items then
    for i=1,#event.consumed_items do
      local stack = event.consumed_items[i]
      if stack.valid_for_read then assert(inv.insert(stack)==stack.count) end
    end
  elseif event.robot or event.platform then
    assert(inv.insert{name=arm, quality=e.quality.name, count=1, health=e.health/e.max_health}==1)
  end
  local message = {'tg-postal.invalid',e.position.x,e.position.y,e.surface.name}
  if player then player.create_local_flying_text{text=message,position=e.position}
  else e.force.print(message) end
  e.destroy()
  cargo.drop(box,player and player.get_main_inventory())
end

local function bind(n)
  local p = storage.postal
  n.registration = script.register_on_object_destroyed(n.entity)
  p.nodes[n.id], p.registrations[n.registration] = n,n
  track.listen()
end

local function fit(player,e,stack,point)
  local p = storage.postal
  if not p.enabled or not e or not e.valid or not supported[e.name]
    or player.controller_type~=defines.controllers.character or e.force~=player.force
    or player.physical_surface~=e.surface or not player.can_reach_entity(e) or not e.operable
    or e.speed~=0 or e.to_be_deconstructed() or not ui.allowed(player,'build')
    or not ui.allowed(player,'select_area') or not stack or not stack.valid_for_read or stack.name~=kit then return end
  -- The selectable body is offset from the track under the wheels.
  local bounds = e.selection_box
  local side = cargo.side(e,point,{x=(bounds.left_top.x+bounds.right_bottom.x)/2,
    y=(bounds.left_top.y+bounds.right_bottom.y)/2})
  local n = p.nodes[e.unit_number]
  if not side or (n and n.sides[side]) then return end
  if not n then
    local box = cargo.helper(e)
    n = {entity=e,id=e.unit_number,scope=net.scope(e.force,e.surface),art={},sides={},
      rack=box,slots=box.get_inventory(defines.inventory.chest),mail={},revision=0}
    n.scope.wagons[n.id], p.wagons = n, p.wagons+1
    bind(n)
  end
  n.sides[side] = stack.quality.name
  stack.clear()
  cargo.update(n)
  return n
end

script.on_event(ev.on_player_selected_area,function(event)
  if event.item~=kit then return end
  local player = game.get_player(event.player_index)
  local stack = player.cursor_stack
  local area = event.area
  if #event.entities~=1 or area.left_top.x~=area.right_bottom.x or area.left_top.y~=area.right_bottom.y
    or not stack or not stack.valid_for_read or stack.quality.name~=event.quality
    or not fit(player,event.entities[1],stack,area.left_top) then
    player.print({'tg-postal.'..(enabled and 'fit-refused' or 'off')})
  end
end)

local function build(event)
  local e, p = event.destination or event.entity, storage.postal
  if not e.valid then return end
  if e.name~=arm then
    if e.name=='tg-postal-rack' then e.destroy()
    else track.built(e) end
    return
  end
  local id = e.unit_number
  if p.nodes[id] then return end
  local tag = event.tags and event.tags.tg_postal
  if event.source then
    local source = p.nodes[event.source.unit_number]
    tag = source and net.export(source)
    e.get_inventory(defines.inventory.chest).clear()
  end
  local n = {entity=e,id=id,scope=net.scope(e.force,e.surface),art={}}
  local cfg = net.settings(tag) or {mode='send',high=p.elevated[event.player_index]}
  local target = track.target(e,cfg.high)
  if not target then reject(e,event); return end
  e.rotatable = false
  n.slot = e.get_inventory(defines.inventory.chest)[1]
  n.remaining = 0
  net.assign(n,cfg)
  track.place(n,target)
  p.arms[id] = n
  if n.mode=='receive' then net.refresh(n.scope) end
  bind(n)
end

local function remove(n, buffer)
  if not n then return end
  local p = storage.postal
  p.nodes[n.id], p.registrations[n.registration] = nil,nil
  for index, v in pairs(p.views) do
    if v.node==n then ui.close(game.get_player(index)) end
  end
  if n.rack then
    p.wagons, n.scope.wagons[n.id] = p.wagons-1,nil
    for _, a in pairs(p.active) do a.near[n.id]=nil end
    net.assign(n,nil)
  else
    p.arms[n.id], p.active[n.id] = nil,nil
    track.detach(n)
    net.assign(n,{mode='send'})
    net.refresh(n.scope)
  end
  display.clear(n)
  cargo.remove(n,buffer)
  track.listen()
end

function ui.detach(n, side, inventory)
  local quality = n.sides[side]
  if not quality or n.entity.speed~=0 or n.entity.to_be_deconstructed()
    or n.slots[side].valid_for_read or n.slots[side+1].valid_for_read
    or not inventory or inventory.insert{name=kit,quality=quality,count=1}~=1 then return false end
  n.sides[side] = nil
  if next(n.sides) then cargo.update(n) else remove(n) end
  return true
end

-- Extend existing name-filtered handlers without sending postal clones to other methods.
local function register(event, handler, extra)
  local previous = script.get_event_handler(event)
  local filters = script.get_event_filter(event) or {}
  local other = {}
  for _, f in pairs(filters) do if f.name then other[f.name]=true end end
  filters[#filters+1]={filter='name',name=arm}
  for _, filter in ipairs(extra or {}) do filters[#filters+1]=filter end
  script.on_event(event, function(data)
    local e = data.source or data.entity
    if not e.valid then return end
    if previous and other[e.name] then previous(data) else handler(data) end
  end,filters)
end
for _, event in ipairs{ev.on_built_entity,ev.on_robot_built_entity,ev.on_space_platform_built_entity,
    ev.script_raised_built,ev.script_raised_revive} do register(event,build,{{filter='rail'}}) end
register(ev.on_entity_cloned,build,{{filter='name',name='tg-postal-rack'},{filter='rail'}})
for _, event in ipairs{ev.on_player_mined_entity,ev.on_robot_mined_entity,ev.on_space_platform_mined_entity,
    ev.on_entity_died,ev.script_raised_destroy} do
  register(event,function(data) remove(storage.postal.nodes[data.entity.unit_number], data.buffer) end,vehicles)
end

local function also(event, fn)
  local previous = script.get_event_handler(event)
  script.on_event(event, function(data)
    if previous then previous(data) end
    fn(data)
  end)
end
also(ev.on_object_destroyed,function(event)
  local reg, p = event.registration_number, storage.postal
  if p.rails[reg] then track.lost(reg) end
  remove(p.registrations[reg])
end)
also(ev.on_force_created,function(event) recipes(event.force) end)
also(ev.on_forces_merged,function(event)
  for _, n in pairs(storage.postal.nodes) do
    if n.entity.valid and n.entity.force==event.destination and n.scope.force~=event.destination then
      local cfg = net.export(n)
      local scope = net.scope(event.destination,n.entity.surface)
      if n.rack then
        n.scope.wagons[n.id], scope.wagons[n.id] = nil,n
        net.assign(n,nil)
        n.scope = scope
        net.import(n,cfg)
        for i, addr in pairs(n.mail) do
          n.mail[i] = net.named(scope.addresses,addr.name) or net.add(scope.addresses,addr.name)
        end
      else
        net.assign(n,{mode='send'})
        n.scope = scope
        net.assign(n,cfg)
      end
    end
  end
  for _, scope in pairs(storage.postal.scopes) do if scope.force==event.destination then net.refresh(scope) end end
  track.listen()
end)
register(ev.script_raised_teleported,function(event)
  local n = storage.postal.nodes[event.entity.unit_number]
  if not n then return end
  if n.rack then
    for _, a in pairs(storage.postal.arms) do a.near[n.id]=nil end
  else
    track.detach(n)
    local target = track.target(n.entity,n.high)
    if target then track.place(n,target) else display.pose(n) end
  end
end,vehicles)

local function blueprint(e,plan,index)
  if e.name~=arm then return end
  local n = storage.postal.nodes[e.unit_number]
  local tag = n and net.export(n)
  if tag then plan.set_blueprint_entity_tag(index,'tg_postal',tag) end
end
return {configure=configure,load=function() track.listen();ui.listen() end,blueprint=blueprint}
