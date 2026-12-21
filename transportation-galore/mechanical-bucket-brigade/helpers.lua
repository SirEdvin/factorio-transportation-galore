-- Entity inventories keep a surface and position for spoil trigger effects.
local function private(kind, name)
  return {
    type = kind, name = 'tg-brigade-' .. name, hidden = true,
    flags = {'not-on-map', 'not-blueprintable', 'not-deconstructable', 'not-selectable-in-game',
      'hide-alt-info', 'no-automated-item-removal', 'no-automated-item-insertion',
      'no-logistic-connection', 'not-flammable', 'placeable-off-grid'},
    selectable_in_game = false, collision_mask = {layers = {}},
    collision_box = {{-0.1, -0.1}, {0.1, 0.1}},
    picture = util.empty_sprite(), max_health = 1,
  }
end

local bucket = private('container', 'bucket')
bucket.inventory_size = 1
bucket.quality_affects_inventory_size = false
local power = private('electric-energy-interface', 'drive')
power.energy_source = {type = 'electric', usage_priority = 'secondary-input',
  buffer_capacity = '20kJ', input_flow_limit = '30kW', output_flow_limit = '0W', drain = '0W'}
power.energy_production = '0W'
power.energy_usage = '0W'
power.gui_mode = 'none'
data:extend{bucket, power}
