local enabled=settings.startup['tg-enable-quantum-exchange-chambers'].value
local chamber,block='tg-quantum-exchange-chamber','tg-counterweight'
local art='__transportation-galore__/quantum-exchange/art/'
local icon=art..'chamber-icon.png'
local points={wire={red={-.98,.85},green={.98,.85}},shadow={red={-.51,1.3},green={1.45,1.3}}}
local flags={'placeable-player','player-creation','hide-alt-info'}
if not enabled then flags[#flags+1]='no-automated-item-insertion' end
data:extend{
  {type='container',name=chamber,icon=icon,icon_size=64,flags=flags,max_health=600,
    minable={mining_time=.5,result=chamber},inventory_type='with_weight_limit',inventory_size=8,
    inventory_weight_limit=1000000,quality_affects_inventory_size=false,
    collision_box={{-1.42,-1.42},{1.42,1.42}},selection_box={{-1.5,-1.5},{1.5,1.5}},
    circuit_wire_max_distance=9,circuit_connector={{points=points}},
    picture={layers={{filename=art..'chamber.png',size=384,scale=.5},
      {filename=art..'shadow.png',size=384,scale=.5,draw_as_shadow=true}}}},
  {type='item',name=chamber,icon=icon,icon_size=64,hidden=not enabled,subgroup='transport',
    order='z[quantum]-a',stack_size=10,place_result=enabled and chamber or nil,localised_name={'entity-name.'..chamber}},
  {type='item',name=block,icon=art..'weight.png',icon_size=64,hidden=not enabled,subgroup='transport',
    order='z[quantum]-b',stack_size=100,weight=10000},
  {type='animation',name='tg-quantum-shutters',filename=art..'shutters.png',size=96,scale=.5,
    frame_count=36,line_length=6,allow_reducing_frames=false},
  {type='animation',name='tg-quantum-rings',filename=art..'rings.png',size=192,scale=.5,
    frame_count=24,line_length=8,allow_reducing_frames=false},
}

local effects={}
local function recipe(name,bill)
  local ingredients={}
  for _,part in ipairs(bill) do ingredients[#ingredients+1]={type='item',name=part[1],amount=part[2]} end
  data:extend{{type='recipe',name=name,enabled=false,hidden=not enabled,ingredients=ingredients,
    results={{type='item',name=name,amount=1}},allow_productivity=false,energy_required=name==block and .5 or 10}}
  if enabled then effects[#effects+1]={type='unlock-recipe',recipe=name} end
end
recipe(chamber,{{'steel-plate',45},{'copper-cable',100},{'electric-engine-unit',5},{'accumulator',3},{'processing-unit',4}})
recipe(block,{{'steel-plate',1}})
data:extend{{type='technology',name='tg-quantum-exchange',enabled=enabled,hidden=not enabled,
  prerequisites={'logistic-robotics','processing-unit','electric-energy-accumulators'},effects=effects,
  icon=art..'quantum-exchange.png',icon_size=256,unit={count=200,time=30,ingredients={{'automation-science-pack',1},
    {'logistic-science-pack',1},{'chemical-science-pack',1}}}}}

if mods['space-age'] then
  data:extend{{type='technology',name='tg-quantum-planetary',enabled=enabled,hidden=not enabled,
    prerequisites={'tg-quantum-exchange','electromagnetic-science-pack'},
    icons={
      {icon='__base__/graphics/icons/starmap-planet-nauvis.png',icon_size=512,scale=.103,shift={-29,-24}},
      {icon='__space-age__/graphics/icons/starmap-planet-vulcanus.png',icon_size=512,scale=.103,shift={27,-34}},
      {icon=art..'quantum-planetary.png',icon_size=256,scale=.445,shift={0,27}}
    },
    effects={{type='nothing',effect_description={'tg-q.unlock'}}},
    unit={count=200,time=30,ingredients={{'automation-science-pack',1},{'logistic-science-pack',1},
      {'chemical-science-pack',1},{'space-science-pack',1},{'electromagnetic-science-pack',1}}}}}
end

local private=require('private-entity')
local bank=private('electric-energy-interface','tg-quantum-bank')
bank.gui_mode,bank.energy_production,bank.energy_usage='none','0W','0W'
bank.energy_source={type='electric',drain='0W',usage_priority='secondary-input',buffer_capacity='10MJ',
  input_flow_limit=enabled and '1MW' or '0W',output_flow_limit='0W'}
local out=private('constant-combinator','tg-quantum-port')
out.picture,out.draw_circuit_wires,out.circuit_wire_max_distance=nil,false,9
out.circuit_wire_connection_points={points,points,points,points}
out.activity_led_light_offsets={{0,0},{0,0},{0,0},{0,0}}
data:extend{bank,out}
