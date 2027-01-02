-- Connector feasibility and vanilla reference views, not the finished UI.
local check=require('profile')
local ids=defines.wire_connector_id
local colors={'red','green'}
local function connector(e,id) return e.get_wire_connector(id,true) end
local function signal(s) return {type='virtual',name='signal-'..s,quality='normal'} end
local function section(e) return e.get_or_create_control_behavior().get_section(1) end
local function make(name,x,y)
  return (assert(game.surfaces[1].create_entity{force='player',name=name,position={x,y}},name))
end
local function report(n,values)
  local rows={}
  for i,s in ipairs{'G','T','M','S','R'} do rows[i]={value=signal(s),min=values[i]} end
  section(n.port).filters=rows
end
local function verify(n,values)
  for _,c in ipairs(colors) do
    for i,s in ipairs{'G','T','M','S','R'} do
      local got=n.reader.get_signal(signal(s),ids['circuit_'..c])
      assert(got==values[i],c..' '..s..' '..got)
    end
  end
end
local function external(n)
  for _,c in ipairs(colors) do
    if connector(n.core,ids['combinator_input_'..c]).real_connection_count>0 then return true end
    for _,wire in pairs(connector(n.core,ids['combinator_output_'..c]).real_connections) do
      if wire.target.owner~=n.port then return true end
    end
  end
  return false
end
local function wire(n,c,input,join)
  local from=connector(n.core,ids[(input and 'combinator_input_' or 'combinator_output_')..c])
  local to=connector(input and n.bus or n.reader,ids['circuit_'..c])
  if join then assert(from.connect_to(to)) else assert(from.disconnect_from(to)) end
end
local function gates(n,enabled,growing)
  local active=not external(n) or n.core.get_signal(signal('G'),ids.combinator_input_red)>0
  local grow=active and (not external(n) or n.core.get_signal(signal('T'),ids.combinator_input_green)>0)
  assert(active==enabled and grow==growing,serpent.line{active,grow})
end
local function setup()
  local n={core=make('arithmetic-combinator',.5,-4),port=make('constant-combinator',1.5,-4.5),
    reader=make('small-electric-pole',3.5,-4.5),bus=make('constant-combinator',-2.5,-4.5)}
  storage.n=n
  for _,c in ipairs(colors) do
    local out=connector(n.core,ids['combinator_output_'..c])
    assert(out.connect_to(connector(n.port,ids['circuit_'..c]),false,defines.wire_origin.script))
  end
  assert(not external(n));gates(n,true,true)
  for _,c in ipairs(colors) do wire(n,c,true,true);wire(n,c,false,true) end
  assert(external(n));report(n,{99,5000,2,2,1})
end
local function reference(n,p,t)
  if t==40 then
    assert(p.teleport({.5,2.5}));p.zoom=1
    p.force.technologies['circuit-network'].researched=true
    n.robo=make('roboport',-4,0);n.arm=make('fast-inserter',3.5,.5)
    for _,e in ipairs{n.robo,n.arm} do
      assert(connector(e,ids.circuit_red).connect_to(connector(n.bus,ids.circuit_red)))
    end
    p.opened=n.robo
  elseif t==100 then p.opened=n.arm
  elseif t==160 then p.opened=n.core
  elseif t==80 or t==140 or t==200 then
    local name=t==80 and 'roboport' or t==140 and 'inserter' or 'operand'
    game.take_screenshot{player=p,show_gui=true,path=name..'.png',force_render=true}
    log('TG_VIEW '..name)
  elseif t>200 then
    local value=n.core.get_or_create_control_behavior().parameters.second_constant
    if value==-17 then log('TG_DELIVERED operand -17');storage.done=true end
  end
end
script.on_init(function()
  check();remote.call('freeplay','set_skip_intro',true);remote.call('freeplay','set_disable_crashsite',true)
  local s=game.surfaces[1];s.always_day=true
  s.request_to_generate_chunks({0,0},2);s.force_generate_chunk_requests()
  local tiles={}
  for x=-10,10 do for y=-8,8 do tiles[#tiles+1]={name='stone-path',position={x,y}} end end
  s.set_tiles(tiles,true,true,true)
  log('TG_SCENE_READY')
end)
script.on_event(defines.events.on_tick,function(event)
  local t,n=event.tick,storage.n
  if storage.done or t<2 then return end
  if t==2 then setup();return end
  if t==7 then
    verify(n,{99,5000,2,2,1});gates(n,false,false)
    section(n.bus).set_slot(1,{value=signal('G'),min=1})
    report(n,{100,5003,3,4,2})
  elseif t==12 then
    verify(n,{100,5003,3,4,2});gates(n,true,false)
    section(n.bus).set_slot(2,{value=signal('T'),min=1})
  elseif t==17 then
    gates(n,true,true);section(n.bus).filters={}
  elseif t==22 then
    gates(n,false,false)
    for _,c in ipairs(colors) do wire(n,c,true,false) end
    wire(n,'red',false,false);assert(external(n));gates(n,false,false)
    wire(n,'green',false,false);assert(not external(n));gates(n,true,true)
  elseif t==27 then
    verify(n,{0,0,0,0,0});wire(n,'red',true,true);wire(n,'green',true,true)
  elseif t==32 then
    gates(n,false,false);log('TG_ISOLATED two inputs, five outputs on both wires, final disconnect and reconnect')
    if script.test_arg then log('TG_DELIVERED wire trial');script.finish_test(true) end
  elseif t>=40 and not script.test_arg then reference(n,assert(game.connected_players[1]),t) end
end)
