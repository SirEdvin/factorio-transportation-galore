-- Disposable test geometry only. No prototypes from this file ship in the mod.
local function container(name,slots,layers)
  local e={type='container',name=name,icon='__base__/graphics/icons/steel-chest.png',icon_size=64,
    localised_name={'' ,slots==0 and 'Resting bay (probe)' or 'Cargo Mimic (probe)'},
    flags={'placeable-player','player-creation'},max_health=200,inventory_type='with_bar',
    inventory_size=slots,quality_affects_inventory_size=false,collision_mask={layers=layers},
    collision_box={{-.35,-.35},{.35,.35}},selection_box={{-.5,-.5},{.5,.5}},
    minable={mining_time=.2,result=name},placeable_by={item=name,count=1}}
  data:extend{e,{type='item',name=name,icon=e.icon,icon_size=64,subgroup='transport',
    stack_size=50,place_result=name}}
  return e
end
local bay=container('tg-test-bay',0,{object=true,item=true,water_tile=true})
bay.picture={filename=bay.icon,size=64,scale=.48,draw_as_shadow=true,shift={0,.12}}
bay.circuit_connector={{points={wire={red={.34,-.16},green={.34,.08}},shadow={red={.4,.15},green={.4,.25}}}}}
bay.circuit_wire_max_distance=9
bay.flags[#bay.flags+1]='no-automated-item-insertion'
bay.flags[#bay.flags+1]='no-automated-item-removal'
local chest=container('tg-test-visitor',48,{player=true})
chest.picture=data.raw.container['steel-chest'].picture
-- Reserve the right-hand terminal for wiring, even with a visitor.
chest.selection_box={{-.5,-.5},{.18,.5}}
chest.selection_priority=70
local bag=require('__transportation-galore__.private-entity')('container','tg-test-pack')
bag.inventory_size,bag.quality_affects_inventory_size=48,false
local walker=table.deepcopy(data.raw.unit['small-biter'])
walker.name,walker.movement_speed='tg-test-walker',.15
walker.loot,walker.corpse,walker.dying_explosion=nil,nil,nil
data:extend{bag,walker}
