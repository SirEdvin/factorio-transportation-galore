local profile=require('profile')
local place=require('flume-scene')
local ore,crate='iron-ore','tg-flume-crate'
script.on_init(function()
  profile()
  remote.call('freeplay','set_skip_intro',true)
  remote.call('freeplay','set_disable_crashsite',true)
  local s=game.surfaces[1]
  s.always_day=true
  s.daytime=0
  s.request_to_generate_chunks({48,20},3)
  s.force_generate_chunk_requests()
  local tiles={}
  for x=-12,106 do for y=-10,74 do
    tiles[#tiles+1]={name='stone-path',position={x,y}}
  end end
  s.set_tiles(tiles,true,true,true)
  for _,e in pairs(s.find_entities_filtered{area={{-12,-10},{107,75}},type={'tree','resource','simple-entity'}}) do e.destroy() end
  log('TG_SCENE_READY')
end)
local function setup(s,y,advanced,fluid,period)
  local id=(advanced and 'advanced-' or 'standard-')..fluid
  local f=game.create_force(id)
  f.technologies['tg-hydraulic-flumes'].researched=true
  if advanced then f.technologies['tg-flume-pump-engineering'].researched=true end
  if fluid=='lubricant' then f.technologies['tg-flume-lubricant'].researched=true end
  local function at(name,x,dy,d)
    return assert(s.create_entity{name=name,position={x,y+dy},force=f,direction=d or 0,raise_built=true})
  end
  local a={id=id,fluid=fluid,period=period,received=0,fed=0,pipes={}}
  local grid=at('electric-energy-interface',-6,5)
  grid.power_production=0;grid.power_usage=0;grid.electric_buffer_size=250000000;grid.energy=250000000
  a.grid=grid;at('substation',-2,5)
  for x=0,102 do
    local service=x==1 and 'pickup' or x==101 and 'delivery' or nil
    place(s,f,x,y,x==102 and 8 or 4,'channel',service and {service=service,side=3})
    if service then a[x==1 and 'src' or 'dst']=at('steel-chest',x+.5,-.5) end
    at('tg-flume-channel',x+.5,2.5,x==0 and 0 or 12)
  end
  at('tg-flume-channel',102.5,1.5,8)
  a.pump,a.reserve=place(s,f,0,y+1,0,advanced and 'advanced-pump' or 'pump',{mode=fluid,target=52})
  local pump=a.pump
  a.motor=assert(s.find_entity('tg-flume-motor',pump.position))
  for i=1,5 do a.pipes[i]=at('pipe',.5-i,1.5) end
  assert(pump.add_fluid_segment_fluid(1,{name=fluid,amount=416})==416)
  return a
end
local function reconcile(a)
  local boats=a.src.surface.find_entities_filtered{name='tg-flume-float',force=a.src.force}
  local total=a.received+a.src.get_item_count(ore)
  assert(#boats==52 and a.reserve.get_item_count(crate)==0)
  for _,e in pairs(boats) do
    assert(e.get_item_count(crate)==1)
    total=total+e.get_item_count(ore)
  end
  assert(total==a.fed and not a.pump.get_fluid_segment_fluid(1))
  assert(a.grid.energy>0)
  return a.grid.energy+a.motor.energy
end
local function measure(a,t)
  if t==370 then
    assert(not a.pump.get_fluid_segment_fluid(1))
    assert(a.pump.add_fluid_segment_fluid(1,{name=a.fluid,amount=416})==416)
  end
  if t<800 or a.done then return end
  if t==800 then
    assert(not a.pump.get_fluid_segment_fluid(1))
    for _,pipe in pairs(a.pipes) do assert(pipe.destroy()) end
    assert(a.reserve.insert{name=crate,count=52}==52)
  end
  if a.src.get_item_count(ore)<100 then
    assert(a.src.insert{name=ore,count=50}==50);a.fed=a.fed+50
  end
  if not a.launch and a.reserve.get_item_count(crate)<52 then a.launch=t end
  if not a.pickup and a.src.get_item_count(ore)<a.fed then a.pickup=t end
  local count=a.dst.get_item_count(ore)
  if count==0 then return end
  assert(count==48 and a.dst.remove_item{name=ore,count=48}==48,a.id..' batch='..count)
  if not a.last then
    assert(t-a.pickup==100*a.period and a.pickup-a.launch==2*a.period,serpent.line{a.id,t,a.pickup,a.launch})
    log('TG_FIRST '..a.id..' feed=800 launch='..a.launch..' arrival='..t..' tiles/s='..60/a.period)
  else assert(t-a.last==4*a.period,a.id..' gap='..(t-a.last)) end
  a.last=t;a.received=a.received+count
  local lap=208*a.period
  if t<11600 then return end
  if not a.start then
    a.start,a.initial,a.j=t,a.received,reconcile(a)
  elseif t-a.start==math.ceil(36000/lap)*lap then
    local elapsed=(t-a.start)/60
    local items=a.received-a.initial
    local kj=(a.j-reconcile(a))/1000
    log('TG_WINDOW '..a.id..' ticks='..a.start..':'..t..' items='..items..' rate='..items/elapsed..' kW='..kj/elapsed..' kJ/item='..kj/items)
    assert(items/elapsed==720/a.period and math.abs(kj/items-2)<.00001)
    a.done=true;storage.done=storage.done+1
  end
end
script.on_event(defines.events.on_tick,function(event)
  local t,s=event.tick,game.surfaces[1]
  if t<2 then return end
  if t==2 then
    profile();storage.done=0
    storage.loops={setup(s,0,false,'water',24),setup(s,20,true,'water',16),
      setup(s,40,false,'lubricant',16),setup(s,60,true,'lubricant',12)}
  end
  for _,a in ipairs(storage.loops) do measure(a,t) end
  if storage.done==4 then log('TG_DELIVERED four rates');script.finish_test(true) end
end)
