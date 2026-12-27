-- Compare the same urgent order with a scheduled round trip, not a teleport to orbit.
local check=require('profile')
local age=script.active_mods['space-age']
local chip,ballast='processing-unit','tg-counterweight'
local inv=defines.inventory
local function prepare(s)
  s.request_to_generate_chunks({0,0},2);s.force_generate_chunk_requests()
  local tiles={}
  for x=-24,24 do for y=-16,16 do tiles[#tiles+1]={name='stone-path',position={x,y}} end end
  s.set_tiles(tiles,true,true,true)
  for _,e in pairs(s.find_entities_filtered{area={{-24,-16},{25,17}},type={'tree','resource','simple-entity','cliff'}}) do e.destroy() end
end
script.on_init(function()
  check();remote.call('freeplay','set_disable_crashsite',true)
  prepare(game.surfaces[1]);if age then prepare(game.planets.vulcanus.create_surface()) end
  log('TG_SCENE_READY')
end)
local function put(s,name,x,y,d)
  return (assert(s.create_entity{name=name,position={x,y},force='player',direction=d or 0},name))
end
local function add(e,item,n) assert(e.insert{name=item,count=n}==n,item) end
local function consumer(s,x,y)
  local arm=put(s,'fast-inserter',x,y,12);arm.use_filters=true;arm.set_filter(1,chip)
  local m=put(s,'assembling-machine-2',x+2,y);m.set_recipe('speed-module-2')
  add(m,'speed-module',12);add(m,'advanced-circuit',15)
  put(s,'medium-electric-pole',x+1,y+2);put(s,'electric-energy-interface',x+2.5,y+4.5)
  put(s,'fast-inserter',x+4,y,12);put(s,'steel-chest',x+5,y)
  return m
end
local function endpoint(s,sender)
  local cfg={frequency=427,planetary=true,mass=200}
  if sender then cfg.item=chip;cfg.count=5 end
  local g=assert(s.create_entity{name='entity-ghost',inner_name='tg-quantum-exchange-chamber',
    position={10.5,.5},force='player',tags={tg_quantum=cfg}})
  local _,e=g.revive{raise_revive=true};assert(e)
  add(e,ballast,20)
  put(s,'medium-electric-pole',9.5,-1.5);put(s,'electric-energy-interface',8,-4)
  return {e=e,bank=assert(s.find_entity('tg-quantum-bank',e.position)),draw=0}
end
local function orders(t)
  local a,b=storage.a,storage.b
  local delivered=storage.delivered
  for _,n in ipairs{a,b} do
    local joules=n.bank.energy
    if n.last and joules<n.last then n.draw=n.draw+n.last-joules end
    n.last=joules
  end
  if storage.sent==t or storage.missed==t then
    storage.pending=storage.sent==t and 5 or 10
    log('TG_REQUEST '..t..' chips='..storage.pending)
  end
  if t==storage.sent or t==storage.missed or delivered==2 and t==storage.last+600 then
    assert(storage.pending>=5 and a.e.get_item_count(chip)==0)
    storage.pending=storage.pending-5
    assert(a.bank.energy==10000000 and b.bank.energy==10000000)
    add(a.e,chip,5);log('TG_ORDER '..t..' grams='..a.e.get_inventory(inv.chest).weight)
  end
  if b.e.custom_status.label[1]=='tg-q.success' and (not storage.last or t-storage.last>18) then
    assert(not storage.last or t-storage.last==18180)
    assert(a.e.get_item_count(ballast)==20 and b.e.get_item_count(ballast)==20 and a.e.get_item_count(chip)==0)
    storage.delivered=delivered+1;storage.last=t
    log('TG_EXCHANGE '..t..' bank='..a.bank.energy..'/'..b.bank.energy)
  end
  if storage.last and delivered<3 then
    if t==storage.last+300 then
      assert(b.e.get_item_count(chip)==0 and b.e.remove_item{name=ballast,count=1}==1)
    elseif t==storage.last+360 then add(b.e,ballast,1) end
  end
  for _,key in ipairs{'vanilla','quantum'} do
    local m=storage[key]
    local started=m.products_finished+(m.crafting_progress>0 and 1 or 0)
    if started>storage[key..'Count'] then
      assert(started<=3 and (key=='vanilla' or started<=storage.delivered))
      storage[key..'Count']=started;log('TG_CONSUMED '..key..' '..started..' '..t)
    end
  end
  if storage.quantum.products_finished==3 and storage.vanilla.products_finished==3 then
    assert(storage.delivered==3 and storage.second and storage.missed and storage.pending==0)
    assert(a.e.get_item_count()==20 and b.e.get_item_count()==20 and storage.pad.get_item_count(chip)==0)
    log('TG_DELIVERED three modules per factory; observed capacitor losses '..a.draw..'/'..b.draw)
    script.finish_test(true)
  end
end
local function setup(s,v,f)
  f.technologies['tg-quantum-planetary'].researched=true
  storage.a=endpoint(s,true);storage.b=endpoint(v,false);storage.quantum=consumer(v,12.5,.5)
  storage.delivered,storage.vanillaCount,storage.quantumCount=0,0,0
  f.technologies['rocket-silo'].researched=true;f.technologies['speed-module-2'].researched=true
  f.unlock_space_location('vulcanus')
  local p=assert(f.create_space_platform{planet='nauvis',starter_pack='space-platform-starter-pack'})
  assert(p.apply_starter_pack(true));p.paused=true;storage.ship=p
  local tiles={}
  for x=-5,4 do for y=-5,11 do tiles[#tiles+1]={name='space-platform-foundation',position={x,y}} end end
  p.surface.set_tiles(tiles)
  storage.engine=put(p.surface,'thruster',0,9.5);storage.engine.destructible=false;p.hub.destructible=false
  storage.pad=put(v,'cargo-landing-pad',-8,0);storage.vanilla=consumer(v,-3.5,.5)
  local silo=put(s,'rocket-silo',-8.5,.5);storage.silo=silo
  put(s,'substation',-2,0);put(s,'electric-energy-interface',1,0)
  silo.rocket_parts=silo.prototype.rocket_parts_required
  log('TG_LOAD grams='..prototypes.item[chip].weight..' ship='..p.weight..' parts='..silo.prototype.rocket_parts_required)
end
local function stop(name,wait)
  return {station=name,wait_conditions={{type='time',compare_type='and',ticks=wait}}}
end
local function flight(t)
  local p,e,silo=storage.ship,storage.engine,storage.silo
  for _,fluid in ipairs{'thruster-fuel','thruster-oxidizer'} do
    local fill=e.insert_fluid{name=fluid,amount=1000}
    if t>3 then storage[fluid]=(storage[fluid] or 0)+fill end
  end
  local loc=p.space_location and p.space_location.name or 'flying'
  if loc=='flying' and not storage.missed then
    storage.missed=t;silo.rocket_parts=silo.prototype.rocket_parts_required
  end
  if loc~=storage.loc then
    log('TG_MOVE '..t..' '..loc..' '..p.speed..' '..silo.rocket_silo_status..' '..p.hub.get_item_count(chip)..' '..storage.pad.get_item_count(chip)..' fuel='..(storage['thruster-fuel'] or 0))
    storage.loc=loc
  end
  if not storage.sent and silo.rocket_silo_status==defines.rocket_silo_status.rocket_ready then
    add(silo.get_inventory(inv.rocket_silo_rocket),chip,5)
    assert(silo.launch_rocket({type=defines.cargo_destination.station,station=p.hub}))
    storage.sent=t;log('TG_LAUNCH '..t)
    p.schedule={current=1,records={stop('nauvis',1800),stop('vulcanus',1800)}};p.paused=false
  elseif loc=='nauvis' and storage.missed and not storage.second then
    assert(silo.rocket_silo_status==defines.rocket_silo_status.rocket_ready)
    add(silo.get_inventory(inv.rocket_silo_rocket),chip,10)
    assert(silo.launch_rocket({type=defines.cargo_destination.station,station=p.hub}))
    storage.second=t;log('TG_LAUNCH '..t)
  end
  if loc=='vulcanus' and p.hub.get_item_count(chip)>0 then
    local pod=assert(p.hub.create_cargo_pod())
    local n=storage.second and 10 or 5
    assert(p.hub.remove_item{name=chip,count=n}==n);add(pod.get_inventory(inv.cargo_unit),chip,n)
    pod.cargo_pod_destination={type=defines.cargo_destination.station,station=storage.pad};log('TG_DROP '..t)
  end
  orders(t)
  assert(t<45000,serpent.line{storage.quantum.products_finished,storage.vanilla.products_finished,storage.b.e.get_item_count(chip),storage.quantum.status})
end
script.on_event(defines.events.on_tick,function(event)
  local t=event.tick
  if t<2 then return end
  if not age then log('TG_DELIVERED no planetary service');script.finish_test(true);return end
  if t==2 then setup(game.surfaces[1],game.planets.vulcanus.surface,game.forces.player) else flight(t) end
end)
