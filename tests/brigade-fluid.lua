-- Disposable contact prototype. The companion owns the batches, not the player ZIP.
local profile=require('profile')
local enabled=settings.startup['tg-enable-mechanical-bucket-brigade'].value
script.on_init(function()
  profile()
  remote.call('freeplay','set_skip_intro',true)
  remote.call('freeplay','set_disable_crashsite',true)
  local s=game.surfaces[1]
  s.always_day=true
  s.daytime=0
  s.request_to_generate_chunks({0,0},2)
  s.force_generate_chunk_requests()
  local tiles={}
  for x=-14,24 do for y=-10,26 do
    tiles[#tiles+1]={name='stone-path',position={x,y}}
  end end
  s.set_tiles(tiles,true,true,true)
  for _,e in pairs(s.find_entities_filtered{area={{-14,-10},{25,27}},type={'tree','resource','simple-entity'}}) do e.destroy() end
  log('TG_SCENE_READY')
end)

local function make(name,x,y,d)
  return assert(game.surfaces[1].create_entity{name=name,position={x,y},direction=d or 0,
    force='player',raise_built=true,create_build_effect_smoke=false})
end
local function steam(amount,temp) return {name='steam',amount=amount,temperature=temp} end
local function near(a,b,epsilon) assert(math.abs(a-b)<=(epsilon or 1e-6),serpent.line{a,b}) end
local function check(f,amount,temp)
  assert(f and f.name=='steam');near(f.amount,amount);near(f.temperature,temp,.001)
end
local function direction(e,i)
  local box=e.get_fluid_box_prototype(i)
  if box.production_type then return box.production_type end
  local kind=box[1].production_type
  for _,part in ipairs(box) do if part.production_type~=kind then return nil end end
  return kind
end
local function pour(e,i,f)
  if not e.valid or e.force~=game.forces.player or not f or f.amount<=0 then return 0 end
  if e.type=='assembling-machine' then
    local recipe=e.get_recipe()
    if not recipe or i>e.fluids_count or direction(e,i)~='input' then return 0 end
    local filter=e.get_fluid_filter(i)
    if not filter or filter.name~=f.name then return 0 end
    for _,part in pairs(recipe.ingredients) do
      if part.type=='fluid' and part.name==f.name and
          (part.minimum_temperature and f.temperature<part.minimum_temperature or
           part.maximum_temperature and f.temperature>part.maximum_temperature) then return 0 end
    end
  end
  local actual=e.add_fluid(i,f)
  assert(actual>=0 and actual<=f.amount)
  f.amount=f.amount-actual
  return actual
end

local function trial()
  local plant=make('chemical-plant',6.5,10.5)
  plant.disabled_by_script=true
  plant.set_recipe('tg-probe-steam')
  local port={}
  for i=1,plant.fluids_count do
    local filter=plant.get_fluid_filter(i)
    log('TG_PORT '..serpent.line{i,filter and filter.name,direction(plant,i),plant.get_fluid_capacity(i)})
    if filter then port[filter.name]=i end
  end
  local k=assert(port.steam)
  assert(direction(plant,port['light-oil'])=='output')
  near(plant.add_fluid(port['light-oil'],{name='light-oil',amount=11}),11)
  near(plant.remove_fluid(port['light-oil'],7).amount,7)
  near(plant.add_fluid(port.water,{name='water',amount=17}),17)
  local source=make('storage-tank',-5.5,10.5)
  near(source.add_fluid(1,steam(87.75,421.25)),87.75)
  local f=source.remove_fluid(1,50)
  check(source.get_fluid(1),37.75,421.25);check(f,50,421.25)
  near(pour(plant,k,steam(3,165)),0);near(pour(plant,k,steam(3,500)),0)
  near(pour(plant,port.water,f),0);near(pour(plant,port['light-oil'],f),0)
  local stale=make('storage-tank',-6.5,19.5)
  stale.destroy();near(pour(stale,1,f),0)
  local incompatible=make('storage-tank',-6.5,19.5)
  near(incompatible.add_fluid(1,{name='water',amount=11}),11)
  near(pour(incompatible,1,f),0);near(incompatible.get_fluid_count('water'),11)
  assert(not plant.get_fluid(k));check(f,50,421.25)
  local cap=plant.get_fluid_capacity(k)
  near(plant.add_fluid(k,steam(cap,237.5)),cap)
  local temp,removed=237.5,0
  for j=1,40 do
    local n=.25+j/100
    local drained=plant.remove_fluid(k,n);check(drained,n,temp)
    storage.rounding=math.max(storage.rounding or 0,math.abs(n-drained.amount))
    removed=removed+drained.amount
    near(pour(plant,k,f),drained.amount,1e-10);near(pour(plant,k,f),0)
    temp=(temp*(cap-drained.amount)+421.25*drained.amount)/cap
    local mixed=plant.get_fluid(k)
    check(mixed,cap,temp);check(f,50-removed,421.25);near(f.amount+removed,50,1e-10)
    storage.error=math.max(storage.error or 0,math.abs(temp-mixed.temperature))
  end
  near(plant.get_fluid_count('water'),17);near(plant.get_fluid_count('light-oil'),4)
  plant.set_recipe('heavy-oil-cracking');near(pour(plant,k,f),0)
  assert(storage.error<.0001 and storage.rounding<.00000006)
  storage.spent=removed;check(f,50-removed,421.25)
  local crane=make('tg-brigade-arm',0,10,4)
  local drive=assert(crane.surface.find_entity('tg-brigade-drive',crane.position))
  assert(drive.energy==0 and not drive.electric_network_id)
  for x=-3,2 do for y=7,12 do
    if x< -1 or x>0 or y<9 or y>10 then make('steel-chest',x+.5,y+.5) end
  end end
  local site=crane.position
  crane.destroy{raise_destroy=true}
  for x=-1,0 do for y=9,10 do make('steel-chest',x+.5,y+.5) end end
  assert(not game.surfaces[1].find_non_colliding_position('storage-tank',site,2,.5))
  storage.marker=rendering.draw_sprite{sprite='fluid/steam',target=site,surface=game.surfaces[1],forces={'player'}}
  storage.load=f
  storage.sink=make('storage-tank',3.5,10.5)
  local tank=storage.sink
  local limit=tank.get_fluid_capacity(1)
  near(tank.add_fluid(1,steam(limit-7.5,421.25)),limit-7.5)
  near(pour(tank,1,f),7.5);near(pour(tank,1,f),0)
  check(f,50-storage.spent-7.5,421.25)
  log(string.format('TG_PARTIAL 40 pours, max rounding %.12f, max temperature error %.9f, remaining %.9f',storage.rounding,storage.error,f.amount))
end

-- Same tank spacing, supply and withdrawal. Direct arm: scoop, pour, reset.
local function setup()
  trial()
  local force=game.forces.player
  force.technologies['tg-mechanical-bucket-brigade'].researched=true
  local function iron(name)
    if name=='iron-plate' then return 1 end
    local recipe=force.recipes[name]
    local cost=0
    for _,v in pairs(recipe.ingredients) do cost=cost+v.amount*iron(v.name) end
    return cost/recipe.products[1].amount
  end
  assert(iron('tg-brigade-arm')==82 and 10*iron('pipe')==10)
  storage.arm=make('tg-brigade-arm',0,0,4)
  storage.drive=assert(game.surfaces[1].find_entity('tg-brigade-drive',{0,0}))
  storage.grid=make('electric-energy-interface',-3,-4)
  storage.grid.power_production=0;storage.grid.power_usage=0
  storage.grid.electric_buffer_size=5000000;storage.grid.energy=5000000
  make('medium-electric-pole',-1.5,-2.5)
  storage.src=make('storage-tank',-6.5,.5);storage.dst=make('storage-tank',6.5,.5,4)
  storage.left=make('storage-tank',-6.5,-6.5);storage.right=make('storage-tank',6.5,-6.5,4)
  for x=-5,4 do make('pipe',x+.5,-5.5) end
  assert(storage.left.get_fluid_segment_id(1)==storage.right.get_fluid_segment_id(1))
  storage.units=0;storage.pipe=0;game.speed=6
end
local function compare(t)
  local d=storage.drive
  local beat=game.forces.player.technologies['tg-brigade-speed'].researched and 20 or 40
  local r=t%(beat*3)
  if r==0 then
    if t==0 then storage.start=storage.grid.energy+d.energy end
    if t==3600 then
      local joules=storage.start-storage.grid.energy-d.energy
      local expected=t/(beat*3)*50
      assert(storage.pipe==expected and storage.units==expected and storage.grid.energy>0)
      near(joules,expected*400,.01)
      log('TG_COMPARE '..serpent.line{beat=beat,ticks=t,pipe=storage.pipe,arm=storage.units,joules=joules})
      return
    end
    for _,source in ipairs{storage.src,storage.left} do near(source.add_fluid(1,steam(50,421.25)),50) end
  end
  if r==0 or r==beat then assert(d.energy>=10000);d.energy=d.energy-10000 end
  if r==beat/2 then storage.batch=storage.src.remove_fluid(1,50);check(storage.batch,50,421.25) end
  if r==beat*1.5 then near(pour(storage.dst,1,storage.batch),50) end
  if r==beat*2.5 then
    local direct=storage.dst.remove_fluid(1,50)
    local pipe=storage.right.remove_fluid_segment_fluid(1,50)
    check(direct,50,421.25);check(pipe,50,421.25)
    storage.pipe=storage.pipe+pipe.amount;storage.units=storage.units+direct.amount
  end
end
local phase
script.on_load(function() phase=storage.stage end)
local function save(stage)
  storage.stage=stage;game.server_save('tg');log('TG_SAVED '..stage)
end
script.on_event(defines.events.on_tick,function(event)
  local t=event.tick
  if storage.stage~=phase or t<2 then return end
  if not phase then
    assert(enabled)
    if t==2 then profile();setup() end
    if t>=120 and t<=3720 then compare(t-120) end
    if t==3721 then
      game.forces.player.technologies['tg-brigade-speed'].researched=true
      storage.pipe,storage.units=0,0
    end
    if t>=3840 then compare(t-3840) end
    if t==7440 then save('stranded') end
    return
  end
  profile()
  local f,sink=storage.load,storage.sink
  local cap=sink.get_fluid_capacity(1)
  check(sink.get_fluid(1),cap,421.25)
  assert(storage.marker.valid and storage.marker.forces[1]==sink.force)
  if phase=='stranded' then
    assert(not enabled);check(f,50-storage.spent-7.5,421.25)
    near(pour(sink,1,f),0);check(sink.remove_fluid(1,5.25),5.25,421.25)
    near(pour(sink,1,f),5.25);check(f,50-storage.spent-12.75,421.25)
    save('partial');return
  end
  assert(phase=='partial' and enabled==(script.test_arg=='resumed'))
  check(f,50-storage.spent-12.75,421.25);check(sink.remove_fluid(1,50),50,421.25)
  near(pour(sink,1,f),50-storage.spent-12.75,1e-10);near(pour(sink,1,f),0)
  check(sink.get_fluid(1),cap-storage.spent-12.75,421.25)
  near(sink.get_fluid(1).amount-cap+50+storage.spent+12.75,50,1e-10)
  storage.marker.destroy();assert(not storage.marker.valid)
  log('TG_DELIVERED '..script.test_arg..' reclaim 7.5 + 5.25 + '..(50-storage.spent-12.75)..', 421.25 C')
  script.finish_test(true)
end)
