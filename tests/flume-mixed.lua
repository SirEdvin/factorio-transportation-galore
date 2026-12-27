-- Compare restart with removal of a partially unloaded crate on a robot-built copy.
local check=require('profile')
local place=require('flume-scene')
local wood,steel,plate='tg-flume-crate','tg-flume-steel-crate','iron-plate'
local cold
script.on_load(function() cold=storage.saved end)
script.on_init(function()
  check()
  remote.call('freeplay','set_disable_crashsite',true)
  local s=game.surfaces[1]
  s.request_to_generate_chunks({0,0},2);s.force_generate_chunk_requests()
  local tiles={}
  for x=-18,18 do for y=-12,12 do tiles[#tiles+1]={name='stone-path',position={x,y}} end end
  s.set_tiles(tiles,true,true,true)
  for _,e in pairs(s.find_entities_filtered{area={{-18,-12},{19,13}},type={'tree','resource','simple-entity'}}) do e.destroy() end
  log('TG_SCENE_READY')
end)
local function put(name,x,y,d)
  return assert(game.surfaces[1].create_entity{name=name,position={x,y},force='player',direction=d or 0,raise_built=true})
end
local function setup(s)
  local f=game.forces.player
  f.technologies['tg-hydraulic-flumes'].researched=true
  storage.grid=put('electric-energy-interface',-4,5)
  put('substation',0,5);put('substation',-10,5);put('substation',10,5)
  local port=put('roboport',4,6)
  assert(port.get_inventory(defines.inventory.roboport_robot).insert{name='construction-robot',count=24}==24)
  local supply=put('passive-provider-chest',7.5,6.5)
  local function tile(x,y,d,role,tag)
    local name='tg-flume-'..(role or 'channel')
    assert(supply.insert{name=name,count=1}==1)
    place(s,f,x,y,d,role,tag)
  end
  for x=-11,-3 do
    local service=x==-10 and 'pickup' or x==-4 and 'delivery' or nil
    tile(x,-2,4,x==-3 and 'sluice' or 'channel',service and {service=service,side=3})
    tile(x,0,x==-11 and 0 or 12)
  end
  tile(-3,-1,8);tile(-11,-1,0,'pump',{target=2})
  local inv=game.create_inventory(1)
  local plan=inv[1];plan.set_stack{name='blueprint',count=1}
  local mapping=plan.create_blueprint{surface=s,force=f,area={{-11,-2},{-2,1}},include_entities=true}
  for i,e in pairs(mapping) do
    local x=e.position.x
    if e.name=='tg-flume-pump' then plan.set_blueprint_entity_tag(i,'tg_flume',{target=2})
    elseif e.position.y==-1.5 and (x==-9.5 or x==-3.5) then
      plan.set_blueprint_entity_tag(i,'tg_flume',{service=x==-9.5 and 'pickup' or 'delivery',side=3})
    end
  end
  storage.built=0
  assert(#plan.build_blueprint{surface=s,force=f,position={6.5,-.5},skip_fog_of_war=true,raise_built=true}==20)
  inv.destroy()
end
script.on_event(defines.events.on_robot_built_entity,function(e)
  assert(e.entity.position.x>0);storage.built=storage.built+1
end)
local function start(s,pump)
  local x,y=pump.position.x,pump.position.y
  local src,dst=put('steel-chest',x+1,y-2),put('steel-chest',x+7,y-2)
  local gate=assert(s.find_entity('tg-flume-sluice',{x+8,y-1}))
  local ctrl=put('constant-combinator',x+8,y-3)
  local red=defines.wire_connector_id.circuit_red
  assert(ctrl.get_wire_connector(red,true).connect_to(gate.get_wire_connector(red,true)))
  local signal=ctrl.get_or_create_control_behavior().get_section(1)
  signal.set_slot(1,{value={type='virtual',name='signal-S',quality='normal'},min=1})
  assert(src.get_item_count()==0 and dst.get_item_count()==0)
  assert(put('pipe',x-1,y).add_fluid_segment_fluid(1,{name='water',amount=140})==140)
  dst.get_inventory(defines.inventory.chest).set_bar(2)
  assert(dst.insert{name=plate,count=52}==52)
  local reserve=assert(s.find_entity('tg-flume-reserve',{x,y}))
  local inv=reserve.get_inventory(defines.inventory.chest)
  assert(#inv==4 and inv.is_empty() and inv.set_filter(1,nil) and inv.set_filter(2,{name=steel,quality='normal',comparator='>='}) and inv.set_filter(4,wood))
  assert(inv[1].set_stack{name=plate,count=7} and inv[2].set_stack(storage.hull) and inv[4].set_stack{name=wood,count=1})
  assert(src.insert{name=plate,count=144}==144)
  return {reserve=reserve,signal=signal,gate=gate,src=src,dst=dst,pump=pump,area={{x-.5,y-1.5},{x+8.5,y+1.5}}}
end
local function stopped(s,a)
  local inv=a.reserve.get_inventory(defines.inventory.chest)
  assert(inv.get_item_count()==7 and inv[1].name==plate and not inv.get_filter(1))
  local boats=s.find_entities_filtered{name='tg-flume-float',area=a.area}
  assert(#boats==2 and a.src.get_item_count()==0 and a.dst.get_item_count(plate)==100)
  for _,b in pairs(boats) do
    assert(b.get_item_count(plate)==48)
    if b.get_item_count(storage.hull)==1 then
      assert(b.position.x==a.gate.position.x and (not a.metal or a.metal==b));a.metal=b
    else
      assert(b.get_item_count(wood)==1 and b.position.x==a.dst.position.x and (not a.wood or a.wood==b));a.wood=b
    end
  end
  assert(a.wood and a.metal)
end
script.on_event(defines.events.on_tick,function(event)
  local t,s=event.tick,game.surfaces[1]
  if t==2 then setup(s) end
  if storage.built~=20 then assert(t<1600);return end
  if not storage.run then
    assert(not game.forces.player.technologies['tg-steel-flume-crates'].researched)
    storage.hull={name=steel,count=1,quality=script.feature_flags.quality and 'uncommon' or 'normal'}
    for _,p in pairs(s.find_entities_filtered{name='tg-flume-pump'}) do
      storage[p.position.x<0 and 'run' or 'cut']=start(s,p)
    end
    storage.start=t
  end
  local a,b=storage.run,storage.cut
  if not cold then
    if t==storage.start+80 then
      for _,line in pairs{a,b} do
        assert(line.reserve.get_item_count()==8 and line.reserve.get_item_count(wood)==1)
        assert(line.reserve.get_item_count(storage.hull)==0)
      end
    elseif t==storage.start+440 then
      stopped(s,a);stopped(s,b);assert(storage.grid.destroy())
    elseif t==storage.start+530 then
      stopped(s,a);stopped(s,b)
      assert(a.pump.custom_status.label[1]=='tg-flume.power' and b.pump.custom_status.label[1]=='tg-flume.power')
      storage.saved=t;game.server_save('tg');log('TG_SAVED half steel, wood queued '..t)
    end
    return
  end
  local dt=t-storage.saved
  if dt==1 then
    check();stopped(s,a);stopped(s,b)
    a.dst.get_inventory(defines.inventory.chest).set_bar()
    a.signal.clear_slot(1)
    b.dst.get_inventory(defines.inventory.chest).set_bar()
    assert(b.gate.destroy{raise_destroy=true})
    local boxes=s.find_entities_filtered{name='tg-flume-salvage'}
    assert(#boxes==1);storage.box=boxes[1]
    local p=b.pump.position
    put('tg-flume-channel',p.x+8,p.y-1,8)
    assert(put('pipe',p.x-2,p.y).add_fluid_segment_fluid(1,{name='water',amount=4})==4)
  elseif dt==60 then
    stopped(s,a);assert(b.dst.get_item_count(plate)==100 and b.wood.get_item_count(plate)==48)
    put('electric-energy-interface',-4,5)
  elseif dt>60 then
    if a.metal.position.x==a.src.position.x and a.metal.position.y==a.src.position.y+1 then a.returned=true end
    if a.wood.position.x==a.src.position.x and a.wood.position.y==a.src.position.y+1 then a.followed=true end
    if dt==760 then
      assert(a.returned and a.followed and a.dst.get_item_count(plate)==196 and b.dst.get_item_count(plate)==148)
      assert(a.metal.get_item_count(storage.hull)==1 and a.metal.get_item_count()==1 and not b.metal.valid)
      for _,line in pairs{a,b} do assert(line.wood.get_item_count(wood)==1 and line.wood.get_item_count()==1) end
      assert(#s.find_entities_filtered{name='tg-flume-float'}==3)
      assert(storage.box.get_item_count(storage.hull)==1 and storage.box.get_item_count(plate)==48)
      local player=game.get_player(1)
      player.set_controller{type=defines.controllers.god,surface=s,position=a.pump.position}
      local before=player.get_item_count(plate)
      assert(player.mine_entity(a.pump,true) and not a.reserve.valid)
      assert(player.get_item_count(plate)==before+7 and b.reserve.get_item_count(plate)==7)
      log('TG_DELIVERED preserved both hulls, removed steel recovered once');script.finish_test(true)
    end
  end
end)
