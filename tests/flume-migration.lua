-- Companion loaded on the legacy smoke save. No fresh setup or live player inventory.
local check=require('profile')
local enabled=settings.startup['tg-enable-hydraulic-flumes'].value
script.on_configuration_changed(function(event)
  check()
  if not storage.converted then
    assert(event.mod_changes['transportation-galore'].old_version=='0.1.1')
    storage.converted=true
    assert(#game.surfaces[1].find_entities_filtered{ghost_name='tg-flume-channel'}==19)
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
  assert(p.get_item_count('tg-flume-crate')==1)
  local seat=assert(s.find_entity('tg-flume-channel',{6.5,2.5}))
  assert(p.mine_entity(seat,true))
  assert(p.get_item_count('tg-flume-crate')==2 and p.get_item_count('iron-ore')==41)
  assert(#s.find_entities_filtered{name='tg-flume-float'}==4)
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
    assert(storage.converted)
  end
  if t==1 then
    assert(not storage.src.valid and not storage.dst.valid)
    assert(s.find_entity('tg-flume-channel',{1.5,.5}).direction==4)
    assert(s.find_entity('tg-flume-channel',{6.5,2.5}).direction==12)
    storage.stop=s.find_entity('tg-flume-channel',{1.5,.5})
    if script.test_arg=='enabled' then
      local p=game.get_player(1)
      p.set_controller{type=defines.controllers.god,surface=s,position={4,1}}
      for i,item in ipairs{'tg-flume-loader','tg-flume-collector'} do
        local pos={i+1.5,6.5}
        assert(p.clear_cursor() and p.cursor_stack.set_stack{name=item,count=1})
        p.build_from_cursor{position=pos,direction=4}
        local tile=assert(s.find_entity('tg-flume-channel',pos))
        assert(tile.direction==4 and not p.cursor_stack.valid_for_read and tile.get_item_count()==0)
      end
    end
    storage.imported=game.create_inventory(1)
    assert(storage.imported[1].import_stack(storage.export)==0)
    game.forces.player.chart(s,{{-32,0},{32,32}})
  elseif t==5 then
    local bp=storage.imported[1]
    local ghosts=bp.build_blueprint{surface=s,force='player',position={-20,18},raise_built=true}
    assert(#bp.get_blueprint_entities()==21 and #ghosts>0)
    assert(#s.find_entities_filtered{ghost_name='tg-flume-channel'}==38)
  end
  assert(#s.find_entities_filtered{name={'tg-flume-loader','tg-flume-collector'}}==0)
  assert(#s.find_entities_filtered{ghost_name={'tg-flume-loader','tg-flume-collector'}}==0)
  local a=s.find_entity('tg-flume-salvage',{1.5,.5})
  local boxes=s.find_entities_filtered{name='tg-flume-salvage',position={6.5,2.5}}
  assert(#boxes==1)
  local b=boxes[1]
  local reserve=assert(s.find_entity('tg-flume-reserve',storage.pump.position))
  assert(reserve.get_item_count('tg-flume-crate')==1)
  assert(a.get_item_count('iron-ore')==11 and a.get_item_count('tg-flume-crate')==0)
  local tags=a.get_inventory(defines.inventory.chest)[8].tags
  assert(tags.hp==133 and tags.energy==9876)
  assert(b.get_item_count('copper-plate')==700 and b.get_item_count('iron-ore')==50)
  local boats=s.find_entities_filtered{name='tg-flume-float'}
  assert(#boats==5)
  if t==1 or not enabled or t==61 and script.test_arg=='resumed' then
    local paid={[84]={6.5,2.5,41},[85]={7.5,2.5,48},[86]={8.375,2.375,48},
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
  assert(count==233 and (bend or t>1 and enabled))
  assert(storage.stop.valid and storage.stop.direction==4)
  assert(#s.find_entities_filtered{name='tg-flume-salvage'}==2)
  -- The old fixture holds exactly the prime. Retain its paid bend, then fund new steps.
  if enabled and t==(client and 1 or 90) then
    local pipe=assert(s.find_entity('pipe',{-.5,1.5}))
    assert(not pipe.get_fluid_segment_fluid(1))
    if not client then assert(storage.pump.custom_status.label[1]=='tg-flume.starved') end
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
    assert(storage.frozen and bend and #s.find_entities_filtered{ghost_name='tg-flume-channel'}==38)
  end
  if t==150 then
    assert(bend==not enabled)
    if not enabled then mine(s,reserve) end
    storage.done=true
    log('TG_DELIVERED '..script.test_arg..' upgrade, salvage 11+tag/50+700, reserve=1, afloat=233, old+imported ghosts=4')
    script.finish_test(true)
  end
end)
