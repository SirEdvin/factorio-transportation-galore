local display = require('mechanical-bucket-brigade.display')
local ports = require('mechanical-bucket-brigade.ports')
local cargo = require('mechanical-bucket-brigade.cargo')
local motion = require('mechanical-bucket-brigade.motion')
local events = defines.events
local enabled = settings.startup['tg-enable-mechanical-bucket-brigade'].value
local modes = {['tg-brigade-arm'] = 'arm', ['tg-brigade-junction'] = 'split', ['tg-brigade-station'] = 'load'}
local reverse = {load = 'unload', unload = 'load', split = 'merge', merge = 'split'}
local filters = {}
for name in pairs(modes) do table.insert(filters, {filter = 'name', name = name}) end

local function refresh(n, detach)
  ports.refresh(n, detach, motion.wake, enabled)
end

local function recipes(force)
  local tech = force.technologies['tg-mechanical-bucket-brigade']
  tech.enabled = enabled
  for name in pairs(modes) do force.recipes[name].enabled = enabled and tech.researched end
end

local function configure()
  storage.brigade = storage.brigade or {nodes = {}, registrations = {}, due = {}, salvage = {}}
  local b = storage.brigade
  for _, force in pairs(game.forces) do recipes(force) end
  if b.enabled ~= enabled then
    b.enabled = enabled
    for _, n in pairs(b.nodes) do
      motion.stop(n)
      if n.entity.valid then
        display.pose(n, 'idle')
        display.ports(n, enabled)
        motion.wake(n)
      end
    end
  end
  motion.listen()
end
script.on_init(configure)
script.on_configuration_changed(configure)
script.on_load(motion.listen)
script.on_event(events.on_force_created, function(event) recipes(event.force) end)

local function add(entity, mode)
  local b, id = storage.brigade, entity.unit_number
  if b.nodes[id] then return end
  local default = modes[entity.name]
  if not mode or mode ~= reverse[default] then mode = default end
  local bucket = cargo.helper(entity, 'bucket')
  local n = {entity = entity, id = id, mode = mode, turn = 12,
    near = {}, inputs = {}, outputs = {}, markers = {},
    bucket = bucket, slot = bucket.get_inventory(defines.inventory.chest)[1],
    drive = cargo.helper(entity, 'drive'), registration = script.register_on_object_destroyed(entity)}
  n.drive.energy = 0
  if default == 'load' then n.buffer = entity.get_inventory(defines.inventory.chest)
  else entity.operable = false end
  b.nodes[id], b.registrations[n.registration] = n, n
  ports.attach(n)
  display.pose(n, 'idle')
  refresh(n)
end

local function build(event)
  local entity = event.entity
  if entity.valid and modes[entity.name] then add(entity, event.tags and event.tags.tg_brigade_mode) end
end
for _, event in ipairs{events.on_built_entity, events.on_robot_built_entity,
    events.on_space_platform_built_entity, events.script_raised_built, events.script_raised_revive} do
  script.on_event(event, build, filters)
end

local clone_filters = {table.unpack(filters)}
for _, name in ipairs{'tg-brigade-drive', 'tg-brigade-bucket'} do
  table.insert(clone_filters, {filter = 'name', name = name})
end
script.on_event(events.on_entity_cloned, function(event)
  local entity = event.destination
  if not entity.valid then return end
  if not modes[entity.name] then entity.destroy(); return end
  local original = storage.brigade.nodes[event.source.unit_number]
  add(entity, original and original.mode)
end, clone_filters)

local function remove(n, buffer)
  if not n then return end
  local b = storage.brigade
  b.nodes[n.id], b.registrations[n.registration] = nil, nil
  motion.stop(n)
  refresh(n, true)
  display.remove(n)
  cargo.remove(n, buffer)
  motion.listen()
end
-- Death and its post-event bracket native ghost creation. Keep only the mode, never the load.
local repair_modes = {}
local function removed(event)
  if not event.entity.valid then return end
  local n = storage.brigade.nodes[event.entity.unit_number]
  if n and event.name == events.on_entity_died and reverse[n.mode] then repair_modes[n.id] = n.mode end
  remove(n, event.buffer)
end
for _, event in ipairs{events.on_player_mined_entity, events.on_robot_mined_entity,
    events.on_space_platform_mined_entity, events.on_entity_died, events.script_raised_destroy} do
  script.on_event(event, removed, filters)
end
script.on_event(events.on_post_entity_died, function(event)
  local mode, ghost = repair_modes[event.unit_number], event.ghost
  if not mode then return end
  repair_modes[event.unit_number] = nil
  if ghost and ghost.valid then
    local tags = ghost.tags or {}
    tags.tg_brigade_mode = mode
    ghost.tags = tags
  end
end, {{filter = 'type', type = 'container'}})
script.on_event(events.on_object_destroyed, function(event)
  remove(storage.brigade.registrations[event.registration_number])
end)

local function changed(event)
  local e = event.entity
  if not e.valid or not modes[e.name] then return end
  local n = storage.brigade.nodes[e.unit_number]
  if not n then return end
  motion.cancel(n)
  if event.name == events.script_raised_teleported then
    refresh(n, true)
    assert(n.bucket.teleport(e.position, e.surface))
    assert(n.drive.teleport(e.position, e.surface))
    ports.attach(n)
  end
  display.pose(n, 'idle')
  refresh(n)
end
script.on_event({events.on_player_rotated_entity, events.on_player_flipped_entity}, changed)
for _, event in ipairs{events.on_marked_for_deconstruction, events.on_cancelled_deconstruction,
    events.script_raised_teleported} do script.on_event(event, changed, filters) end
script.on_event(events.on_forces_merged, function(event)
  for _, n in pairs(storage.brigade.nodes) do
    if n.entity.valid and n.entity.force == event.destination then refresh(n) end
  end
end)

script.on_event('tg-brigade-toggle', function(event)
  local player = game.get_player(event.player_index)
  local e = player.selected
  if not e or not modes[e.name] or player.force ~= e.force or not player.can_reach_entity(e)
    or (player.permission_group and not player.permission_group.allows_action(defines.input_action.rotate_entity)) then return end
  local n = storage.brigade.nodes[e.unit_number]
  if not n or not reverse[n.mode] then return end
  local message
  if not enabled then message = 'disabled'
  elseif n.pair or n.ready or not ports.live(n) or n.slot.valid_for_read or (n.buffer and not n.buffer.is_empty()) then
    message = 'busy'
  else
    n.mode, n.turn = reverse[n.mode], 12
    refresh(n)
    message = n.mode
  end
  player.create_local_flying_text{text = {'tg-brigade.' .. message}, position = e.position}
end)

script.on_event(events.on_player_setup_blueprint, function(event)
  local player = game.get_player(event.player_index)
  local blueprint = event.record
  if not blueprint then
    local stack = event.stack or player.blueprint_to_setup
    if not (stack and stack.valid_for_read) then stack = player.cursor_stack end
    if stack and stack.valid_for_read and stack.is_blueprint then blueprint = stack end
  end
  if not blueprint or not blueprint.valid or not blueprint.is_blueprint_setup() then return end
  for index, e in pairs(event.mapping.get()) do
    if e.valid and modes[e.name] then
      local n = storage.brigade.nodes[e.unit_number]
      if n and reverse[n.mode] then blueprint.set_blueprint_entity_tag(index, 'tg_brigade_mode', n.mode) end
    end
  end
end)
