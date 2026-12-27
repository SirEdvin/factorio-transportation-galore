local check=require('profile')
local place=require('flume-scene')
local ore,crate='iron-ore','tg-flume-crate'
local steel,plate,copper='tg-flume-steel-crate','iron-plate','copper-plate'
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
  check()
  game.forces.player.technologies['tg-hydraulic-flumes'].researched=true
  local function at(name,x,y,d)
    return assert(s.create_entity{name=name,position={x,y},force='player',direction=d or 0,raise_built=true})
  end
  storage.grid=at('electric-energy-interface',-5,5);at('substation',0,5)
  at('electric-energy-interface',-15,5);at('substation',-20,5)
  for _,offset in ipairs{0,7,-18} do
    local y=math.max(offset,0)
    local left=math.min(offset,0)
    for x=0,8 do
      local service=x==1 and 'pickup' or x==7 and 'delivery' or nil
      place(s,'player',left+x,y,x==8 and 8 or 4,'channel',service and {service=service,side=3})
      place(s,'player',left+x,y+2,x==0 and 0 or 12)
    end
    place(s,'player',left+8,y+1,8)
    local pump,inv=place(s,'player',left,y+1,0,'pump',{target=offset==0 and 5 or y==7 and 1 or 3})
    storage[offset==0 and 'reserve' or y==7 and 'spare' or 'fleet']=inv
    if offset==0 then storage.pump=pump end
    local feed=at('pipe',left-.5,y+1.5)
    assert(feed.add_fluid_segment_fluid(1,{name='water',amount=180})==180)
  end
  storage.mixed=at('steel-chest',-16.5,-.5);storage.sink=at('steel-chest',-10.5,-.5)
  storage.extra=at('steel-chest',1.5,6.5);storage.endpoint=at('steel-chest',7.5,6.5)
  storage.src=at('steel-chest',1.5,-.5);storage.dst=at('wooden-chest',7.5,-.5)
  -- Two wood loads followed by steel: overshoot, bypass, then feed again.
  at('substation',4,-3)
  for x=0,8 do
    local service=x==1 and 'pickup' or (x==4 or x==7) and 'delivery' or nil
    place(s,'player',x,-7,x==8 and 8 or 4,'channel',service and {service=service,side=3})
    place(s,'player',x,-5,x==0 and 0 or 12)
  end
  place(s,'player',8,-6,8)
  local _,reserve=place(s,'player',0,-6,0,'pump',{target=3})
  assert(at('pipe',-.5,-5.5).add_fluid_segment_fluid(1,{name='water',amount=180})==180)
  assert(reserve.insert{name=crate,count=2}==2 and reserve.insert{name=steel,count=1}==1)
  storage.feed=at('steel-chest',1.5,-7.5);assert(storage.feed.insert{name=copper,count=192}==192)
  storage.bypass=at('steel-chest',7.5,-7.5)
  local machine=at('assembling-machine-2',4.5,-8.5)
  machine.disabled_by_script=true;machine.set_recipe('copper-cable')
  storage.cable=machine.get_inventory(defines.inventory.crafter_input)
  assert(storage.cable.insert{name=copper,count=2}==2)
end
local function demand()
  local stock=storage.cable.get_item_count()
  local passed=storage.bypass.get_item_count(copper)
  if not storage.consumed then
    assert(stock==2 or stock==50)
    if passed>0 then
      assert(stock==50 and passed==48)
      assert(storage.cable.remove{name=copper,count=48}==48);storage.consumed=true
    end
  else
    assert(passed==48 and (stock==2 or stock==98))
    if stock==98 then
      assert(storage.feed.get_item_count()==0);storage.demandDone=true
      log('TG_DEMAND wood=48 bypass=48 steel=96')
    end
  end
end
local function mixed(s,t,age)
  local src=storage.mixed
  local inv=src.get_inventory(defines.inventory.chest)
  local boats=s.find_entities_filtered{name='tg-flume-float',area={{-18,0},{-9,3}}}
  local fleet=storage.fleet
  if t==150 then
    assert(fleet.insert{name=steel,count=1}==1 and fleet.insert{name=plate,count=1}==0)
    assert(inv[2].set_stack{name=steel,count=1} and inv[4].set_stack{name=crate,count=1})
    if age then assert(inv[1].set_stack{name='tg-test-aging',count=96}) end
  elseif t==270 then
    assert(#boats==1 and boats[1].get_item_count()==1 and src.get_item_count(steel)==1 and src.get_item_count(crate)==1)
    if age then assert(inv[1].count==96) end
    inv[2].clear();inv[4].clear()
    assert(inv[3].set_stack{name=plate,count=60} and inv[6].set_stack{name=plate,count=84})
    if age then assert(inv[5].set_stack{name=plate,count=40,quality='uncommon'}) end
  end
  if not storage.launch then
    if not boats[1] or boats[1].get_item_count(plate)==0 then assert(t<750);return end
    local b=boats[1];storage.launch=t;storage.firstSteel=b
    assert(b.get_item_count(steel)==1 and b.get_item_count(plate)==96 and inv[6].count==48)
    if age then assert(inv[1].count==96 and inv[5].count==40);inv[1].clear();inv[5].clear() end
  end
  local dt=t-storage.launch
  if dt==36 then
    assert(fleet.insert{name=crate,count=1}==1 and fleet.insert{name=steel,count=1}==1)
  elseif dt==96 then
    assert(#boats==2 and src.get_item_count()==0)
    for _,b in pairs(boats) do if b.get_item_count(crate)==1 then storage.wood=b end end
    assert(storage.wood.get_item_count(plate)==48)
    assert(inv[1].set_stack{name=ore,count=50})
  elseif dt==192 then
    assert(#boats==3 and src.get_item_count()==0)
    for _,b in pairs(boats) do if b.get_item_count(ore)==50 then storage.oreBoat=b end end
    assert(storage.oreBoat.get_item_count(steel)==1)
  elseif dt==470 then
    assert(storage.sink.get_item_count(plate)==144 and storage.sink.get_item_count(ore)==50)
    assert(inv[1].set_stack{name=crate,count=1} and inv[2].set_stack{name=plate,count=96})
  elseif dt==480 then
    assert(#boats==3 and storage.firstSteel.get_item_count(plate)==96 and src.get_item_count(crate)==1)
    inv[1].clear()
  elseif dt==662 then
    assert(inv[1].set_stack{name=plate,count=7})
  elseif dt==672 then
    assert(storage.oreBoat.get_item_count(plate)==7 and storage.oreBoat.get_item_count(steel)==1)
  elseif dt==840 then
    assert(storage.sink.get_item_count(plate)==247 and storage.sink.get_item_count(ore)==50)
    log('TG_MIXED steel=96 wood=48 ore=50 partial=7 returning steel first');storage.mixedDone=true
  end
end
local function quality(e,q) return e.get_item_count{name=ore,quality=q} end
script.on_event(defines.events.on_tick,function(event)
  local t,s=event.tick,game.surfaces[1]
  if t<2 then return end
  if t==2 then setup(s) end
  if not storage.demandDone then demand() end
  if t<150 then return end
  local src,dst=storage.src,storage.dst
  local inv=src.get_inventory(defines.inventory.chest)
  local age=script.feature_flags.quality
  if not storage.mixedDone then mixed(s,t,age) end
  if t==150 then
    assert(storage.spare.insert{name=crate,count=1}==1)
    assert(storage.extra.insert{name='nuclear-reactor',count=11}==11)
    assert(inv[1].set_stack{name=ore,count=2})
    if age then assert(inv[2].set_stack{name=ore,count=46,quality='uncommon'}) end
    assert(storage.reserve.insert{name=crate,count=1}==1)
  end
  if not storage.limit then
    local extra=s.find_entities_filtered{name='tg-flume-float',area={{0,6},{9,10}}}[1]
    if extra and extra.get_item_count('nuclear-reactor')>0 then
      assert(extra.get_item_count('nuclear-reactor')==10 and storage.extra.get_item_count('nuclear-reactor')==1)
      storage.limit,storage.extra_boat=t,extra
      assert(storage.extra.remove_item{name='nuclear-reactor',count=1}==1)
      if age then
        local slot=storage.extra.get_inventory(defines.inventory.chest)[3]
        assert(slot.set_stack{name='nutrients',count=12});slot.spoil_tick=t+660
        storage.deadline=slot.spoil_tick
      end
    end
  elseif age and t==storage.deadline-10 then
    local slot=storage.extra_boat.get_inventory(defines.inventory.chest)[2]
    assert(slot.name=='nutrients' and slot.count==12 and slot.spoil_tick==storage.deadline)
  elseif age and t==storage.deadline+3 then
    assert(storage.extra_boat.get_item_count('spoilage')==12);storage.aged=true
  end
  local boats=s.find_entities_filtered{name='tg-flume-float',area={{0,0},{9,3}}}
  local b=boats[1]
  if not storage.queue then
    assert(#boats<=1 and storage.reserve.get_item_count(crate)+(b and b.get_item_count(crate) or 0)==1)
    if not b or not storage.first and quality(b,'normal')==0 then assert(t<250);return end
    if not storage.first then
      storage.first,storage.boat=t,b
      assert(quality(b,'normal')==2)
      if age then
        assert(quality(src,'uncommon')==46 and quality(b,'uncommon')==0)
        assert(src.remove_item{name=ore,quality='uncommon',count=46}==46)
      end
      assert(inv[3].set_stack{name=ore,count=2} and inv[4].set_stack{name=ore,count=50})
      assert(storage.grid.destroy())
    end
    assert(storage.boat==b and quality(b,'normal')+quality(src,'normal')+quality(dst,'normal')==54)
    local elapsed=t-storage.first
    if elapsed==48 then
      assert(storage.pump.custom_status.label[1]=='tg-flume.power');storage.x=b.position.x
    elseif elapsed==120 then
      assert(b.position.x==storage.x and quality(b,'normal')==2 and dst.get_item_count()==0)
      assert(s.create_entity{name='electric-energy-interface',position={-5,5},force='player'})
    end
    if quality(dst,'normal')==2 and not storage.received then storage.received=t end
    if quality(b,'normal')==48 and not storage.returned then
      assert(storage.received and b.position.x==1.5 and b.position.y==.5 and quality(src,'normal')==4)
      storage.returned=t;log('TG_REUSE '..t)
    end
    if quality(dst,'normal')==50 then
      assert(storage.returned and b.get_item_count(ore)==0)
      assert(src.remove_item{name=ore,count=4}==4 and dst.remove_item{name=ore,count=50}==50)
      assert(dst.insert{name='copper-plate',count=1600}==1600)
      assert(storage.reserve.insert{name=crate,count=4}==4 and src.insert{name=ore,count=300}==300)
      storage.queue=t;storage.fed=300;storage.out=0;storage.loads=0
    end
  else
    local count=src.get_item_count(ore)
    if count<storage.fed then
      assert(storage.fed-count==48 and (not storage.last or t-storage.last>=96),'dispatch '..t)
      storage.fed,storage.last,storage.loads=count,t,storage.loads+1
    end
    local total=count+storage.out+dst.get_item_count(ore)
    for _,boat in pairs(boats) do total=total+boat.get_item_count(ore);assert(boat.get_item_count(crate)==1) end
    assert(#boats+storage.reserve.get_item_count(crate)==5 and total==300)
    if t==storage.queue+960 then
      assert(#boats==5 and storage.loads==5 and dst.get_item_count('copper-plate')==1600,serpent.line{#boats,storage.loads})
      assert(dst.remove_item{name='copper-plate',count=1600}==1600)
      log('TG_RELEASE '..t)
    end
    if t>storage.queue+960 then
      storage.out=storage.out+dst.remove_item{name=ore,count=300}
      if count<100 then
        assert(src.insert{name=ore,count=100}==100);storage.fed=count+100;storage.out=storage.out-100
      end
    end
    if storage.loads>=12 then
      assert(t>storage.queue+960)
      local tile=s.find_entity('tg-flume-channel',{2.5,.5})
      assert(tile.destroy{raise_destroy=true})
      local salvage=s.find_entities_filtered{name='tg-flume-salvage'}
      assert(#salvage==1 and salvage[1].get_item_count(ore)==48 and salvage[1].get_item_count(crate)==1)
      assert(#s.find_entities_filtered{name='tg-flume-float',area={{0,0},{9,3}}}==4)
      assert(storage.demandDone and storage.mixedDone and storage.limit and storage.endpoint.get_item_count('nuclear-reactor')==10)
      assert(not age or storage.aged and storage.endpoint.get_item_count('spoilage')==12)
      log('TG_DELIVERED reuse, queue, power, removal, stack limit; quality and aging='..tostring(age))
      script.finish_test(true)
    end
  end
end)
