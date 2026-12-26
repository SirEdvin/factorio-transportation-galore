local private=require('private-entity')
local enabled=settings.startup['tg-enable-hydraulic-flumes'].value
local art='__transportation-galore__/hydraulic-flumes/art/'
local prefix='tg-flume-'
local unlocks={}
local function icon(role) return art..role..'-icon.png' end
local function part(role,input,count)
  local name=prefix..role
  local place=role~='crate' and role~='steel-crate'
  local legacy=role=='loader' or role=='collector'
  local ingredients={}
  for _,v in ipairs(input) do ingredients[#ingredients+1]={type='item',name=v[1],amount=v[2]} end
  data:extend{{type='item',name=name,icon=icon(role),icon_size=64,stack_size=100,subgroup='transport',
    hidden=legacy or not enabled,order='z[flume]-'..role,localised_name=place and {'entity-name.'..name} or nil,
    place_result=place and enabled and (legacy and prefix..'channel' or name) or nil}}
  if not legacy then
    data:extend{{type='recipe',name=name,hidden=not enabled,enabled=false,ingredients=ingredients,
      results={{type='item',name=name,amount=count or 1}},allow_productivity=false}}
    if role~='advanced-pump' and role~='steel-crate' then unlocks[#unlocks+1]={type='unlock-recipe',recipe=name} end
  end
  if not place then return end
  local picture={sheet={filename=art..role..'-base.png',size=128,scale=.5,frames=4}}
  local body={name=name,icon=icon(role),icon_size=64,max_health=160,
    integration_patch=picture,integration_patch_render_layer='ground-patch',
    flags={'placeable-player','player-creation','hide-alt-info'},
    collision_box={{-.4,-.4},{.4,.4}},selection_box={{-.5,-.5},{.5,.5}},
    minable={mining_time=.2,result=name},placeable_by={item=name,count=1}}
  if role=='pump' or role=='advanced-pump' then
    body.type='storage-tank'
    body.fast_replaceable_group=prefix..'pump'
    if enabled and role=='pump' then body.next_upgrade=prefix..'advanced-pump' end
    body.fluid_box={volume=100,pipe_connections={{position={0,0},direction=defines.direction.west}}}
    body.window_bounding_box={{0,0},{0,0}}
    body.flow_length_in_ticks,body.show_fluid_icon=1,false
    body.pictures={picture=util.empty_sprite()}
  else
    body.type,body.picture,body.direction_count='container',util.empty_sprite(),4
    -- Retain old slot capacity until the configuration migration can stage every stack.
    body.inventory_size=legacy and 8 or 0
    if legacy then
      body.hidden=true
      body.minable.result=prefix..'channel'
      table.insert(body.flags,'no-automated-item-removal')
    end
    body.inventory_type,body.quality_affects_inventory_size='with_bar',false
    if legacy or not enabled then table.insert(body.flags,'no-automated-item-insertion') end
  end
  if role=='sluice' or role=='channel' or body.type=='storage-tank' then
    body.circuit_wire_max_distance,body.circuit_connector=9,{}
    for i=0,3 do
      local function post(y,shadow)
        local x=-.36
        for _=1,i do x,y=-y,x end
        return shadow and {x+.325,y+.23} or {x,y-.325}
      end
      body.circuit_connector[i+1]={points={wire={red=post(-.23),green=post(.23)},
        shadow={red=post(-.23,true),green=post(.23,true)}}}
    end
  end
  data:extend{body}
end
part('channel',{{'iron-plate',1}},2)
part('pump',{{'pipe',4},{'iron-plate',55},{'iron-gear-wheel',66},{'electronic-circuit',12}})
part('advanced-pump',{{'tg-flume-pump',1},{'electric-engine-unit',2},{'advanced-circuit',4}})
part('loader',{})
part('collector',{})
part('sluice',{{'iron-gear-wheel',2},{'electronic-circuit',2}})
for _,role in ipairs{'entrance','exit'} do part(role,{{'tg-flume-channel',1},{'iron-plate',2}}) end
part('crate',{{'wood',1},{'iron-plate',1}},2)
part('steel-crate',{{'steel-plate',1}},2)
data:extend{{type='technology',name='tg-hydraulic-flumes',icon=art..'hydraulic-flumes.png',icon_size=256,
  hidden=not enabled,enabled=enabled,prerequisites={'logistics','fluid-handling'},effects=enabled and unlocks or {},
  unit={count=50,time=30,ingredients={{'automation-science-pack',1},{'logistic-science-pack',1}}}}}

data:extend{
  {type='technology',name='tg-steel-flume-crates',icon=art..'steel-flume-crates.png',icon_size=256,
   hidden=not enabled,enabled=enabled,prerequisites={'tg-hydraulic-flumes','steel-processing'},
   effects=enabled and {{type='unlock-recipe',recipe='tg-flume-steel-crate'}} or {},
   unit={count=50,time=30,ingredients={{'automation-science-pack',1},{'logistic-science-pack',1}}}},
  {type='technology',name='tg-flume-pump-engineering',icon=art..'flume-pump-engineering.png',icon_size=256,
   hidden=not enabled,enabled=enabled,prerequisites={'tg-hydraulic-flumes','electric-engine'},
   effects=enabled and {{type='unlock-recipe',recipe='tg-flume-advanced-pump'}} or {},
   unit={count=100,time=30,ingredients={{'automation-science-pack',1},{'logistic-science-pack',1},{'chemical-science-pack',1}}}},
  {type='technology',name='tg-flume-lubricant',icon=art..'flume-lubricant.png',icon_size=256,
   hidden=not enabled,enabled=enabled,prerequisites={'tg-hydraulic-flumes','lubricant'},
   effects=enabled and {{type='nothing',effect_description={'tg-flume.lubricant-effect'}}} or {},
   unit={count=100,time=30,ingredients={{'automation-science-pack',1},{'logistic-science-pack',1}}}},
}

-- Tank connections share a segment. A separate socket cannot bridge neighboring pipes.
local inlet=private('storage-tank',prefix..'inlet')
inlet.fluid_box={volume=.01,pipe_connections={{position={0,0},direction=defines.direction.east}}}
inlet.window_bounding_box={{0,0},{0,0}}
inlet.flow_length_in_ticks,inlet.show_fluid_icon=1,false
inlet.pictures={picture=inlet.picture};inlet.picture=nil
data:extend{inlet}

local motor=private('electric-energy-interface',prefix..'motor')
motor.energy_source={type='electric',buffer_capacity='30kJ',input_flow_limit=enabled and '120kW' or '0W',
  usage_priority='secondary-input',drain='0W',output_flow_limit='0W'}
motor.gui_mode,motor.energy_production,motor.energy_usage='none','0W','0W'
local float=private('container',prefix..'float')
float.inventory_size,float.quality_affects_inventory_size=2,false
-- A non-colliding chest is always available, even on a completely built-up bank.
local wreck={type='container',name=prefix..'salvage',icon=icon('crate'),icon_size=64,
  inventory_size=12,quality_affects_inventory_size=false,max_health=100,create_ghost_on_death=false,
  collision_mask={layers={}},collision_box={{-.1,-.1},{.1,.1}},selection_box={{-.36,-.36},{.36,.36}},
  selection_priority=70,minable={mining_time=.2,results={}},
  flags={'placeable-player','player-creation','not-blueprintable','no-automated-item-insertion'},
  picture={filename=art..'crate.png',size=128,scale=.5}}
local reserve=private('container',prefix..'reserve')
reserve.inventory_size,reserve.quality_affects_inventory_size=4,false
reserve.inventory_type='with_filters_and_bar'
if enabled then
  reserve.flags={'not-on-map','not-selectable-in-game','not-blueprintable','not-deconstructable',
    'hide-alt-info','no-logistic-connection','not-flammable','placeable-off-grid'}
end
local port=private('constant-combinator',prefix..'port')
local points={wire={red={0,0},green={0,0}},shadow={red={0,0},green={0,0}}}
port.picture,port.draw_circuit_wires,port.circuit_wire_max_distance=nil,false,9
port.circuit_wire_connection_points={points,points,points,points}
port.activity_led_light_offsets={{0,0},{0,0},{0,0},{0,0}}
data:extend{motor,float,reserve,port,wreck,{type='custom-input',name='tg-open-flume-pump',key_sequence='',
  linked_game_control='open-gui',consuming='none'}}
for _,role in ipairs{'bed','dry-bed','dry-bend','dry-return','dry-fork','parked-sluice','rim','elbow-bed','elbow','channel-mark','sluice-mark','sluice-vertical','crate','steel-crate'} do
  data:extend{{type='sprite',name=prefix..role,filename=art..role..'.png',size=128,scale=.5}}
end
for _,role in ipairs{'water','bend'} do
  data:extend{{type='animation',name=prefix..role,filename=art..role..'.png',size=128,scale=.5,
    frame_count=24,line_length=24,allow_reducing_frames=false}}
end
for _,role in ipairs{'entrance','exit','pump','advanced-pump','sluice','scoop','rollers'} do
  for i=0,3 do
    local name=i==0 and role or role..'-'..i
    local part={type='sprite',name=prefix..name,filename=art..name..'.png',size=128,scale=.5}
    if role~='entrance' and role~='exit' then
      part.type,part.frame_count,part.line_length,part.allow_reducing_frames='animation',8,8,false
    end
    data:extend{part}
  end
end
