-- Vanilla reference scene. Click the building four tiles north, then Escape.
local scene=require('courier-scene')
scene.prepare(56,40,function(f) f.technologies['circuit-network'].researched=true end)
local function setup(s)
  local function at(name,x,y,d)
    return (assert(s.create_entity{name=name,position={x,y},force='player',direction=d},name))
  end
  local red=defines.wire_connector_id.circuit_red
  local function link(e,x,y,id)
    local c=at('constant-combinator',x,y)
    c.get_or_create_control_behavior().get_section(1).set_slot(1,{value={type='item',name='iron-plate',quality='normal'},min=35})
    assert(c.get_wire_connector(red,true).connect_to(e.get_wire_connector(id or red,true)))
  end
  local rows={}
  local function show(e,key) rows[#rows+1]={entity=e,key=key} end
  for x=1,47,2 do at('straight-rail',x,1,4) end
  for i,key in ipairs{'plain','wired'} do
    local x=14+(i-1)*20
    at('electric-energy-interface',x,18);at('substation',x+3,18)
    local box=at('steel-chest',x+.5,11.5)
    assert(box.insert{name='iron-plate',count=20}==20 and box.insert{name='copper-cable',count=85}==85)
    box.get_inventory(defines.inventory.chest).set_bar(18)
    local port=at('roboport',x+7,15)
    assert(port.get_inventory(defines.inventory.roboport_robot).insert{name='construction-robot',count=12}==12)
    local stop=at('train-stop',x,4,4);stop.backer_name=i==1 and 'Plates' or 'Gears'
    local dec=at('decider-combinator',x-3.5,15,0)
    dec.get_or_create_control_behavior().parameters={conditions={
      {first_signal={type='item',name='iron-plate'},comparator='≥',constant=20},
      {first_signal={type='item',name='copper-cable'},comparator='=',constant=0,compare_type='and'}},
      outputs={{signal={type='virtual',name='signal-A'},copy_count_from_input=false,constant=1}},else_outputs={}}
    if i==2 then
      link(box,x+3.5,11.5);link(port,x+4.5,14.5);link(stop,x+3.5,5.5)
      link(dec,x-6.5,14.5,defines.wire_connector_id.combinator_input_red)
      port.get_or_create_control_behavior().read_robot_stats=true
      local c=stop.get_or_create_control_behavior();c.read_from_train=true;c.read_stopped_train=true
    end
    show(box,'box-'..key);show(port,'port-'..key);show(stop,'stop-'..key);show(dec,'decider-'..key)
  end
  local loco=at('locomotive',23,1,4);assert(loco.insert{name='coal',count=5}==5)
  loco.train.schedule={current=1,records={{station='Plates',wait_conditions={{type='full'}}},
    {station='Gears',wait_conditions={{type='empty'}}}}}
  show(loco,'train');storage.rows=rows;storage.index=1
end
script.on_event(defines.events.on_tick,function(event)
  if event.tick<12 or storage.done then return end
  if not storage.rows then setup(game.surfaces[1]) end
  if script.test_arg and script.test_arg~='' then log('TG_DELIVERED setup only');script.finish_test(true);return end
  local p=game.connected_players[1];if not p then return end
  local r=storage.rows[storage.index]
  if not r then storage.done=true;log('TG_DELIVERED');return end
  local e=r.entity
  if not r.ready then
    if r.key=='box-plain' then r.before=p.get_item_count('iron-plate') end
    assert(p.teleport({e.position.x,e.position.y+4}));p.zoom=1
    r.ready=true;log('TG_VIEW '..r.key..' scale='..p.display_scale)
  elseif p.opened==e then
    r.closed=nil
    if not r.open then r.open=event.tick;log('TG_WINDOW '..r.key) end
    -- The entity is opened before the graphical client finishes showing its window.
    if not r.captured and event.tick>r.open+24 then
      r.captured=true;game.take_screenshot{player=p,show_gui=true,force_render=true,path=r.key..'.png'}
    end
  elseif r.captured and not p.opened then
    r.closed=r.closed or event.tick
    if event.tick-r.closed>12 then
      if r.key=='box-plain' then assert(p.get_item_count('iron-plate')==r.before+20 and e.get_item_count('iron-plate')==0) end
      if e.type=='decider-combinator' then assert(e.get_control_behavior().parameters.conditions[1].constant==20) end
      storage.index=storage.index+1
    end
  end
end)
