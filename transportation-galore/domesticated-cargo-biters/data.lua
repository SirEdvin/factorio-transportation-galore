local enabled=settings.startup['tg-enable-cargo-biters'].value
local art='__transportation-galore__/domesticated-cargo-biters/art/'
local bays={provider='loader',requester='unloader'}
local chests=data.raw['logistic-container']
local storage={provider=chests['passive-provider-chest'],requester=chests['requester-chest']}
local function icon(role) return art..(bays[role] or role)..'-icon.png' end
local chest_side={provider=-1,requester=1}
local function bay_icon(p,role)
  if not bays[role] then return end
  p.icons={{icon=icon(role),icon_size=64},{icon=storage[role].icon,icon_size=64,scale=.225,shift={8*chest_side[role],7}}}
  p.icon,p.icon_size=nil,nil
end
local prefix='tg-biter-'
local tech='tg-cargo-biters'
local unlocks={}
local reach=require('domesticated-cargo-biters.coverage')
local function item(role,size,place)
  local name=prefix..role
  local prototype={type=role=='worker' and 'item-with-tags' or 'item',name=name,
    icon=icon(role=='worker' and 'walk' or role),icon_size=64,stack_size=size,
    subgroup='transport',order='z[colony]-'..role,hidden=not enabled,
    localised_name=place and {'entity-name.'..name} or nil,place_result=place and enabled and name or nil,
    weight=role=='feed' and 1000 or nil}
  bay_icon(prototype,role)
  data:extend{prototype}
end
local function recipe(role,ingredients,product,count,chem,effects)
  local name=prefix..role
  local input={}
  for _,i in ipairs(ingredients) do input[#input+1]={type=i[3] or 'item',name=i[1],amount=i[2]} end
  data:extend{{type='recipe',name=name,enabled=false,hidden=not enabled,energy_required=chem and 2 or 1,
    categories=chem and {'chemistry'} or {'crafting'},ingredients=input,auto_recycle=not product,
    results={{type='item',name=product or name,amount=count or 1}},
    allow_productivity=false,allow_quality=(product or name)~='tg-biter-feed'}}
  local list=effects or unlocks
  list[#list+1]={type='unlock-recipe',recipe=name}
end
local function hardware(role,steel,gears,green,red,batteries)
  local ingredients={{'steel-plate',steel},{'iron-gear-wheel',gears},{'advanced-circuit',red}}
  if green>0 then ingredients[#ingredients+1]={'electronic-circuit',green} end
  if batteries then ingredients[#ingredients+1]={'battery',batteries} end
  if role=='nest' then ingredients[#ingredients+1]={'tg-biter-egg',2} end
  recipe(role,ingredients)
end
local function animation(role,size)
  data:extend{{type='animation',name=prefix..role,filename=art..role..'.png',size=size,scale=.5,
    frame_count=8,line_length=8,allow_reducing_frames=false}}
end
-- The expansion loads after this mod. Refer to its art only when enabled.
local function station(role,size)
  local still,active={},{}
  local age=mods['space-age']
  local function layer(path,k,dy,frames,shadow,tint)
    local img=util.sprite_load(path,{scale=k*.5,multiply_shift=k,shift={0,dy},draw_as_shadow=shadow,tint=tint})
    if not (tint and age) then still[#still+1]=img end
    if frames and not shadow then
      local motion=table.deepcopy(img)
      motion.frame_count=frames
      if frames==7 then motion.frame_sequence={1,2,3,4,5,6,7,7,7,7,6,5,4,3,2,1}
      elseif frames==32 then motion.frame_sequence={1,3,5,7,9,11,13,15,17,19,21,23,25,27,29,31}
      else motion.frame_sequence={1,5,9,13,17,21,25,29,33,37,41,45,49,53,57,61} end
      active[#active+1]=motion
    end
  end
  if age then
    local function part(path,frames,shadow,tint)
      local k=role=='nest' and .56 or .54
      layer('__space-age__/graphics/entity/'..path,k,role=='nest' and -.1 or -.24,frames,shadow,tint)
    end
    if role=='nest' then
      part('captive-spawner/captive-anim',32)
      part('captive-spawner/captive-shadow',nil,true)
      part('captive-spawner/captive-fluids',32,false,{.34,.53,.06,1})
    end
  elseif role=='nest' then
    layer('__base__/graphics/entity/spawner/spawner-idle',.47,-.15,7)
    layer('__base__/graphics/entity/spawner/spawner-idle-mask',.47,-.15,7,false,data.raw['unit-spawner']['biter-spawner'].graphics_set.animations[1].layers[2].tint)
    layer('__base__/graphics/entity/spawner/spawner-idle-shadow',.47,-.15,nil,true)
  end
  local file=art..(bays[role] or role)..'.png'
  still[#still+1]={filename=file,size=size,scale=.5}
  if bays[role] then
    -- The small ground pad beside the ramp is part of the Blender frame.
    local lid=storage[role].robot_door.animation.layers[1]
    still[#still+1]={filename=lid.filename,width=lid.width,height=lid.height,scale=.335,shift={.625*chest_side[role],.20}}
  end
  if role=='requester' then
    active[1]={filename=art..'pull.png',size=size,scale=.5,frame_count=28,line_length=7,allow_reducing_frames=false}
  else
    active[#active+1]={filename=file,size=size,scale=.5,x=size,frame_count=16,line_length=16,allow_reducing_frames=false}
  end
  data:extend{{type='animation',name=prefix..role,layers=active}}
  return {layers=still}
end
for _,role in ipairs{'nest','provider','requester','wreck'} do
  local wreck=role=='wreck'
  local name=prefix..role
  local half=role=='nest' and 1.5 or wreck and .5 or 1
  local r=half-.14
  local size=64*(half*2+2)
  local body={type='container',name=name,icon=icon(role),icon_size=64,max_health=role=='nest' and 600 or 240,
    flags={'placeable-player','player-creation','hide-alt-info'},inventory_size=wreck and 32 or role=='nest' and 64 or 8,
    inventory_type='with_bar',quality_affects_inventory_size=false,collision_box={{-r,-r},{r,r}},
    selection_box={{-half,-half},{half,half}},picture=wreck and {filename=art..role..'.png',size=size,scale=.5} or station(role,size)}
  if storage[role] then
    local chest=storage[role]
    -- A passive provider's Enable if can turn robot pickups back on.
    if role=='requester' then
      body.type,body.logistic_mode='logistic-container',chest.logistic_mode
      body.render_not_in_network_icon=false
      body.trash_inventory_size=0
    end
    body.open_sound,body.close_sound=chest.open_sound,chest.close_sound
    body.default_empty_slots_signal=chest.default_empty_slots_signal
    bay_icon(body,role)
  end
  if wreck then
    table.insert(body.flags,'not-blueprintable')
    body.minable={mining_time=.35,results={}}
    body.create_ghost_on_death=false
  else
    if not enabled then table.insert(body.flags,'no-automated-item-insertion') end
    body.minable={mining_time=.35,result=name}
    body.placeable_by={item=name,count=1}
    item(role,20,true)
    local x=half==1 and .78 or 1.24
    body.circuit_wire_max_distance=9
    body.circuit_connector={{points={wire={red={-x,-.97},green={x,-.97}},shadow={red={.65-x,.14},green={.65+x,.14}}}}}
    if role=='nest' then
      body.radius_visualisation_specification={distance=reach,draw_in_cursor=true,draw_on_selection=false,
        sprite={filename=art..'coverage.png',size=1040,scale=reach*64/1040}}
    end
  end
  data:extend{body}
end
local safe=require('private-entity')('container','tg-biter-cache')
safe.inventory_size,safe.quality_affects_inventory_size=32,false
data:extend{safe}
item('saddle',50); item('broken',20); item('feed',200); item('worker',1)
item('egg',20)
local egg=data.raw.item['tg-biter-egg']
-- The expansion owns its shell texture. The fracture uses the same canvas in both editions.
egg.icons={
  {icon=mods['space-age'] and '__space-age__/graphics/icons/biter-egg.png' or egg.icon,icon_size=64},
  {icon=art..'egg-crack.png',icon_size=64}
}
egg.icon=nil
if feature_flags.spoiling then
  egg.spoil_ticks=432000
  egg.quality_affects_spoil_ticks=false
else
  data:extend{{type='recipe',name='tg-biter-discard-egg',icons=egg.icons,
    subgroup='transport',enabled=enabled,hidden=not enabled,allow_productivity=false,allow_quality=false,
    auto_recycle=false,ingredients={{type='item',name=egg.name,amount=1}},results={}}}
end
-- Map generation is only known at runtime, so research must not grant this unconditionally.
recipe('egg',{{'tg-biter-feed',50},{'petroleum-gas',200,'fluid'},{'water',500,'fluid'}},egg.name,1,true,{})
local synthesis=data.raw.recipe[egg.name]
synthesis.localised_name={'recipe-name.tg-biter-egg'}
synthesis.allow_quality=false
synthesis.energy_required=30
hardware('nest',30,25,0,36)
hardware('provider',8,4,3,4)
hardware('requester',8,4,3,4)
hardware('saddle',5,3,3,5,2)
recipe('repair',{{'tg-biter-broken',1},{'steel-plate',2},{'advanced-circuit',2},{'battery',1}},'tg-biter-saddle')
recipe('feed',{{'coal',1},{'petroleum-gas',20,'fluid'},{'water',40,'fluid'}},nil,5,true)
recipe('fish-feed',{{'raw-fish',1}},'tg-biter-feed',10)
local fish=data.raw.recipe['tg-biter-fish-feed']
fish.icon='__base__/graphics/icons/fish.png'
fish.localised_name={'recipe-name.tg-biter-fish-feed'}
local function research(name,needs,effects,blue)
  local science={{'automation-science-pack',1},{'logistic-science-pack',1}}
  if blue then science[3]={'chemical-science-pack',1} end
  data:extend{{type='technology',name=name,icon=art..name:sub(4)..'.png',icon_size=256,enabled=enabled,hidden=not enabled,
    prerequisites=needs,effects=enabled and effects or {},unit={count=blue and 100 or 60,time=30,ingredients=science}}}
end
research(tech,{'oil-processing','battery','steel-processing','advanced-circuit'},unlocks)
research('tg-biter-capacity',{tech,'chemical-science-pack'},{{type='nothing',effect_description={'tg-biter.upgrade'}}},true)
if mods['space-age'] then
  local effects={}
  recipe('culture',{{'nutrients',5}},'tg-biter-feed',5,false,effects)
  research('tg-biter-culture',{tech,'agriculture'},effects)
end
-- The cinch turns with the back; the load sits level on the swivel above it.
local gait=table.deepcopy(data.raw.unit['medium-biter'].run_animation)
local stride=gait.layers[1]
table.insert(gait.layers,{filename=art..'cinch.png',size=192,scale=.5,shift={0,-1.16},
  direction_count=16,line_length=8,frame_count=1,repeat_count=stride.frame_count})
local blank=util.empty_sprite()
blank.direction_count,blank.frame_count=1,1
data:extend{{type='unit',name='tg-cargo-biter',icon=icon('walk'),icon_size=64,
  flags={'placeable-player','placeable-off-grid','not-blueprintable','not-deconstructable','not-repairable'},
  max_health=180,resistances={{type='physical',decrease=4,percent=20},{type='acid',percent=25}},
  collision_box={{-.21,-.21},{.21,.21}},selection_box={{-.5,-.55},{.5,.5}},
  has_belt_immunity=true,can_open_gates=true,affected_by_tiles=false,
  movement_speed=.05,rotation_speed=.08,distance_per_frame=.108,run_animation=gait,
  vision_distance=0,max_pursue_distance=0,min_pursue_time=0,distraction_cooldown=3600,
  -- Native separation locks opposing workers nose-to-nose on a shared approach.
  ai_settings={join_attacks=false,do_separation=false,destroy_when_commands_fail=false,allow_try_return_to_spawner=false},
  attack_parameters={type='projectile',range=0,cooldown=3600,ammo_category='melee',animation=blank,
    ammo_type={target_type='entity',action={type='direct',action_delivery={type='instant'}}}}}}
for _,role in ipairs{'walk','haul','tired','spent'} do animation(role,192) end
data:extend{{type='custom-input',name='tg-biter-rescue',key_sequence='CONTROL + SHIFT + B'}}
