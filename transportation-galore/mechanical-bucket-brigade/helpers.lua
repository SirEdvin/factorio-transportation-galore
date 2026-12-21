local private = require('private-entity')
local bucket = private('container', 'tg-brigade-bucket')
bucket.inventory_size = 1
bucket.quality_affects_inventory_size = false
local power = private('electric-energy-interface', 'tg-brigade-drive')
power.energy_source = {type = 'electric', usage_priority = 'secondary-input',
  buffer_capacity = '20kJ', input_flow_limit = '30kW', output_flow_limit = '0W', drain = '0W'}
power.energy_production = '0W'
power.energy_usage = '0W'
power.gui_mode = 'none'
data:extend{bucket, power}
