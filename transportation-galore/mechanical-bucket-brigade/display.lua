local display = {}
local direction = {[0] = 'n', [4] = 'e', [8] = 's', [12] = 'w'}
local function clear(object)
  if object and object.valid then object.destroy() end
end

function display.remove(node)
  clear(node.clip)
  clear(node.label)
  for _, marker in pairs(node.markers) do clear(marker) end
  node.markers = {}
end

function display.pose(node, phase, facing)
  if not node.entity.valid then return end
  local fill = node.slot.valid_for_read and 'full' or 'empty'
  local animation = 'tg-brigade-' .. phase .. '-' .. direction[facing or node.entity.direction] .. '-' .. fill
  if phase == 'idle' and node.pose == animation and node.clip.valid then return end
  clear(node.clip)
  node.pose = animation
  node.clip = rendering.draw_animation{
    animation = animation,
    surface = node.entity.surface, target = node.entity, render_layer = 'above-inserters',
    animation_frame = 0, animation_speed = phase == 'reset' and 0.25 or 1,
    time_to_live = ({extend = 20, ['return'] = 20, reset = 40})[phase],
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
    only_in_alt_mode = not node.conflict, use_rich_text = true}
  for d, peer in pairs(node.outputs) do
    if peer.entity.valid then
      local p, q = e.position, peer.entity.position
      node.markers[d] = rendering.draw_line{surface = e.surface, width = 3, color = {0.35, 0.93, 0.79},
        from = {p.x + (q.x-p.x)/6, p.y + (q.y-p.y)/6}, only_in_alt_mode = true,
        to = {q.x - (q.x-p.x)/6, q.y - (q.y-p.y)/6}, draw_on_ground = true}
    end
  end
end

function display.sound(name, a, b)
  local p, q = a.entity.position, b.entity.position
  a.entity.surface.play_sound{path = 'tg-brigade-' .. name, position = {(p.x+q.x)/2, (p.y+q.y)/2}}
end

return display
