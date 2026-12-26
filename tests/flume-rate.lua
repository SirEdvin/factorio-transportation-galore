local profile=require('profile')
local place=require('flume-scene')
local ore,crate='iron-ore','tg-flume-crate'
local steel,plate='tg-flume-steel-crate','iron-plate'
script.on_init(function()
  profile()
  remote.call('freeplay','set_skip_intro',true)
  remote.call('freeplay','set_disable_crashsite',true)
  local s=game.surfaces[1]
  s.always_day=true
  s.daytime=0
  s.request_to_generate_chunks({48,80},4)
  s.force_generate_chunk_requests()
  local tiles={}
  for x=-12,106 do for y=-10,164 do
    tiles[#tiles+1]={name='stone-path',position={x,y}}
  end end
  s.set_tiles(tiles,true,true,true)
  for _,e in pairs(s.find_entities_filtered{area={{-12,-10},{107,165}},type={'tree','resource','simple-entity'}}) do e.destroy() end
  log('TG_SCENE_READY')
end)
local function setup(s,y,advanced,fluid,period,hull,item,matched)
  local id=(advanced and 'advanced-' or 'standard-')..fluid
  hull,item=hull or crate,item or ore
  id=id..'-'..hull..'-'..item..(matched and '-matched' or '')
  local f=game.create_force(id)
  if hull==steel then f.technologies['steel-processing'].researched=true end
  f.technologies['tg-hydraulic-flumes'].researched=true
  if hull==steel then f.technologies['tg-steel-flume-crates'].researched=true end
  if advanced then f.technologies['tg-flume-pump-engineering'].researched=true end
  if fluid=='lubricant' then f.technologies['tg-flume-lubricant'].researched=true end
  local function at(name,x,dy,d)
    return assert(s.create_entity{name=name,position={x,y+dy},force=f,direction=d or 0,raise_built=true})
  end
  local a={id=id,fluid=fluid,period=period,received=0,fed=0,pipes={}}
  a.item,a.hull,a.matched=item,hull,matched
  a.batch=(hull==crate or matched) and 48 or item==ore and 50 or 96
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
  local total=a.received+a.src.get_item_count(a.item)
  assert(#boats==52 and a.reserve.get_item_count(a.hull)==0)
  for _,e in pairs(boats) do
    assert(e.get_item_count(a.hull)==1)
    total=total+e.get_item_count(a.item)
  end
  assert(total==a.fed and #a.pipes==5)
  local used=a.supplied-a.pump.get_fluid_segment_fluid(1).amount-832
  if a.initial_use then
    local elapsed=(game.tick-a.start)/60
    assert(math.abs(used-a.initial_use-elapsed)<.001,serpent.line{a.id,used,a.initial_use,elapsed})
    log('TG_METER '..a.id..' prime=832 used='..(used-a.initial_use)..' seconds='..elapsed)
  else a.initial_use=used end
  assert(a.grid.energy>0)
  return a.grid.energy+a.motor.energy
end
local function measure(a,t)
  if t==370 then
    assert(not a.pump.get_fluid_segment_fluid(1))
    assert(a.pump.add_fluid_segment_fluid(1,{name=a.fluid,amount=416})==416)
    a.supplied=832
  elseif t==371 or t%3000==0 and not a.done then
    assert(a.pipes[5].add_fluid_segment_fluid(1,{name=a.fluid,amount=50})==50)
    a.supplied=a.supplied+50
  end
  if t<800 or a.done then return end
  if t==800 then
    local remaining=a.pump.get_fluid_segment_fluid(1).amount
    assert(remaining>0 and remaining<50)
    assert(a.reserve.insert{name=a.hull,count=52}==52)
  end
  local stock=a.src.get_item_count(a.item)
  if (a.matched and stock==0) or (not a.matched and stock<100) then
    local n=a.matched and 48 or a.item==ore and 50 or 100
    assert(a.src.insert{name=a.item,count=n}==n);a.fed=a.fed+n
  end
  if not a.launch and a.reserve.get_item_count(a.hull)<52 then a.launch=t end
  if not a.pickup and a.src.get_item_count(a.item)<a.fed then a.pickup=t end
  local count=a.dst.get_item_count(a.item)
  if count==0 then return end
  assert(count==a.batch and a.dst.remove_item{name=a.item,count=count}==count,a.id..' batch='..count)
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
    assert(items/elapsed==15*a.batch/a.period and math.abs(kj/items-96/a.batch)<.00001)
    a.done=true;storage.done=storage.done+1
  end
end
-- One extra tile observes the exit of the 100th belt, not a 99-tile shortcut.
local function red(s,y,item)
  local b={item=item,received=0}
  for x=0,100 do
    local e=assert(s.create_entity{name='fast-transport-belt',force='player',position={x+.5,y+.5},direction=4})
    if x==0 then b.src=e elseif x==100 then b.dst=e end
  end
  return b
end
local function belt(b,t)
  if t<800 or b.done then return end
  for i=1,2 do
    if t%4==0 then assert(b.src.get_transport_line(i).insert_at_back({name=b.item,count=1},1)) end
    local n=b.dst.get_transport_line(i).remove_item{name=b.item,count=1}
    if n>0 and b.received==0 then log('TG_FIRST red-'..b.item..' feed=800 arrival='..t) end
    b.received=b.received+n
  end
  if t==11600 then b.initial=b.received
  elseif t==11600+8*208*24 then
    local rate=(b.received-b.initial)*60/(t-11600)
    assert(rate==30);log('TG_WINDOW red-'..b.item..' rate='..rate);b.done=true
  end
end
script.on_event(defines.events.on_tick,function(event)
  local t,s=event.tick,game.surfaces[1]
  if t<2 then return end
  if t==2 then
    profile();storage.done=0
    storage.loops={setup(s,0,false,'water',24),setup(s,20,true,'water',16),
      setup(s,40,false,'lubricant',16),setup(s,60,true,'lubricant',12),
      setup(s,80,false,'water',24,steel,ore,true),setup(s,100,false,'water',24,steel,ore),
      setup(s,120,false,'water',24,crate,plate),setup(s,140,false,'water',24,steel,plate),
      setup(s,160,false,'water',24,steel,plate,true)}
    storage.red={red(s,-6,ore),red(s,-8,plate)}
    local grids={}
    for _,a in ipairs(storage.loops) do
      local id=a.grid.electric_network_id
      assert(id and id==a.motor.electric_network_id and not grids[id]);grids[id]=true
    end
  end
  for _,a in ipairs(storage.loops) do measure(a,t) end
  for _,b in ipairs(storage.red) do belt(b,t) end
  if storage.done==#storage.loops and storage.red[1].done and storage.red[2].done then
    log('TG_DELIVERED matched and saturated rates');script.finish_test(true)
  end
end)
