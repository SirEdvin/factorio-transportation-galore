-- Demand disappears after pickup: returning cargo costs more than walking home empty.
local scene=require('biter-scene')
local cargo=require('__transportation-galore__.domesticated-cargo-biters.custody')
local ammo,feed=scene.ammo,scene.feed
scene.prepare(780)
local function lane(s,y,x,kind)
  local f=game.create_force(kind)
  local n=scene.stamp({{'nest',-39.5,y-1.5,{breed={enabled=true}}},{'provider',x,y-1},
    {'requester',-43,y-1,{requests={scene.request(ammo,12)}}}},f)
  local function at(name,x,y,d) return assert(s.create_entity{name=name,position={x,y},force=f,direction=d}) end
  local red=defines.wire_connector_id.circuit_red
  local bus=at('constant-combinator',-39.5,y-4.5)
  assert(n[1].get_wire_connector(red,true).connect_to(bus.get_wire_connector(red,true)))
  local dry=kind=='dry'
  if not dry then
    for i=24,728,64 do scene.stamp({{'nest',i+.5,y-6.5}},f) end
    scene.stamp({{'nest',765.5,y-6.5}},f)
  end
  cargo.worker(n[1].get_inventory(defines.inventory.chest),137,dry and 1600 or 128000)
  scene.stock(n[1],'tg-biter-saddle',1);scene.stock(n[2],ammo,12)
  if not dry then scene.stock(n[1],feed,4) end
  return {n=n,f=f,y=y,dry=dry}
end
local function inspect(l,s,t)
  local home,src,dst=table.unpack(l.n)
  if l.done then return end
  local u=l.unit
  if not u or not u.valid then
    u=s.find_entities_filtered{name='tg-cargo-biter',force=l.f,area={{-43,l.y-2},{-32,l.y+2}}}[1]
    l.unit=u
  end
  if not l.picked and src.get_item_count()==0 then
    assert(u and scene.bags(ammo)>=12 and home.get_item_count(feed)==(l.dry and 0 or 4))
    scene.stock(dst,ammo,12);l.picked=t
  end
  if not l.picked then return end
  if not l.dry then
    if not l.meal and home.get_item_count(feed)<4 then
      assert(u and scene.bags(ammo)==12 and math.abs(u.position.x+39.5)<1)
      assert(tonumber(u.custom_status.label[2])==143230 and home.get_item_count(feed)==1,serpent.line{u.position,u.custom_status})
      l.meal=t;log('TG_MEAL '..t)
    end
    if src.get_item_count(ammo)==12 then
      assert(l.meal and dst.get_item_count(ammo)==12 and scene.bags(ammo)==0,'skipped meal on loaded return')
      l.done=t
    end
    return
  end
  if not l.rest and u and u.position.x< -40 and u.speed<.02 and not u.disabled_by_script then l.slow=t end
  if not l.rest and not u then
    assert(l.slow and src.get_item_count(ammo)==12 and dst.get_item_count(ammo)==12)
    local slot=home.get_inventory(defines.inventory.chest).find_item_stack('tg-biter-worker')
    assert(slot.tags.hp==137 and slot.tags.energy==0);l.rest=t
    assert(dst.remove_item{name=ammo,count=12}==12)
  elseif l.rest and t==l.rest+600 then
    assert(not u and src.get_item_count(ammo)==12 and dst.get_item_count()==0)
    local function at(name,x,y,d) return assert(s.create_entity{name=name,position={x,y},force=l.f,direction=d}) end
    at('electric-energy-interface',-34,l.y+6);at('substation',-37,l.y+5)
    local chest=at('steel-chest',-42.5,l.y-2.5)
    at('fast-inserter',-41.5,l.y-2.5,defines.direction.west);scene.stock(chest,feed,1)
  elseif l.rest and not u and dst.get_item_count(ammo)==12 then
    assert(src.get_item_count()==0 and home.get_item_count(feed)==0 and home.get_item_count('tg-biter-saddle')==1)
    assert(home.get_inventory(defines.inventory.chest).find_item_stack('tg-biter-worker').tags.energy>0)
    l.done=t;log('TG_REFILLED '..t)
  end
end
script.on_event(defines.events.on_tick,function(e)
  local t,s=e.tick,game.surfaces[1]
  if t==2 then storage.long=lane(s,-10,764,'long');storage.short=lane(s,10,-27,'dry') end
  if t<2 or t%6~=0 then return end
  inspect(storage.short,s,t);inspect(storage.long,s,t)
  if storage.long.done and storage.short.done then
    log('TG_DELIVERED loaded return, dry slow recovery and inserter refill');script.finish_test(true)
  end
  assert(t<78000,serpent.line{storage.short.picked,storage.short.rest,storage.short.done,storage.long.picked,storage.long.meal})
end)
