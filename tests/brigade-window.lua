-- Loopback with two graphical players. Real clicks, not injected GUI events.
local scene=require('brigade-scene')
local arm='tg-brigade-crane'
local red=defines.wire_connector_id.circuit_red
local function mark(phase)
  storage.phase=phase
  log('TG_WINDOW '..phase)
end
local function targeting(p)
  local stack=p.cursor_stack
  return stack and stack.valid_for_read and stack.name=='tg-brigade-target'
end
local function panel(p)
  local r=p.gui.screen.tg_crane
  if r and r.valid and p.opened==r then
    assert(not r.actions)
    return r
  end
end
local function size(r)
  local rows=r.panels.main.links.children
  if rows[1].type=='label' then return 0 end
  return #rows
end
local function guides(p)
  local radii={}
  for _,o in pairs(rendering.get_all_objects('transportation-galore')) do
    if o.type=='circle' and o.players and #o.players==1 and o.players[1]==p then radii[o.radius]=true end
  end
  assert(radii[6] and radii[12],serpent.line(radii))
end
local function wire(on)
  local x,y=storage.b.e.get_wire_connector(red,true),storage.bus.get_wire_connector(red,true)
  if on then assert(x.connect_to(y)) else assert(x.disconnect_from(y)) end
end
script.on_event(defines.events.on_tick,function(event)
  local t=event.tick
  local p,q=game.connected_players[1],game.connected_players[2]
  if not p or not q or storage.done then return end
  local step=storage.phase
  if not step then
    for i,player in ipairs{p,q} do
      player.opened=nil
      assert(player.teleport({i==1 and -4 or 4,5}))
      player.zoom=1
      assert(player.clear_cursor())
    end
    storage.a=scene.linked(-4,0,{},{})
    storage.b=scene.linked(4,0,{},{{f=4.5,r=.5}})
    storage.bus=scene.make('constant-combinator',4.5,-3.5)
    storage.src=scene.make('steel-chest',-8.5,.5)
    storage.dst=scene.make('steel-chest',8.5,.5)
    mark('open')
    return
  end
  local x,y=panel(p),panel(q)
  if step=='open' and x and y then
    assert(size(x)==0 and size(y)==1 and not x.panels.circuit.visible and not y.panels.circuit.visible)
    storage.root=x;storage.peer=y;mark('pickup')
  elseif step=='pickup' and targeting(p) and size(storage.root)==1 then
    assert(y==storage.peer);guides(p);mark('escape')
  elseif step=='escape' and x and not targeting(p) and x.panels.visible then
    assert(x==storage.root and p.is_cursor_empty() and size(x)==1)
    mark('delivery')
  elseif step=='delivery' and targeting(p) and size(storage.root)==2 and not storage.peer.valid then
    guides(p);mark('reopen')
  elseif step=='reopen' and y then
    assert(size(y)==2 and targeting(p));storage.peer=y;mark('remove')
  elseif step=='remove' and size(storage.root)==1 and not storage.peer.valid then
    assert(targeting(p));mark('restore')
  elseif step=='restore' and size(storage.root)==2 then
    assert(targeting(p));mark('peer')
  elseif step=='peer' and y then
    assert(size(y)==2);storage.peer=y;mark('filter')
  elseif step=='filter' and not storage.root.valid then
    assert(y==storage.peer and p.is_cursor_empty() and size(y)==2)
    wire(true);mark('wired')
  elseif step=='wired' and y and y.panels.circuit.visible then
    wire(false);mark('unwired')
  elseif step=='unwired' and y and not y.panels.circuit.visible then
    assert(y==storage.peer);mark('verify')
  elseif step=='verify' and not y then mark('again')
  elseif step=='again' and y then
    assert(size(y)==2 and y.panels.main.filters.use.state)
    assert(storage.src.insert{name='iron-plate',count=30}==30)
    storage.start=t;mark('blocked')
  elseif step=='blocked' and t>=storage.start+100 then
    assert(storage.src.get_item_count()==30 and storage.a.drive.energy==20000)
    mark('release')
  elseif step=='release' and storage.dst.get_item_count()==30 then
    assert(storage.src.get_item_count()==0 and storage.a.bucket.get_item_count()+storage.b.bucket.get_item_count()==0)
    assert(storage.a.drive.energy==0 and storage.b.drive.energy==0 and y and size(y)==2)
    storage.done=true;log('TG_DELIVERED two players, immediate reciprocal links and manual filters')
  end
end)
