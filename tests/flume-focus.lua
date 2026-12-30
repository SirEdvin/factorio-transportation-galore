-- Graphical client: see README for the reserve gestures and settings checks.
local check=require('profile')
local place=require('flume-scene')
local wood,steel,plate='tg-flume-crate','tg-flume-steel-crate','iron-plate'
local advanced='tg-flume-advanced-pump'
local red,green=defines.wire_connector_id.circuit_red,defines.wire_connector_id.circuit_green
script.on_init(function()
  check()
  remote.call('freeplay','set_skip_intro',true)
  remote.call('freeplay','set_disable_crashsite',true)
  local s=game.surfaces[1]
  s.always_day=true
  s.request_to_generate_chunks({0,0},2);s.force_generate_chunk_requests()
  local tiles={}
  for x=-12,12 do for y=-8,10 do tiles[#tiles+1]={name='stone-path',position={x,y}} end end
  s.set_tiles(tiles,true,true,true)
  for _,e in pairs(s.find_entities_filtered{area={{-12,-8},{13,11}},type={'tree','resource','simple-entity'}}) do e.destroy() end
  log('TG_SCENE_READY')
end)
local function wire(e,id) return e.get_wire_connector(id,true) end
local function ports(e)
  local inlet=assert(e.surface.find_entity('tg-flume-inlet',e.position))
  assert(inlet.direction==e.direction)
  assert(e.get_fluid_segment_id(1)==storage.left.get_fluid_segment_id(1))
  assert(inlet.get_fluid_segment_id(1)==storage.right.get_fluid_segment_id(1))
  assert(e.get_fluid_segment_id(1)~=inlet.get_fluid_segment_id(1))
  for _,id in ipairs{red,green} do assert(wire(e,id).is_connected_to(wire(storage.pole,id))) end
end
local function inventory(e)
  local reserve=assert(e.surface.find_entity('tg-flume-reserve',e.position))
  local v=reserve.get_inventory(defines.inventory.chest)
  assert(#v==4 and v.is_empty())
  for i=1,4 do assert(v.get_filter(i).name==(i<=2 and wood or steel)) end
  return reserve,v
end
local function setup(s,p)
  assert(p.teleport({-.5,.5}));p.zoom=1.5
  local function at(name,x,y)
    return assert(s.create_entity{name=name,force=p.force,position={x,y}})
  end
  storage.pump=place(s,p.force,-4,-2,0,'pump',{target=0})
  storage.reserve,storage.stock=inventory(storage.pump)
  storage.left,storage.right=at('pipe',-4.5,-1.5),at('pipe',-2.5,-1.5)
  storage.port=at('roboport',4,-2)
  storage.arm=at('fast-inserter',-3.5,-2.5)
  storage.output=at('fast-inserter',-3.5,-.5)
  storage.output.disabled_by_script=true
  storage.from,storage.to=at('steel-chest',-3.5,-3.5),at('steel-chest',-3.5,.5)
  storage.pole=at('medium-electric-pole',.5,-4.5)
  at('electric-energy-interface',-6,5);at('substation',0,5)
  assert(storage.port.get_inventory(defines.inventory.roboport_robot).insert{name='construction-robot',count=4}==4)
  assert(at('passive-provider-chest',5.5,2.5).insert{name=advanced,count=2}==2)
  at('storage-chest',5.5,3.5)
  p.get_main_inventory().clear()
  for _,name in ipairs{wood,steel,plate} do assert(p.insert{name=name,count=8}==8) end
  storage.start=game.tick
end
script.on_event(defines.events.on_player_rotated_entity,function(event)
  assert(event.entity==storage.pump and event.entity.direction==(event.previous_direction+4)%16)
  storage.turns=(storage.turns or 0)+1
end)
script.on_event(defines.events.on_robot_built_entity,function(event)
  local e=event.entity
  if e.name~=advanced then return end
  inventory(e)
  if not storage.upgraded then
    assert(not storage.pump.valid and not storage.reserve.valid)
    storage.pump=e;storage.upgraded=true;ports(e)
    assert(e.surface.create_entity{name='entity-ghost',inner_name=advanced,position={-6.5,-1.5},force=e.force,direction=4})
  else
    assert(e.direction==4 and e~=storage.pump)
    storage.ready=true;log('TG_GUI_READY rotated, upgraded and robot-built')
  end
end)
local function probe(p,t)
  local e,v=storage.pump,storage.stock
  if t==10 or t==50 or t==90 or t==130 then
    local ref=(t==10 or t==90) and storage.port or storage.arm
    p.opened=nil
    if t>=90 then assert(wire(ref,red).connect_to(wire(storage.pole,red))) end
    p.opened=ref;assert(p.opened==ref)
    storage.ref=ref.name..(t>=90 and '-wired' or '-unwired')
  elseif t==30 or t==70 or t==110 or t==150 then
    game.take_screenshot{player=p,path=storage.ref..'.png',show_gui=true,force_render=true}
  elseif t==170 then
    p.opened=nil
    for _,id in ipairs{red,green} do assert(wire(e,id).connect_to(wire(storage.pole,id))) end
    ports(e)
    log('TG_CLICK_PUMP')
  elseif t>170 and not storage.fed then
    local panel=p.gui.relative.tg_flume
    if not storage.panel and not panel then return end
    assert(panel and p.opened==storage.reserve and p.can_reach_entity(e))
    if not storage.panel then
      storage.panel=panel
      storage.opened=t
      local reports=panel.panels.circuit.reports
      assert(panel.panels.circuit.visible and reports.read_fleet.state and reports.read_cargo.state)
      assert(panel.panels.main.fluids.water.toggled)
      assert(not panel.panels.main.fluids.lubricant.enabled)
      game.take_screenshot{player=p,path='reserve.png',show_gui=true,force_render=true}
    end
    local dt=t-storage.opened
    if dt==1 then assert(wire(e,red).disconnect_from(wire(storage.pole,red)))
    elseif dt==16 then
      assert(panel.panels.circuit.visible);assert(wire(e,green).disconnect_from(wire(storage.pole,green)))
    elseif dt==32 then
      assert(not panel.panels.circuit.visible and panel.panels.main.fleet.target.enabled)
      for _,id in ipairs{red,green} do assert(wire(e,id).connect_to(wire(storage.pole,id))) end
    elseif dt==48 then
      assert(panel==storage.panel and panel.panels.circuit.visible)
      log('TG_RESERVE_OPEN')
    end
    local cursor=p.cursor_stack
    if not v.get_filter(1) and v.get_item_count(plate)==8 then
      assert(tonumber(panel.panels.main.summary.stock.caption[2])==0);storage.placed=true
    end
    if storage.placed and p.get_item_count(plate)==8 then storage.retrieved=true end
    if storage.retrieved and v.get_item_count(wood)==8 and p.is_cursor_empty() then storage.quick=true end
    if storage.quick and cursor.valid_for_read and cursor.name==wood and cursor.count==4 then storage.split=true end
    if storage.split and v[1].valid_for_read and v[2].valid_for_read and v[1].count==4 and v[2].count==4 then storage.both=true end
    if storage.both and p.get_item_count(wood)==8 and v.is_empty() and p.is_cursor_empty() then
      assert(storage.from.insert{name=steel,count=2}==2);storage.fed=t;log('TG_HAND_OK')
    end
  elseif storage.fed and not storage.away then
    assert(t-storage.fed<400,'inserter timeout')
    if v.get_item_count(steel)==2 then
      assert(storage.arm.drop_target==storage.reserve);storage.output.disabled_by_script=false
    end
    if storage.to.get_item_count(steel)==2 then
      assert(storage.output.pickup_target==storage.reserve and v.is_empty() and storage.from.get_item_count()==0)
      assert(p.opened==storage.reserve and p.teleport({24,5}));storage.away=t
    end
  elseif storage.away and t==storage.away+20 then
    assert(not p.can_reach_entity(e) and not p.opened,'reserve retained focus')
    assert(not storage.panel.valid and p.teleport({-.5,.5}));log('TG_ROTATE')
  elseif storage.turns==4 and not storage.order then
    ports(e);assert(e.order_upgrade{force=p.force,target=advanced});storage.order=t
  elseif storage.order then assert(t-storage.order<2400,'robot timeout') end
end
script.on_event(defines.events.on_tick,function(event)
  local t=event.tick
  if t<2 or storage.done then return end
  local p=game.connected_players[1]
  if not p then return end
  if not storage.pump then setup(game.surfaces[1],p);log('TG_SCALE '..p.display_scale) end
  if not storage.ready then probe(p,t-storage.start);return end
  local ui=p.gui.relative.tg_flume
  if ui and not storage.last then
    storage.i=(storage.i or 0)+1
    assert(p.opened==p.surface.find_entity('tg-flume-reserve',storage.pump.position))
    local target=ui.panels.main.fleet.target.caption
    log('TG_VIEW '..storage.i..' target='..target)
    if storage.i==1 then
      local g=game.permissions.create_group('observer');g.add_player(p)
      g.set_allows_action(defines.input_action.paste_entity_settings,false)
      assert(not p.permission_group.allows_action(defines.input_action.paste_entity_settings))
    elseif storage.i==2 then
      assert(target=='0','denied pump edit persisted: '..target)
      p.permission_group.set_allows_action(defines.input_action.paste_entity_settings,true)
      log('TG_DENIED')
    elseif storage.i==3 then
      assert(target=='2','authorized target '..target)
      assert(storage.pump.order_deconstruction(p.force,p,0));storage.far=t
    end
  end
  if storage.far and t==storage.far+20 then
    assert(not ui and not p.opened,'stale focus')
    assert(p.teleport({-.5,.5}));storage.done=true;log('TG_DELIVERED settings, refusal, focus')
    game.take_screenshot{player=p,resolution={800,480},path='panel.png',show_gui=false,force_render=true}
  end
  storage.last=ui~=nil
end)
