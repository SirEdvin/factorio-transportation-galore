-- Save a blocked return, then change only the bar at another nest. Fill that
-- nest while the biter is walking and make the original nest available again.
local scene=require('biter-scene')
local cargo=require('__transportation-galore__.domesticated-cargo-biters.custody')
local worker,saddle,feed='tg-biter-worker','tg-biter-saddle',scene.feed
local cold
scene.prepare(100,40)
script.on_load(function() cold=storage.saved end)
local function inventory(e) return e.get_inventory(defines.inventory.chest) end
local function full(u)
  return u.custom_status and u.custom_status.label[1]=='tg-biter.nest-full'
end
local function alert()
  local kind=defines.alert_type.custom
  for _,types in pairs(game.get_player(1).get_alerts{type=kind}) do
    for _,a in pairs(types[kind] or {}) do
      if a.message and a.message[1]=='tg-biter.nest-full' then return a.target end
    end
  end
end
local function prepare()
  local n=scene.stamp({{'nest',-8.5,-1.5},{'provider',-3,-1},
    {'requester',5,-1,{requests={scene.request(scene.ammo,4)}}},{'nest',-20.5,-1.5}})
  storage.nodes=n
  storage.q=script.feature_flags.quality and 'uncommon' or 'normal'
  cargo.worker(inventory(n[1]),137,128000)
  inventory(n[1])[1].tags={hp=137,energy=128000,identity='lark'}
  scene.stock(n[1],saddle,1,storage.q);scene.stock(n[2],scene.ammo,4)
  inventory(n[4]).set_bar(1)
  -- Deliberately leave a nearby disconnected nest empty.
  storage.other=scene.stamp({{'nest',70.5,6.5}})[1]
  for i=1,2 do
    local e=scene.stamp({{'nest',70.5,8.5+i*6}})[1]
    storage[i]=e
    scene.stock(e,feed,2)
  end
end
script.on_event(defines.events.on_tick,function(event)
  local t,s=event.tick,game.surfaces[1]
  if t==2 then prepare() end
  if not storage.nodes or storage.saved and not cold then return end
  local home,src,dst,alt=table.unpack(storage.nodes)
  if t==100 then
    for i=1,2 do
      local inv=inventory(storage[i])
      assert(inv.is_empty())
      if i==2 then for j=1,50 do cargo.worker(inv,180,j) end end
      assert(inv.insert{name='iron-plate',count=10000}>0)
    end
  end
  if t==320 then
    for i=1,2 do assert(storage[i].custom_status.label[1]=='tg-biter.no-space') end
    assert(scene.bags(feed)==4)
    for i=1,2 do assert(storage[i].remove_item{name='iron-plate',count=100}==100) end
  end
  if t==480 then
    assert(storage[1].get_item_count(worker)==1 and storage[1].get_item_count(feed)==0)
    assert(storage[2].get_item_count(worker)==50 and storage[2].get_item_count(feed)==2)
    assert(scene.bags(feed)==0);log('TG_HATCH delayed birth and refund once')
  end
  local u=s.find_entities_filtered{name='tg-cargo-biter'}[1]
  if u and not storage.unit then
    storage.unit=u
    assert(inventory(home).insert{name='iron-plate',count=10000}==6400)
  end
  if not storage.unit then assert(t<350);return end
  assert(src.get_item_count()+scene.bags(scene.ammo)+dst.get_item_count()==4)
  assert(storage.other.get_item_count()==0 and s.count_entities_filtered{name='tg-biter-cache'}==0)
  if not u then
    assert(cold and storage.release and not storage.unit.valid and dst.get_item_count()==4)
    local inv=inventory(home)
    assert(inv.get_item_count(worker)==1 and inv.get_item_count(scene.item(saddle,storage.q))==1)
    local tags=inv.find_item_stack(worker).tags
    assert(tags.identity=='lark' and tags.hp==137 and tags.energy>0 and tags.energy<storage.energy)
    assert(scene.bags(worker)==0 and scene.bags(saddle,storage.q)==0 and alt.get_item_count()==0)
    if t>storage.release+300 then
      assert(not alert());log('TG_DELIVERED full, reload, reroute, full on arrival, automatic recovery and alert cleared')
      script.finish_test(true)
    end
    return
  end
  assert(u==storage.unit and scene.bags(worker)==1 and scene.bags(saddle,storage.q)==1)
  assert(home.get_item_count(worker)==0 and alt.get_item_count()==0)
  if not storage.saved then
    assert(t<2300)
    if not full(u) then return end
    assert(math.abs(u.position.x+8.5)<1 and dst.get_item_count()==4)
    storage.saved=t;game.server_save('tg');log('TG_SAVED waiting outside full nest')
    return
  end
  local elapsed=t-storage.saved
  if elapsed<=220 then
    assert(full(u) and math.abs(u.position.x+8.5)<1)
    if elapsed==220 then
      assert(alert()==u)
      for _,inv in pairs(game.get_script_inventories('transportation-galore')['transportation-galore']) do
        local item=inv.find_item_stack(worker)
        if item then storage.energy=item.tags.energy end
      end
      assert(storage.energy and storage.energy<128000)
      inventory(alt).set_bar();log('TG_RESUME bar opened')
    end
  elseif not storage.race and u.position.x< -12 then
    assert(not alert());inventory(alt).set_bar(1);storage.race=true
  elseif storage.race and full(u) and not storage.one then
    assert(math.abs(u.position.x+20.5)<1)
    assert(home.remove_item{name='iron-plate',count=100}==100)
    storage.one=t;log('TG_REFUSED alternate filled on approach')
  end
  if storage.one and not storage.release and t>=storage.one+210 then
    assert(full(u) and alert()==u and math.abs(u.position.x+20.5)<1)
    assert(home.remove_item{name='iron-plate',count=100}==100);storage.release=t
  end
  assert(elapsed<2600)
end)
