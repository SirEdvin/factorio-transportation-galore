-- Test-only: keep the original tank body, fast-replace group and pipe geometry.
for _,name in ipairs{'tg-flume-pump','tg-flume-advanced-pump'} do
  local p=data.raw['storage-tank'][name]
  p.circuit_connector=table.deepcopy(data.raw.container['tg-flume-sluice'].circuit_connector)
  p.circuit_wire_max_distance=9
end
local reserve=table.deepcopy(data.raw.container['tg-flume-float'])
reserve.name='tg-probe-reserve'
reserve.flags={'not-on-map','not-selectable-in-game','not-blueprintable','not-deconstructable','placeable-off-grid'}
reserve.inventory_type='with_filters_and_bar'
local port=table.deepcopy(data.raw['constant-combinator']['tg-quantum-port'])
port.name='tg-probe-port'
data:extend{reserve,port}
