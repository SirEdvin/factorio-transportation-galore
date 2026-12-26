-- Prototype the pump's physical ports independently of fleet scheduling.
local check=require('profile')
local wire=defines.wire_connector_id
local red,green=wire.circuit_red,wire.circuit_green
local crate='tg-flume-crate'
local tSignal={type='virtual',name='signal-T',quality='normal'}
script.on_init(function()
  check()
  remote.call('freeplay','set_skip_intro',true);remote.call('freeplay','set_disable_crashsite',true)
  local s=game.surfaces[1]
  s.request_to_generate_chunks({0,0},2);s.force_generate_chunk_requests()
  local tiles={}
  for x=-10,16 do for y=-6,6 do tiles[#tiles+1]={name='concrete',position={x,y}} end end
  s.set_tiles(tiles,true,true,true)
  log('TG_SCENE_READY')
end)
local function connect(a,b,id,origin)
  assert(a.get_wire_connector(id,true).connect_to(b.get_wire_connector(id,true),false,origin or defines.wire_origin.player))
end
local function bind(p)
  p.get_or_create_control_behavior().circuit_exclusive_mode_of_operation=defines.control_behavior.single_fluid_box.exclusive_mode.none
  -- Fast replacement preserves player wires but drops script connections.
  for id,port in pairs(storage.ports) do connect(p,port,id,defines.wire_origin.script) end
end
local function setup(s)
  local function at(name,x,y,d)
    return assert(s.create_entity{name=name,position={x+.5,y+.5},direction=d or 0,force='player'})
  end
  at('electric-energy-interface',-6,4);at('substation',-2,4)
  local p=at('tg-flume-pump',2,0);storage.p=p
  storage.pipe=at('pipe',1,0)
  storage.right=at('pipe',3,0)
  assert(storage.right.add_fluid_segment_fluid(1,{name='lubricant',amount=82})==82)
  storage.inlet=at('tg-flume-inlet',2,0)
  assert(p.add_fluid_segment_fluid(1,{name='water',amount=80})==80)
  local reserve=at('tg-probe-reserve',2,0);storage.reserve=reserve
  reserve.operable,reserve.destructible,reserve.minable_flag=false,false,false
  local inv=reserve.get_inventory(defines.inventory.chest)
  for i=1,#inv do assert(inv.set_filter(i,{name=crate})) end
  assert(inv.insert{name='coal',count=1}==0)
  local player=assert(game.get_player(1))
  assert(player.clear_cursor() and player.cursor_stack.set_stack{name=crate,count=4})
  player.cursor_transfer(inv,1);assert(inv.get_item_count(crate)==4 and not player.cursor_stack.valid_for_read)
  player.cursor_transfer(inv,1);assert(inv.is_empty() and player.cursor_stack.count==4)
  player.cursor_transfer(inv,1);assert(inv.get_item_count(crate)==4)
  storage.from=at('steel-chest',2,-2);storage.to=at('steel-chest',2,2)
  storage.input=at('fast-inserter',2,-1);storage.output=at('fast-inserter',2,1)
  storage.output.disabled_by_script=true
  assert(storage.from.insert{name=crate,count=3}==3)
  assert(p.get_signal(tSignal,red,green)==0)
  local source=at('constant-combinator',5,0)
  source.get_or_create_control_behavior().get_section(1).set_slot(1,{value=tSignal,min=7})
  storage.pole=at('medium-electric-pole',5,2)
  connect(p,source,red);connect(p,storage.pole,green)
  local values={}
  for name,proto in pairs(prototypes.item) do
    if not proto.hidden then
      for _,q in ipairs(script.feature_flags.quality and {'normal','uncommon'} or {'normal'}) do
        values[#values+1]={value={type='item',name=name,quality=q},min=#values+1}
      end
    end
    if #values>=120 then break end
  end
  assert(#values==120)
  storage.values=values
  storage.ports={}
  for _,id in ipairs{red,green} do
    local port=at('tg-probe-port',2,0)
    storage.ports[id]=port
    port.get_or_create_control_behavior().get_section(1).filters=values
  end
  bind(p)
end
local function inspect()
  local p,pipe=storage.p,storage.pipe
  assert(storage.inlet.get_fluid_segment_id(1)==storage.right.get_fluid_segment_id(1))
  assert(storage.inlet.get_fluid_segment_id(1)~=p.get_fluid_segment_id(1))
  assert(storage.inlet.get_fluid_segment_fluid(1).amount==82)
  assert(p.get_fluid_segment_id(1)==pipe.get_fluid_segment_id(1) and pipe.get_fluid_segment_fluid(1).amount==80)
  assert(p.get_signal(tSignal,red,green)==7 and storage.pole.get_signal(tSignal,green)==0)
  local signals=storage.pole.get_signals(green) or {}
  assert(#signals==#storage.values,'signal count '..#signals)
  for _,f in ipairs(storage.values) do
    assert(storage.pole.get_signal(f.value,green)==f.min and p.get_signal(f.value,red)==f.min,f.value.name)
  end
end
script.on_event(defines.events.on_tick,function(event)
  local t,s=event.tick,game.surfaces[1]
  if t==2 then check();setup(s)
  elseif t==20 then inspect()
  elseif t==220 then
    local p=storage.p
    assert(storage.input.drop_target==storage.reserve)
    assert(storage.reserve.get_item_count(crate)==7 and storage.from.get_item_count()==0)
    local name='tg-flume-advanced-pump'
    assert(s.can_fast_replace{name=name,position=p.position,force=p.force,direction=0})
    storage.p=assert(s.create_entity{name=name,position=p.position,force=p.force,fast_replace=true,spill=false})
    assert(not p.valid and storage.reserve.get_item_count(crate)==7)
    bind(storage.p);storage.output.disabled_by_script=false
  elseif t==240 then
    inspect();assert(storage.output.pickup_target==storage.reserve)
  elseif t==600 then
    inspect()
    assert(storage.to.get_item_count(crate)==7 and storage.reserve.get_item_count()==0)
    assert(not storage.input.held_stack.valid_for_read and not storage.output.held_stack.valid_for_read)
    log('TG_DELIVERED hand=4 inserter=3 drained=7 water=80 signals=120 T=7 echo=0');script.finish_test(true)
  end
end)
