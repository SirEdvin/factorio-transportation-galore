local cfg = require('mechanical-bucket-brigade.settings')
local contact = require('mechanical-bucket-brigade.contact')
local display = require('mechanical-bucket-brigade.display')
local ports = require('mechanical-bucket-brigade.ports')
local cargo = require('mechanical-bucket-brigade.cargo')
local motion = require('mechanical-bucket-brigade.motion')
local links = require('mechanical-bucket-brigade.links')
local clearance = require('mechanical-bucket-brigade.clearance')
local ui = require('mechanical-bucket-brigade.window')
local events = defines.events
local enabled = settings.startup['tg-enable-mechanical-bucket-brigade'].value
local modes = {['tg-brigade-arm'] = 'arm', ['tg-brigade-junction'] = 'split', ['tg-brigade-station'] = 'load'}
modes[cfg.crane]='crane'
local reverse = {load = 'unload', unload = 'load', split = 'merge', merge = 'split'}
local filters = {}
for name in pairs(modes) do table.insert(filters, {filter = 'name', name = name}) end
local tall={table.unpack(filters)}
local poles={['big-electric-pole']=true,substation=true}
for name in pairs(poles) do tall[#tall+1]={filter='name',name=name} end

local function refresh(n, detach)
  if n.mode=='crane' then
    if detach or not n.entity.valid then return end
    local pair=n.pair
    if pair and not pair.coupled then
      local plan=pair.direct
      local key=plan and (plan.pick and 'take' or 'put') or (pair.a==n and 'put' or 'take')
      local p=plan and plan.point or (pair.a==n and pair.outlet or pair.inlet)
      if not cfg.index(n.cfg[key],p) or clearance.blocker(n.entity,cfg.tile(n,p)) then motion.cancel(n) end
    end
    n.obstruction=links.blocked(n)
    display.ports(n,enabled)
    motion.wake(n)
    return
  end
  ports.refresh(n, detach, motion.wake, enabled)
end

local function nearby(surface,pos)
  if not surface or not surface.valid then return end
  for _,e in pairs(surface.find_entities_filtered{position=pos,radius=14,name=cfg.crane}) do
    local n=storage.brigade.nodes[e.unit_number]
    if n then refresh(n) end
  end
  ui.nearby(surface,pos)
end

local function recipes(force)
  local tech = force.technologies['tg-mechanical-bucket-brigade']
  tech.enabled = enabled
  force.technologies['tg-brigade-speed'].enabled = enabled
  for name in pairs(modes) do force.recipes[name].enabled = name==cfg.crane and enabled and tech.researched end
end

local function configure()
  storage.brigade = storage.brigade or {nodes = {}, registrations = {}, due = {}, salvage = {}}
  local b = storage.brigade
  b.moving,b.reclaim,b.reflections = b.moving or {},b.reclaim or {},{}
  b.views,b.guides = b.views or {},b.guides or {}
  b.blockers=b.blockers or {}
  ui.reset()
  for _,n in pairs(b.nodes) do n.cfg = n.cfg or {} end
  display.init()
  for _, force in pairs(game.forces) do recipes(force) end
  local changed = b.enabled ~= enabled
  motion.enable(enabled)
  for _, n in pairs(b.nodes) do
    if n.entity.valid then
      display.remove(n)
      display.pose(n)
      if n.mode=='crane' then refresh(n) else display.ports(n,enabled) end
      if changed then motion.wake(n) end
    end
  end
  motion.listen()
end
script.on_event(events.on_force_created, function(event) recipes(event.force) end)

script.on_event({events.on_pre_surface_deleted,events.on_pre_surface_cleared}, function(event)
  local reclaim = storage.brigade.reclaim
  for id,r in pairs(reclaim) do
    if not r.surface.valid or r.surface.index == event.surface_index then
      if r.marker.valid then r.marker.destroy() end
      reclaim[id] = nil
    end
  end
end)

local function add(entity, mode, settings, flip)
  local b, id = storage.brigade, entity.unit_number
  if b.nodes[id] then return end
  local default = modes[entity.name]
  if not mode or mode ~= reverse[default] then mode = default end
  local bucket = cargo.helper(entity, 'bucket')
  local n = {entity = entity, id = id, mode = mode, turn = 12, cfg = cfg.read(mode,settings,flip),
    near = {}, inputs = {}, outputs = {}, markers = {},
    bucket = bucket, slot = bucket.get_inventory(defines.inventory.chest)[1],
    drive = cargo.helper(entity, 'drive'), registration = script.register_on_object_destroyed(entity)}
  n.drive.energy = 0
  if default == 'load' then n.buffer = entity.get_inventory(defines.inventory.chest)
  else entity.operable = false end
  b.nodes[id], b.registrations[n.registration] = n, n
  display.pose(n)
  if mode=='crane' then links.replace(n,n.cfg,refresh,true)
  else ports.attach(n);refresh(n) end
  nearby(entity.surface,entity.position)
end

local function build(event)
  local entity = event.entity
  if entity.valid and poles[entity.name] then return nearby(entity.surface,entity.position) end
  if not entity.valid or not modes[entity.name] then return end
  local tags = event.tags or {}
  local flip = event.name == events.on_built_entity and storage.brigade.reflections[event.player_index] == event.tick
  add(entity,tags.tg_brigade_mode,tags.tg_brigade,flip)
end
for _, event in ipairs{events.on_built_entity, events.on_robot_built_entity,
    events.on_space_platform_built_entity, events.script_raised_built, events.script_raised_revive} do
  script.on_event(event, build, tall)
end

local clone_filters = {table.unpack(tall)}
for _, name in ipairs{'tg-brigade-drive', 'tg-brigade-bucket'} do
  table.insert(clone_filters, {filter = 'name', name = name})
end
script.on_event(events.on_entity_cloned, function(event)
  local entity = event.destination
  if not entity.valid then return end
  if poles[entity.name] then return nearby(entity.surface,entity.position) end
  if not modes[entity.name] then entity.destroy(); return end
  local original = storage.brigade.nodes[event.source.unit_number]
  add(entity, original and original.mode, original and original.cfg)
end, clone_filters)

local function remove(n, buffer)
  if not n then return end
  local b = storage.brigade
  b.nodes[n.id], b.registrations[n.registration] = nil, nil
  motion.stop(n)
  ui.removed(n)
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
  if n and event.player_index and n.mode=='crane' then links.remember(event.player_index,n) end
  if n and event.name == events.on_entity_died then repair_modes[n.id] = {mode=n.mode,cfg=n.cfg} end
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
    tags.tg_brigade_mode,tags.tg_brigade = mode.mode,mode.cfg
    ghost.tags = tags
  end
end, {{filter = 'type', type = 'container'}})
script.on_event(events.on_object_destroyed, function(event)
  remove(storage.brigade.registrations[event.registration_number])
  local blocks=storage.brigade.blockers
  local old=blocks[event.registration_number]
  if old then blocks[event.registration_number]=nil;nearby(old.surface,old.position) end
end)

local function changed(event)
  local e = event.entity
  if e.valid and poles[e.name] and event.old_position then
    nearby(game.surfaces[event.old_surface_index],event.old_position)
    return nearby(e.surface,e.position)
  end
  if not e.valid or not modes[e.name] then return end
  local n = storage.brigade.nodes[e.unit_number]
  if not n then return end
  motion.cancel(n)
  local flip=event.name==events.on_player_flipped_entity
  if flip and n.mode~='crane' then n.cfg = cfg.read(n.mode,n.cfg,true) end
  if event.name == events.script_raised_teleported then
    refresh(n, true)
    assert(n.bucket.teleport(e.position, e.surface))
    assert(n.drive.teleport(e.position, e.surface))
    if n.mode~='crane' then ports.attach(n) end
    display.remove(n)
  end
  display.pose(n)
  if n.mode=='crane' then
    links.replace(n,cfg.read('crane',n.cfg,flip),refresh)
  else refresh(n) end
  if event.old_position then
    nearby(game.surfaces[event.old_surface_index],event.old_position)
    nearby(e.surface,e.position)
  end
end
script.on_event({events.on_player_rotated_entity, events.on_player_flipped_entity}, changed)
for _, event in ipairs{events.on_marked_for_deconstruction, events.on_cancelled_deconstruction,
    events.script_raised_teleported} do script.on_event(event, changed, event==events.script_raised_teleported and tall or filters) end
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
  elseif n.pair or n.ready or not ports.live(n) or cargo.loaded(n) or (n.buffer and not n.buffer.is_empty()) then
    message = 'busy'
  else
    n.mode, n.turn = reverse[n.mode], 12
    refresh(n)
    message = n.mode
  end
  player.print({'tg-brigade.' .. message})
end)

local function apply(n,settings)
  local c = cfg.read(n.mode,settings)
  if n.mode=='crane' then
    links.replace(n,c,refresh)
    ui.nearby(n.entity.surface,n.entity.position)
    return
  end
  if n.mode == 'arm' and n.pair and n.pair.direct then
    local key = n.pair.direct.pick and 'pick' or 'drop'
    local a,b = n.cfg[key],c[key]
    if not b or a.f ~= b.f or a.r ~= b.r then motion.cancel(n) end
  end
  n.cfg = c
  refresh(n)
end

script.on_event(events.on_pre_build,function(event)
  storage.brigade.reflections[event.player_index] = event.flip_horizontal ~= event.flip_vertical and event.tick or nil
end)
script.on_event(events.on_entity_settings_pasted,function(event)
  local a,b = event.source,event.destination
  if not enabled or not a.valid or not b.valid or a.force ~= b.force or a.name ~= b.name then return end
  local nodes = storage.brigade.nodes
  local src,dst = nodes[a.unit_number],nodes[b.unit_number]
  if not src or not dst or not ports.live(dst) then return end
  if dst.mode=='crane' then
    local player=game.get_player(event.player_index)
    if not player or player.force~=b.force or player.surface~=b.surface or not player.can_reach_entity(b)
      or player.permission_group and not player.permission_group.allows_action(defines.input_action.paste_entity_settings) then return end
  end
  if src.mode ~= dst.mode then
    if dst.pair or dst.ready or cargo.loaded(dst) or dst.buffer and not dst.buffer.is_empty() then return end
    dst.mode,dst.turn = src.mode,12
  end
  apply(dst,src.cfg)
end)
script.on_event('tg-brigade-reclaim',function(event)
  local p = game.get_player(event.player_index)
  if not event.in_gui then contact.reclaim(p,p.selected) end
end)

local function blueprint(e, plan, index)
  if not modes[e.name] then return end
  local n = storage.brigade.nodes[e.unit_number]
  if n and reverse[n.mode] then plan.set_blueprint_entity_tag(index, 'tg_brigade_mode', n.mode) end
  if n and next(n.cfg) then plan.set_blueprint_entity_tag(index,'tg_brigade',n.cfg) end
end

local function load()
  motion.listen()
  ui.listen()
  links.listen()
  display.load()
  display.listen()
end

local function register()
  -- Stamp handedness onto the ghost once, before a robot revives it.
  local previous = script.get_event_handler(events.on_built_entity)
  local list = script.get_event_filter(events.on_built_entity)
  for name in pairs(modes) do list[#list+1] = {filter='ghost_name',name=name} end
  script.on_event(events.on_built_entity,function(event)
    local e = event.entity
    if e.type == 'entity-ghost' and modes[e.ghost_name] then
      if storage.brigade.reflections[event.player_index] == event.tick then
        local tags = e.tags or {}
        tags.tg_brigade = cfg.read(modes[e.ghost_name],tags.tg_brigade,true)
        e.tags = tags
      end
    else previous(event) end
  end,list)
  links.register(refresh)
  require('mechanical-bucket-brigade.gui')(apply)
  ui.register(apply)
end
return {configure = configure, load = load, blueprint = blueprint, register = register}
