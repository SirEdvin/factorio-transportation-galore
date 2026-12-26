local private=require('private-entity')
local enabled=settings.startup['tg-enable-magnetic-freight-rails'].value
local art='__transportation-galore__/magnetic-freight-rails/art/'
local effects={}
local function part(role,bill,count)
  local name,icon='tg-mag-'..role,art..role..'-icon.png'
  local ingredients={}
  for _,pair in ipairs(bill) do
    ingredients[#ingredients+1]={type='item',name=pair[1],amount=pair[2]}
  end
  local shell=role=='shell'
  data:extend{{type='item',name=name,icon=icon,icon_size=64,hidden=not enabled,
    subgroup='transport',order='z[magnetic]-'..role,stack_size=shell and 10 or 100,
    weight=shell and 50000 or nil,place_result=enabled and not shell and name or nil,
    localised_name=not shell and {'entity-name.'..name} or nil},
    {type='recipe',name=name,ingredients=ingredients,hidden=not enabled,enabled=false,
    results={{type='item',name=name,amount=count or 1}},allow_productivity=false}}
  effects[#effects+1]={type='unlock-recipe',recipe=name}
  if shell then return end
  local station=role=='station'
  local r=station and 1.5 or .5
  local e={type='container',name=name,icon=icon,icon_size=64,max_health=station and 450 or 140,
    flags={'placeable-player','player-creation','hide-alt-info'},placeable_by=enabled and {item=name,count=1} or nil,
    minable={mining_time=.2,result=name},direction_count=4,inventory_size=station and 8 or 0,
    inventory_type='with_bar',quality_affects_inventory_size=false,
    collision_box={{.06-r,.06-r},{r-.06,r-.06}},selection_box={{-r,-r},{r,r}},
    picture={sheet={filename=art..role..'.png',size=station and 320 or 128,scale=.5,frames=4}}}
  if station then
    e.circuit_wire_max_distance,e.circuit_connector=9,{}
    for i=0,3 do
      local function post(x,shadow)
        local y=1.2
        for _=1,i do x,y=-y,x end
        if shadow then return {x+.55,y+.39} end
        return {x,y-.69}
      end
      e.circuit_connector[i+1]={points={wire={red=post(-.2),green=post(.2)},
        shadow={red=post(-.2,true),green=post(.2,true)}}}
    end
    if not enabled then table.insert(e.flags,'no-automated-item-insertion') end
  end
  data:extend{e}
end
part('rail',{{'steel-plate',2},{'iron-gear-wheel',2}},4)
for _,role in ipairs{'diagonal','left','right','arc-left','arc-right','join-left','join-right','crossing'} do
  part(role,{{'tg-mag-rail',2}})
end
for _,role in ipairs{'branch','merge'} do part(role,{{'tg-mag-rail',2},{'advanced-circuit',2}}) end
local function cost(s,g,a,c,m,b)
  local bill={{'steel-plate',s},{'iron-gear-wheel',g},{'advanced-circuit',a},{'electronic-circuit',c}}
  if m then bill[5],bill[6]={'electric-engine-unit',m},{'battery',b} end
  return bill
end
part('station',cost(24,8,40,36,6,12))
part('coil',cost(4,2,12,8,4,8))
part('shell',cost(10,4,4,2))
data:extend{{type='technology',name='tg-magnetic-freight-rails',hidden=not enabled,enabled=enabled,
  icon=art..'magnetic-freight-rails.png',icon_size=256,prerequisites={'robotics','electric-energy-accumulators'},
  effects=enabled and effects or {},unit={count=150,time=30,ingredients={{'automation-science-pack',1},
    {'logistic-science-pack',1},{'chemical-science-pack',1}}}},
  {type='custom-input',name='tg-mag-panel',key_sequence='CONTROL + SHIFT + M'},
  {type='sprite',name='tg-mag-shell',filename=art..'shell.png',size=128,scale=.5},
  {type='sprite',name='tg-mag-shoes',filename=art..'shoes.png',size=128,scale=.5}}
for _,name in ipairs{'boost','regen'} do
  data:extend{{type='animation',name='tg-mag-'..name,filename=art..name..'.png',size=128,
    frame_count=8,line_length=8,scale=.5,allow_reducing_frames=false}}
end
for _,name in ipairs{'feed','bank','launch'} do
  local e=private('electric-energy-interface','tg-mag-'..name)
  local output=name=='bank'
  e.gui_mode,e.energy_production,e.energy_usage='none','0W','0W'
  e.energy_source={type='electric',drain='0W',usage_priority=output and 'primary-output' or 'secondary-input',
    buffer_capacity=output and '600kJ' or name=='launch' and '325kJ' or '3MJ',
    input_flow_limit=enabled and not output and '500kW' or '0W',
    output_flow_limit=enabled and output and '500kW' or '0W'}
  data:extend{e}
end
for _,role in ipairs{'hold','salvage'} do
  local e=private('container','tg-mag-'..role)
  e.inventory_size,e.quality_affects_inventory_size=role=='hold' and 5 or 8,false
  data:extend{e}
end
