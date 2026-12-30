local scene=require('biter-scene')
local cargo=require('__transportation-galore__.domesticated-cargo-biters.custody')
local ammo,feed=scene.ammo,scene.feed
scene.prepare(1300,52)
local function lane(y,kind)
  local f=game.create_force(kind)
  local name=kind=='heavy' and 'rocket-silo' or ammo
  local count=name==ammo and 12 or 1
  local x=kind=='far' and 1281 or 1280
  -- Home is on the return line: 3.5 empty out + 1280 loaded + 1276.5 empty back.
  local n=scene.stamp({{'nest',3.5,y-1.5,{breed={enabled=true}}},{'provider',0,y-1},
    {'requester',x,y-1,{requests={scene.request(name,count)}}}},f)
  for i=64,1280,64 do scene.stamp({{'nest',i+.5,y-7.5}},f) end
  local bus=assert(n[1].surface.create_entity{name='constant-combinator',position={3.5,y-4.5},force=f})
  local red=defines.wire_connector_id.circuit_red
  assert(n[1].get_wire_connector(red,true).connect_to(bus.get_wire_connector(red,true)))
  cargo.worker(n[1].get_inventory(defines.inventory.chest),150,kind=='credit' and 128140 or 0)
  scene.stock(n[1],'tg-biter-saddle',1);scene.stock(n[2],name,count)
  if kind~='empty' and kind~='credit' then scene.stock(n[1],feed,kind=='three' and 3 or 4) end
  return {n=n,y=y,force=f,kind=kind,name=name,count=count}
end
local function inspect(l,t,s)
  local home,src,dst=table.unpack(l.n)
  local unit=l.unit
  if unit and not unit.valid then l.unit=nil;unit=nil end
  if not unit and not l.done and not l.drop then
    unit=s.find_entities_filtered{name='tg-cargo-biter',force=l.force,area={{-3,l.y-2},{7,l.y+2}}}[1]
    l.unit=unit
  end
  if l.kind=='three' and t==1200 then
    assert(not unit and home.get_item_count(feed)==3 and src.get_item_count()==12)
    scene.stock(home,feed,1);l.kind='refilled'
  end
  if l.kind=='empty' or l.kind=='far' or l.kind=='heavy' or l.kind=='three' then
    assert(not unit and src.get_item_count(l.name)==l.count and dst.get_item_count()==0,l.kind)
    return
  end
  if l.done then assert(not unit);return end
  local extra=l.kind=='credit' and 140 or 0
  if not unit then
    if not l.drop then assert(t<(l.repeat_at or 0)+1800,l.kind);return end
    local worker=home.get_inventory(defines.inventory.chest).find_item_stack('tg-biter-worker')
    assert(worker.tags.hp==150 and worker.tags.energy==extra and home.get_item_count('tg-biter-saddle')==1)
    assert(home.get_item_count(feed)==0 and dst.get_item_count(ammo)==12 and src.get_item_count()==0)
    if l.kind=='exact' and not l.repeat_at then
      l.repeat_at=t;l.pick,l.drop=nil,nil
      assert(dst.remove_item{name=ammo,count=12}==12);scene.stock(src,ammo,12);scene.stock(home,feed,4)
    else l.done=t end
    return
  end
  local x,j=unit.position.x,tonumber(unit.custom_status.label[2])
  if not l.pick and src.get_item_count()==0 then
    assert(j==127860+extra and unit.health==150 and home.get_item_count(feed)==0,serpent.line{l.kind,j,x})
    l.pick=t;log('TG_PICK '..l.kind..' '..t..' '..j)
  end
  if x>20 and x<1260 and not unit.disabled_by_script then assert(unit.speed>.025,'exhausted travel '..unit.speed) end
  if not l.drop and dst.get_item_count()>0 then
    assert(l.pick and j==51060+extra and x>1278 and dst.get_item_count(ammo)==12,serpent.line{j,x,t})
    l.drop=t;log('TG_DROP '..l.kind..' '..t..' '..j)
  end
end
script.on_event(defines.events.on_tick,function(e)
  local t,s=e.tick,game.surfaces[1]
  if t==2 then
    game.get_player(1).teleport({-25,-25});storage.lanes={}
    for i,kind in ipairs{'exact','credit','three','far','heavy','empty'} do
      storage.lanes[i]=lane(i*14-49,kind)
    end
  end
  if t<2 or t%12~=0 then return end
  local lanes=storage.lanes
  for _,l in ipairs(lanes) do inspect(l,t,s) end
  if lanes[1].done and lanes[2].done and lanes[3].done then
    assert(scene.bags(ammo)==0 and s.count_entities_filtered{name='tg-cargo-biter'}==0)
    log('TG_DELIVERED 1280 tiles twice, surplus credit, short meal, empty and overweight '..t)
    script.finish_test(true)
  end
  assert(t<165000,'outpost stalled')
end)
