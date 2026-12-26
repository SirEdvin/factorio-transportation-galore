local private = require('private-entity')
local enabled = settings.startup['tg-enable-clockwork-couriers'].value
local art = '__transportation-galore__/clockwork-couriers/art/'
local basket = private('container','tg-beetle-basket')
basket.inventory_size, basket.quality_affects_inventory_size = 1, false
local beetle = {
  type='car', name='tg-beetle', max_health=40, weight=40,
  flags={'placeable-player','player-creation','not-blueprintable','no-copy-paste','hide-alt-info',
    'no-automated-item-insertion','no-automated-item-removal','no-logistic-connection'},
  allow_passengers=false, allow_remote_driving=false, has_belt_immunity=true, create_ghost_on_death=false,
  collision_box={{-.29,-.29},{.29,.29}}, selection_box={{-.38,-.38},{.38,.38}},
  energy_source={type='void'}, consumption='1W', effectivity=1, inventory_size=0,
  rotation_speed=.01, rotation_snap_angle=.01, energy_per_hit_point=1,
  braking_force=1, friction_force=.001,
}
for _,kw in ipairs{80,160,320} do
  local drive = private('electric-energy-interface',kw==80 and 'tg-beetle-drive' or 'tg-beetle-drive-'..kw)
  drive.energy_source = {type='electric',buffer_capacity='3200kJ',input_flow_limit=enabled and kw..'kW' or '0W',
    output_flow_limit='0W',usage_priority='secondary-input',drain='0W'}
  drive.energy_production, drive.energy_usage, drive.gui_mode = '0W','0W','none'
  data:extend{drive}
end
local output = private('constant-combinator','tg-beetle-output')
output.picture, output.draw_circuit_wires, output.circuit_wire_max_distance = nil,false,9
local points = {wire={red={-.37,-.25},green={.37,-.25}},shadow={red={0,.25},green={.74,.25}}}
output.circuit_wire_connection_points = {points,points,points,points}
output.activity_led_light_offsets = {{0,0},{0,0},{0,0},{0,0}}
local salvage = private('container','tg-beetle-salvage')
salvage.inventory_size, salvage.quality_affects_inventory_size = 16,false
data:extend{basket,output,salvage}

local root={type='technology',name='tg-clockwork-couriers',icon=art..'clockwork-couriers.png',icon_size=256,
  enabled=enabled,hidden=not enabled,effects={},research_trigger={type='craft-item',item='iron-gear-wheel',count=4}}
local function machine(role,plates,gears)
  local name = role=='beetle' and 'tg-beetle' or 'tg-beetle-'..role
  local electric = role=='electric'
  local floor = role=='junction' or role=='arrow'
  local body = role=='beetle' and beetle or {
    type='container', name=name, max_health=160, flags={'placeable-player','player-creation','hide-alt-info'},
    inventory_size=floor and 0 or 8, quality_affects_inventory_size=false, direction_count=4,
    inventory_type=(electric or role=='burner') and 'with_filters_and_bar' or 'with_bar',
    collision_mask={layers={object=true,water_tile=true}}, collision_box={{-.4,-.4},{.4,.4}},
    selection_box={{-.5,-.5},{.5,.5}}, selection_priority=65,
    picture={sheet={filename=art..role..'.png',size=128,scale=.5,frames=4}},
  }
  if role=='loader' or role=='unloader' then
    body.picture.sheet.filename=art..'dock.png'
  end
  if body~=beetle and role~='arrow' then
    local connector = {points=points}
    body.circuit_connector={connector,connector,connector,connector}
    body.circuit_wire_max_distance=9
  end
  if not enabled and body~=beetle then table.insert(body.flags,'no-automated-item-insertion') end
  body.minable={mining_time=.25,result=name}
  body.icon,body.icon_size=art..role..'-icon.png',64
  if body==beetle then
    body.radius_visualisation_specification={distance=.5,draw_in_cursor=true,draw_on_selection=false,
      sprite={filename=body.icon,size=64,scale=.5}}
  end
  body.placeable_by={item=name,count=1}
  local ingredients={{type='item',name=electric and 'tg-beetle-burner' or 'iron-plate',amount=plates}}
  if gears then ingredients[2]={type='item',name=electric and 'electronic-circuit' or 'iron-gear-wheel',amount=gears} end
  data:extend{body,{type='item',name=name,icon=body.icon,icon_size=64,subgroup='transport',
    localised_name={'entity-name.'..name},order='z[clockwork]-'..role,stack_size=50,
    hidden=not enabled,place_result=enabled and name or nil},
    {type='recipe',name=name,enabled=false,hidden=not enabled,
      ingredients=ingredients,results={{type='item',name=name,amount=1}}}}
  if enabled then
    local tech=electric and data.raw.technology.electronics or root
    table.insert(tech.effects,{type='unlock-recipe',recipe=name})
  end
end
machine('beetle',4,4)
machine('arrow',1)
machine('junction',2,1)
machine('loader',2,2)
machine('unloader',2,2)
machine('burner',2,4)
machine('electric',1,2)
data:extend{root}

for _,kind in ipairs{'basket','winding','range'} do
  local prefix='tg-beetle-'..kind..'-'
  for level=1,2 do
    local packs={{'automation-science-pack',1}}
    if level==2 then packs[2]={'logistic-science-pack',1} end
    data:extend{{type='technology',name=prefix..level,
      icon=art..kind..'-'..level..'.png',icon_size=256,
      enabled=enabled,hidden=not enabled,prerequisites=level==2 and {prefix..'1','logistic-science-pack'} or {root.name,'automation-science-pack'},
      effects={{type='nothing',effect_description={'tg-beetle.'..kind..'-'..level}}},
      unit={count=25*level,time=level==1 and 15 or 20,ingredients=packs}}}
  end
end

for _,name in ipairs{'walk0','walk1','walk2','walk3','fold0','fold1','fold2','fold3',
    'loader','unloader','wheel','chuck'} do
  local frames=name:sub(1,4)=='walk' and 16 or name:sub(1,4)=='fold' and 8 or name=='chuck' and 48 or 24
  data:extend{{type='animation',name='tg-beetle-'..name,filename=art..name..'.png',size=name=='unloader' and 192 or frames<=16 and 144 or 128,
    shift=name=='unloader' and {0,-.25} or nil,
    scale=.5,frame_count=frames,line_length=8,allow_reducing_frames=false}}
end
data:extend{{type='animation',name='tg-beetle-roller',filename=art..'roller.png',size=128,
  scale=.5,frame_count=4,line_length=4,allow_reducing_frames=false}}
data:extend{{type='animation',name='tg-beetle-sort',filename=art..'sort.png',size=64,
  scale=.5,frame_count=8,line_length=8,allow_reducing_frames=false}}
for d=0,3 do
  for _,kind in ipairs{'jump','shade-jump'} do
    data:extend{{type='sprite',name='tg-beetle-'..kind..d,filename=art..kind..d..'.png',size=144,scale=.5}}
  end
end
data:extend{{type='sprite',name='tg-beetle-turn',filename=art..'turn.png',size=64,scale=.5}}
data:extend{{type='sound',name='tg-beetle-fold',category='game-effect',filename=art..'fold.ogg',volume=.65}}
for name,key in pairs{wind='W',turn='R',panel='G'} do
  data:extend{{type='custom-input',name='tg-beetle-'..name,key_sequence='CONTROL + SHIFT + '..key}}
end