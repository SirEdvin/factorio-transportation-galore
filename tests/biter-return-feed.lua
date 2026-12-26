-- The trough is near home, but returning a rejected saddle takes a long detour.
local scene=require('biter-scene')
local ammo,feed=scene.ammo,scene.feed
scene.prepare(780)
script.on_event(defines.events.on_tick,function(e)
  local t=e.tick
  if t<2 then return end
  if t==2 then
    local n=scene.stamp({{'nest',-39.5,-1.5,{2}},{'trough',-36,-1,{1,3,4}},
      {'loader',764,-1,{2}},{'unloader',-43,-1,{2},{item=scene.item(ammo),target=12}}})
    storage.n=n
    local function at(name,x) return assert(game.surfaces[1].create_entity{name=name,position={x,8},force='player'}) end
    at('electric-energy-interface',0);at('substation',4)
    local e=at('assembling-machine-1',8.5);e.set_recipe('tg-biter-fish-feed')
    assert(e.insert{name='raw-fish',count=2}==2);storage.machine=e
    scene.stock(n[3],ammo,12)
  elseif t==320 then
    local n=storage.n
    local pellets=storage.machine.get_output_inventory()[1]
    assert(pellets.name==feed and pellets.count==20)
    assert(n[2].get_inventory(defines.inventory.chest)[1].transfer_stack(pellets,12))
    assert(n[1].get_inventory(defines.inventory.chest)[1].transfer_stack(pellets,2) and pellets.count==6)
    scene.stock(n[1],'tg-biter-saddle',1)
  end
  local n=storage.n
  if e.tick%6~=0 then return end
  if storage.picked and not storage.meal and n[2].get_item_count(feed)<8 then
    local u=game.surfaces[1].find_entities_filtered{name='tg-cargo-biter'}[1]
    assert(scene.bags(ammo)==12 and math.abs(u.position.x+36)<1)
    assert(tonumber(u.custom_status.label[2])==143160 and n[2].get_item_count(feed)==5,serpent.line{u.position,u.custom_status})
    storage.meal=t
  end
  if not storage.picked and n[3].get_item_count()==0 then
    assert(scene.bags(ammo)==12 and n[2].get_item_count(feed)==8)
    scene.stock(n[4],ammo,12) -- demand disappears after pickup
    storage.picked=t
  elseif storage.picked and n[3].get_item_count()==12 then
    assert(storage.meal and n[2].get_item_count(feed)==5,'skipped stocked trough on loaded return')
    assert(n[3].get_item_count(ammo)==12 and n[4].get_item_count(ammo)==12 and scene.bags(ammo)==0)
    log('TG_DELIVERED refuelled loaded return');script.finish_test(true)
  end
  assert(t<78000,'loaded return stalled')
end)
