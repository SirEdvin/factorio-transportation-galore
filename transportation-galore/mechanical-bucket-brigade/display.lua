local display = {}
local direction = {[0] = 'n', [4] = 'e', [8] = 's', [12] = 'w'}
local function clear(object)
  if object and object.valid then object.destroy() end
end

local icon = {type = 'item', name = 'tg-brigade-arm'}
local function warn(e)
  if e.valid then e.force.add_custom_alert(e, icon, {'tg-brigade.conflict'}, true) end
end

local function renew()
  for _, e in pairs(storage.brigade.conflicts) do warn(e) end
end

local function alert(node, active)
  local alerts, e = storage.brigade.conflicts, node.entity
  if not alerts then return end -- Legacy labels are converted together on the first update.
  if active and not alerts[node.id] then
    if not next(alerts) then script.on_nth_tick(120, renew) end
    alerts[node.id] = e
    warn(e)
  elseif not active and alerts[node.id] then
    alerts[node.id] = nil
    if e.valid then e.force.remove_alert{type = defines.alert_type.custom, entity = e, icon = icon} end
    if not next(alerts) then script.on_nth_tick(120, nil) end
  end
end

function display.init()
  local b = storage.brigade
  if b.conflicts then return end
  b.conflicts = {}
  for _, n in pairs(b.nodes) do
    if n.conflict and n.entity.valid then display.ports(n, b.enabled) end
  end
end

function display.load()
  local b = storage.brigade
  if b and not b.conflicts then
    script.on_nth_tick(7, function()
      script.on_nth_tick(7, nil)
      display.init()
    end)
  elseif b and next(b.conflicts) then
    script.on_nth_tick(120, renew)
  end
end

function display.remove(node)
  alert(node, false)
  clear(node.clip)
  clear(node.label)
  for _, marker in pairs(node.markers) do clear(marker) end
  node.markers = {}
end

local function distance(a, b)
  local p, q = a.entity.position, b.entity.position
  return math.abs(q.x-p.x) + math.abs(q.y-p.y)
end

function display.pose(node, phase, facing, reset_beat)
  if not node.entity.valid then return end
  local fill = node.slot.valid_for_read and 'full' or 'empty'
  local pair = node.pair
  local beat = reset_beat or (pair and pair.beat) or 40
  local span = pair and distance(pair.a, pair.b) == 12 and 'long-' or ''
  local animation = 'tg-brigade-' .. phase .. '-' .. span .. direction[facing or node.entity.direction] .. '-' .. fill
  if phase == 'idle' and node.pose == animation and node.clip.valid then return end
  clear(node.clip)
  node.pose = animation
  node.clip = rendering.draw_animation{
    animation = animation,
    surface = node.entity.surface, target = node.entity, render_layer = 'above-inserters',
    animation_frame = 0, animation_speed = (reset_beat and 10 or 40) / beat,
    time_to_live = reset_beat or (pair and beat / 2),
  }
end

function display.ports(node, enabled)
  local e = node.entity
  clear(node.label)
  for _, marker in pairs(node.markers) do clear(marker) end
  node.markers = {}
  local state = not enabled and 'disabled' or node.conflict and 'conflict' or node.mode
  local label = {'tg-brigade.' .. state}
  local color = node.conflict and {1, 0.25, 0.1} or {1, 0.91, 0.62}
  e.custom_status = {label = label, diode = node.conflict and defines.entity_status_diode.red
    or enabled and defines.entity_status_diode.green or defines.entity_status_diode.yellow}
  node.label = rendering.draw_text{text = label, target = {entity = e, offset = {0, 0.64}},
    surface = e.surface, color = color, alignment = 'center', scale = 0.85,
    only_in_alt_mode = true, use_rich_text = true}
  alert(node, state == 'conflict')
  for d, peer in pairs(node.outputs) do
    if peer.entity.valid then
      local p, q = e.position, peer.entity.position
      local span = distance(node, peer)
      node.markers[d] = rendering.draw_line{surface = e.surface, width = 3, color = {0.35, 0.93, 0.79},
        from = {p.x + (q.x-p.x)/span, p.y + (q.y-p.y)/span}, only_in_alt_mode = true,
        to = {q.x - (q.x-p.x)/span, q.y - (q.y-p.y)/span}, draw_on_ground = true}
    end
  end
end

function display.sound(name, a, b)
  local p, q = a.entity.position, b.entity.position
  a.entity.surface.play_sound{path = 'tg-brigade-' .. name, position = {(p.x+q.x)/2, (p.y+q.y)/2}}
end

return display
