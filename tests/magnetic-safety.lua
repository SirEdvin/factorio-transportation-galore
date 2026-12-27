local profile=require('profile')
local ore,shell='iron-ore','tg-mag-shell'
script.on_init(function()
  profile()
  remote.call('freeplay','set_skip_intro',true)
  remote.call('freeplay','set_disable_crashsite',true)
  local s=game.surfaces[1]
  s.always_day=true
  s.daytime=0
  s.request_to_generate_chunks({30,35},3)
  s.force_generate_chunk_requests()
  local tiles={}
  for x=-12,74 do for y=-10,45 do
    tiles[#tiles+1]={name='stone-path',position={x,y}}
  end end
  s.set_tiles(tiles,true,true,true)
  for _,e in pairs(s.find_entities_filtered{area={{-12,-10},{75,46}},type={'tree','resource','simple-entity'}}) do e.destroy() end
  log('TG_SCENE_READY')
end)
local E=require('__transportation-galore__.magnetic-freight-rails.energy')
local function setup(s,p)
  profile()
  local f=p.force
  f.technologies['tg-magnetic-freight-rails'].researched=true
  assert(p.teleport({-3,3}))
  local function at(role,x,y,d,cfg)
    local name='tg-mag-'..role
    assert(f.recipes[name].enabled)
    local spec={name=name,force=f,position={x,y},direction=d,raise_built=true,create_build_effect_smoke=false}
    if not cfg then return assert(s.create_entity(spec)) end
    spec.name,spec.inner_name,spec.tags='entity-ghost',name,{tg_mag=cfg}
    local ghost=assert(s.create_entity(spec))
    local _,e=ghost.revive{raise_revive=true}
    assert(e and e.valid and e.direction==d)
    return e
  end
  storage.src=at('station',.5,.5,4,{address=1,target=2})
  storage.dst=at('station',60.5,.5,12,{receiver=true,address=2})
  storage.open=at('branch',3.5,-4.5,4,{1,2})
  storage.closed=at('branch',4.5,-4.5,4,{1,1})
  for i=1,57 do
    local x=i+1.5
    if i==1 or i==28 or i==57 then
      at('coil',x,-.5,4,{brake=i~=1,speed=i==57 and 0 or 30})
    elseif i==29 then storage.switch=at('branch',x,-.5,4,{1,2})
    else at('rail',x,-.5,4) end
    if i==1 or i==57 then at('coil',x,1.5,12,{brake=i==1,speed=i==1 and 0 or 18})
    else at('rail',x,1.5,12) end
  end
  storage.unsafe=at('station',.5,10.5,4,{address=1,target=2})
  storage.turn=at('branch',30.5,9.5,4,{1,3})
  storage.other=at('station',29.5,39.5,0,{receiver=true,address=2})
  at('coil',2.5,9.5,4,{speed=60})
  for i=3,4 do at('coil',i+.5,9.5,4,{speed=60}) end
  for i=5,29 do at('rail',i+.5,9.5,4) end
  -- A full-speed runner crosses a midpoint and a tile edge every tick.
  for i=1,2 do
    storage['hit'..i]=assert(s.create_entity{name='wooden-chest',position={30.5+i*2,9.5},force=f})
  end
  for i=10,36 do at('rail',30.5,i+.5,8) end
  at('coil',30.5,37.5,8,{brake=true,speed=0})
  for _,e in ipairs{storage.src,storage.unsafe} do
    assert(e.insert{name=shell,count=1}==1 and e.insert{name=ore,count=50}==50)
  end
  assert(storage.dst.insert{name='copper-plate',count=800}==800)
  for _,e in pairs(s.find_entities_filtered{name='tg-mag-feed'}) do
    assert(not e.electric_network_id)
    if e.position.x==29.5 then storage.restart=e
    elseif e.position.x==58.5 and e.position.y==-.5 then storage.catch=e
    else e.energy=3000000 end
  end
  -- Align a service bucket with the roller stroke, while the chest has room for ten.
  local src=at('station',.5,20.5,4,{address=1,target=2})
  local dst=at('station',16.5,20.5,12,{receiver=true,address=2})
  local speed=({[0]=16,20,14})[(dst.unit_number-src.unit_number)%3]
  local supply=assert(s.create_entity{name='wooden-chest',position={-2.5,20.5},force=f})
  local arm=assert(s.create_entity{name='burner-inserter',position={-1.5,20.5},direction=12,force=f})
  assert(arm.get_fuel_inventory().insert{name='coal',count=1}==1)
  assert(src.insert{name=shell,count=1}==1 and src.insert{name=ore,count=50}==50)
  assert(dst.insert{name='copper-plate',count=700}==700 and dst.insert{name=ore,count=40}==40)
  local launch=assert(s.find_entity('tg-mag-launch',src.position))
  launch.energy=325000
  s.find_entity('tg-mag-launch',dst.position).energy=325000
  at('coil',2.5,19.5,4,{speed=speed})
  local brake=at('coil',14.5,19.5,4,{brake=true,speed=0})
  at('coil',14.5,21.5,12,{speed=18})
  at('coil',2.5,21.5,12,{brake=true,speed=0})
  for i=3,13 do
    if i~=8 then at('rail',i+.5,19.5,4) end
    at('rail',i+.5,21.5,12)
  end
  for _,x in ipairs{2.5,14.5} do
    s.find_entity('tg-mag-feed',{x,x==2.5 and 19.5 or 21.5}).energy=3000000
  end
  storage.loop={src=src,dst=dst,supply=supply,launch=launch,brake=brake}
  storage.bank=assert(s.find_entity('tg-mag-bank',{29.5,-.5}))
  storage.throat=assert(s.find_entity('tg-mag-bank',{58.5,-.5}))
  storage.launch=assert(s.find_entity('tg-mag-launch',storage.src.position))
  storage.returning=assert(s.find_entity('tg-mag-launch',storage.dst.position))
  storage.price=E.fee==162500 and 1 or 2
  p.zoom=1
  storage.spare=at('station',-6.5,.5,4,{address=3,target=4})
  assert(storage.spare.insert{name=shell,count=1}==1 and storage.spare.insert{name=ore,count=7}==7)
  storage.public=at('station',-6.5,6.5,4,{receiver=true,address=5})
  assert(#storage.public.get_inventory(defines.inventory.chest)==8)
  local red=defines.wire_connector_id.circuit_red
  storage.reader=assert(s.create_entity{name='small-electric-pole',position={-3.5,-2.5},force=f})
  storage.port=storage.reader.get_wire_connector(red,true)
  storage.input=storage.src.get_wire_connector(red,true)
  assert(storage.port.connect_to(storage.input))
  assert(storage.src.insert{name=shell,count=2}==2)
end
local function service(s,t,a)
  if t==210 then
    assert(a.launch.energy==325000 and a.src.get_item_count(ore)==0)
    a.box=assert(s.find_entity('tg-mag-hold',a.src.position))
    assert(s.create_entity{name='tg-mag-rail',force=a.src.force,position={8.5,19.5},direction=4,raise_built=true})
  end
  if not a.box or a.done then return end
  local x,y=a.box.position.x,a.box.position.y
  local delivered=a.dst.get_item_count(ore)-40
  local held=a.box.get_item_count(ore)
  if not a.checked and x>15 and x<16.5 and t%11==0 and t%3==a.dst.unit_number%3 then
    assert(y<20.5 and held==50 and delivered==0)
    a.checked=t
  end
  if not a.partial and delivered>0 then
    assert(a.checked and t>a.checked and x==16.5 and y==20.5 and delivered==10 and held==40)
    a.partial=t
    assert(a.supply.insert{name=ore,count=1}==1)
  end
  if a.partial and t==a.partial+90 then
    assert(held==40 and delivered==10 and a.src.get_item_count(ore)==1)
    assert(a.dst.remove_item{name='copper-plate',count=200}==200)
  end
  if delivered==50 and not a.reloaded then
    if x>.5 then assert(held==0 and a.src.get_item_count(ore)==1)
    elseif held==1 then a.reloaded=true end
  end
  if delivered==51 and not a.second then
    assert(a.reloaded and held==0 and a.box.get_item_count(shell)==1)
    a.second=t
    -- With no final brake, the next trip must overrun instead of rolling onto the deck.
    a.brake.destroy{raise_destroy=true}
    assert(s.create_entity{name='tg-mag-rail',force=a.src.force,position={14.5,19.5},direction=4,raise_built=true})
    a.launch.energy=E.fee
    assert(a.src.insert{name=ore,count=1}==1)
  end
  if a.second and a.dst.health<450 then
    assert(x==15 and y==19.5 and delivered==51 and held==1)
    a.done=true;log('TG_SERVICE checked='..a.checked..' partial='..a.partial..' repeated='..a.second..' overrun='..t)
  end
end
local function inspect(p)
  local gui=p.gui.relative.tg_mag
  if not gui then return end
  for _,child in pairs(gui.children) do
    local c=child.caption
    if type(c)=='table' and c[1]=='tg-mag.prediction' then
      local key=c[4][1]..':'..c[2]
      if not storage[key] then
        log('TG_PREVIEW '..serpent.line(c))
        storage[key]=true
      end
    end
  end
end
script.on_event(defines.events.on_tick,function(event)
  local t,s,p=event.tick,game.surfaces[1],game.connected_players[1]
  if t<2 or storage.done then return end
  if t==2 then setup(s,p) end
  service(s,t,storage.loop)
  local a=storage
  if t==140 then
    local red=defines.wire_connector_id.circuit_red
    local box=assert(s.find_entity('tg-mag-hold',a.src.position))
    assert(box.get_item_count(ore)==50 and box.get_item_count(shell)==1)
    assert(a.reader.get_signal({name=ore},red)==0 and a.reader.get_signal({name=shell},red)==2)
    assert(a.port.disconnect_from(a.input) and a.src.remove_item{name=shell,count=2}==2)
    a.wreck=assert(s.find_entity('tg-mag-hold',a.spare.position))
    assert(a.spare.destroy{raise_destroy=true})
  elseif t==160 then
    assert(a.wreck.valid and a.wreck.get_item_count(ore)==7 and a.wreck.get_item_count(shell)==1)
    assert(#s.find_entities_filtered{position={-6.5,.5},name={'tg-mag-hold','tg-mag-salvage'}}==1)
    log('TG_PUBLIC sealed hold excluded, recovered one shell')
  end
  if not a.begin then
    if t<180 then return end
    if not script.test_arg then
      if t==180 then log('TG_PANEL') end
      if a.public.get_item_count('iron-plate')>0 and not a.moved then a.moved=true;log('TG_NATIVE') end
      if not a.wreck.valid and not a.claimed then
        assert(p.get_item_count(shell)==1 and p.get_item_count(ore)==7)
        a.claimed=true;log('TG_CLAIM')
      end
      local live=assert(s.find_entity('tg-mag-hold',a.src.position))
      assert(live.get_item_count(ore)==50 and live.get_item_count(shell)==1 and a.launch.energy==0)
      inspect(p)
      if not (a.moved and a.claimed and a['tg-mag.caught:50'] and a['tg-mag.caught:150'] and a['tg-mag.safe:150']) then return end
      a.delay=a.delay or t+90
      if t<a.delay then return end
      if not a.inspecting then
        p.opened=nil;assert(p.teleport({-3,10}));p.opened=a.unsafe;a.inspecting=true
      end
      if not a['tg-mag.overspeed:150'] then return end
      a.delay2=a.delay2 or t+90
      if t<a.delay2 then return end
      p.opened=nil
    end
    a.begin=t
    a.b=assert(s.find_entity('tg-mag-hold',a.src.position))
    a.fast=assert(s.find_entity('tg-mag-hold',a.unsafe.position))
    a.launch.energy=325000
    s.find_entity('tg-mag-launch',a.unsafe.position).energy=325000
  end
  if a.full and not a.second then a.second=s.find_entity('tg-mag-hold',a.src.position) end
  local b=a.b
  local x,y=b.position.x,b.position.y
  local cargo=a.src.get_item_count(ore)+b.get_item_count(ore)+a.dst.get_item_count(ore)
  if a.second then cargo=cargo+a.second.get_item_count(ore) end
  assert(b.get_item_count(shell)==1 and cargo==(a.full and 100 or 50))
  local fast=a.fast.position
  if fast.x>6 and fast.x<30 then
    assert(fast.y==9.5 and fast.x-a.prev==1,'full speed '..fast.x..' prev '..a.prev)
    a.crossed=true
  end
  a.prev=fast.x
  if not a.hit1.valid and not a.first_hit then
    assert(a.crossed and a.hit2.valid and fast.x>=31 and fast.x<33)
    for i=2,4 do assert(s.find_entity('tg-mag-feed',{i+.5,9.5}).energy==1500000) end
    a.first_hit=t
  end
  if not a.hit2.valid and not a.second_hit then
    assert(a.first_hit and t>a.first_hit and fast.x>=33)
    a.second_hit=t;log('TG_IMPACTS '..a.first_hit..' '..t)
  end
  if x>4 and not a.denied then
    a.switch.copy_settings(a.closed,p)
    a.denied=t;log('TG_LAUNCH '..(t-a.begin))
  end
  if x==30 and not a.stop and a.bank.energy>0 then
    assert(y==-.5 and a.bank.energy==225000*a.price)
    a.stop=t;log('TG_STOP '..(t-a.begin)..' x='..x..' bank='..a.bank.energy)
  end
  if a.stop and t==a.stop+30 then a.switch.copy_settings(a.open,p) end
  if a.stop and t==a.stop+60 then
    assert(x==30 and a.restart.energy==0 and a.bank.energy==225000*a.price)
    assert(a.fast.valid and a.fast.get_item_count(ore)==50 and a.other.get_item_count(ore)==0)
    log('TG_RUNOUT '..a.fast.position.x..':'..a.fast.position.y)
    assert(a.second_hit and a.fast.position.x>=34 and a.fast.position.y==9.5)
    a.restart.energy=3000000
  end
  if x==60.5 and not a.full then
    assert(a.restart.energy==3000000-45000*a.price and a.throat.energy==9000*a.price)
    assert(a.dst.get_item_count(ore)==0 and b.get_item_count(ore)==50)
    a.full=t;log('TG_FULL '..(t-a.begin))
    assert(a.src.insert{name=shell,count=1}==1 and a.src.insert{name=ore,count=50}==50)
    a.launch.energy=325000
    s.find_entity('tg-mag-feed',{2.5,-.5}).energy=3000000
  end
  if a.full and a.throat.energy>9000*a.price and not a.queue then
    assert(x==60.5 and a.second.position.x==59 and a.second.get_item_count(ore)==50)
    a.queue=t;log('TG_QUEUE '..(t-a.begin)..' x=59')
    assert(a.dst.remove_item{name='copper-plate',count=200}==200)
  end
  if a.queue and t==a.queue+60 then
    assert(a.dst.get_item_count(ore)==50 and x==60.5 and a.second.position.x==59)
    a.returning.energy=E.fee
  end
  if a.queue and x==.5 and not a.back then
    assert(b.get_item_count(ore)==0 and a.second.position.x==59 and a.catch.energy==0)
    a.back=t;a.catch.energy=3000000
    log('TG_RETURN '..(t-a.begin))
  end
  if a.back and a.dst.get_item_count(ore)==100 and a.loop.done then
    assert(a.returning.energy==0 and a.catch.energy==3000000-20000*a.price and a.second.position.x==60.5,
      'remaining '..a.catch.energy..' x='..a.second.position.x)
    assert(a.second.get_item_count(shell)==1 and b.position.x==.5)
    a.done=true;log('TG_DELIVERED '..(t-a.begin)..' restart='..(3000000-a.catch.energy))
    script.finish_test(true)
  end
  assert(t-a.begin<2200,'stalled '..x..':'..y..' bank='..a.bank.energy..' throat='..a.throat.energy)
end)
