local scene=require('biter-scene')
local cargo=require('__transportation-galore__.domesticated-cargo-biters.custody')
scene.prepare(24,16)
local red=defines.wire_connector_id.circuit_red
local function signal(value)
  local section=storage.bus.get_or_create_control_behavior().get_section(1)
  if value then section.set_slot(1,{value={type='virtual',name='signal-G',quality='normal'},min=value})
  else section.clear_slot(1) end
end
script.on_event(defines.events.on_tick,function(event)
  local p=game.connected_players[1]
  if not p or storage.done then return end
  local s=p.surface
  if not storage.home then
    p.teleport({2.5,2.5});p.zoom=1
    local n=scene.stamp({{'nest',-3.5,-1.5},{'provider',1,-1},{'requester',9,-1,{requests={scene.request(scene.ammo,4)}}}})
    storage.home,storage.src,storage.dst=n[1],n[2],n[3]
    local function put(name,x,y)
      return assert(s.create_entity{name=name,position={x,y},force='player'})
    end
    storage.bus=put('constant-combinator',-7.5,-1.5)
    put('assembling-machine-2',5.5,-1.5);put('steel-chest',12.5,-1.5);put('inserter',11.5,-1.5)
    for i=-9,10 do put('transport-belt',i+.5,-4.5) end
    scene.stock(n[1],'tg-biter-saddle',1);scene.stock(n[2],scene.ammo,4)
    storage.start=event.tick;return
  end
  local t,n=event.tick-storage.start,storage.home
  local function frame(name)
    game.take_screenshot{surface=s,position={2,0},resolution={992,432},zoom=1,path=name..'.png',show_gui=false,show_entity_info=false,force_render=true,hide_clouds=true}
  end
  if t==60 then frame('idle') end
  if t==90 then p.opened=n end
  if t==120 then
    local panel=assert(p.gui.screen.tg_colony)
    assert(p.opened==panel and not panel.circuit.visible)
    local counts=panel.main.panes.home.population.caption
    assert(tonumber(counts[2])==0 and tonumber(counts[3])==0,serpent.line(counts))
    game.take_screenshot{player=p,show_gui=true,path='unwired.png',force_render=true}
  elseif t==150 then
    assert(n.get_wire_connector(red,true).connect_to(storage.bus.get_wire_connector(red,true)))
    log('TG_WIRED Shift-click iron to the nest and back, then check Breed if')
  end
  if t==175 then
    assert(p.gui.screen.tg_colony.circuit.visible)
    assert(n.get_wire_connector(red).disconnect_from(storage.bus.get_wire_connector(red)))
  elseif t==200 then
    assert(not p.gui.screen.tg_colony.circuit.visible)
    assert(n.get_wire_connector(red,true).connect_to(storage.bus.get_wire_connector(red,true)))
    log('TG_REWIRED')
  end
  if t<215 then return end
  local panel=p.gui.screen.tg_colony
  local root=panel and panel.circuit
  if panel and n.get_item_count('iron-plate')>0 then storage.shifted=true end
  if not storage.begin then
    if not root or not root.controls.input.breed.state then return end
    assert(root.visible and storage.shifted and n.get_item_count('iron-plate')==0,'Shift-click iron in and out first')
    scene.stock(n,scene.feed,6);storage.begin=event.tick;log('TG_GATE')
  end
  local d=event.tick-storage.begin
  if d==65 then frame('selected') end
  if d==145 then
    assert(n.get_item_count(scene.feed)==6 and n.custom_status.label[1]=='tg-biter.paused')
    signal(1)
  elseif d==300 then signal(nil)
  elseif d==405 then
    assert(n.get_item_count(scene.feed)==4 and n.custom_status.label[1]=='tg-biter.paused')
    signal(1)
  elseif d==560 then signal(nil);p.opened=nil end
  local u=s.find_entities_filtered{name='tg-cargo-biter'}[1]
  if u and u.position.x>5.3 and scene.bags(scene.ammo)==4 and not storage.shown then
    storage.shown=true;frame('loaded')
    if script.feature_flags.quality then
      local inv=n.get_inventory(defines.inventory.chest)
      for i=1,64 do cargo.worker(inv,180,i) end
    end
  end
  if storage.dst.get_item_count(scene.ammo)==4 and u and u.custom_status and u.custom_status.label[1]=='tg-biter.nest-full' then
    assert(scene.bags('tg-biter-saddle')==1)
    if not storage.waiting then
      assert(n.get_item_count('tg-biter-worker')==64)
      storage.waiting=d;log('TG_WAITING');frame('waiting')
    elseif d==storage.waiting+50 then
      game.take_screenshot{player=p,show_gui=true,path='alert.png',force_render=true}
    elseif d==storage.waiting+200 then
      assert(n.remove_item{name='tg-biter-worker',count=2}==2)
    end
  end
  if storage.dst.get_item_count(scene.ammo)==4 and not u then
    assert(storage.shown and (not script.feature_flags.quality or storage.waiting))
    assert(n.get_item_count('tg-biter-saddle')==1 and n.get_item_count('tg-biter-worker')==(storage.waiting and 63 or 1))
    assert(s.count_entities_filtered{name='tg-biter-cache'}==0)
    p.opened=n
    log('TG_DELIVERED paused and resumed with 4 magazines, home and saddle safe');storage.done=true
  end
  assert(d<2900)
end)
