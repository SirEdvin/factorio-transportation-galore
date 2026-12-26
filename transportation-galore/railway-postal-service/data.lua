local private = require('private-entity')
local rack = private('container', 'tg-postal-rack')
rack.inventory_size = 4
rack.quality_affects_inventory_size = false
data:extend{rack}

local enabled = settings.startup['tg-enable-railway-postal-service'].value
local art = '__transportation-galore__/railway-postal-service/art/'
local tech = {type='technology', name='tg-railway-postal-service', icon=art..'railway-postal-service.png', icon_size=256,
  enabled=enabled, hidden=not enabled, prerequisites={'automated-rail-transportation'}, effects={},
  unit={count=50, time=20, ingredients={{'automation-science-pack',1},{'logistic-science-pack',1}}}}
local connector = {points={wire={red={-.7,-.98}, green={.7,-.98}}, shadow={red={-.11,-.28}, green={1.29,-.28}}}}
local station = {type='container', name='tg-postal-station', flags={'placeable-player','player-creation'},
  max_health=300, inventory_size=1, quality_affects_inventory_size=false, direction_count=4,
  selection_box={{-1,-1},{1,1}}, collision_box={{-.86,-.86},{.86,.86}},
  circuit_connector={connector,connector,connector,connector}, circuit_wire_max_distance=9,
  radius_visualisation_specification={sprite={filename=art..'target.png', size=128, scale=.5},
    distance=1, offset={0,-3}}, picture={layers={
      {filename=art..'base-shadow.png',size=192,shift={.5,0},draw_as_shadow=true},
      {filename=art..'base.png',size=256,scale=.5}}}}
station.icon, station.icon_size = art..'station.png', 64
station.minable = {mining_time=.5, result=station.name}
local item = table.deepcopy(data.raw.item['steel-chest'])
item.name, item.place_result, item.hidden = station.name, station.name, not enabled
item.icon, item.icon_size, item.icons = station.icon, 64, nil
item.order = item.order..'-z[postal]'
local select = {mode={'any-entity'},entity_filters=require('railway-postal-service.hosts'),
  border_color={.3,1,.6},cursor_box_type='entity'}
local kit = {type='selection-tool',name='tg-postal-rack-kit',icon=art..'wagon.png',icon_size=64,
  subgroup='train-transport',order='c[rolling-stock]-z[postal]',stack_size=1,hidden=not enabled,
  select=select,alt_select=select}
data:extend{station,item,kit,{type='custom-input',name='tg-open-postal-rack',key_sequence='',
  linked_game_control='open-gui',consuming='none'}}
for _, name in ipairs{station.name,kit.name} do
  local ingredients = {{type='item',name='steel-plate',amount=2},{type='item',name='electronic-circuit',amount=2}}
  if name==station.name then
    ingredients[3] = {type='item',name='inserter',amount=1}
    ingredients[4] = {type='item',name='iron-gear-wheel',amount=2}
  end
  data:extend{{type='recipe',name=name,enabled=false,hidden=not enabled,
    ingredients=ingredients, results={{type='item',name=name,amount=1}}}}
  if enabled then table.insert(tech.effects,{type='unlock-recipe',recipe=name}) end
end
data:extend{tech, {type='shortcut',name='tg-postal-manager',action='lua',icon=art..'wagon.png',icon_size=64,
  small_icon=art..'wagon.png',small_icon_size=64}}
data:extend{{type='sprite',name='tg-postal-tower-shadow',filename=art..'tower-shadow.png',size=192}}
for name, size in pairs{rack=320,send=128,receive=128,bag=128,stowed=128,tower=384} do
  data:extend{{type='sprite',name='tg-postal-'..name,filename=art..name..'.png',size=size,scale=.5}}
end
for d in ('nesw'):gmatch('.') do
  for _, suffix in ipairs{'','-shadow'} do
    local name = d..suffix
    data:extend{{type='animation',name='tg-postal-'..name,filename=art..name..'.png',
      size=suffix=='' and 384 or 192,scale=suffix=='' and .5 or 1,
      frame_count=9,line_length=9,allow_reducing_frames=false}}
  end
end