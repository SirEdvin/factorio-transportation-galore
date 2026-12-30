-- Real placement, paste and turn gestures; see README for the sequence.
local check=require('profile')
local place=require('flume-scene')
local bus={'coal','copper-ore','copper-plate','iron-ore','iron-plate','stone'}
script.on_init(function()
  check();remote.call('freeplay','set_disable_crashsite',true);remote.call('freeplay','set_skip_intro',true)
  local s=game.surfaces[1];s.always_day=true;s.request_to_generate_chunks({0,0},2);s.force_generate_chunk_requests()
  local tiles={};for x=-20,20 do for y=-12,12 do table.insert(tiles,{name='stone-path',position={x,y}}) end end
  s.set_tiles(tiles,true,true,true);log('TG_SCENE_READY')
end)
script.on_event(defines.events.on_tick,function(event)
  local p=game.connected_players[1];if not p or event.tick<2 then return end
  local s=p.surface
  if not storage.ready then
    storage.ready=true;assert(p.teleport({.5,.5}));p.zoom=1
    local function at(name,x,y) return assert(s.create_entity{name=name,position={x+.5,y+.5},direction=0,force=p.force,raise_built=true}) end
    storage.control=at('inserter',-3,-3)
    local b=at('inserter',3,-3)
    local red=defines.wire_connector_id.circuit_red
    assert(b.get_wire_connector(red,true).connect_to(at('constant-combinator',5,-3).get_wire_connector(red,true)))
    storage.parts={}
    for i,k in ipairs{'channel','pump','advanced-pump','sluice','entrance','exit'} do
      local e=at('tg-flume-'..k,2*i-7,2);storage.parts[i]=e;log('TG_ROT '..e.name..' '..tostring(e.rotatable))
      assert(e.operable)
    end
    storage.source=place(s,p.force,-5,-4,4,'channel',{side=3,
      use_filters=true,filters={[5]={name='battery'}},set_filters=true,
      gates={pickup={signal={type='virtual',name='signal-A'},op='≥',limit=-1},
        delivery={signal={type='virtual',name='signal-B'},op='>',limit=2,enabled=false}}})
    local c=at('constant-combinator',-7,2)
    storage.bus=c
    assert(c.get_wire_connector(red,true).connect_to(storage.parts[1].get_wire_connector(red,true)))
    local section=c.get_or_create_control_behavior().get_section(1)
    for i,name in ipairs(bus) do section.set_slot(i,{value={type='item',name=name,quality='normal'},min=1}) end
    storage.next=1
    assert(p.clear_cursor());p.cursor_stack.set_stack{name='tg-flume-channel',count=2}
    log('TG_READY '..p.display_scale)
  end
  local ui=p.gui.screen.tg_flume
  if ui and storage.pasted and not storage.manual then
    local main,circuit=ui.panels.main.body,ui.panels.circuit.body.controls
    assert(circuit.pickup.enable.state and circuit.pickup.condition.right.caption=='-1')
    assert(not circuit.delivery.enable.state and circuit.delivery.condition.right.caption=='2')
    assert(circuit.pickup.condition.visible and not circuit.delivery.condition.visible)
    local port=storage.parts[1].get_wire_connector(defines.wire_connector_id.circuit_red,false)
    local peer=storage.bus.get_wire_connector(defines.wire_connector_id.circuit_red,false)
    if not storage.opened then
      assert(ui.panels.circuit.visible and circuit.set.state)
      assert(circuit.pickup.enable.tooltip[1]=='tg-flume.enable-tip')
      assert(main.children[1].caption[1]~='' and main.children[1].caption[1]~='tg-flume.blocked')
      local inputs=ui.panels.circuit.body.children[1].input_wires
      assert(inputs.red.enabled and inputs.red.state and not inputs.green.enabled)
      assert(tonumber(inputs.red.tooltip[4])==port.network_id)
      assert(circuit.delivery.enable.tooltip[1]=='tg-flume.enable-tip')
      for _,child in pairs(circuit.pickup.children) do assert(child.type~='label' or not child.visible) end
      storage.opened=event.tick;storage.panel=ui
    end
    assert(not main.service)
    if storage.panel~=ui then
      assert(storage.flips==2 and circuit.set.state)
      storage.panel=ui
    end
    assert(storage.panel==ui)
    local dt=event.tick-storage.opened
    if dt==12 then assert(port.disconnect_from(peer)) end
    -- Reconnect just after a GUI refresh so the new circuit has a tick to propagate.
    if dt>=26 and dt<38 and event.tick%12==1 then
      assert(not ui.panels.circuit.visible and circuit.set.state)
      assert(port.connect_to(peer))
    end
    if dt==52 then assert(ui.panels.circuit.visible and circuit.set.state);storage.rewired=true;log('TG_REWIRED') end
    local wired=ui.panels.circuit.visible and circuit.set.state
    local slots=main.filters.slots.children
    assert(#slots==5)
    for i,slot in ipairs(slots) do
      local expected=wired and bus[i] or i==5 and 'battery' or nil
      assert(slot.enabled==not wired)
      if script.feature_flags.quality then
        assert(slot.sprite==(expected and 'item/'..expected or ''),serpent.line{dt,i,slot.sprite,expected})
      else
        assert(slot.locked==wired and slot.elem_value==expected,serpent.line{dt,i,slot.elem_value,expected})
      end
    end
    if dt>52 and not circuit.set.state then
      assert(storage.flips==2);storage.manual=true;log('TG_MANUAL')
    end
  end
  if storage.next<=6 and p.is_cursor_empty() then
    storage.next=storage.next+1
    if storage.next<=6 then assert(p.cursor_stack.set_stack{name=storage.parts[storage.next].name,count=2}) end
  end
  if storage.turns==50 and not storage.done then
    storage.done=true;assert(storage.built==12 and storage.manual)
    game.take_screenshot{player=p,path='turned.png',show_gui=false,force_render=true}
    log('TG_DELIVERED six forward/reverse pairs placed and all in-place turns')
    local g=game.permissions.create_group('no-turn');g.add_player(p);g.set_allows_action(defines.input_action.rotate_entity,false)
  end
end)
script.on_event(defines.events.on_entity_settings_pasted,function(e)
  assert(e.source==storage.source and e.destination==storage.parts[1]);storage.pasted=true;log('TG_PASTED')
end)
script.on_event(defines.events.on_player_flipped_entity,function(e)
  assert(storage.rewired and e.entity==storage.parts[1] and e.entity.direction==0)
  local first=not storage.flips
  assert(e.horizontal==first)
  local label=e.entity.custom_status.label
  local status=label[2][2][2][2]
  assert(status[1]=='tg-flume.blocked' and status[2][1]=='tg-flume.pickup')
  assert(e.entity.custom_status.diode==defines.entity_status_diode.red)
  assert(label[4][1]=='tg-flume.delivery' and label[2][4][1]=='tg-flume.pickup')
  assert(label[6][1]==(first and 'tg-flume.west' or 'tg-flume.east'))
  assert(label[2][6][1]==(first and 'tg-flume.east' or 'tg-flume.west'))
  storage.flips=(storage.flips or 0)+1;log('TG_FLIP '..storage.flips)
end)
script.on_event(defines.events.on_player_rotated_entity,function(e)
  log('TG_TURN '..e.entity.name..' '..e.previous_direction..' '..e.entity.direction)
  assert(not storage.done)
  local i=storage.turns or 0
  assert(e.entity==(storage.parts[1+math.floor(i/8)] or storage.control))
  local forward=i<48 and i%8<4 or i==48
  assert(e.entity.direction==(e.previous_direction+(forward and 4 or -4))%16)
  if i<8 then
    local side=({'west','north','east','south'})[1+e.entity.direction/4]
    assert(e.entity.custom_status.label[2][6][1]=='tg-flume.'..side)
  end
  storage.turns=i+1
end)
script.on_event(defines.events.on_built_entity,function(e)
  log('TG_PLACE '..e.entity.name..' '..e.entity.direction)
  local i=storage.built or 0
  assert(e.entity.name==storage.parts[1+math.floor(i/2)].name and e.entity.direction==(i%2==0 and 4 or 0))
  storage.built=i+1
end)
