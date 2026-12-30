-- Loopback with two graphical players. Real clicks, not injected GUI events.
local scene=require('brigade-scene')
local red=defines.wire_connector_id.circuit_red
local function shot(p,name,alt)
  game.take_screenshot{player=p,by_player=p,position={0,0},resolution={800,360},zoom=1,
    show_gui=false,show_entity_info=alt or false,force_render=true,path=name..'.png'}
end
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
  local rows=r.panels.main.body.links.children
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
    local signal={type='virtual',name='signal-A',quality='normal'}
    storage.b=scene.linked(4,0,{},{{f=4.5,r=.5}},4,{condition={signal=signal,op='>',limit=0}})
    storage.bus=scene.make('constant-combinator',4.5,-3.5)
    local section=storage.bus.get_or_create_control_behavior().get_section(1)
    section.set_slot(1,{value=signal,min=1})
    for i,name in ipairs{'battery','coal','copper-ore','copper-plate','iron-ore','iron-plate'} do
      section.set_slot(i+1,{value={type='item',name=name,quality='normal'},min=1})
    end
    for x=-8,7 do scene.make('transport-belt',x+.5,3.5,4) end
    scene.make('fast-inserter',-8.5,2.5)
    storage.src=scene.make('steel-chest',-8.5,.5)
    storage.dst=scene.make('steel-chest',8.5,.5)
    shot(p,'idle')
    mark('open')
    return
  end
  local x,y=panel(p),panel(q)
  local f=y and y.panels.main.body.filters
  local c=y and y.panels.circuit.body.controls
  local picker=q.gui.screen.tg_value_picker
  if step=='open' and x and y then
    assert(size(x)==0 and size(y)==1 and not x.panels.circuit.visible and not y.panels.circuit.visible)
    assert(not x.panels.main.body.children[1].visible and not y.panels.main.body.children[1].visible)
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
    assert(f.policy.use.state and #f.slots.children==5)
    wire(true);mark('cargo')
  elseif step=='cargo' and picker and picker.children[1].children[3].text=='signal-A' then
    assert(#picker.children[2].children[2].children[1].children==0)
    mark('mixed')
  elseif step=='mixed' and f and f.slots.slot1.sprite=='item/iron-plate' and f.slots.slot2.sprite=='fluid/water' then
    mark('clear')
  elseif step=='clear' and f and f.slots.slot2.sprite=='' then
    assert(f.slots.slot1.sprite=='item/iron-plate');mark('target')
  elseif step=='target' and targeting(q) then mark('return')
  elseif step=='return' and y and not targeting(q) and y.panels.visible then
    assert(f.slots.slot1.sprite=='item/iron-plate' and size(y)==2);mark('signed')
  elseif step=='signed' and c and c.condition.right.caption=='-2147483648' then
    assert(y.panels.circuit.body.children[1].input_wires.red.enabled and not y.panels.circuit.body.children[1].input_wires.green.enabled);mark('signal')
  elseif step=='signal' and c and c.condition.right.sprite=='virtual-signal/signal-B' then
    assert(c.condition.signal.elem_value.name=='signal-A' and c.condition.op.selected_index==6)
    mark('deny')
  elseif step=='deny' and c and c.set.state and f.policy.deny.switch_state=='right' and picker then
    assert(not f.visible and not f.slots.slot1.enabled);wire(false);mark('unwired')
  elseif step=='unwired' and c and not y.panels.circuit.visible then
    assert(not picker and y==storage.peer and f.visible and f.policy.deny.switch_state=='right')
    assert(f.slots.slot1.enabled and f.slots.slot1.sprite=='item/iron-plate');mark('verify')
  elseif step=='verify' and not y then mark('again')
  elseif step=='again' and y then
    assert(size(y)==2 and f.policy.use.state and f.policy.deny.switch_state=='right')
    assert(c.condition.right.sprite=='virtual-signal/signal-B' and c.enable.state and c.set.state)
    assert(storage.src.insert{name='iron-plate',count=30}==30)
    storage.start=t;mark('blocked')
  elseif step=='blocked' and t>=storage.start+100 then
    assert(storage.src.get_item_count()==30 and storage.a.drive.energy==20000)
    wire(true);mark('release')
  elseif step=='release' and storage.a.bucket.get_item_count()==30 then
    assert(not f.visible);mark('paid')
  elseif step=='paid' and storage.b.drive.energy==0 and storage.b.bucket.get_item_count()==30 then
    storage.bus.get_or_create_control_behavior().get_section(1).clear_slot(1)
    shot(p,'working');mark('finish')
  elseif step=='finish' and storage.dst.get_item_count()==30 then
    assert(storage.src.get_item_count()==0 and storage.a.bucket.get_item_count()+storage.b.bucket.get_item_count()==0)
    assert(storage.a.drive.energy==0 and storage.b.drive.energy==0 and y and size(y)==2)
    shot(p,'alt',true)
    storage.done=true;log('TG_DELIVERED two players, mixed filters, sixth signal and paid stroke')
  end
end)
