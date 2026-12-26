local scene=require('biter-scene')
local check=require('profile')
local worker,ammo,feed='tg-biter-worker',scene.ammo,scene.feed
local enabled=settings.startup['tg-enable-cargo-biters'].value
local phase
script.on_load(function() phase=storage.phase end)
scene.prepare(64)
local function save(stage,t)
  storage.phase,storage.tick=stage,t
  game.server_save('tg');log('TG_SAVED '..stage..' '..t)
end
local function slot(e) return e.get_inventory(defines.inventory.chest)[1] end
local function tag(s,hp,j)
  assert(s.set_stack{name=worker});s.tags={hp=hp,energy=j}
end
local function lane(y)
  return scene.stamp({{'nest',-4.5,y-1.5,{2}},{'loader',0,y-1,{1,3}},
    {'unloader',46,y-1,{2},{item=scene.item(ammo),target=12}}})
end
local function reserve(u) return tonumber(u.custom_status.label[2]) end
local function setup()
  game.speed=5
  storage.move,storage.sleep,storage.tagged,storage.high=lane(-24),lane(-12),lane(12),lane(24)
  tag(slot(storage.move[1]),131,12500);scene.stock(storage.move[2],ammo,12)
  tag(slot(storage.sleep[1]),132,9876)
  storage.bag=game.create_inventory(1);tag(storage.bag[1],133,12345)
  local n=scene.stamp({{'nest',-7.5,-1.5,{2}},{'trough',-4,-1,{1,3}},
    {'loader',0,-1,{2,4}},{'unloader',10,-1,{3},{item=scene.item(ammo),target=12}}})
  storage.dine=n;scene.hatch(n[1],1);scene.stock(n[2],feed,4);scene.stock(n[3],ammo,12)
end
local function recovered(s,resume)
  local total,cargo=0,0
  for _,e in pairs(s.find_entities_filtered{name='tg-biter-wreck'}) do
    local inv=e.get_inventory(defines.inventory.chest)
    local a=assert(inv.find_item_stack(worker));local tag=a.tags
    total=total+inv.get_item_count(worker);cargo=cargo+inv.get_item_count(ammo)
    if tag.hp==131 then
      assert(tag.energy>0 and tag.energy<12320 and e.get_item_count(ammo)==12)
    elseif tag.hp==132 then
      assert(tag.energy==9876)
      if resume then assert(slot(storage.sleep[1]).swap_stack(a)) end
    else assert(tag.hp==180 and tag.energy==0) end
  end
  assert(total==3 and cargo==12 and scene.bags(ammo)==0,serpent.line{total,cargo})
end
script.on_event(defines.events.on_tick,function(event)
  local t,s=event.tick,game.surfaces[1]
  if t<2 or storage.phase~=phase then return end
  if not phase then
    if t==2 then setup() end
    for _,obj in pairs(rendering.get_all_objects('transportation-galore')) do
      if obj.type=='animation' and obj.animation=='tg-biter-trough' then storage.eat=storage.eat or t end
    end
    if storage.eat and t==storage.eat+30 then
      local m=assert(s.find_entities_filtered{name='tg-cargo-biter',area={{-3,-26},{46,-20}}}[1])
      assert(m.position.x>0 and reserve(m)==12320 and scene.bags(ammo)==12)
      assert(storage.dine[1].get_item_count()==0 and storage.dine[2].get_item_count()==4)
      assert(storage.sleep[1].get_item_count()==0)
      storage.m=m;save('old',t)
    end
    assert(t<1200,'no old meal');return
  end
  local dt=t-storage.tick
  if phase=='old' then
    if dt==1 then
      check();assert(storage.bag[1].tags.energy==12345)
      if enabled then
        assert(storage.m.valid and reserve(storage.m)==12320 and scene.bags(ammo)==12)
      else recovered(s,false) end
    end
    if dt==18 then save(enabled and 'on' or 'off',t) end
    return
  end
  if dt==1 then
    game.get_player(1).teleport({-25,-25})
    assert(enabled==(script.test_arg~='disabled'))
    if phase=='off' then recovered(s,enabled) end
    if enabled then
      assert(slot(storage.tagged[1]).swap_stack(storage.bag[1]))
      tag(slot(storage.high[1]),134,143160)
      for _,n in ipairs{storage.sleep,storage.tagged,storage.high} do scene.stock(n[2],ammo,12) end
    end
  end
  if not enabled then
    if dt==180 then recovered(s,false);log('TG_DELIVERED disabled salvage');script.finish_test(true) end
    return
  end
  if phase=='on' and not storage.fed and storage.dine[2].get_item_count()==0 then
    local u=assert(s.find_entities_filtered{name='tg-cargo-biter',area={{-6,-2},{0,2}}}[1])
    assert(reserve(u)==128000 and dt<=48);storage.fed=true
  end
  if dt%6==0 then
    for _,u in pairs(s.find_entities_filtered{name='tg-cargo-biter'}) do
      local hp=u.health
      if hp~=180 and u.position.x>45 and u.disabled_by_script then
        local j=({[131]=9560,[132]=6936,[133]=9405,[134]=140220})[hp]
        assert(reserve(u)==j,serpent.line{hp,reserve(u),j});storage[hp]=true
      end
    end
  end
  if dt==4200 then
    assert(storage[132] and storage[133] and storage[134] and not storage.bag[1].valid_for_read)
    for _,n in ipairs{storage.sleep,storage.tagged,storage.high} do assert(n[3].get_item_count(ammo)==12) end
    if phase=='on' then
      assert(storage[131] and storage.fed and storage.move[3].get_item_count(ammo)==12 and storage.dine[4].get_item_count(ammo)==12,
        serpent.line{storage[131],storage.fed,storage.move[3].get_item_count(),storage.dine[4].get_item_count(),storage.dine[2].get_item_count(),scene.bags(ammo)})
    else assert(storage.move[3].get_item_count()==0 and storage.dine[2].get_item_count()==4) end
    assert(s.count_entities_filtered{name='tg-cargo-biter'}==0 and scene.bags(ammo)==0)
    log('TG_DELIVERED '..script.test_arg..' exact reserves, sleepers, tags and custody');script.finish_test(true)
  end
end)
