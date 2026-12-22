local scene=require('biter-scene')
local check=require('profile')
scene.prepare()
local iron,feed,row=scene.iron,scene.feed,scene.row
local cold
script.on_load(function() cold=storage.saved end)
local function lane(y,lost)
  local function target(amount) return {item=scene.item(iron),target=amount} end
  local nodes={{'nest',-11.5,y-1.5,{2}},{'trough',-8,y-1,{1,3,4}},
    {'loader',-5,y-1,{2,4}},{'loader',-2,y-1,{2,3,5}},
    {'unloader',1,y-1,{4,6,7},target(102)},{'unloader',4,y-1,{5,7},target(6)},
    {'unloader',7,y-1,{5,6},target(8)}}
  local route={row(3,'loader',iron,4),row(4,'loader',iron,14),row(5,'unloader',iron,4),
    row(6,'unloader',iron,6),row(7,'unloader',iron,8)}
  local n=scene.stamp(nodes,route,true)
  scene.stock(n[3],iron,4);scene.stock(n[4],iron,14)
  scene.stock(n[5],'copper-plate',700);scene.stock(n[5],iron,98)
  scene.stock(n[2],feed,12);scene.hatch(n[1],1)
  return {n=n,y=y,lost=lost}
end
local function inspect(l,t,s)
  local n,y=l.n,l.y
  local u=s.find_entities_filtered{name='tg-cargo-biter',area={{-15,y-2},{11,y+3}}}[1]
  if u then assert(not l.u or u==l.u);l.u=u end
  if not l.loaded and n[4].get_item_count()==0 then
    assert(u and math.abs(u.position.x+2)<1 and n[3].get_item_count()==0)
    l.loaded=t;assert(n[6].order_deconstruction('player'))
    log('TG_MISSING '..y..' '..t)
  end
  local a,b=n[5].get_item_count(iron),n[7].get_item_count(iron)
  assert((a==98 or a==100) and (b==0 or b==8) and n[6].get_item_count()==0)
  if a==100 and not l.partial then
    assert(u and b==0 and math.abs(u.position.x-1)<1);l.partial=t
  end
  if b==8 and not l.last then
    assert(l.partial and u and math.abs(u.position.x-7)<1 and n[3].get_item_count()+n[4].get_item_count()==0)
    l.last=t;log('TG_LAST '..y..' '..t..' accepted 2+0+8')
  end
  if not storage.resumed then return end
  if n[4].get_item_count()>0 then
    assert(n[4].get_item_count(iron)==6 and a==100 and b==8)
    if not l.lost then
      assert(n[3].get_item_count(iron)==2)
      if not u and not l.rest then l.rest=t;log('TG_BACK '..t..' 2+6') end
    elseif storage.a.rest and not l.died and u.custom_status.diode==defines.entity_status_diode.red then
      assert(n[3].get_item_count()==0 and scene.bags(iron)==2)
      local alerts=game.get_player(1).get_alerts{entity=u,type=defines.alert_type.custom}
      assert(next(alerts));log('TG_ALERT '..t..' held=2')
      assert(u.die());l.died=t
    end
  end
end
script.on_event(defines.events.on_tick,function(e)
  local t,s=e.tick,game.surfaces[1]
  if t<2 then return end
  if t==2 then storage.a=lane(-5,false);storage.b=lane(5,true) end
  local a,b=storage.a,storage.b
  if cold and not storage.resumed then
    check();assert(t==cold+1 and scene.bags(iron)==16)
    storage.resumed=t;assert(b.n[3].order_deconstruction('player'))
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
    assert(wreck.get_item_count(iron)==2 and wreck.get_item_count('tg-biter-broken')==1)
    assert(wreck.remove_item{name=iron,count=2}==2 and wreck.remove_item{name=iron,count=2}==0)
    assert(wreck.order_deconstruction('player'))
    log('TG_DELIVERED partial, missing, last, cold returns, stranded, death, salvage');script.finish_test(true)
  end
  assert(t<4200,'return stalled '..serpent.line({a.last,b.last,a.rest,b.died}))
end)