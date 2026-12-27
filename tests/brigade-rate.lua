local profile=require('profile')
local iron,arm='iron-plate','tg-brigade-crane'
script.on_init(function()
  profile()
  remote.call('freeplay','set_skip_intro',true)
  remote.call('freeplay','set_disable_crashsite',true)
  local s=game.surfaces[1]
  s.always_day=true
  s.daytime=0
  s.request_to_generate_chunks({24,2},2)
  s.force_generate_chunk_requests()
  local tiles={}
  for x=-8,56 do for y=-11,46 do
    tiles[#tiles+1]={name='stone-path',position={x,y}}
  end end
  s.set_tiles(tiles,true,true,true)
  for _,e in pairs(s.find_entities_filtered{area={{-8,-11},{56,46}},type={'tree','resource','simple-entity'}}) do e.destroy() end
  log('TG_SCENE_READY')
end)
local function setup(s)
  local force=game.forces.player
  for _,p in pairs(game.connected_players) do assert(p.teleport({-6,-6},s)) end
  force.technologies['tg-mechanical-bucket-brigade'].researched=true
  local function make(name,x,y,d)
    return assert(s.create_entity{name=name,position={x,y},force=force,direction=d or 4,raise_built=true,create_build_effect_smoke=false})
  end
  storage.grid=make('electric-energy-interface',-5,6)
  storage.grid.power_production=0
  storage.grid.power_usage=0
  storage.grid.electric_buffer_size=250000000
  storage.grid.energy=250000000
  for _,x in ipairs{0,16,32,48} do make('substation',x,5) end
  storage.source=make('steel-chest',.5,2.5)
  storage.sink=make('steel-chest',48.5,2.5)
  storage.tags={}
  for x=0,48,12 do
    local cfg={version=1,take={x==0 and {f=.5,r=2.5} or {f=-12,r=0,peer=true}},
      put={x==48 and {f=.5,r=2.5} or {f=12,r=0,peer=true}}}
    local ghost=assert(s.create_entity{name='entity-ghost',inner_name=arm,position={x,0},
      direction=4,force=force,tags={tg_brigade=cfg}})
    local _,built=ghost.revive{raise_revive=true};assert(built,x)
    storage.tags[built.unit_number]=cfg
  end
  storage.buckets=s.find_entities_filtered{name='tg-brigade-bucket'}
  assert(#storage.buckets==5)
  storage.drives=s.find_entities_filtered{name='tg-brigade-drive'}
  assert(#storage.drives==5)
  storage.fed,storage.delivered=0,0
  storage.window_start=2
  storage.windows=0
  force=game.create_force('copy')
  force.technologies['tg-mechanical-bucket-brigade'].researched=true
  make('electric-energy-interface',-4,38)
  for _,x in ipairs{0,16,32,48} do make('substation',x,37) end
  local port=make('roboport',24,38)
  assert(port.get_inventory(defines.inventory.roboport_robot).insert{name='construction-robot',count=10}==10)
  local chest=make('passive-provider-chest',20.5,38.5)
  assert(chest.insert{name='steel-chest',count=2}==2)
  assert(chest.insert{name=arm,count=5}==5)
  force.chart(s,{{-8,20},{56,46}})
  storage.built=0
end
script.on_event(defines.events.on_robot_built_entity,function(event)
  local e=event.entity
  assert(e.force==game.forces.copy)
  storage.built=storage.built+1
  if e.name=='steel-chest' then
    assert(e.get_item_count()==0)
    if e.position.x>24 then storage.finish=e else storage.start=e end
  else
    assert(e.name==arm and event.tags.tg_brigade)
    assert(e.surface.find_entity('tg-brigade-bucket',e.position).get_item_count()==0)
  end
end)
local function joules()
  local j=storage.grid.energy
  for _,e in pairs(storage.drives) do j=j+e.energy end
  assert(storage.grid.energy>0)
  return j
end
script.on_event(defines.events.on_tick,function(event)
  local t=event.tick
  if t<2 then return end
  if t==2 then setup(game.surfaces[1]) end
  if storage.windows==1 and not storage.stamped then
    storage.stamped=true
    local s=game.surfaces[1]
    local inv=game.create_inventory(1)
    local bp=inv[1]
    bp.set_stack{name='blueprint',count=1}
    local mapping=bp.create_blueprint{surface=s,force='player',area={{-2,-2},{50,3}},include_entities=true}
    -- Script capture skips the player event. Supply settings, never live state.
    for i,e in pairs(mapping) do
      if e.name==arm then bp.set_blueprint_entity_tag(i,'tg_brigade',storage.tags[e.unit_number]) end
    end
    local ghosts=bp.build_blueprint{surface=s,force='copy',position={24,32},raise_built=true}
    assert(#ghosts==7,#ghosts)
    inv.destroy()
  end
  if storage.built==7 and not storage.copy_done then
    if not storage.copy_count then
      assert(storage.finish.position.x-storage.start.position.x==48)
      assert(storage.start.insert{name=iron,count=300}==300)
      storage.copy_count=0
    end
    local count=storage.finish.get_item_count(iron)
    if count~=storage.copy_count then
      assert(count==storage.copy_count+30 and (not storage.last or t-storage.last==120))
      storage.last,storage.copy_count=t,count
      if count==300 then
        assert(not game.forces.copy.technologies['tg-brigade-speed'].researched)
        storage.copy_done=true
        log('TG_ROBOT 5 arms and 2 chests built, 10 loads, 120 ticks apart')
      end
    end
  end
  local input=storage.source
  if input.get_item_count()<60 then
    assert(input.insert{name=iron,count=30}==30)
    storage.fed=storage.fed+30
  end
  local n=storage.sink.remove_item{name=iron,count=30}
  if n==0 then return end
  assert(n==30 and storage.sink.get_item_count()==0)
  storage.delivered=storage.delivered+n
  local total=input.get_item_count()+storage.delivered
  for _,bucket in pairs(storage.buckets) do total=total+bucket.get_item_count(iron) end
  assert(total==storage.fed)
  if not storage.first then storage.first=t;log('TG_FIRST '..t) end
  if t-storage.window_start<10800 then return end
  local interval=storage.windows==0 and 120 or 60
  if storage.previous then assert(t-storage.previous==interval,serpent.line{t,storage.previous,interval}) end
  storage.previous=t
  if not storage.from then
    storage.from,storage.stock,storage.j=t,storage.delivered,joules()
    log('TG_START '..t..' '..storage.stock..' '..storage.j)
  elseif t-storage.from>=36000 then
    local seconds=(t-storage.from)/60
    local count=storage.delivered-storage.stock
    local kj=(storage.j-joules())/1000
    log('TG_WINDOW '..t..' '..storage.delivered..' '..joules()..' seconds='..seconds..' items='..count..' rate='..count/seconds..' kW='..kj/seconds..' kJ/load='..kj*30/count)
    assert(t-storage.from==36000 and count==(storage.windows==0 and 9000 or 18000))
    assert(count/seconds==(storage.windows==0 and 15 or 30) and math.abs(kj*30/count-100)<.00001)
    if storage.windows==1 then
      assert(storage.copy_done)
      log('TG_DELIVERED rates')
      script.finish_test(true)
    else
      storage.windows=1
      storage.window_start=t
      storage.from=nil;storage.previous=nil
      game.forces.player.technologies['tg-brigade-speed'].researched=true
    end
  end
end)