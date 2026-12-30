-- A live roboport covers both colony bays. Only the vanilla pair may use robots.
local scene=require('biter-scene')
local cargo=require('__transportation-galore__.domesticated-cargo-biters.custody')
local check=require('profile')
scene.prepare()
local ammo,iron,copper=scene.ammo,scene.iron,'copper-plate'
local point=scene.point
local red=defines.wire_connector_id.circuit_red
local go={value={type='virtual',name='signal-G',quality='normal'},min=1}
local cold
script.on_load(function() cold=storage.saved end)
local function item(name,n) return {value={type='item',name=name,quality='normal'},min=n} end
local function count(e,name)
  for _,f in ipairs(point(e).filters or {}) do if f.name==name then return f.count end end
  return 0
end
local function setup()
  local function at(name,x,y)
    return (assert(game.surfaces[1].create_entity{name=name,position={x,y},force='player'},name))
  end
  local n=scene.stamp({{'nest',-9.5,-1.5},{'provider',-4,-1},
    {'requester',7,-1,{group='Wall',requests={scene.request(ammo,3)}}},{'requester',3,35}})
  storage.n=n
  game.forces.player.technologies['tg-biter-capacity'].researched=true
  game.speed=5
  local dst=n[3]
  point(dst).get_section(1).multiplier=2
  point(dst).add_section().set_slot(1,item(ammo,1))
  n[4].copy_settings(dst)
  assert(point(n[4]).get_section(1).group=='Wall' and count(n[4],ammo)==7)
  assert(point(n[4]).remove_section(2));point(n[4]).get_section(1).multiplier=1
  local gate=at('constant-combinator',-4.5,-4.5)
  storage.sensor=gate
  n[2].get_or_create_control_behavior().read_contents=true
  local green=defines.wire_connector_id.circuit_green
  assert(n[2].get_wire_connector(green,true).connect_to(gate.get_wire_connector(green,true)))
  local bus=at('constant-combinator',6.5,-4.5)
  local signals=bus.get_or_create_control_behavior().get_section(1);storage.signals=signals
  signals.set_slot(1,item(iron,4));signals.set_slot(2,item(copper,-3))
  storage.bus=bus
  assert(dst.get_wire_connector(red,true).connect_to(bus.get_wire_connector(red,true)))
  local b=dst.get_or_create_control_behavior();b.read_contents=false;b.set_requests=true
  local grid=at('electric-energy-interface',-4,16)
  grid.power_production=0;grid.power_usage=0;grid.electric_buffer_size=2000000000;grid.energy=2000000000
  at('substation',0,15);local port=at('roboport',0,10)
  assert(port.get_inventory(defines.inventory.roboport_robot).insert{name='logistic-robot',count=10}==10)
  local a,z=at('passive-provider-chest',-3.5,6.5),at('requester-chest',4.5,6.5)
  storage.src,storage.dst=a,z
  storage.buffer=at('buffer-chest',7.5,6.5);scene.stock(storage.buffer,ammo,10)
  local sec=point(z).get_section(1) or point(z).add_section()
  sec.set_slot(1,item(copper,3));sec.set_slot(2,item('stone',2))
  scene.stock(a,copper,3);scene.stock(a,ammo,30);scene.stock(a,iron,10)
  scene.stock(n[2],'stone',2);scene.stock(n[2],ammo,20);scene.stock(n[2],iron,10);scene.stock(n[2],copper,5)
end
script.on_event(defines.events.on_tick,function(event)
  local t=event.tick
  if t<2 or storage.saved and not cold then return end
  if t==2 then setup();return end
  local n=storage.n
  local home,src,dst,peer=n[1],n[2],n[3],n[4]
  local b=dst.get_control_behavior()
  if point(dst).enabled or point(peer).enabled then
    error('robot service reactivated '..serpent.line{t,src.type,point(dst).enabled,point(peer).enabled,storage.dst.get_item_count(),storage.src.get_item_count()})
  end
  if t==60 then
    dst.request_from_buffers=true
    assert(count(dst,ammo)==7 and count(dst,iron)==4)
    point(dst).get_section(2).active=false
  elseif t==120 then
    assert(count(dst,ammo)==1 and count(peer,ammo)==3)
    point(dst).get_section(2).active=true
    point(peer).get_section(1).set_slot(1,item(ammo,6))
    storage.signals.set_slot(1,item(iron,2))
  elseif t==180 then
    assert(count(dst,ammo)==13 and count(peer,ammo)==6 and count(dst,iron)==2)
    b.set_requests=false
  elseif t==240 then
    assert(count(dst,ammo)==13 and count(dst,iron)==0)
    b.set_requests=true
    storage.signals.set_slot(4,item(ammo,2))
  elseif t==300 then
    assert(count(dst,ammo)==15 and count(peer,ammo)==6)
    storage.signals.clear_slot(4)
    storage.signals.clear_slot(1)
  elseif t==360 then
    assert(count(dst,ammo)==13 and count(dst,iron)==0)
    storage.signals.set_slot(1,item(iron,2))
  elseif t==420 then
    assert(dst.get_wire_connector(red,true).disconnect_from(storage.bus.get_wire_connector(red,true)))
  elseif t==480 then
    assert(count(dst,ammo)==13 and count(dst,iron)==0)
    assert(dst.get_wire_connector(red,true).connect_to(storage.bus.get_wire_connector(red,true)))
  elseif t==540 then
    assert(count(dst,ammo)==13 and count(dst,iron)==2)
    b.set_requests=false
    b.circuit_condition={comparator='>',first_signal=go.value,constant=0}
    b.circuit_condition_enabled=true
  elseif t==600 then
    assert(count(dst,ammo)==0)
    storage.signals.set_slot(3,go)
  elseif t==660 then
    assert(count(dst,ammo)==13 and count(dst,iron)==0)
    b.circuit_condition_enabled=false;storage.signals.clear_slot(3);b.set_requests=true
  elseif t==900 then
    assert(storage.sensor.get_signal({type='item',name=ammo,quality='normal'},defines.wire_connector_id.circuit_green)==20)
    assert(dst.request_from_buffers and storage.buffer.get_item_count(ammo)==10)
    assert(storage.dst.get_item_count(copper)==3 and storage.dst.get_item_count('stone')==0)
    assert(storage.src.get_item_count()==40 and dst.get_item_count()==0 and src.get_item_count('stone')==2)
    assert(src.type=='container' and not point(dst).enabled and not point(peer).enabled)
    log('TG_ROBOTS vanilla delivered 3, colony isolated')
    b.circuit_condition_enabled=true
  elseif t==960 then
    assert(not b.circuit_condition.fulfilled and dst.custom_status.diode==defines.entity_status_diode.red)
    cargo.worker(home.get_inventory(defines.inventory.chest),137,128000);scene.stock(home,'tg-biter-saddle',1)
  elseif t==1300 then
    assert(home.get_item_count('tg-biter-saddle')==1 and src.get_item_count(ammo)==20,'disabled station dispatched')
    storage.signals.set_slot(3,go)
  elseif t>1300 and not storage.saved and scene.bags(ammo)>0 then
    assert(scene.bags(ammo)==13 and scene.bags(iron)==2 and scene.bags(copper)==0,serpent.line{scene.bags(ammo),scene.bags(iron),scene.bags(copper),point(dst).filters})
    storage.saved=t;log('TG_SAVED '..t);game.server_save('tg')
  elseif cold and t==cold+1 then
    check();assert(src.type=='container' and not point(dst).enabled and not point(peer).enabled)
    assert(scene.bags(ammo)==13 and count(dst,ammo)==13 and count(dst,iron)==2)
    assert(point(dst).get_section(2).group=='Wall' and b.set_requests)
    point(peer).get_section(1).set_slot(1,item(ammo,2))
    log('TG_WITHDRAW reduced shared target while loaded')
  elseif cold and t==cold+1600 then
    assert(dst.get_item_count(ammo)==5 and dst.get_item_count(iron)==2 and dst.get_item_count()==7)
    assert(src.get_item_count(ammo)==15 and src.get_item_count(iron)==8 and home.get_item_count('tg-biter-saddle')==1)
    -- Only a shared edit changes demand. No inserter or inventory change to wake dispatch.
    point(peer).get_section(1).set_slot(1,item(ammo,4))
  elseif cold and t==cold+3300 then
    assert(count(dst,ammo)==9 and dst.get_item_count(ammo)==9 and src.get_item_count(ammo)==11)
    assert(scene.bags(ammo)==0 and home.get_item_count('tg-biter-saddle')==1 and peer.get_item_count()==0)
    assert(dst.request_from_buffers and storage.buffer.get_item_count(ammo)==10)
    assert(storage.src.get_item_count()==40 and storage.dst.get_item_count()==3 and src.get_item_count('stone')==2)
    log('TG_DELIVERED shared group 13 -> 5 -> 9, circuit 2, no robot transfers');script.finish_test(true)
  end
  assert(storage.saved or t<2600,'no pickup after enable')
end)
