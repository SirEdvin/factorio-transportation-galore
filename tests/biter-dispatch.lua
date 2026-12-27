local scene=require('biter-scene')
local net=require('__transportation-galore__.domesticated-cargo-biters.network')
local ammo,iron,feed=scene.ammo,scene.iron,scene.feed
scene.prepare()
local function lane(y,cfg,item,target,second)
  local roles={{'nest',-13.5,y-1.5,{2},{target=second and 2 or 1}},
    {'trough',-10,y-1,{1,3}},{'loader',-3,y-1,{2,4},cfg},
    {'unloader',2,y-1,{3,5},{item=scene.item(item),target=target}}}
  if second then roles[5]={'unloader',8,y-1,{4},{item=scene.item(iron),target=30}} end
  local n=scene.stamp(roles)
  scene.hatch(n[1],second and 2 or 1);scene.stock(n[2],feed,16)
  return n
end
local function signal(i,letter)
  storage.signal.set_slot(i,{value={type='virtual',name='signal-'..letter,quality='normal'},min=1})
end
local function setup(s)
  local n=lane(0,{wait=0},ammo,8,true);storage.n=n
  scene.stock(n[3],ammo,8);scene.stock(n[3],iron,30)
  local g=lane(-10,{wait=100,gate=true,emergency=true},ammo,10);storage.g=g
  scene.stock(g[3],ammo,2)
  local c=s.create_entity{name='constant-combinator',position={-3.5,-14.5},force='player'}
  local red=defines.wire_connector_id.circuit_red
  assert(c.get_wire_connector(red,true).connect_to(g[3].get_wire_connector(red,true)))
  storage.signal=c.get_or_create_control_behavior().get_section(1);signal(1,'E')
  local manual=lane(30,{wait=0,gate=true,emergency=true},ammo,10)
  local off=lane(-30,{wait=0,disabled=true,gate=true,emergency=true},ammo,10)
  for _,row in ipairs{manual,off} do scene.stock(row[3],ammo,10) end
  storage.manual,storage.off=manual,off
  local green=defines.wire_connector_id.circuit_green
  local bus=assert(s.create_entity{name='constant-combinator',position={-3.5,25.5},force='player'})
  assert(bus.get_wire_connector(green,true).connect_to(manual[3].get_wire_connector(green,true)))
  storage.bus=bus
  local batch=lane(10,{wait=12},iron,16);storage.batch=batch
  scene.stock(batch[3],iron,3)
  if script.active_mods['space-age'] then
    storage.unsafe=lane(20,nil,'biter-egg',1);scene.stock(storage.unsafe[3],'biter-egg',1)
  end
end
local function units(s,y) return s.find_entities_filtered{name='tg-cargo-biter',area={{-16,y-2},{10,y+3}}} end
-- Exercise the colony's shared link with two contenders and actual endpoint alerts.
local function backoff(n)
  local a,b={entity=n[3],edges={}},{entity=n[4],id=n[4].unit_number,x=2,y=-11}
  local edge={a=a,b=b,failures=0,attempt=0}
  a.edges[b.id]=edge
  storage.colony={due={},alerts={},sequence=0}
  local first,other={},{}
  net.crossed(edge,first,'fail');assert(net.open(edge))
  net.crossed(edge,other,'fail')
  for _,delay in ipairs{300,1200,4800} do
    assert(not net.open(edge) and edge.due>=game.tick+delay and edge.due<game.tick+delay+6)
    net.retry(edge);assert(net.open(edge));edge.trial=first
    assert(not net.open(edge));net.crossed(edge,other,'success');assert(edge.fault)
    net.crossed(edge,first,'fail')
  end
  assert(not edge.due and edge.fault and not net.open(edge))
  net.retry(edge);edge.trial=other;net.crossed(edge,other,'success');assert(net.open(edge) and not edge.alert)
  log('TG_BACKOFF shared 300/1200/4800 latch and repair')
end
script.on_event(defines.events.on_tick,function(e)
  local t,s=e.tick,game.surfaces[1]
  if t<2 then return end
  if t==2 then setup(s) end
  local n,g,h=storage.n,storage.g,storage.batch
  local peers=units(s,0)
  assert(#peers<=2)
  if #peers==2 and not storage.competition then
    assert(n[3].get_item_count()==38)
    assert(n[3].remove_item{name=iron,count=4}==4);scene.stock(n[5],iron,4)
    storage.competition=t;log('TG_COMPETE '..t)
  end
  for _,u in pairs(peers) do
    local label=u.custom_status.label
    if label[3]:find(ammo,1,true) and label[3]:find(iron,1,true) then storage.mixed=true end
    assert(tonumber(label[2])>=0)
  end
  assert(n[4].get_item_count()<=8 and n[5].get_item_count()<=30)
  if t<=600 then assert(#units(s,-10)==0 and g[3].get_item_count(ammo)==2) end
  assert(storage.off[3].get_item_count(ammo)==10 and #units(s,-30)==0)
  if t<=600 then assert(storage.manual[3].get_item_count(ammo)==10 and #units(s,30)==0) end
  if t==600 then
    storage.bus.destroy()
    assert(g[3].get_signal({type='virtual',name='signal-E'},defines.wire_connector_id.circuit_red)==1)
    signal(2,'G');scene.stock(h[3],iron,2)
  end
  if t<=720 then assert(#units(s,10)==0) end
  if t==800 then assert(#units(s,10)==1 and #units(s,-10)==1);backoff(g) end
  if t==900 and storage.unsafe then
    assert(next(game.get_player(1).get_alerts{entity=storage.unsafe[3],type=defines.alert_type.custom}))
    assert(storage.unsafe[3].get_item_count('biter-egg')==1 and #units(s,20)==0)
    log('TG_UNSAFE refused egg with alert')
  end
  if t==1900 then
    assert(#peers==0 and n[5].get_item_count(iron)==30,'opposing workers failed to pass')
  end
  if t==3300 then
    assert(storage.manual[4].get_item_count(ammo)==10 and #units(s,30)==0)
    log('TG_GATES silent green held, last wire released once, manual stop held')
    assert(storage.competition and storage.mixed and #peers==0)
    assert(n[4].get_item_count(ammo)==8 and n[5].get_item_count(iron)==30 and n[3].get_item_count()==0)
    assert(g[4].get_item_count(ammo)==2 and h[4].get_item_count(iron)==5 and #units(s,10)+#units(s,-10)==0)
    assert(n[4].remove_item{name=ammo,count=1}==1 and n[5].remove_item{name=iron,count=1}==1)
    scene.stock(n[3],ammo,1);scene.stock(n[3],iron,1)
  end
  if t==5500 then
    assert(#peers==0 and n[4].get_item_count(ammo)==8 and n[5].get_item_count(iron)==30 and n[3].get_item_count()==0)
    assert(scene.bags(ammo)+scene.bags(iron)==0)
    log('TG_DELIVERED changing supply, targets, two workers, timer, emergency, gate, renewed demand');script.finish_test(true)
  end
end)