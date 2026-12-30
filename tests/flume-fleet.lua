local check=require('profile')
local place=require('flume-scene')
local plate,crate='iron-plate','tg-flume-crate'
script.on_init(function()
  check()
  remote.call('freeplay','set_skip_intro',true)
  remote.call('freeplay','set_disable_crashsite',true)
  local s=game.surfaces[1]
  s.always_day=true; s.daytime=0
  s.request_to_generate_chunks({0,0},2); s.force_generate_chunk_requests()
  local tiles={}
  for x=-21,21 do for y=-11,11 do tiles[#tiles+1]={name='stone-path',position={x,y}} end end
  s.set_tiles(tiles,true,true,true)
  for _,e in pairs(s.find_entities_filtered{area={{-21,-11},{22,12}},type={'tree','resource','simple-entity'}}) do e.destroy() end
  log('TG_SCENE_READY '..serpent.line(script.active_mods))
end)
local function setup(s)
  local function at(name,x,y)
    return assert(s.create_entity{name=name,position={x,y},force='player'})
  end
  at('electric-energy-interface',-5,5);at('substation',0,5)
  local function machine(x,recipe)
    local e=at('assembling-machine-2',x+.5,-1.5)
    e.disabled_by_script=true;e.set_recipe(recipe)
    local input=e.get_inventory(defines.inventory.crafter_input)
    local full=input.insert{name=plate,count=1000}
    assert(full>=100 and input.remove{name=plate,count=2}==2)
    return input,full-2
  end
  local f=at('stone-furnace',1,-1)
  storage.a=f.get_output_inventory();assert(storage.a[1].set_stack{name=plate,count=48})
  storage.b=at('probe-stock',2.5,-.5);assert(storage.b.insert{name=plate,count=192}==192)
  at('character',2.5,-.5);at('tg-brigade-bucket',2.5,-.5)
  local copper='copper-plate'
  for y=-6,-2 do
    place(s,'player',-12,y,y==-6 and 4 or 0,y==-2 and 'pump' or 'channel',
      y==-2 and {target=1} or y==-3 and {service='pickup',side=3,filter={name=copper}}
      or y==-4 and {service='delivery',side=3,filter={name=copper}} or nil)
    place(s,'player',-9,y,8)
  end
  for x=-11,-10 do place(s,'player',x,-6,4);place(s,'player',x,-1,12) end
  place(s,'player',-9,-1,12);place(s,'player',-12,-1,0)
  at('substation',-14,0);at('electric-energy-interface',-17,0)
  local pipe=at('pipe',-12.5,-1.5)
  assert(pipe.add_fluid_segment_fluid(1,{name='water',amount=160})==160)
  local reserve=s.find_entity('tg-flume-reserve',{-11.5,-1.5})
  assert(reserve.insert{name=crate,count=1}==1)
  storage.west=at('infinity-chest',-12.5,-2.5)
  storage.sink=at('linked-chest',-12.5,-3.5);storage.sink.link_id=19
  storage.shared=at('linked-chest',-14.5,-3.5);storage.shared.link_id=19
  assert(not next(storage.west.infinity_container_filters) and not storage.west.remove_unfiltered_items)
  assert(storage.west.insert{name=copper,count=37}==37 and storage.west.insert{name='coal',count=1}==1)
  storage.block=at('iron-chest',-12.5,-2.5)
  storage.partial=at('steel-chest',4.5,-.5).get_inventory(defines.inventory.chest)
  storage.partial.set_bar(2);assert(storage.partial.insert{name=plate,count=98}==98)
  storage.satisfied,storage.initial=machine(7,'iron-gear-wheel')
  storage.queue=machine(10,'tg-probe-bulk');assert(storage.queue.get_item_count()==100)
  storage.last=at('steel-chest',14.5,-.5).get_inventory(defines.inventory.chest)
  for x=0,16 do
    local service=(x==1 or x==2) and 'pickup' or (x==4 or x==7 or x==10 or x==14) and 'delivery' or nil
    local cfg=service and {service=service,side=3,filter={name=plate}}
    -- The furnace spans two channels. Reserve its plates for the pickup at x=1.
    if x==0 then cfg={side=3,deny=true,filter={name=plate}} end
    if x==10 then cfg.condition={signal={type='virtual',name='signal-D'},op='≥',limit=0} end
    local e=place(s,'player',x,0,x==16 and 8 or 4,x==11 and 'sluice' or 'channel',cfg)
    if x==10 then storage.stop=e elseif x==11 then storage.gate=e end
    place(s,'player',x,2,x==0 and 0 or 12)
  end
  place(s,'player',16,1,8)
  storage.pump,storage.reserve=place(s,'player',0,1,0,'pump',{target=3})
  local inv=storage.reserve.get_inventory(defines.inventory.chest)
  assert(inv.set_filter(1,nil) and inv.insert{name=plate,count=8}==8)
  storage.zero=place(s,'player',-8,1,0,'pump',{target=0})
  at('pipe',-.5,1.5)
  at('pipe',-1.5,1.5)
  assert(storage.pump.add_fluid_segment_fluid(1,{name='water',amount=224})==224)
  local c=at('constant-combinator',12.5,-3.5)
  local red=defines.wire_connector_id.circuit_red
  assert(c.get_wire_connector(red,true).connect_to(storage.gate.get_wire_connector(red,true)))
  assert(c.get_wire_connector(red,true).connect_to(storage.stop.get_wire_connector(red,true)))
  storage.signal=c.get_or_create_control_behavior().get_section(1)
  storage.signal.set_slot(1,{value={type='virtual',name='signal-S',quality='normal'},min=-1})
end
script.on_event(defines.events.on_tick,function(event)
  local t,s=event.tick,game.surfaces[1]
  if t<2 then return end
  if t==2 then setup(s) end
  local r=storage.reserve
  local boats=s.find_entities_filtered{name='tg-flume-float',area={{-1,-1},{18,4}}}
  local west=s.find_entities_filtered{name='tg-flume-float',area={{-13,-7},{-8,0}}}
  local held=west[1] and west[1].get_item_count('copper-plate') or 0
  local delivered=storage.shared.get_item_count('copper-plate')
  assert(#west<=1 and storage.sink.get_item_count('copper-plate')==delivered)
  assert(storage.west.get_item_count('copper-plate')+held+delivered==37 and storage.west.get_item_count('coal')==1)
  if t==350 then assert(#west==1 and held+delivered==0);storage.block.destroy() end
  if t==850 then assert(delivered==37) end
  if t<200 then assert(#boats==0 and storage.a.get_item_count()==48);return end
  if t==200 then
    assert(#boats==0 and r.remove_item{name=plate,count=8}==8)
    assert(r.get_inventory(defines.inventory.chest).set_filter(1,crate) and r.insert{name=crate,count=2}==2)
  end
  assert(#boats+r.get_item_count()==2+(storage.added or 0))
  if #boats>(storage.previous or 0) then
    assert(not storage.launch or t-storage.launch>=96);storage.launch=t
  end
  storage.previous=#boats
  local q=storage.queue
  local total=storage.a.get_item_count()+storage.b.get_item_count()+storage.last.get_item_count()
    +storage.partial.get_item_count()-98+q.get_item_count()-100+(storage.removed or 0)
  for _,boat in pairs(boats) do total=total+boat.get_item_count(plate);assert(boat.get_item_count(crate)==1) end
  assert(total==240+(storage.new or 0) and storage.satisfied.get_item_count()==storage.initial,serpent.line{t,total})
  if t==700 then
    assert(#boats==2 and storage.partial.get_item_count()==100 and q.get_item_count()==102)
    assert(storage.last.is_empty() and storage.a.is_empty() and storage.b.get_item_count()==144)
    local positions={}
    for _,b in pairs(boats) do positions[b.position.x]=b.get_item_count(plate) end
    assert(positions[11.5]==44 and positions[10.5]==48,serpent.line(positions))
    storage.removed=q.remove{name=plate,count=100};assert(storage.removed==100)
    storage.signal.set_slot(2,{value={type='virtual',name='signal-D',quality='normal'},min=-1})
    if game.is_multiplayer() then game.server_save('tg');log('TG_SAVED queued with room again') end
  elseif t==750 then
    -- Reopening the receiver's gate must not grant a second Put on this visit.
    assert(storage.stop.get_signal({type='virtual',name='signal-D'},defines.wire_connector_id.circuit_red)==-1)
    storage.signal.set_slot(2,{value={type='virtual',name='signal-D',quality='normal'},min=1})
  elseif t==850 then
    assert(storage.stop.get_signal({type='virtual',name='signal-D'},defines.wire_connector_id.circuit_red)==1)
    assert(q.get_item_count()==2 and storage.last.is_empty())
    storage.signal.set_slot(1,{value={type='virtual',name='signal-S',quality='normal'},min=1})
    assert(storage.a[1].set_stack{name=plate,count=96});storage.new=96
  elseif t>850 and not storage.drain then
    if storage.a.get_item_count()==48 and not storage.first then
      assert(storage.last.get_item_count()==92 and q.get_item_count()==2)
      storage.first=t
    end
    if storage.b.get_item_count()==96 then
      assert(storage.first and t-storage.first<96 and t>storage.first,serpent.line{storage.first,t})
      log('TG_PICKUP_GAP '..(t-storage.first))
      storage.pump.copy_settings(storage.zero,game.get_player(1))
      storage.drain=t
      storage.added=r.insert{name=crate,count=201};assert(storage.added==200)
    end
  elseif storage.drain then
    assert(storage.a.get_item_count()==48 and storage.b.get_item_count()==96,'pickup while draining')
    if t==storage.drain+1100 then
      assert(#boats==2 and q.get_item_count()==98 and storage.last.get_item_count()==92)
      assert(r.remove_item{name=crate,count=2}==2);storage.added=198
    elseif #boats==0 then
      assert(r.get_item_count()==200 and storage.added==198)
      log('TG_DELIVERED partial, refusal, gate, independent pickups, shortage and full-reserve drain')
      script.finish_test(true)
    end
  end
  assert(t<3800,serpent.line{t,storage.first,storage.drain,#boats})
end)
