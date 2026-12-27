local cfg = require('mechanical-bucket-brigade.settings')
local contact = require('mechanical-bucket-brigade.contact')
local display = require('mechanical-bucket-brigade.display')
local cargo = require('mechanical-bucket-brigade.cargo')
local motion = require('mechanical-bucket-brigade.motion')
local links = require('mechanical-bucket-brigade.links')
local clearance = require('mechanical-bucket-brigade.clearance')
local ui = require('mechanical-bucket-brigade.window')
local events = defines.events
local enabled = settings.startup['tg-enable-mechanical-bucket-brigade'].value
local filters = {{filter='name',name=cfg.crane}}
local tall={table.unpack(filters)}
local poles={['big-electric-pole']=true,substation=true}
for name in pairs(poles) do tall[#tall+1]={filter='name',name=name} end

local function refresh(n)
  if not n.entity.valid then return end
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
  force.recipes[cfg.crane].enabled = enabled and tech.researched
end

local remove
local function configure()
  storage.brigade = storage.brigade or {nodes = {}, registrations = {}, due = {}, salvage = {}}
  local b = storage.brigade
  b.moving,b.reclaim,b.reflections = b.moving or {},b.reclaim or {},{}
  b.blockers=b.blockers or {}
  ui.reset()
  b.conflicts=b.conflicts or {}
  -- Removed prototypes can leave private buckets behind until the destruction event.
  for _,n in pairs(b.nodes) do
    if not n.entity.valid then remove(n) end
  end
  for _, force in pairs(game.forces) do recipes(force) end
  motion.enable(enabled)
  for _, n in pairs(b.nodes) do
    if n.entity.valid then
      display.remove(n)
      display.pose(n)
      refresh(n)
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

local function add(entity, settings, flip)
  local b, id = storage.brigade, entity.unit_number
  if b.nodes[id] then return end
  local bucket = cargo.helper(entity, 'bucket')
  local n = {entity = entity, id = id, cfg = cfg.read(settings,flip), markers = {},
    bucket = bucket, slot = bucket.get_inventory(defines.inventory.chest)[1],
    drive = cargo.helper(entity, 'drive'), registration = script.register_on_object_destroyed(entity)}
  n.drive.energy = 0
  entity.operable = true
  b.nodes[id], b.registrations[n.registration] = n, n
  display.pose(n)
  links.replace(n,n.cfg,refresh,true)
  nearby(entity.surface,entity.position)
end

local function build(event)
  local entity = event.entity
  if entity.valid and poles[entity.name] then return nearby(entity.surface,entity.position) end
  if not entity.valid or entity.name~=cfg.crane then return end
  local tags = event.tags or {}
  local flip = event.name == events.on_built_entity and storage.brigade.reflections[event.player_index] == event.tick
  add(entity,tags.tg_brigade,flip)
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
  if entity.name~=cfg.crane then entity.destroy(); return end
  local original = storage.brigade.nodes[event.source.unit_number]
  add(entity, original and original.cfg)
end, clone_filters)

remove = function(n, buffer)
  if not n then return end
  local b = storage.brigade
  b.nodes[n.id], b.registrations[n.registration] = nil, nil
  motion.stop(n)
  ui.removed(n)
  display.remove(n)
  cargo.remove(n, buffer)
  motion.listen()
end
-- A repair ghost inherits the route, never the load.
local repairs = {}
local function removed(event)
  if not event.entity.valid then return end
  local n = storage.brigade.nodes[event.entity.unit_number]
  if n and event.player_index then links.remember(event.player_index,n) end
  if n and event.name == events.on_entity_died then repairs[n.id] = n.cfg end
  remove(n, event.buffer)
end
for _, event in ipairs{events.on_player_mined_entity, events.on_robot_mined_entity,
    events.on_space_platform_mined_entity, events.on_entity_died, events.script_raised_destroy} do
  script.on_event(event, removed, filters)
end
script.on_event(events.on_post_entity_died, function(event)
  local route, ghost = repairs[event.unit_number], event.ghost
  if not route then return end
  repairs[event.unit_number] = nil
  if ghost and ghost.valid then
    local tags = ghost.tags or {}
    tags.tg_brigade = route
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
  if not e.valid or e.name~=cfg.crane then return end
  local n = storage.brigade.nodes[e.unit_number]
  if not n then return end
  motion.cancel(n)
  local flip=event.name==events.on_player_flipped_entity
  if event.name == events.script_raised_teleported then
    assert(n.bucket.teleport(e.position, e.surface))
    assert(n.drive.teleport(e.position, e.surface))
    display.remove(n)
  end
  display.pose(n)
  links.replace(n,cfg.read(n.cfg,flip),refresh)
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

local function apply(n,c)
  links.replace(n,c,refresh)
end

script.on_event(events.on_pre_build,function(event)
  storage.brigade.reflections[event.player_index] = event.flip_horizontal ~= event.flip_vertical and event.tick or nil
end)
script.on_event(events.on_entity_settings_pasted,function(event)
  local a,b = event.source,event.destination
  if not enabled or not a.valid or not b.valid or a.force ~= b.force or a.name ~= b.name then return end
  local nodes = storage.brigade.nodes
  local src,dst = nodes[a.unit_number],nodes[b.unit_number]
  if not src or not dst or not cfg.live(dst) then return end
  local player=game.get_player(event.player_index)
  if not player or player.force~=b.force or player.surface~=b.surface or not player.can_reach_entity(b)
    or player.permission_group and not player.permission_group.allows_action(defines.input_action.paste_entity_settings) then return end
  apply(dst,cfg.read(src.cfg))
  ui.nearby(b.surface,b.position)
end)
script.on_event('tg-brigade-reclaim',function(event)
  local p = game.get_player(event.player_index)
  if not event.in_gui then contact.reclaim(p,p.selected) end
end)

local function blueprint(e, plan, index)
  if e.name~=cfg.crane then return end
  local n = storage.brigade.nodes[e.unit_number]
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
  list[#list+1] = {filter='ghost_name',name=cfg.crane}
  script.on_event(events.on_built_entity,function(event)
    local e = event.entity
    if e.type == 'entity-ghost' and e.ghost_name==cfg.crane then
      if storage.brigade.reflections[event.player_index] == event.tick then
        local tags = e.tags or {}
        tags.tg_brigade = cfg.read(tags.tg_brigade,true)
        e.tags = tags
      end
    else previous(event) end
  end,list)
  links.register(refresh)
  ui.register(apply)
end
return {configure = configure, load = load, blueprint = blueprint, register = register}
