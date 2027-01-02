local cfg=require('factory-organism.settings')
local private=require('private-entity')
local name,enabled=cfg.name,cfg.enabled
local art='__transportation-galore__/factory-organism/art/'
-- Keep the same bounds for partial, complete and pulsing exposures. Native
-- cropping otherwise shifts the fibres when the last partial layer retires.
for _,shape in ipairs(require('factory-organism.tissue')) do
  for k=0,12 do
    data:extend{{type='sprite',name='tg-organism-'..shape..k,
      filename=art..shape..'.png',flags={'no-crop'},
      x=k%3*640,y=math.floor(k/3)*384,width=640,height=384,scale=.5}}
  end
end

data:extend{{type='sprite',name='tg-organism-vein',filename=art..'vein.png',
  width=512,height=128,scale=.5,flags={'no-crop'}}}
for shape,patches in pairs(require('factory-organism.layers')) do
  for i,r in ipairs(patches) do
    for k=0,11 do
      data:extend{{type='sprite',name='tg-organism-sprout-'..shape..'-'..((i-1)*12+k+1),
        filename=art..'sprout-'..shape..'.png',x=k*r[2],y=r[1],width=r[2],height=r[3],
        scale=.5,flags={'no-crop'}}}
    end
  end
end

-- The native sprite is the common opaque interior for ghosts and placement.
-- The entity-bound heartbeat supplies the complete pose, including its shadow.
local function heart(k)
  return {filename='__transportation-galore__/factory-organism/art/heart.png',x=320*k,size=320,scale=.5}
end
for k=0,3 do
  local frame=heart(k)
  frame.name='tg-organism-heart-'..k;frame.type='sprite'
  data:extend{frame}
end
local core=table.deepcopy(data.raw['arithmetic-combinator']['arithmetic-combinator'])
core.name=name
core.radius_visualisation_specification={distance=16,draw_in_cursor=true,draw_on_selection=false,
  sprite={filename=art..'reach.png',size=1024,scale=1}}
core.sprites={north=heart(4),east=heart(4),south=heart(4),west=heart(4)}
core.activity_led_sprites=nil
core.frozen_patch=nil
core.water_reflection=nil
for _,op in ipairs{'and','divide','left_shift','minus','modulo','multiply','or','plus','power','right_shift','xor'} do
  core[op..'_symbol_sprites']=nil
end
core.flags={'placeable-player','player-creation','hide-alt-info'}
core.fast_replaceable_group=nil
core.max_health=400
core.minable={mining_time=.5,result='iron-gear-wheel',count=5}
core.placeable_by=enabled and {item=name,count=1} or nil
core.collision_box={{-1.42,-1.42},{1.42,1.42}}
core.selection_box={{-1.5,-1.5},{1.5,1.5}}
core.energy_source={type='void'}
core.working_sound=nil
core.icon='__transportation-galore__/factory-organism/art/core-icon.png'
core.icon_size=64
local ingredients={}
for _,v in ipairs{{'raw-fish',10},{'wood',20},{'electronic-circuit',10},{'iron-gear-wheel',5}} do
  ingredients[#ingredients+1]={type='item',name=v[1],amount=v[2]}
end
-- Independent output wires need separate constant combinators for the five readings.
local meter=private('constant-combinator','tg-organism-meter')
local points={wire={red={0,0},green={0,0}},shadow={red={0,0},green={0,0}}}
meter.picture,meter.draw_circuit_wires,meter.circuit_wire_max_distance=nil,false,9
meter.circuit_wire_connection_points={points,points,points,points}
meter.activity_led_light_offsets={{0,0},{0,0},{0,0},{0,0}}
data:extend{core,meter,
  {type='item',name=name,icon=core.icon,subgroup='transport',order='z[organism]',stack_size=10,
   hidden=not enabled,place_result=enabled and name or nil,auto_recycle=false,
   localised_name={'entity-name.'..name},localised_description={'entity-description.'..name}},
  {type='recipe',name=name,enabled=false,hidden=not enabled,energy_required=15,ingredients=ingredients,
   results={{type='item',name=name,amount=1}},allow_productivity=false,auto_recycle=false}}

local function technology(id,icon,prerequisites,level,effects)
  local packs={{'automation-science-pack',1},{'logistic-science-pack',1}}
  if level>=2 then packs[3]={'chemical-science-pack',1} end
  if level>=3 then packs[4]={'production-science-pack',1} end
  data:extend{{type='technology',name=id,icon=icon,icon_size=256,
    enabled=enabled,hidden=not enabled,prerequisites=prerequisites,effects=effects,
    unit={count=50*2^level,time=20,ingredients=packs}}}
end
technology(name,'__transportation-galore__/factory-organism/art/organism.png',{'logistic-science-pack','automation-2'},0,
  enabled and {{type='unlock-recipe',recipe=name}} or {})
for _,branch in ipairs{'metabolism','growth'} do
  local levels=cfg.levels[branch]
  for level=1,#levels-1 do
    local previous=level==1 and name or cfg.tech(branch,level-1)
    local science=level==2 and 'chemical-science-pack' or level==3 and 'production-science-pack' or nil
    local icon='__transportation-galore__/factory-organism/art/'..branch..'-'..level..'.png'
    technology(cfg.tech(branch,level),icon,
      {previous,science},level,{{type='nothing',effect_description={'tg-organism.'..branch,tostring(levels[level+1])}}})
  end
end
