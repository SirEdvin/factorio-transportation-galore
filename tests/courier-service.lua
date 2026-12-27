local scene=require('courier-scene')
local put=scene.put
scene.prepare(36,30)
local check=require('profile')
local cold
script.on_load(function() cold=storage.saved end)
local function drive(w)
  local d=assert(w.surface.find_entities_filtered{position=w.position,type='electric-energy-interface'}[1])
  assert(not d.electric_network_id)
  return d
end
local function bank(w)
  if w.name=='tg-beetle-electric' then return drive(w).energy end
  return tonumber(w.custom_status.label[2])*1000
end
local function station(f,x,y,role,amount,tag)
  local w=put(role,x,y,4,f,tag)
  if role=='electric' then drive(w).energy=amount
  else assert(w.insert{name='tg-test-cell',count=1}==1) end
  return w
end
local function setup(s)
  storage.lanes={}
  for i=0,2 do
    local f=game.create_force('tier'..i)
    f.technologies.electronics.researched=true
    scene.tech(f,'winding',i)
    for k,role in ipairs{'burner','electric'} do
      local y=i*6+k*2
      local w=station(f,0,y,role,1600000)
      local second=station(f,4,y,role,1600000)
      local sink=put('burner',5,y,4,f,{mode='collect'})
      storage.lanes[#storage.lanes+1]={w=w,second=second,sink=sink,y=y,step=20000*2^i,time=120/2^i,last=0}
    end
  end
  local f=game.forces.player
  f.technologies['tg-clockwork-couriers'].researched=true
  f.technologies.electronics.researched=true
  f.technologies['circuit-network'].researched=true
  storage.booked=station(f,0,20,'electric',3200000,{spring=true,flywheel=true})
  scene.probe(storage.booked)
  storage.deploy=station(f,0,23,'electric',3200000,{mode='wire',reserve=true,flywheel=true})
  local ctrl=assert(s.create_entity{name='constant-combinator',position={-2.5,23.5},force=f})
  local red=defines.wire_connector_id.circuit_red
  assert(ctrl.get_wire_connector(red,true).connect_to(storage.deploy.get_wire_connector(red,true)))
  ctrl.get_or_create_control_behavior().get_section(1).set_slot(1,{value={type='virtual',name='signal-D',quality='normal'},min=1})
  -- A silent green connection overrides Deploy. Only a real disconnect may launch.
  local manual=station(f,16,23,'electric',3200000,{mode='deploy',commands=true,reserve=true,fleet=true})
  storage.manual=manual
  storage.silent=scene.probe(manual,defines.wire_connector_id.circuit_green)
  assert(manual.insert{name='tg-beetle',count=2}==2)
  storage.receiver=put('burner',19,23,4,f,{mode='collect'})
  storage.collect=put('burner',6,23,4,f,{mode='collect'})
  storage.wall=assert(s.create_entity{name='stone-wall',position={1.5,23.5},force=f})
  assert(storage.deploy.insert{name='tg-beetle',count=2}==2)
  storage.low=station(f,0,26,'electric',50000,{pass=true})
  storage.outage=station(f,0,28,'electric',50000)
end
local function visit(t,l)
  if t<1320 and l.w.name=='tg-beetle-burner' then
    local j=bank(l.w)
    if j~=l.last then
      assert(j-l.last==l.step and (not l.at or t-l.at==15))
      l.last,l.at=j,t
    end
  elseif t==1320 then
    assert(bank(l.w)==1600000 and bank(l.second)==1600000)
    if l.w.name=='tg-beetle-burner' then assert(l.w.get_item_count('stone')==1 and l.w.get_item_count()==1) end
    l.b=put('beetle',0,l.y,4,l.w.force)
  elseif t>1320 and not l.done then
    local d=t-1320
    if d==l.time then assert(bank(l.w)==0 and l.b.position.x==.5) end
    if d==l.time+1 then assert(l.b.position.x>.5) end
    if d==l.time+60 then assert(l.b.position.x==4.5 and bank(l.second)==1600000) end
    if d==2*l.time+60 then assert(l.b.position.x==4.5 and bank(l.second)==1580000) end
    if d==2*l.time+61 then assert(l.b.position.x>4.5) end
    if d==2*l.time+75 then
      assert(not l.b.valid and l.sink.get_item_count('tg-beetle')==1)
      log('TG_VISIT '..l.w.name..' ticks='..l.time..' topup='..(1600000-bank(l.second)))
      l.done=true
    end
  end
end
script.on_event(defines.events.on_tick,function(event)
  local t,s=event.tick,game.surfaces[1]
  if t<2 then return end
  if t==2 then game.speed=3;setup(s) end
  for _,l in ipairs(storage.lanes) do visit(t,l) end
  local w,deploy=storage.booked,storage.deploy
  if t>1725 and not storage.launched and deploy.get_item_count()==0 then
    local b=assert(s.find_entity('tg-beetle',deploy.position))
    assert(bank(deploy)==0 and tonumber(b.custom_status.label[3])==1280)
    storage.launched=t
  end
  if t==200 then
    local function signal(k)
      return storage.silent.get_signal({type='virtual',name='signal-'..k},defines.wire_connector_id.circuit_green)
    end
    assert(signal('R')==2 and signal('T')==0 and storage.manual.get_item_count()==2)
    storage.silent.destroy()
  elseif t==360 then
    assert(storage.manual.get_item_count()==1 and bank(storage.manual)==1600000)
    assert(not s.find_entity('tg-beetle-output',storage.manual.position))
    storage.silent=scene.probe(storage.manual)
  elseif t==750 then
    assert(storage.receiver.get_item_count()==1 and storage.manual.get_item_count()==1)
    assert(scene.signal(storage.silent,'R')==1 and scene.signal(storage.silent,'T')==0)
    log('TG_OVERRIDE silent green, manual deploy once, silent red')
  elseif t==1320 then
    assert(bank(deploy)==3200000 and deploy.get_item_count()==2 and scene.signal(deploy,'R')==2)
    storage.wall.destroy()
    storage.b=put('beetle',0,20,4,'player')
    storage.pass=put('beetle',0,26,4,'player')
    storage.wait=put('beetle',0,28,4,'player')
  elseif t==1362 then
    assert(storage.wait.position.x==.5 and bank(storage.outage)==0)
    local j=bank(w)
    scene.tech(game.forces.player,'winding',2);scene.tech(game.forces.player,'range',2)
    assert(bank(w)==j and bank(deploy)==3200000)
  elseif t==1380 then
    assert(bank(w)>1600000 and bank(w)<3200000 and scene.signal(w,'S')>0)
    storage.j=bank(w);storage.saved=t;game.server_save('tg');log('TG_SAVED '..t..' J='..storage.j)
  elseif t==1381 and cold then
    check()
    assert(storage.j-bank(w)>13330 and storage.j-bank(w)<13340)
    storage.resumed=true;log('TG_COLD '..t)
  elseif t==1440 then
    assert(storage.b.position.x==.5 and bank(w)==1600000 and storage.pass.position.x==.5 and bank(storage.low)==0)
    assert(storage.wait.position.x==.5 and bank(storage.outage)==0)
    drive(storage.outage).energy=1550000
  elseif t==1441 then
    assert(storage.b.position.x>.5 and storage.pass.position.x>.5)
  elseif t==1650 then
    assert(storage.pass.position.x==10.5 and storage.wait.position.x>.5 and bank(storage.outage)==0)
    assert(storage.collect.get_item_count()==1 and deploy.get_item_count()==1 and bank(deploy)==1600000)
    drive(deploy).energy=6399999
  elseif t==1725 then
    assert(deploy.get_item_count()==1 and bank(deploy)==6399999 and scene.signal(deploy,'J')==6399)
    drive(deploy).energy=6400000
  elseif t==1780 then
    assert(deploy.get_item_count()==0 and bank(deploy)==0)
    assert(storage.launched)
  elseif t==1950 then
    assert(storage.resumed and storage.collect.get_item_count()==2)
    for _,l in ipairs(storage.lanes) do assert(l.done) end
    log('TG_DELIVERED winding, ash, outage, pass, cold deployment, collection');script.finish_test(true)
  end
end)
