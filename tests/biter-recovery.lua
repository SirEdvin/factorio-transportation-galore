local scene=require('biter-scene')
local ammo,worker,saddle,broken=scene.ammo,'tg-biter-worker','tg-biter-saddle','tg-biter-broken'
scene.prepare()
local function equip(n)
  local slot=assert(n.get_inventory(defines.inventory.chest).find_empty_stack())
  assert(slot.set_stack{name=worker});slot.tags={hp=134,energy=128000,identity='rook'}
  scene.stock(n,saddle,1,storage.q)
end
local function lane(f,y,count)
  local n=scene.stamp({{'nest',-9.5,y-1.5},{'provider',-4,y-1},
    {'requester',14,y-1,{requests={scene.request(ammo,12)}}}},f)
  equip(n[1]);scene.stock(n[2],ammo,count)
  return n
end
local function unit(s,f) return s.find_entities_filtered{name='tg-cargo-biter',force=f}[1] end
local function verify(inv)
  assert(inv.get_item_count(worker)==1 and inv.get_item_count(scene.item(saddle,storage.q))==1)
  local tags=inv.find_item_stack(worker).tags
  assert(tags.identity=='rook' and tags.hp==134 and tags.energy>0 and tags.energy<128000)
  assert(inv.get_item_count(ammo)==12 and inv.get_item_count(broken)==0)
end
local function interactive(p,s,n)
  local u=unit(s,p.force)
  if not storage.lost and n[2].get_item_count()==0 then
    scene.stock(n[3],ammo,12);storage.lost=true
  end
  if storage.lost and u and u.position.x>12 and u.disabled_by_script and not storage.marked then
    assert(n[2].order_deconstruction(p.force));storage.marked=true
  end
  if storage.lost and u and not storage.alert and u.custom_status.diode==defines.entity_status_diode.red then
    assert(scene.bags(ammo)==12);p.teleport({u.position.x,u.position.y+3});p.zoom=1
    storage.alert=true;log('TG_RESCUE '..serpent.line(u.position))
  elseif storage.alert and not u then
    verify(p.get_main_inventory());assert(scene.bags(ammo)==0 and n[3].get_item_count()==12)
    assert(s.count_entities_filtered{name={'tg-biter-wreck','tg-biter-cache'}}==0)
    game.take_screenshot{player=p,show_gui=true,path='rescued.png',force_render=true}
    storage.done=true;log('TG_DELIVERED live collection with original gear, tags and ammunition')
  end
end
script.on_event(defines.events.on_tick,function(event)
  local t,s=event.tick,game.surfaces[1]
  local p=game.get_player(1)
  if not p or storage.done then return end
  if not storage.n then
    storage.q=script.feature_flags.quality and 'uncommon' or 'normal'
    p.teleport({1,5});p.get_main_inventory().clear()
    storage.n=lane(p.force,0,script.test_arg and 36 or 12)
    if script.test_arg then
      storage.other=lane(game.create_force('removed'),16,12);storage.deaths=0
    end
    return
  end
  local n,r=storage.n,storage.other
  if not r then return interactive(p,s,n) end
  local u=unit(s,p.force)
  if u and storage.deaths<2 and u.position.x>1 then
    assert(u.die());storage.deaths=storage.deaths+1;equip(n[1])
  end
  -- Interrupt coverage without replacing either endpoint. This is not a manual retry.
  if storage.deaths==2 and not storage.split then
    assert(n[1].order_deconstruction(p.force));storage.split=t
  elseif storage.split and t==storage.split+60 then
    n[1].cancel_deconstruction(p.force)
    assert(not n[1].to_be_deconstructed())
  elseif storage.split and t>storage.split+60 then
    assert(not u,'reconnected coverage sent a replacement through danger')
  end
  local away=unit(s,r[1].force)
  if away and away.position.x>0 then
    assert(r[1].order_deconstruction(r[1].force))
    local wreck=assert(s.find_entities_filtered{name='tg-biter-wreck',force=r[1].force}[1])
    verify(wreck.get_inventory(defines.inventory.chest))
    assert(wreck.destroy{raise_destroy=true});storage.removed=true
  end
  if t==4800 then
    assert(storage.removed and storage.deaths==2 and not u and not away and scene.bags(ammo)==0)
    assert(n[1].get_item_count(worker)==1 and n[1].get_item_count(scene.item(saddle,storage.q))==1)
    assert(n[2].get_item_count(ammo)==12 and n[3].get_item_count()==0 and r[3].get_item_count()==0)
    local count,danger=0,false
    local kind=defines.alert_type.custom
    for _,alerts in pairs(p.get_alerts{type=kind}) do
      for _,a in pairs(alerts[kind] or {}) do
        if a.target==n[2] and a.message[1]=='tg-biter.danger' then danger=true end
      end
    end
    for _,e in pairs(s.find_entities_filtered{name='tg-biter-wreck',force=p.force}) do
      assert(e.get_item_count(ammo)==12 and e.get_item_count(scene.item(broken,storage.q))==1 and e.get_item_count()==13)
      count=count+1
    end
    assert(count==2 and danger,serpent.line{count,danger})
    local wrecks=s.find_entities_filtered{name='tg-biter-wreck',force=r[1].force}
    assert(#wrecks==1);local inv=wrecks[1].get_inventory(defines.inventory.chest)
    verify(inv)
    local full=game.create_inventory(1);scene.stock(full,'iron-plate',100)
    assert(full.transfer_from_inventory(inv)==0);verify(inv);full.destroy()
    assert(p.get_main_inventory().transfer_from_inventory(inv)==14 and inv.is_empty());verify(p.get_main_inventory())
    log('TG_DELIVERED danger latched, two damaged saddles, removed home and full salvage');script.finish_test(true)
  end
end)
