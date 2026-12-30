local scene=require('biter-scene')
local check=require('profile')
scene.prepare()
local iron=scene.iron
local cold
script.on_load(function() cold=storage.saved end)
local function lane(y,lost)
  local function target(amount) return {requests={scene.request(iron,amount)}} end
  local f=lost and game.create_force('lost') or game.forces.player
  local n=scene.stamp({{'nest',-11.5,y-1.5},{'provider',-2,y-1},
    {'requester',1,y-1,target(102)},{'requester',4,y-1,target(6)},{'requester',7,y-1,target(8)}},f)
  scene.stock(n[2],iron,18)
  scene.stock(n[3],'copper-plate',700);scene.stock(n[3],iron,98)
  scene.stock(n[1],scene.feed,4);scene.hatch(n[1],1)
  return {n=n,y=y,lost=lost}
end
local function inspect(l,t,s)
  local n,y=l.n,l.y
  local u=s.find_entities_filtered{name='tg-cargo-biter',area={{-15,y-2},{11,y+3}}}[1]
  if u then assert(not l.u or u==l.u);l.u=u end
  if not l.loaded and n[2].get_item_count()==0 then
    assert(u and math.abs(u.position.x+2)<1)
    l.loaded=t;assert(n[4].order_deconstruction(n[4].force))
    log('TG_MISSING '..y..' '..t)
  end
  local a,b=n[3].get_item_count(iron),n[5].get_item_count(iron)
  assert((a==98 or a==100) and (b==0 or b==8) and n[4].get_item_count()==0)
  if a==100 and not l.partial then
    assert(u and b==0 and math.abs(u.position.x-1)<1);l.partial=t
  end
  if b==8 and not l.last then
    assert(l.partial and u and math.abs(u.position.x-7)<1 and n[2].get_item_count()==0)
    l.last=t;log('TG_LAST '..y..' '..t..' accepted 2+0+8')
  end
  if not storage.resumed then return end
  if not l.lost and not u and not l.rest then
    assert(n[2].get_item_count(iron)==8 and a==100 and b==8)
    assert(n[1].get_item_count('tg-biter-saddle')==1)
    l.rest=t;log('TG_BACK '..t..' 8')
  elseif l.lost and storage.a.rest and not l.died and u and u.custom_status.diode==defines.entity_status_diode.red then
    assert(n[2].get_item_count()==0 and scene.bags(iron)==8)
    assert(u.force==game.forces.lost)
    log('TG_STRANDED '..t..' held=8');assert(u.die());l.died=t
  end
end
script.on_event(defines.events.on_tick,function(e)
  local t,s=e.tick,game.surfaces[1]
  if t<2 then return end
  if t==2 then storage.a=lane(-5,false);storage.b=lane(5,true) end
  local a,b=storage.a,storage.b
  if cold and not storage.resumed then
    check();assert(t==cold+1 and scene.bags(iron)==16)
    storage.resumed=t;assert(b.n[2].order_deconstruction(game.forces.lost))
    log('TG_COLD '..t..' returns=16')
  end
  inspect(a,t,s);inspect(b,t,s)
  if not storage.saved and a.last and b.last and a.u.position.x<5 then
    assert(scene.bags(iron)==16);storage.saved=t;log('TG_SAVED '..t);game.server_save('tg')
  end
  if b.died and a.rest and t>math.max(b.died,a.rest)+180 then
    local wrecks=s.find_entities_filtered{name='tg-biter-wreck'}
    assert(#wrecks==1 and scene.bags(iron)==0)
    local wreck=wrecks[1]
    assert(wreck.get_item_count(iron)==8 and wreck.get_item_count('tg-biter-broken')==1)
    assert(wreck.remove_item{name=iron,count=8}==8 and wreck.remove_item{name=iron,count=2}==0)
    assert(wreck.order_deconstruction(wreck.force))
    log('TG_DELIVERED partial, missing, last, cold returns, stranded, death, salvage');script.finish_test(true)
  end
  assert(t<4200,'return stalled '..serpent.line({a.last,b.last,a.rest,b.died}))
end)