-- Each lane has one crate: plates in, gears out, on opposite banks of the same tile.
local check=require('profile')
local place=require('flume-scene')
local plate,gear,crate='iron-plate','iron-gear-wheel','tg-flume-crate'
local red=defines.wire_connector_id.circuit_red
local function signal(k) return {type='virtual',name='signal-'..k,quality='normal'} end
script.on_init(function()
  check();remote.call('freeplay','set_skip_intro',true);remote.call('freeplay','set_disable_crashsite',true)
  local s=game.surfaces[1];s.always_day=true
  s.request_to_generate_chunks({0,22},2);s.force_generate_chunk_requests()
  local tiles={}
  for x=-14,14 do for y=-8,56 do tiles[#tiles+1]={name='stone-path',position={x,y}} end end
  s.set_tiles(tiles,true,true,true)
  for _,e in pairs(s.find_entities_filtered{area={{-14,-8},{15,57}},type={'tree','resource','simple-entity'}}) do e.destroy() end
  log('TG_SCENE_READY')
end)
local function lane(s,i)
  local y=(i-1)*9-2
  local function at(name,x,b)
    return (assert(s.create_entity{name=name,force='player',position={x+.5,y+b+.5}}))
  end
  local function tile(x,b,d,c) return place(s,'player',x,y+b,d,'channel',c) end
  local function wire(e,c) assert(e.get_wire_connector(red,true).connect_to(c.get_wire_connector(red,true))) end
  local a={src=at('steel-chest',-3,-1),out=at('steel-chest',-1,1),stock=at('steel-chest',-1,-1),dst=at('steel-chest',2,-1),y=y}
  assert(a.src.insert{name=plate,count=17}==17 and a.stock.insert{name='coal',count=1}==1 and a.stock.insert{name=gear,count=8}==8)
  if i==2 then
    local inv=a.out.get_inventory(defines.inventory.chest);inv.set_bar(2)
    assert(inv[1].set_stack{name=plate,count=95})
  end
  at('electric-energy-interface',-9,1);at('substation',-7,1)
  a.pump,a.reserve=place(s,'player',-4,y+1,0,'pump',{target=1,wired=i==5})
  assert(at('pipe',-5,1).add_fluid_segment_fluid(1,{name='water',amount=180})==180)
  assert(a.reserve.insert{name=crate,count=1}==1)
  local bus=at('constant-combinator',-2,-2)
  a.bus=bus.get_or_create_control_behavior().get_section(1)
  a.bus.set_slot(1,{value=signal('A'),min=(i==3 or i==7) and 1 or -1})
  a.bus.set_slot(2,{value=signal('B'),min=(i==4 or i==7) and 1 or -1})
  a.bus.set_slot(3,{value=signal('T'),min=1})
  wire(a.pump,bus)
  for x=-4,3 do
    if x==-1 then
      local filters={{name=plate},{name=gear}}
      if i==6 then filters[2]=nil end
      local gates={pickup={signal=signal('A'),op='>',limit=0},delivery={signal=signal('B'),op='>',limit=0}}
      if i==1 then gates=nil end
      a.stop=tile(x,0,4,{side=3,use_filters=true,filters=filters,gates=gates})
      wire(a.stop,bus)
    elseif x==2 then tile(x,0,4,{side=1,filter={name=gear}})
    else tile(x,0,x==3 and 8 or 4) end
    -- The receiver also borders the return lane. Only lane 7 lets it unload there.
    if x==-1 and i~=7 then
      wire(tile(x,2,12,{side=3,gates={delivery={signal=signal('T'),op='>',limit=0}}}),bus)
    else tile(x,2,x==-4 and 0 or 12) end
  end
  tile(3,1,8)
  return a
end
script.on_event(defines.events.on_tick,function(event)
  local s,t=game.surfaces[1],event.tick
  if t<2 then return end
  if t==2 then
    storage.lines={}
    for i=1,7 do storage.lines[i]=lane(s,i) end
  end
  for i,a in ipairs(storage.lines) do
    local boats=s.find_entities_filtered{name='tg-flume-float',area={{-5,a.y-1},{5,a.y+4}}}
    assert(#boats+a.reserve.get_item_count(crate)==1)
    local b=boats[1]
    local delivered=a.out.get_item_count(plate)-(i==2 and 95 or 0)
    assert(a.src.get_item_count(plate)+delivered+(b and b.get_item_count(plate) or 0)==17)
    assert(a.stock.get_item_count(gear)+a.dst.get_item_count(gear)+(b and b.get_item_count(gear) or 0)==8)
    assert(a.stock.get_item_count('coal')==1)
    if i==5 and not a.drain and b and b.get_item_count(plate)>0 then a.bus.clear_slot(3);a.drain=true end
    if delivered==17 and not a.full then
      a.full=t
      if i==1 or i==2 or i==4 then assert(b.get_item_count(gear)==8,serpent.line{i,t}) end
    end
    if i==1 and a.full and t==a.full+6 then
      assert(a.stop.get_signal({type='item',name=gear,quality='normal'},red)==8)
      assert(a.stop.get_signal({type='item',name=plate,quality='normal'},red)==0)
    end
    if t==210 then
      assert(delivered==(i==2 and 5 or (i==4 or i==7) and 0 or 17),serpent.line{i,t,delivered})
      assert(a.stock.get_item_count(gear)==(i==1 and 0 or 8),serpent.line{i,t})
    elseif t==230 then
      if i==2 then a.out.get_inventory(defines.inventory.chest).set_bar()
      elseif i==3 then a.bus.clear_slot(1)
      elseif i==4 then a.bus.clear_slot(2) end
    elseif t==450 and i==7 then
      assert(delivered==17 and a.stock.get_item_count(gear)==8)
    elseif t==700 then
      assert(delivered==17 and a.dst.get_item_count(gear)==(i<=4 and 8 or 0),serpent.line{i,t,delivered})
      if i==5 then assert(a.drain and not b) end
    end
  end
  if t==211 and game.is_multiplayer() then game.server_save('tg');log('TG_SAVED partial and gated') end
  if t==700 then log('TG_DELIVERED exchange, partial, both gates, drain and shared filters');script.finish_test(true) end
end)
