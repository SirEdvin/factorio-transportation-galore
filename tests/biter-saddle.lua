local scene=require('biter-scene')
local cargo=require('__transportation-galore__.domesticated-cargo-biters.custody')
scene.prepare(410,40)
local cold
script.on_load(function() cold=storage.saved end)
local function exercise()
  local pair=game.create_inventory(2)
  for name,count in pairs{['tg-biter-saddle']=50,['tg-biter-feed']=200} do
    assert(prototypes.item[name].stack_size==count)
    assert(pair.insert{name=name,count=count}==count)
  end
  assert(pair.insert{name='tg-biter-saddle',count=1}==0 and pair.insert{name='tg-biter-feed',count=1}==0)
  pair.destroy()
  local f=game.forces.player
  local src,dst=game.create_inventory(30),game.create_inventory(30)
  local w={home={force=f}}
  local function take(name,n,expected,q)
    local j={src={inv=src},f={name=name,quality=q or 'normal'}}
    local got=cargo.pick(w,j,n)
    assert(got==expected,name..' '..got..' expected '..expected)
    return j
  end
  local function recover(n)
    assert(w.bag.get_item_count()==n)
    assert(cargo.empty(w.bag,dst) and dst.get_item_count()==n)
    assert(cargo.empty(w.bag,dst) and dst.get_item_count()==n)
    w.bag.destroy();w.bag=nil;dst.clear();src.clear()
  end
  local iron,ammo='iron-plate','firearm-magazine'
  local q=script.feature_flags.quality and 'uncommon' or 'normal'
  assert(not f.technologies['tg-biter-capacity'].researched)
  assert(src.insert{name=iron,count=30}==30 and src.insert{name='copper-plate',count=10,quality=q}==10)
  local a=take('copper-plate',10,10,q)
  local b=take(iron,30,14)
  assert(w.bag[1].quality.name==q and w.bag.weight==24000 and src.get_item_count()==16)
  assert(cargo.give(w,b,dst,14)==14 and cargo.give(w,b,dst,14)==0 and dst.get_item_count(iron)==14)
  assert(cargo.give(w,a,dst,10)==10 and w.bag.is_empty() and dst.get_item_count(a.f)==10)
  w.bag.destroy();w.bag=nil;dst.clear();src.clear()
  src.insert{name=ammo,count=18};src[1].ammo=3
  take(ammo,18,12);assert(w.bag.weight==120000 and src.get_item_count()==6)
  assert(w.bag[1].ammo==3 or src[1].ammo==3);recover(12)
  src[1].set_stack{name=ammo,count=1};src[1].ammo=3
  take(ammo,1,1);assert(w.bag[1].ammo==3)
  assert(cargo.empty(w.bag,dst) and dst[1].ammo==3 and src.is_empty());w.bag.destroy();w.bag=nil;dst.clear()
  src.insert{name=iron,count=13}
  for i=1,13 do take(iron,1,i<=12 and 1 or 0) end
  assert(src.get_item_count()==1);recover(12)
  src[1].set_stack{name='tg-biter-worker',count=1};src[1].tags={energy=315,hp=17}
  take('tg-biter-worker',1,1);assert(cargo.empty(w.bag,dst) and dst[1].tags.hp==17 and dst[1].tags.energy==315 and src.is_empty());dst.clear();w.bag.destroy();w.bag=nil
  src[1].set_stack{name='blueprint-book',count=1}
  local main=defines.inventory.item_main
  assert(src[1].get_inventory(main).insert{name='blueprint',count=1}==1)
  take('blueprint-book',1,1);assert(cargo.empty(w.bag,dst) and src.is_empty() and dst[1].get_inventory(main).get_item_count('blueprint')==1)
  dst.clear();w.bag.destroy();w.bag=nil
  src.insert{name='rocket-silo',count=2};src.insert{name=iron,count=1}
  take('rocket-silo',2,1);assert(w.bag.weight>120000);take(iron,1,0);assert(src.get_item_count()==2);recover(1)
  f.technologies['tg-biter-capacity'].researched=true
  src.insert{name=iron,count=50};take(iron,50,48);assert(src.get_item_count()==2);recover(48)
  src.insert{name=ammo,count=26};take(ammo,26,24);assert(w.bag.weight==240000 and src.get_item_count()==2);recover(24)
  if script.active_mods['space-age'] then
    src.insert{name='biter-egg',count=1};take('biter-egg',1,0);assert(not w.bag and src.get_item_count()==1)
    src.clear();src.insert{name='nutrients',count=5};src[1].spoil_tick=game.tick+90
    local deadline=src[1].spoil_tick
    local j=take('nutrients',5,5);assert(w.bag[1].spoil_tick==deadline)
    storage.w,storage.j,storage.dst=w,j,dst
  else dst.destroy() end
  src.destroy()
  log('TG_SADDLE 24/48 count, 120/240 kg, slots=12, overweight, mixed, tags, book, ammo')
end
local feed,worker,saddle=scene.feed,'tg-biter-worker','tg-biter-saddle'
local red=defines.wire_connector_id.circuit_red
local function signal(value)
  local section=storage.bus.get_or_create_control_behavior().get_section(1)
  if value then section.set_slot(1,{value={type='virtual',name='signal-G',quality='normal'},min=value})
  else section.clear_slot(1) end
end
local function lane(y,x,amount,residents,count,q)
  -- Use independent forces: these neighboring test lanes would otherwise form one colony.
  local force=game.create_force('lane'..y)
  local n=scene.stamp({{'nest',-8.5,y-1.5},{'provider',-3,y-1},
    {'requester',x,y-1,{requests={scene.request(scene.iron,amount)}}},
    count>1 and {'nest',-15.5,y-1.5} or nil},force)
  for i=50,x,60 do scene.stamp({{'nest',i+.5,y-6.5}},force) end
  local inv=n[1].get_inventory(defines.inventory.chest)
  for i=1,residents do cargo.worker(inv,170,128000) end
  scene.stock(n[1],saddle,count,q)
  scene.stock(n[2],scene.iron,amount)
  return n
end
local function prepare(s)
  game.forces.player.technologies['tg-biter-capacity'].researched=false
  storage.q=script.feature_flags.quality and 'uncommon' or 'normal'
  local home=scene.stamp({{'nest',-18.5,-1.5,{breed={enabled=true}}}})[1]
  storage.home=home
  storage.bus=s.create_entity{name='constant-combinator',position={-22.5,-1.5},force='player'}
  assert(home.get_wire_connector(red,true).connect_to(storage.bus.get_wire_connector(red,true)))
  scene.stock(home,feed,100)
  storage.one=lane(12,5,48,2,1,storage.q)
  storage.wall=s.create_entity{name='stone-wall',force='player',position={-8.5,12.5}}
  assert(storage.wall.valid)
  storage.many=lane(-14,382,31*24,50,31,storage.q)
  scene.stock(storage.many[1],feed,62)
  storage.race=lane(26,12,1,49,1,storage.q)
end
local function phase(n)
  return n.custom_status and n.custom_status.label[1]
end
local function total(n,item)
  return n[1].get_item_count(item)+n[4].get_item_count(item)
end
local function verify(t,s)
  local home,one,many,race=storage.home,storage.one,storage.many,storage.race
  local count=home.get_item_count(worker)
  local gear=scene.item(saddle,storage.q)
  if t==210 then
    assert(phase(home)=='tg-biter.paused' and count==0 and home.get_item_count(feed)==100)
    signal(1)
    assert(one[1].get_item_count(gear)==1 and one[1].get_item_count(worker)==2 and one[2].get_item_count()==48)
    storage.wall.destroy()
  elseif t==340 then
    assert(home.get_item_count(feed)==98 and count==0)
    signal(nil)
  elseif t==395 and not storage.saved then
    assert(phase(home)=='tg-biter.paused' and count==0 and home.get_item_count(feed)==98)
    if game.is_multiplayer() then storage.saved=t;log('TG_SAVED paused hatch');game.server_save('tg') end
  elseif t==550 then
    assert((cold or not storage.saved) and count==0 and home.get_item_count(feed)==98)
    assert(home.get_wire_connector(red,false).disconnect_from(storage.bus.get_wire_connector(red,false)))
  elseif t==720 then
    assert(count==1,'resume lost progress '..count)
    assert(home.get_wire_connector(red,true).connect_to(storage.bus.get_wire_connector(red,true)))
  elseif t==845 then
    assert(count==1 and phase(home)=='tg-biter.paused');signal(1)
    log('TG_RESUME prepaid hatch and reconnect')
  elseif t==13400 then
    assert(count==50 and home.get_item_count(feed)==0 and phase(home)=='tg-biter.dormant',count)
    scene.stock(home,feed,64)
    assert(home.remove_item{name=worker,count=30}==30)
  elseif t==13800 then
    assert(count==20 and home.get_item_count(feed)==64 and phase(home)=='tg-biter.dormant')
    assert(home.remove_item{name=worker,count=1}==1)
  elseif t==14200 then
    assert(count>19 and phase(home)=='tg-biter.incubating')
    log('TG_RESTART 50/20/19')
  end
  if t%6~=0 then return end
  local units=s.find_entities_filtered{name='tg-cargo-biter',area={{-15,8},{14,16}}}
  assert(#units<=1 and one[1].get_item_count(gear)+#units==1 and one[1].get_item_count(worker)+#units==2)
  if one[3].get_item_count()==48 and #units==0 and not storage.reused then
    storage.reused=true
    assert(one[3].remove_item{name=scene.iron,count=24}==24);scene.stock(one[2],scene.iron,24)
    log('TG_REUSE '..storage.q)
  end
  if not storage.racing and race[3].get_item_count()==1 then
    assert(race[1].get_item_count(worker)==48)
    cargo.worker(race[1].get_inventory(defines.inventory.chest),180,0)
    storage.racing=true
  end
  if storage.racing and not storage.offered then
    local u=s.find_entities_filtered{name='tg-cargo-biter',area={{-15,22},{17,31}}}[1]
    if u and u.position.x< -4 then scene.stock(race[1],feed,2);storage.offered=t end
  elseif storage.offered and not storage.refunded then
    if race[1].get_item_count(feed)==0 then storage.paid=true end
    if race[1].get_item_count(worker)==50 then
      assert(storage.paid and race[1].get_item_count(feed)==2 and race[1].get_item_count(gear)==1)
      storage.refunded=true;log('TG_REFUND arrival at 49')
    end
  end
  if t%60~=0 then return end
  local at=total(many,worker)
  local away=s.count_entities_filtered{name='tg-cargo-biter',area={{-20,-24},{410,-4}}}
  assert(total(many,gear)+away==31)
  if away>0 and away<=30 and not storage.out then assert(at+away==50 and many[1].get_item_count(feed)==62) end
  if away==31 and at==19 then storage.out=true end
  if away==31 and at==50 and not storage.full then
    assert(storage.out and many[1].get_item_count(feed)==0);storage.full=true;log('TG_FULL 50 + 31 away')
  end
  if t==24000 then
    assert(storage.reused and one[3].get_item_count()==48 and one[1].get_item_count(gear)==1)
    assert(storage.refunded and count==50 and home.get_item_count(feed)==2)
    assert(storage.full and at==81 and away==0 and many[3].get_item_count()==31*24,serpent.line{at,away,many[3].get_item_count()})
    assert(many[1].get_item_count(worker)==63 and many[1].get_item_count(gear)==13)
    assert(many[4].get_item_count(worker)==18 and many[4].get_item_count(gear)==18)
    assert(s.count_entities_filtered{name='tg-biter-cache'}==0)
    log('TG_DELIVERED 63 home + 18 at alternate, 31 saddles, no idle drain');script.finish_test(true)
  end
end
script.on_event(defines.events.on_tick,function(e)
  if e.tick==2 then exercise() end
  if e.tick==120 then
    if storage.w then
      local w,j,d=storage.w,storage.j,storage.dst
      assert(cargo.held(w,j)==0 and cargo.give(w,j,d,5)==0)
      assert(cargo.give(w,j,d)==5 and cargo.give(w,j,d)==0 and d.get_item_count('spoilage')==5 and w.bag.is_empty())
      w.bag.destroy();d.destroy()
    end
    prepare(game.surfaces[1])
  end
  if e.tick>=120 then verify(e.tick,game.surfaces[1]) end
end)