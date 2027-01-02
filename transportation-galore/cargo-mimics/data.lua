local enabled=settings.startup['tg-enable-cargo-mimics'].value
local bay,chest='tg-mimic-bay','tg-cargo-mimic'
local private=require('private-entity')
local function file(name) return '__transportation-galore__/cargo-mimics/art/'..name..'.png' end
local function layer(name,shadow)
  return {filename=file(name),size=192,scale=.5,draw_as_shadow=shadow}
end
local steel=data.raw.container['steel-chest'].picture
local points={wire={red={.34,-.16},green={.34,.08}},shadow={red={.4,.15},green={.4,.25}}}
local effects={}
data:extend{{type='custom-input',name='tg-open-mimic',key_sequence='',linked_game_control='open-gui',consuming='none'}}
local function part(name,seconds,plates,circuits,advanced)
  local visitor=name==chest
  local icon=file(visitor and 'mimic-icon' or 'bay-icon')
  local e={type='container',name=name,icon=icon,icon_size=64,max_health=200,
    flags={'placeable-player','player-creation','hide-alt-info'},inventory_type='with_bar',
    inventory_size=visitor and 48 or 0,quality_affects_inventory_size=false,
    collision_box={{-.35,-.35},{.35,.35}},selection_box={{-.5,-.5},{.5,.5}},
    collision_mask={layers=visitor and {player=true} or {object=true,item=true,water_tile=true}},
    minable={mining_time=.35,result=name},placeable_by={item=name,count=1},
    create_ghost_on_death=false}
  -- Keep the terminal strip clickable and draw the platform beneath the chest.
  if visitor then
    e.picture=table.deepcopy(steel)
    e.selection_box[2][1],e.selection_priority=.18,70
  else
    e.picture=layer('bay-shadow',true)
    e.draw_stateless_visualisations_in_ghost=true
    e.stateless_visualisation={animation=layer('bay',false),render_layer='lower-object'}
    e.circuit_connector,e.circuit_wire_max_distance={{points=points}},9
    e.flags[#e.flags+1]='no-automated-item-removal'
  end
  if not visitor or not enabled then e.flags[#e.flags+1]='no-automated-item-insertion' end
  data:extend{e,{type='item',name=name,subgroup='transport',order='z[mimic]-'..name,
    localised_name={'entity-name.'..name},localised_description={'entity-description.'..name},
    icon=icon,icon_size=64,stack_size=visitor and 10 or 50,hidden=not enabled,place_result=enabled and name or nil},
    {type='recipe',name=name,enabled=false,hidden=not enabled,energy_required=seconds,
      ingredients={{type='item',name=visitor and 'steel-chest' or 'steel-plate',amount=plates},
        {type='item',name='electronic-circuit',amount=circuits},{type='item',name='advanced-circuit',amount=advanced}},
      results={{type='item',name=name,amount=1}},allow_productivity=false}}
  if enabled then effects[#effects+1]={type='unlock-recipe',recipe=name} end
end
part(bay,5,4,10,2)
part(chest,30,5,100,50)
data:extend{{type='technology',name='tg-cargo-mimics',enabled=enabled,hidden=not enabled,
  prerequisites={'steel-processing','advanced-circuit','circuit-network'},effects=effects,
  icon=file('research'),icon_size=256,
  unit={count=100,time=30,ingredients={{'automation-science-pack',1},{'logistic-science-pack',1}}}}}
local pack=private('container','tg-mimic-pack')
-- Salvage is an accessible dead end, never another inserter target or craft.
data:extend{{type='container',name='tg-mimic-salvage',icon=data.raw.item['steel-chest'].icon,icon_size=64,
  flags={'placeable-off-grid','not-blueprintable','not-deconstructable','no-automated-item-insertion',
    'no-automated-item-removal','hide-alt-info'},hidden=true,inventory_size=49,quality_affects_inventory_size=false,
  max_health=200,collision_mask={layers={}},collision_box={{-.2,-.2},{.2,.2}},
  selection_box={{-.5,-.5},{.5,.5}},selection_priority=80,minable={mining_time=.35,results={}},
  picture=table.deepcopy(data.raw.container['steel-chest'].picture)}}
pack.inventory_size,pack.quality_affects_inventory_size=48,false
local port=private('constant-combinator','tg-mimic-port')
port.picture,port.draw_circuit_wires,port.circuit_wire_max_distance=nil,false,9
port.circuit_wire_connection_points={points,points,points,points}
port.activity_led_light_offsets={{0,0},{0,0},{0,0},{0,0}}
local blank=util.empty_sprite()
blank.direction_count,blank.frame_count=1,1
data:extend{pack,port,{type='unit',name='tg-mimic-walker',icon=file('mimic-icon'),icon_size=64,
  flags={'placeable-player','placeable-off-grid','not-blueprintable','not-deconstructable','not-repairable'},
  minable={mining_time=.35,result=chest},
  max_health=200,collision_box={{-.22,-.22},{.22,.22}},selection_box={{-.5,-.5},{.5,.5}},
  has_belt_immunity=true,can_open_gates=true,affected_by_tiles=false,
  movement_speed=.15,rotation_speed=.12,distance_per_frame=.15,
  run_animation=table.deepcopy(blank),
  vision_distance=0,max_pursue_distance=0,min_pursue_time=0,distraction_cooldown=3600,
  ai_settings={join_attacks=false,do_separation=false,destroy_when_commands_fail=false,allow_try_return_to_spawner=false},
  attack_parameters={type='projectile',range=0,cooldown=3600,ammo_category='melee',animation=blank,
    ammo_type={target_type='entity',action={type='direct',action_delivery={type='instant'}}}}}}

-- Raise the installed chest, not a second model. Native shadow masks would
-- render opaque outside the entity shadow pass, so use the projected shadow.
local function pose(name,rise)
  local layers={}
  if rise>0 then layers[1]=layer(name,false) end
  for _,sprite in ipairs(steel.layers or {steel}) do
    if not sprite.draw_as_shadow then
      local body=table.deepcopy(sprite)
      body.shift=util.add_shift(body.shift,{0,-.30*rise})
      layers[#layers+1]=body
    end
  end
  local shade=layer(name..'-shadow',false)
  shade.type,shade.name='sprite','tg-mimic-'..name..'-shadow'
  data:extend{{type='sprite',name='tg-mimic-'..name,layers=layers},shade}
end
for i=0,12 do pose('lift-'..i,i/12) end
for d=0,7 do for i=0,15 do pose('walk-'..d..'-'..i,1) end end
