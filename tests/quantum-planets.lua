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
  if age then prepare(game.planets.vulcanus.create_surface()) end
  log('TG_SCENE_READY')
end)
local function make(s,x,y,frequency,planetary,item,count,f)
  f=f or game.forces.player
  local ghost=assert(s.create_entity{name='entity-ghost',inner_name=name,force=f,position={x+.5,y+.5},
    tags={tg_quantum={frequency=frequency,planetary=planetary,remote=true}}})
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
local function pulse(n)
  local value=n.pole.get_signal({type='virtual',name='signal-S'},wire.circuit_red)
  assert(value==0 or value==1 and n.pulses==0);n.pulses=n.pulses+value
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
local function unlock(s,f)
  local v=game.planets.vulcanus.surface
  f.technologies[child].researched=true
  local other=game.create_force('isolated');other.technologies[child].researched=true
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
  if t==2 then setup(s,f) end
  local l,r=storage.l,storage.r
  pulse(l);pulse(r);pulse(storage.locked)
  if age and t==12 then
    f.technologies[child].researched=true
    storage.x=make(s,5,0,427,true,iron,10)
    storage.y=make(game.planets.vulcanus.surface,5,0,427,true,copper,10)
  elseif age and t==31 then
    assert(signal(storage.x,copper)==10 and signal(storage.y,iron)==10)
    f.technologies[child].researched=false
  elseif age and t==49 then
    -- The first odd-frequency sample after reversal is tick 45.
    local x,y=storage.x,storage.y
    assert(signal(x,copper)==0 and signal(y,iron)==0,'stale partner after research reversal')
    status(x,'locked');status(y,'locked')
    assert(x.e.get_item_count(iron)==10 and y.e.get_item_count(copper)==10)
    remove(x);remove(y);unlock(s,f)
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
    storage.saved=t;log('TG_SAVED '..t);game.server_save('tg')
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
    log('TG_DELIVERED separate 0427, interference, platform, restart, deletion');script.finish_test(true)
  end
end)