-- Companion loaded on the legacy smoke save. No fresh setup or live player inventory.
local check=require('profile')
local place=require('flume-scene')
local enabled=settings.startup['tg-enable-hydraulic-flumes'].value
script.on_configuration_changed(function(event)
  check()
  if not storage.upgraded then
    assert(event.mod_changes['transportation-galore'].old_version=='0.1.1')
    storage.upgraded=true
    assert(#game.surfaces[1].find_entities_filtered{ghost_name='tg-flume-channel'}==17)
  else assert(script.test_arg=='resumed' and enabled,serpent.line{script.test_arg,enabled}) end
end)
script.on_event(defines.events.on_undo_applied,function(event)
  assert(storage.marked and not storage.undone and #event.actions==1)
  storage.undone=event.tick
end)
local function mine(s,reserve)
  local p=game.get_player(1)
  p.set_controller{type=defines.controllers.god,surface=s,position={4,1}}
  assert(p.mine_entity(storage.pump,true) and not reserve.valid)
  assert(p.get_item_count('tg-flume-crate')==0)
  local seat=assert(s.find_entity('tg-flume-channel',{7.5,2.5}))
  assert(p.mine_entity(seat,true))
  assert(p.get_item_count('tg-flume-crate')==1 and p.get_item_count('iron-ore')==48)
  assert(#s.find_entities_filtered{name='tg-flume-float'}==3)
end
script.on_event(defines.events.on_tick,function(event)
  if storage.done then return end
  local s=game.surfaces[1]
  local t=event.tick-storage.saved
  local client=not script.test_arg and not game.is_multiplayer()
  if t==1 or t==61 then
    check()
    for _,o in pairs(rendering.get_all_objects('transportation-galore')) do
      if o.type=='text' then assert(not serpent.line(o.text):find('tg%-flume%.'),'legacy flume caption') end
    end
    assert(enabled==(client or script.test_arg=='enabled' or script.test_arg=='resumed'))
    assert(game.forces.player.recipes['tg-flume-pump'].enabled==enabled)
    for _,id in ipairs{'tg-flume-loader','tg-flume-collector'} do
      assert(not prototypes.entity[id] and not prototypes.item[id] and not prototypes.recipe[id])
    end
    assert(storage.upgraded)
  end
  if t==1 then
    assert(not storage.src.valid and not storage.dst.valid)
    assert(not s.find_entity('tg-flume-channel',{1.5,.5}) and not s.find_entity('tg-flume-channel',{6.5,2.5}))
    storage.imported=game.create_inventory(1)
    assert(storage.imported[1].import_stack(storage.export)~=1)
    game.forces.player.chart(s,{{-32,0},{32,32}})
  elseif t==5 then
    local bp=storage.imported[1]
    local ghosts=bp.build_blueprint{surface=s,force='player',position={-20,18},raise_built=true}
    -- Of 21 original entities only 17 ordinary channels, a pump and a pipe remain.
    assert(#bp.get_blueprint_entities()==19 and #ghosts==19,serpent.line{#bp.get_blueprint_entities(),#ghosts})
    for _,g in pairs(ghosts) do
      assert(g.valid and (g.ghost_name=='pipe' or g.ghost_name=='tg-flume-pump' or g.ghost_name=='tg-flume-channel'))
      assert(not (g.tags or {}).tg_flume or g.ghost_name=='tg-flume-pump')
    end
    assert(#s.find_entities_filtered{ghost_name='tg-flume-channel'}==34)
    log('TG_OBSOLETE holes retained on import')
    -- Explicitly rebuild the gaps; neither station nor its inventory is converted.
    storage.stop=place(s,'player',1,0,4)
    place(s,'player',6,2,12)
  end
  local reserve=assert(s.find_entity('tg-flume-reserve',storage.pump.position))
  assert(reserve.get_item_count()==0)
  -- Only the independent float on the removed seat is recoverable here.
  local boxes=s.find_entities_filtered{name='tg-flume-salvage'}
  assert(#boxes==1 and boxes[1].get_item_count('iron-ore')==41 and boxes[1].get_item_count('tg-flume-crate')==1,
    serpent.line{#boxes,boxes[1] and boxes[1].get_item_count()})
  local boats=s.find_entities_filtered{name='tg-flume-float'}
  assert(#boats==4)
  if t==1 or not enabled or t==61 and script.test_arg=='resumed' then
    local paid={[85]={7.5,2.5,48},[86]={8.375,2.375,48},
      [87]={8.21875,.53125,48},[90]={4.25,.5,48}}
    for _,e in ipairs(boats) do
      local v=assert(paid[e.unit_number])
      assert(e.position.x==v[1] and e.position.y==v[2] and e.get_item_count('iron-ore')==v[3])
    end
  end
  local count,bend=0,false
  for _,e in ipairs(boats) do
    count=count+e.get_item_count('iron-ore');assert(e.get_item_count('tg-flume-crate')==1)
    if e.position.x==8.21875 and e.position.y==.53125 then bend=true end
  end
  assert(count==192 and (bend or t>1 and enabled))
  if t>=5 then assert(storage.stop.valid and storage.stop.direction==4) end
  -- The rebuilt seats need water before new steps can be paid.
  if enabled and t==(client and 6 or 90) then
    local pipe=assert(s.find_entity('pipe',{-.5,1.5}))
    assert(not pipe.get_fluid_segment_fluid(1))
    if not client then assert(storage.pump.custom_status.label[1]=='tg-flume.dry') end
    assert(pipe.add_fluid_segment_fluid(1,{name='water',amount=30})==30)
  end
  if client then
    local p=game.connected_players[1]
    if t>=60 and p and not storage.marked then
      game.speed=1
      assert(p.teleport({4.5,4.5}));p.zoom=1.5
      assert(storage.stop.order_deconstruction(p.force,p,0))
      assert(storage.stop.to_be_deconstructed() and p.undo_redo_stack.get_undo_item_count()>0)
      storage.marked=true;log('TG_UNDO_READY')
    elseif storage.undone and event.tick>storage.undone+60 then
      assert(not storage.stop.to_be_deconstructed())
      assert(storage.pump.custom_status.label[1]=='tg-flume.flow')
      game.take_screenshot{player=p,resolution={800,480},path='undo.png',show_gui=false,force_render=true}
      storage.done=true;log('TG_DELIVERED undo retained original inventory and resumed current')
    end
    return
  end
  if game.is_multiplayer() then
    if t==60 then
      assert(not enabled and bend);storage.frozen=true;game.server_save('tg');log('TG_SAVED')
    end
    return
  end
  if t==61 and script.test_arg~='enabled' then
    assert(storage.frozen and bend and #s.find_entities_filtered{ghost_name='tg-flume-channel'}==34)
  end
  if t==150 then
    assert(bend==not enabled)
    if not enabled then mine(s,reserve) end
    storage.done=true
    log('TG_DELIVERED '..script.test_arg..' obsolete stations absent, independent float recovered, remaining cargo intact')
    script.finish_test(true)
  end
end)
