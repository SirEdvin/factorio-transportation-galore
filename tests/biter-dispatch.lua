local scene=require('biter-scene')
local net=require('__transportation-galore__.domesticated-cargo-biters.network')
local iron=scene.iron
scene.prepare()
local cargo=require('__transportation-galore__.domesticated-cargo-biters.custody')
local gear='iron-gear-wheel'
local function equip(n)
  cargo.worker(n.get_inventory(defines.inventory.chest),170,128000)
  scene.stock(n,'tg-biter-saddle',1)
end
local function setup(s)
  local q=script.feature_flags.quality and 'uncommon' or 'normal';storage.q=q
  local function at(x,y,...)
    return {select('#',...)>0 and 'requester' or 'provider',x,y,{requests={...}}}
  end
  local req=scene.request
  -- Only the provider can supply. A second requester must not receive gears from the first.
  local n=scene.stamp({{'nest',-21.5,-1.5},{'nest',-18.5,-8.5},
    at(-3,-1),at(6,-1,req(iron,80,q)),at(10,-1,req(gear,3))})
  storage.n=n
  scene.stock(n[3],iron,85,q);scene.stock(n[4],iron,35,q)
  if q~='normal' then scene.stock(n[3],iron,20) end
  equip(n[1]);equip(n[2])
  -- Withdraw some surplus and top up a request while the worker is on its way.
  local race=scene.stamp({{'nest',-16.5,12.5},at(-3,13),at(6,13,req(iron,20))},game.create_force('race'))
  storage.race=race;scene.stock(race[2],iron,20);equip(race[1])
  -- Neither a resident swap nor capacity research changes the inventory counts.
  for i,name in ipairs{'swap','research'} do
    local y=-13*i
    local lane=scene.stamp({{'nest',-13.5,y-1.5},at(-10,y-1),at(19,y-1,req(scene.ammo,12))},game.create_force(name))
    storage[name]=lane
    scene.stock(lane[2],scene.ammo,12);equip(lane[1])
    lane[1].get_inventory(defines.inventory.chest).find_item_stack('tg-biter-worker').tags={hp=170,energy=i==1 and 0 or 3000}
  end
  if script.active_mods['space-age'] then
    local unsafe=scene.stamp({{'nest',-18.5,25.5},at(-3,25),at(6,25,req('biter-egg',1))})
    storage.unsafe=unsafe;scene.stock(unsafe[2],'biter-egg',1)
  end
end
-- Exercise the booking ledger with pre-existing commitments, independently of live dispatch.
local market=require('__transportation-galore__.domesticated-cargo-biters.market')
local function reservations(n,q)
  local g={id=1,nest={}}
  local c={nodes={},dirty={}};storage.colony=c
  local function node(i)
    local e=n[i];local p=e.position
    local a={id=e.unit_number,entity=e,force=e.force,surface=e.surface,x=p.x,y=p.y,point=p,
      group=g,edges={},promised={},incoming={},rejected={},logistic=i==4 and scene.point(e),
      inv=game.create_inventory(3)}
    c.nodes[a.id]=a
    return a
  end
  local a,b,src,dst=node(1),node(2),node(3),node(4)
  g.nest,g.provider,g.requester={a,b},{src},{dst}
  local key=iron..'/'..q
  scene.stock(src.inv,iron,60,q);scene.stock(dst.inv,iron,10,q)
  src.promised[key],dst.incoming[key]=15,25
  local function worker(home) return {at=home,home=home,energy=128000} end
  local x,y=worker(a),worker(b)
  -- A silent removal invalidates the point before the destruction callback runs.
  local removed=scene.stamp({{'requester',18,-1}})[1]
  local point=scene.point(removed)
  assert(removed.destroy() and not point.valid)
  g.requester[2]={entity=removed,logistic=point}
  assert(market.assign(x) and market.assign(y) and not market.assign(worker(a)))
  assert(src.promised[key]==60 and dst.incoming[key]==70)
  market.release(x);market.release(x)
  assert(src.promised[key]==36 and dst.incoming[key]==46)
  market.release(y);assert(src.promised[key]==15 and dst.incoming[key]==25)
  for _,v in pairs(c.nodes) do v.inv.destroy() end
  storage.colony=nil
  log('TG_LEDGER 15/25 + 24 + 21, repeated release safe')
end
-- Exercise the colony's shared approach with two contenders and actual endpoint alerts.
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
script.on_event(defines.events.on_tick,function(event)
  local t,s=event.tick,game.surfaces[1]
  if t<2 then return end
  if t==2 then setup(s) end
  local n,r=storage.n,storage.race
  local f=scene.item(iron,storage.q)
  local a,b=n[3].get_item_count(f),n[4].get_item_count(f)
  assert(a>=40 and b<=80 and a+b<=120)
  if t==120 then
    assert(s.count_entities_filtered{name='tg-cargo-biter',force='player'}==2 and a==85 and b==35)
    assert(s.count_entities_filtered{name='tg-cargo-biter',force='race'}==1)
    assert(r[2].remove_item{name=iron,count=13}==13);scene.stock(r[3],iron,10)
    scene.stock(n[4],gear,3);reservations(n,storage.q);backoff(n)
  end
  if t==300 then
    local swap,tech=storage.swap,storage.research
    for _,lane in ipairs{swap,tech} do
      assert(lane[1].get_item_count('tg-biter-worker')==1 and lane[2].get_item_count(scene.ammo)==12)
    end
    assert(swap[1].remove_item{name='tg-biter-worker',count=1}==1)
    cargo.worker(swap[1].get_inventory(defines.inventory.chest),170,128000)
    tech[1].force.technologies['tg-biter-capacity'].researched=true
  end
  if t==1800 then
    assert(a==40 and b==80 and n[5].get_item_count(gear)==0 and n[4].get_item_count(gear)==3,serpent.line{a,b})
    if storage.q~='normal' then assert(n[3].get_item_count(scene.item(iron))==20) end
    assert(r[2].get_item_count()==0 and r[3].get_item_count()==17)
    if storage.unsafe then
      local src=storage.unsafe[2]
      assert(src.get_item_count('biter-egg')==1 and next(game.get_player(1).get_alerts{entity=src,type=defines.alert_type.custom}))
    end
    scene.stock(r[2],iron,3)
    assert(n[4].remove_item{name=iron,quality=storage.q,count=1}==1);scene.stock(n[3],iron,1,storage.q)
  end
  if t==4000 then
    for _,lane in ipairs{storage.swap,storage.research} do
      assert(lane[3].get_item_count(scene.ammo)==12,lane[1].force.name..' did not wake dispatch')
    end
    assert(a==40 and b==80 and r[2].get_item_count()==0 and r[3].get_item_count()==20)
    assert(s.count_entities_filtered{name='tg-cargo-biter'}==0 and scene.bags(iron,storage.q)==0)
    log('TG_DELIVERED two nests 45, no reverse gears, pickup race, partial and renewed demand');script.finish_test(true)
  end
end)