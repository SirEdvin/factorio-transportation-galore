-- The trough is near home, but returning a rejected saddle takes a long detour.
local scene=require('biter-scene')
local ammo,feed=scene.ammo,scene.feed
scene.prepare()
script.on_event(defines.events.on_tick,function(e)
  local t=e.tick
  if t<2 then return end
  if t==2 then
    local n=scene.stamp({{'nest',-39.5,-1.5,{2}},{'trough',-36,-1,{1,3,4}},
      {'loader',38,-1,{2}},{'unloader',-43,-1,{2},{item=scene.item(ammo),target=12}}})
    storage.n=n
    scene.stock(n[2],feed,12);scene.stock(n[3],ammo,12);scene.hatch(n[1],1)
  end
  local n=storage.n
  if not storage.picked and n[3].get_item_count()==0 then
    assert(scene.bags(ammo)==12 and n[2].get_item_count(feed)==8)
    scene.stock(n[4],ammo,12) -- demand disappears after pickup
    storage.picked=t
  elseif storage.picked and n[3].get_item_count()==12 then
    assert(n[2].get_item_count(feed)<8,'skipped stocked trough on loaded return')
    assert(n[3].get_item_count(ammo)==12 and n[4].get_item_count(ammo)==12 and scene.bags(ammo)==0)
    log('TG_DELIVERED refuelled loaded return');script.finish_test(true)
  end
  assert(t<13000,'loaded return stalled')
end)
