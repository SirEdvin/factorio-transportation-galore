-- The release has no explicit crane. Add one on each upgraded copy before saving a paid stroke.
local scene=require('brigade-scene')
local place=require('flume-scene')
local check=require('profile')
local iron,ore,crate='iron-plate','iron-ore','tg-flume-crate'
local red,green=defines.wire_connector_id.circuit_red,defines.wire_connector_id.circuit_green
local signal={type='virtual',name='signal-A',quality='normal'}
local flumes=settings.startup['tg-enable-hydraulic-flumes'].value
local brigade=settings.startup['tg-enable-mechanical-bucket-brigade'].value
local function setup(s)
  local f=game.forces.player
  for _,id in ipairs{'tg-hydraulic-flumes','tg-mechanical-bucket-brigade'} do f.technologies[id].researched=true end
  scene.make('electric-energy-interface',-5,5);scene.make('substation',1,5)
  storage.src=scene.make('steel-chest',.5,-.5);storage.dst=scene.make('steel-chest',5.5,-.5)
  assert(storage.src.insert{name='coal',count=1}==1 and storage.src.insert{name=ore,count=78}==78)
  local take={service='pickup',side=3,filter={name=ore,quality='normal'},condition={signal=signal,op='>',limit=1}}
  for x=0,6 do
    local c=place(s,f,x,0,x==6 and 8 or 4,'channel',x==0 and take or x==5 and {service='delivery',side=3} or nil)
    if x==0 then storage.take=c end
    place(s,f,x,2,x==0 and 0 or 12)
  end
  place(s,f,6,1,8)
  storage.p,storage.r=place(s,f,0,1,0,'pump',{target=1})
  storage.left=scene.make('pipe',-.5,1.5);storage.right=scene.make('pipe',1.5,1.5)
  assert((prototypes.entity['tg-flume-inlet']~=nil)==(prototypes.entity['tg-brigade-crane']~=nil))
  local water=prototypes.entity['tg-flume-inlet'] and 100 or 64
  assert(storage.left.add_fluid_segment_fluid(1,{name='water',amount=water})==water)
  if not prototypes.entity['tg-flume-inlet'] then
    assert(storage.right.add_fluid_segment_fluid(1,{name='lubricant',amount=41})==41)
  end
  assert(storage.r.insert{name=crate,count=2}==2)
  local c=scene.make('constant-combinator',1.5,-2.5)
  storage.signals=c.get_or_create_control_behavior().get_section(1)
  storage.signals.set_slot(1,{value=signal,min=2})
  assert(c.get_wire_connector(red,true).connect_to(storage.take.get_wire_connector(red,true)))
  assert(storage.take.get_wire_connector(green,true).connect_to(storage.p.get_wire_connector(green,true)))
end
local function add_crane()
  local a=scene.linked(0,20,{{f=-5.5,r=.5}},{{f=5.5,r=.5}})
  a.src=scene.make('steel-chest',-5.5,20.5);a.dst=scene.make('steel-chest',5.5,20.5)
  assert(a.src.insert{name=iron,count=30}==30 and not a.drive.electric_network_id);storage.a=a
end
local function save(stage)
  storage.stage=stage;storage.tick=game.tick
  game.server_save('tg');log('TG_SAVED '..stage..' '..game.tick)
end
local loaded
script.on_load(function() loaded=storage.stage end)
script.on_event(defines.events.on_tick,function(event)
  local t,s=event.tick,game.surfaces[1]
  if t==2 then setup(s) end
  if t==40 and prototypes.entity['tg-brigade-crane'] then add_crane() end
  if storage.stage~=loaded then return end
  if not loaded then
    if storage.a then
      assert(t<180,'no paid drop stroke')
      if storage.a.drive.energy>0 or storage.a.bucket.get_item_count(iron)~=30 then return end
    elseif t~=87 then return end
  end
  local a=storage.a
  local boats=s.find_entities_filtered{name='tg-flume-float'}
  local b=assert(boats[1])
  assert(#boats==1 and storage.r.get_item_count(crate)==1 and b.get_item_count(crate)==1)
  assert(storage.src.get_item_count(ore)+b.get_item_count(ore)+storage.dst.get_item_count(ore)==78)
  if not loaded and a then
    -- Start directly on the current two-inlet pump, with both payloads in flight.
    assert(b.get_item_count(ore)==48,serpent.line{b.position,b.get_item_count(ore),storage.p.custom_status})
    assert(a.bucket.get_item_count(iron)==30 and a.drive.energy==0,serpent.line{a.bucket.get_item_count(iron),a.drive.energy})
    assert(storage.left.remove_fluid_segment_fluid(1,100).name=='water')
    assert(storage.right.add_fluid_segment_fluid(1,{name='lubricant',amount=41})==41)
    storage.boat,storage.pos=b,b.position;save('paid');return
  end
  assert(storage.src.get_item_count('coal')==1 and storage.right.get_fluid_segment_fluid(1).amount==41)
  if not loaded then
    assert(not prototypes.entity['tg-brigade-crane'] and b.get_item_count(ore)==48)
    assert(not storage.left.get_fluid_segment_fluid(1))
    storage.boat,storage.pos=b,b.position;save('old');return
  end
  local elapsed=t-storage.tick
  assert(b==storage.boat)
  if elapsed==1 then
    check()
    local inlet=assert(s.find_entity('tg-flume-inlet',storage.p.position))
    assert(inlet.get_fluid_segment_id(1)==storage.right.get_fluid_segment_id(1))
    assert(storage.p.get_fluid_segment_id(1)~=inlet.get_fluid_segment_id(1))
    assert(game.forces.player.recipes['tg-flume-pump'].enabled==flumes)
    assert(game.forces.player.recipes['tg-brigade-crane'].enabled==brigade)
    if loaded=='old' then add_crane();a=storage.a end
    if loaded=='paid' then
      assert(a.dst.destroy());a.dst=scene.make('steel-chest',5.5,20.5)
      storage.signals.set_slot(1,{value=signal,min=1})
    end
    log('TG_TRANSFER flumes='..tostring(flumes)..' brigade='..tostring(brigade))
  end
  if not flumes then
    assert(b.position.x==storage.pos.x and b.position.y==storage.pos.y)
    assert(b.get_item_count(ore)==(loaded=='split' and 28 or 48))
  end
  assert(a.src.get_item_count(iron)+a.bucket.get_item_count(iron)+a.dst.get_item_count(iron)==30)
  if loaded=='old' then
    assert(brigade and b.get_item_count(ore)==48 and not storage.left.get_fluid_segment_fluid(1))
    if elapsed==80 then
      assert(a.bucket.get_item_count(iron)==30 and a.drive.energy==0)
      assert(storage.p.custom_status.label[1]==(flumes and 'tg-flume.wrong' or 'tg-flume.off'))
      storage.pos=b.position;save('paid')
    end
    return
  end
  if not brigade then assert(a.bucket.get_item_count(iron)==30 and a.drive.energy==0) end
  -- First migrate with both methods on. Save again after only two ore fit.
  if loaded=='converted' and game.is_multiplayer() then
    assert(flumes and brigade)
    if elapsed==1 then
      storage.signals.set_slot(1,{value=signal,min=2})
      storage.dst.get_inventory(defines.inventory.chest).set_bar(2)
      assert(a.dst.remove_item{name=iron,count=30}==30 and a.src.insert{name=iron,count=30}==30)
      a.drive.energy=10000
      assert(storage.left.add_fluid_segment_fluid(1,{name='water',amount=30})==30)
    elseif elapsed==660 then
      assert(storage.dst.get_item_count(ore)==50 and b.get_item_count(ore)==28)
      assert(a.bucket.get_item_count(iron)==30 and a.drive.energy==0)
      storage.pos=b.position;storage.water=storage.left.get_fluid_segment_fluid(1).amount
      save('split')
    end
    return
  elseif loaded=='split' then
    assert(flumes~=brigade)
    if elapsed==1 then
      storage.dst.get_inventory(defines.inventory.chest).set_bar()
      if brigade then a.drive.energy=10000 end
    end
    if not flumes then assert(storage.left.get_fluid_segment_fluid(1).amount==storage.water) end
    if elapsed==500 then
      assert(storage.dst.get_item_count(ore)==(flumes and 78 or 50))
      assert(a.dst.get_item_count(iron)==(brigade and 30 or 0))
      save('suspended')
    end
    return
  end
  if loaded=='paid' then
    if elapsed==50 then
      assert(a.dst.get_item_count()==0 and a.bucket.get_item_count(iron)==30)
      assert(storage.p.custom_status.label[1]==(flumes and 'tg-flume.wrong' or 'tg-flume.off'))
      assert(storage.left.add_fluid_segment_fluid(1,{name='water',amount=30})==30)
      if brigade then a.drive.energy=10000 end
    elseif elapsed==500 then
      assert(a.dst.get_item_count(iron)==(brigade and 30 or 0))
      assert(storage.dst.get_item_count(ore)==(flumes and 48 or 0))
      assert(storage.src.get_item_count(ore)==30)
      if not flumes then assert(storage.left.get_fluid_segment_fluid(1).amount==30) end
      save('converted')
    end
  elseif script.test_arg=='off' then
    assert(flumes~=brigade)
    if not flumes then assert(storage.left.get_fluid_segment_fluid(1).amount==30) end
    if elapsed==120 then log('TG_DELIVERED frozen');script.finish_test(true) end
  else
    assert(flumes and brigade and script.test_arg=='resume')
    if elapsed==60 then
      storage.signals.set_slot(1,{value=signal,min=2})
      if a.bucket.get_item_count(iron)==30 then a.drive.energy=10000 end
    elseif elapsed==1200 then
      assert(storage.dst.get_item_count(ore)==78 and a.dst.get_item_count(iron)==30)
      assert(storage.take.get_signal(signal,red)==2 and storage.p.get_signal(signal,green)==0)
      assert(storage.p.get_signal({type='virtual',name='signal-C'},green)==1)
      log('TG_DELIVERED upgrade 48+30 ore and 30 plates');script.finish_test(true)
    end
  end
end)
