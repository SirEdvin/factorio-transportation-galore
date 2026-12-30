-- Private server with two graphical players. Never inject GUI events.
local scene=require('biter-scene')
scene.prepare()
local function amount(e)
  local point=scene.point(e)
  assert(not point.enabled and point.get_section(1).group=='Wall supply')
  return point.get_section(1).get_slot(1).min
end
local function mark(step)
  storage.step=step;log('TG_EDIT '..step)
end
script.on_event(defines.events.on_tick,function(event)
  local p,q=game.connected_players[1],game.connected_players[2]
  if not p or not q or storage.done then return end
  local step=storage.step
  if not step then
    local n=scene.stamp({{'nest',-8.5,-1.5},{'provider',-3,-1},
      {'requester',3,-1,{group='Wall supply',requests={scene.request(scene.ammo,1)}}},
      {'requester',3,35,{group='Wall supply'}}})
    storage.n=n
    for i,player in ipairs{p,q} do
      assert(player.teleport({2,i==1 and 3 or 38}));player.zoom=1
      assert(player.clear_cursor());player.opened=n[i+2]
    end
    assert(amount(n[3])==1 and amount(n[4])==1)
    mark('open');return
  end
  local n=storage.n
  assert(amount(n[3])==amount(n[4]))
  if step=='open' and amount(n[4])==4 then
    assert(p.opened==n[3] and q.opened==n[4]);storage.edited=event.tick;mark('shared')
  elseif step=='shared' and event.tick==storage.edited+300 then
    assert(p.teleport({35,3}));mark('away')
  elseif step=='away' and p.opened~=n[3] then
    assert(amount(n[3])==4 and q.opened==n[4]);assert(p.teleport({2,3}));p.opened=n[3]
    scene.stock(n[2],scene.ammo,8);scene.hatch(n[1],1);scene.stock(n[1],scene.feed,4)
    mark('dispatch')
  elseif step=='dispatch' and n[3].get_item_count()==4 and n[1].get_item_count('tg-biter-saddle')==1 then
    assert(n[2].get_item_count(scene.ammo)==4 and amount(n[3])==4 and n[4].get_item_count()==0)
    assert(scene.bags(scene.ammo)==0);storage.done=true
    log('TG_DELIVERED concurrent edit, out of reach, four delivered once')
  end
end)
