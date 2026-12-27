-- Keep local and interplanetary 0427 active together across a real restart.
local check=require('profile')
local age=script.active_mods['space-age']
local child='tg-quantum-planetary'
local name='tg-quantum-exchange-chamber'
local iron,copper,ballast='iron-plate','copper-plate','tg-counterweight'
local wire=defines.wire_connector_id
local cold
script.on_load(function() cold=storage.saved end)
local function prepare(s)
  s.request_to_generate_chunks({0,0},2);s.force_generate_chunk_requests()
  local tiles={}
  for x=-36,36 do for y=-20,20 do tiles[#tiles+1]={name='stone-path',position={x,y}} end end
  s.set_tiles(tiles,true,true,true)
  for _,e in pairs(s.find_entities_filtered{area={{-36,-20},{37,21}},type={'tree','resource','simple-entity','cliff'}}) do e.destroy() end
end
script.on_init(function()
  check();prepare(game.surfaces[1])
  if age then prepare(game.planets.vulcanus.create_surface());prepare(game.planets.gleba.create_surface()) end
  log('TG_SCENE_READY')
end)
local function make(s,x,y,frequency,planetary,item,count,f,gate)
  f=f or game.forces.player
  local ghost=assert(s.create_entity{name='entity-ghost',inner_name=name,force=f,position={x+.5,y+.5},
    tags={tg_quantum={frequency=frequency,planetary=planetary,remote=true,gate=gate}}})
  local _,e=ghost.revive{raise_revive=true};assert(e)
  local bank=assert(s.find_entity('tg-quantum-bank',e.position));bank.energy=10000000
  assert(e.insert{name=item,count=count}==count)
  local pole=assert(s.create_entity{name='medium-electric-pole',position={x+.5,y+2.5},force=f})
  for _,id in ipairs{wire.circuit_red,wire.circuit_green} do
    assert(e.get_wire_connector(id,true).connect_to(pole.get_wire_connector(id,true)))
  end
  return {e=e,bank=bank,pole=pole,pulses=0}
end
local function signal(n,item) return n.pole.get_signal({name=item},wire.circuit_green) end
local function status(n,key)
  local label=n.e.custom_status.label[1]
  assert(label=='tg-q.'..key,game.tick..' '..label..' expected '..key)
end
local function pulse(n,limit)
  local value=n.pole.get_signal({type='virtual',name='signal-S'},wire.circuit_red)
  assert(value==0 or value==1 and n.pulses<(limit or 1));n.pulses=n.pulses+value
end
local function remove(n)
  n.pole.destroy();assert(n.e.destroy{raise_destroy=true})
end
local function setup(s,f)
  f.technologies['tg-quantum-exchange'].researched=true
  assert((f.technologies[child]~=nil)==(age~=nil))
  storage.locked=make(s,-22,0,427,true,iron,10)
  storage.l=make(s,-12,0,427,false,iron,10)
  storage.r=make(s,-4,0,427,false,copper,10)
  if not age then return end
  local v=game.planets.vulcanus.surface
  storage.vl=make(v,-12,0,427,false,iron,100)
  storage.vr=make(v,-4,0,427,false,copper,100)
end
local function input(n,value)
  n.bus.get_or_create_control_behavior().get_section(1).set_slot(1,
    {value={type='virtual',name='signal-G',quality='normal'},min=value})
end
local function read(n,k)
  return n.pole.get_signal({type='virtual',name='signal-'..k},wire.circuit_red)
end
local function repeats(s)
  local far=game.planets.gleba.surface
  for i,surface in ipairs{s,far} do
    local function sender(freq,x)
      local n=make(surface,x,-12,freq,true,i==1 and iron or copper,10,nil,'G')
      n.bus=assert(surface.create_entity{name='constant-combinator',position={x+3.5,-11.5},force='player'})
      local id=wire.circuit_red
      assert(n.bus.get_wire_connector(id,true).connect_to(n.pole.get_wire_connector(id,true)))
      input(n,1)
      return n
    end
    storage['repeat'..i]=sender(430,-25)
    storage['held'..i]=sender(432,24)
  end
end
-- An independent copy of the cooling save, disabled and then re-enabled.
local enabled=settings.startup['tg-enable-quantum-exchange-chambers'].value
local function suspension(t)
  local a,b=storage.repeat1,storage.repeat2
  if not enabled then
    for _,n in ipairs{a,b} do
      assert(not n.bank.valid and n.e.get_item_count()==10)
      if t>storage.saved+10 then assert(read(n,'L')==0 and read(n,'S')==0) end
    end
    if t==storage.saved+240 then
      storage.off=t;log('TG_SAVED cooling');game.server_save('tg')
    end
    return
  end
  local dt=t-storage.after
  for i,n in ipairs{a,b} do
    if t==storage.off+1 then
      n.bank=assert(n.e.surface.find_entity('tg-quantum-bank',n.e.position))
      assert(n.bank.energy==0);n.bank.energy=10000000
    end
    pulse(n,2)
    if t==storage.off+60 then status(n,'reset');input(n,0) end
    if t==storage.off+100 then input(n,1) end
    if t>storage.off+150 and dt<=18000 then status(n,'recharge') end
    if dt>18000 and dt<=18180 then status(n,'sync') end
    local paid=dt>18180
    assert(n.bank.energy==(paid and 6000000 or 10000000))
    assert(n.e.get_item_count(i==1 and iron or copper)==(paid and 10 or 0) and n.e.get_item_count()==10)
    if dt==18200 then assert(n.pulses==2) end
  end
  if dt==18200 then log('TG_DELIVERED suspended recharge, original deadline');script.finish_test(true) end
end
-- Observe immediately after the mod's 9-tick beat, including the actual debit tick.
script.on_nth_tick(9,function(event)
  if not enabled or storage.off or not storage.repeat1 then return end
  local t=event.tick
  local a,b=storage.repeat1,storage.repeat2
  if not storage.first and a.e.custom_status.label[1]=='tg-q.sync' then
    storage.first=t;log('TG_FIRST '..t)
  end
  if not storage.first then assert(t<100);return end
  local dt=t-storage.first-180
  if dt==0 and game.is_multiplayer() then
    storage.after=t;game.server_save('after')
  end
  if dt==0 or dt==18000 or dt==18180 then log('TG_REPEAT '..t..' '..dt) end
  for i,n in ipairs{a,b} do
    local payments=dt<0 and 0 or dt<18180 and 1 or 2
    assert(n.bank.energy==10000000-4000000*payments,t..' J='..n.bank.energy)
    if dt<0 or dt>=18000 and dt<18180 then status(n,'sync')
    elseif dt==0 or dt==18180 then status(n,'success')
    elseif dt>=108 and dt<18000 then status(n,'recharge')
    else assert(n.e.custom_status.label[1]~='tg-q.sync') end
    local original=i==1 and iron or copper
    assert(n.e.get_item_count()==10 and n.e.get_item_count(original)==(payments==1 and 0 or 10))
  end
end)
local function monitor(t)
  local a,b,h,k=storage.repeat1,storage.repeat2,storage.held1,storage.held2
  for _,n in ipairs{a,b,h,k} do pulse(n,2) end
  if not storage.first then return end
  local dt=t-storage.first-180
  if dt==24 then
    input(a,0);input(h,0)
    assert(h.e.remove_item{name=copper,count=10}==10)
    assert(h.e.insert{name='yumako',count=1}==1)
    h.e.get_inventory(defines.inventory.chest)[1].spoil_tick=t+60
  elseif dt==48 then input(a,1)
  elseif dt==72 then
    assert(read(a,'A')==1 and read(a,'B')==0 and read(b,'A')==0 and read(b,'B')==1)
    input(b,0)
  elseif dt==96 then input(b,1)
  elseif dt==130 then
    assert(signal(k,'spoilage')==1 and h.e.remove_item{name='spoilage',count=1}==1)
    assert(h.e.insert{name=copper,count=10}==10);input(h,1)
    assert(h.bank.energy==6000000 and k.bank.energy==6000000)
    assert(h.e.surface.create_entity{name='electric-energy-interface',position={24,-8},force='player'})
  elseif dt==600 then
    assert(h.bank.energy==10000000 and k.bank.energy==6000000)
    assert(read(h,'A')==1 and read(h,'B')==0 and read(k,'B')==1 and signal(k,copper)==10)
    for _,n in ipairs{a,b} do assert(read(n,'A')==1 and read(n,'B')==1 and read(n,'F')==100) end
  elseif dt==18190 then
    assert(a.pulses==2 and b.pulses==2 and h.pulses==1 and k.pulses==1)
    status(k,'reset');input(k,0)
  elseif dt==18220 then input(k,1)
  elseif dt==18250 then
    status(h,'sync');assert(h.e.remove_item{name=copper,count=2}==2)
  elseif dt==18450 then
    status(h,'balance');assert(h.pulses==1 and k.pulses==1 and k.bank.energy==6000000)
    assert(h.e.insert{name=copper,count=2}==2)
  elseif dt==18660 then
    assert(h.pulses==2 and k.pulses==2 and k.bank.energy==2000000 and h.e.get_item_count(iron)==10)
    assert(a.pulses==2 and b.pulses==2)
    log('TG_DELIVERED repeat +18180; staggered rearm, spoilage, power, held request, invalidated spin')
    script.finish_test(true)
  end
end
local function unlock(s,f)
  local v=game.planets.vulcanus.surface
  f.technologies[child].researched=true
  local other=game.create_force('isolated');other.technologies[child].researched=true
  repeats(s)
  storage.foreign=make(s,-22,9,427,true,copper,10,other)
  storage.a=make(s,5,0,427,true,ballast,9)
  storage.b=make(v,5,0,427,true,ballast,9)
  assert(storage.a.e.insert{name=iron,count=10}==10)
  storage.same=make(s,14,0,428,true,iron,10)
  storage.same2=make(s,22,0,428,true,copper,10)
  local platform=assert(f.create_space_platform{planet='nauvis',starter_pack='space-platform-starter-pack'})
  assert(platform.apply_starter_pack(true));assert(platform.surface.platform)
  local foundation={}
  for x=4,13 do for y=-3,4 do foundation[#foundation+1]={name='space-platform-foundation',position={x,y}} end end
  platform.surface.set_tiles(foundation)
  storage.platform=make(platform.surface,10,0,427,true,iron,10)
  log('TG_UNLOCK '..game.tick)
end
script.on_event(defines.events.on_tick,function(event)
  local t,s,f=event.tick,game.surfaces[1],game.forces.player
  if t<2 then return end
  if not enabled or storage.off then return suspension(t) end
  if t==2 then setup(s,f) end
  local l,r=storage.l,storage.r
  pulse(l);pulse(r);pulse(storage.locked)
  if age and t==12 then
    f.technologies[child].researched=true
    -- Revoking several frequencies at once creates new groups in the same bucket.
    storage.revoked={}
    for i=0,8 do
      local x,y=i==0 and 5 or 6*i-27,i==0 and 0 or 14
      storage.revoked[i+1]={make(s,x,y,427+2*i,true,iron,10),
        make(game.planets.vulcanus.surface,x,y,427+2*i,true,copper,10)}
    end
  elseif age and t==31 then
    for _,pair in ipairs(storage.revoked) do
      assert(signal(pair[1],copper)==10 and signal(pair[2],iron)==10)
    end
    f.technologies[child].researched=false
  elseif age and t==49 then
    -- The first odd-frequency sample after reversal is tick 45.
    for _,pair in ipairs(storage.revoked) do
      local x,y=pair[1],pair[2]
      assert(signal(x,copper)==0 and signal(y,iron)==0,'stale partner after research reversal')
      status(x,'locked');status(y,'locked')
      assert(x.e.get_item_count(iron)==10 and y.e.get_item_count(copper)==10)
      assert(x.bank.energy==10000000 and y.bank.energy==10000000)
      remove(x);remove(y)
    end
    storage.revoked=nil
    unlock(s,f)
  end
  if t==40 then
    status(storage.locked,'locked');status(l,'sync');status(r,'sync')
  end
  if t==230 then
    assert(l.pulses==1 and r.pulses==1 and storage.locked.pulses==0)
    assert(l.e.get_item_count(copper)==10 and r.e.get_item_count(iron)==10)
    assert(l.bank.energy==6000000 and r.bank.energy==6000000)
    if not age then storage.saved=t;log('TG_SAVED '..t);game.server_save('tg') end
  end
  if cold and not storage.resumed then
    check();assert(t==cold+1);storage.resumed=t;log('TG_COLD '..t)
    if not age then
      status(storage.locked,'locked');assert(l.pulses==1 and r.pulses==1)
      log('TG_DELIVERED local only');script.finish_test(true);return
    end
    status(storage.a,'sync');status(storage.b,'sync')
  end
  if not age or not storage.a then return end
  local a,b=storage.a,storage.b
  monitor(t)
  pulse(a);if t<=520 then pulse(b) end
  pulse(storage.foreign);pulse(storage.platform)
  if t==80 then
    status(storage.foreign,'alone');status(storage.same,'same');status(storage.same2,'same')
    status(storage.platform,'nonplanet');status(storage.locked,'locked')
    assert(signal(storage.foreign,iron)==0 and signal(storage.platform,iron)==0)
    assert(a.bank.energy==8000000 and b.bank.energy==8000000 and signal(b,iron)==10 and signal(a,ballast)==9)
    assert(signal(l,copper)==10 and signal(storage.vl,copper)==100)
    a.bank.energy,b.bank.energy=10000000,10000000
  elseif t==120 then
    status(a,'sync');storage.third=make(s,14,10,427,true,copper,10)
  elseif t==165 then
    for _,n in ipairs{a,b,storage.third} do status(n,'interference') end
    assert(signal(b,iron)==0 and signal(a,ballast)==0);remove(storage.third)
  elseif t==210 then
    status(a,'sync');assert(b.e.order_deconstruction(f))
  elseif t==250 then
    status(a,'unavailable');assert(a.pulses+b.pulses==0 and a.bank.energy==10000000)
    assert(storage.vl.e.get_item_count(copper)==100 and storage.vr.e.get_item_count(iron)==100)
    b.e.cancel_deconstruction(f)
  elseif t>250 and not storage.sync and a.e.custom_status.label[1]=='tg-q.sync' then
    storage.sync=t;log('TG_SYNC '..t)
  elseif t==330 then
    assert(storage.sync and a.e.get_item_count(iron)==10 and b.e.get_item_count(iron)==0)
    if script.test_arg then
      assert(storage.after==storage.first+180 and storage.repeat1.pulses==1 and storage.repeat2.pulses==1)
      storage.resumed=t
    else storage.saved=t;log('TG_SAVED '..t);game.server_save('tg') end
  elseif storage.sync and t==storage.sync+180 then
    assert(storage.resumed and a.bank.energy==0 and b.bank.energy==0)
    status(a,'success');status(b,'success')
    assert(a.e.get_item_count(iron)==0 and b.e.get_item_count(iron)==10)
    assert(a.e.get_item_count(ballast)==9 and b.e.get_item_count(ballast)==9)
    log('TG_SWAP '..t..' 12 MJ each, ballast intact')
  elseif t==520 then
    assert(a.pulses==1 and b.pulses==1 and l.pulses==1 and r.pulses==1)
    assert(storage.foreign.pulses+storage.platform.pulses+storage.locked.pulses==0)
    assert(signal(a,iron)==10 and signal(b,iron)==0 and signal(l,iron)==10)
    assert(game.delete_surface(game.planets.vulcanus.surface))
  elseif t==580 then
    status(a,'alone');assert(signal(a,iron)==0 and a.pulses==1 and not b.e.valid)
    assert(a.e.get_item_count(ballast)==9 and l.pulses==1 and r.pulses==1)
    log('TG_ISOLATED separate 0427, interference, platform, restart, deletion')
  end
end)