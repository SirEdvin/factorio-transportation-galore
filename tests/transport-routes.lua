-- Each pair starts from the same stocked-equipment save, without a pending delivery.
local check=require('profile')
local case=require('case')
local colony=require('biter-scene')
local cargo=require('__transportation-galore__.domesticated-cargo-biters.custody')
local iron,copper,mail,ore='iron-plate','copper-plate','firearm-magazine','iron-ore'
local cold
require('courier-scene').prepare(70,32)

local function put(name,x,y,d,tags)
  local spec={name=name,force='player',position={x,y},direction=d or 0,raise_built=true}
  local s=game.surfaces[1]
  if not tags then return (assert(s.create_entity(spec),name)) end
  spec.name,spec.inner_name,spec.tags='entity-ghost',name,tags
  local _,e=assert(s.create_entity(spec)).revive{raise_revive=true}
  return (assert(e,name))
end
local function setup(r)
  local f=game.forces.player
  if case.method=='postal' then
    f.technologies['tg-railway-postal-service'].researched=true
    for x=-11,55,2 do put('straight-rail',x,1,4) end
    r.src=put('tg-postal-station',15,4,0,{tg_postal={mode='send',address='Wall'}})
    r.dst=put('tg-postal-station',25,4,0,{tg_postal={mode='receive',address='Wall',filter=mail}})
    r.car=put('cargo-wagon',2,1,4)
    r.loco=put('locomotive',9,1,4)
    assert(r.loco.train==r.car.train and r.loco.insert{name='coal',count=5}==5)
    r.rack=remote.call('tg-postal-test','fit',r.car)
    r.direction=1
  elseif case.method=='biters' then
    local n=colony.stamp{{'nest',.5,.5,{breed={enabled=true}}},{'provider',10,1},
      {'requester',16,1,{requests={colony.request(iron,20)}}}}
    -- Unwired nests spend spare meals on additional residents, even when idle.
    -- Keep one worker and the original four meals for the route in both runs.
    local red=defines.wire_connector_id.circuit_red
    local bus=put('constant-combinator',.5,-2.5)
    assert(n[1].get_wire_connector(red,true).connect_to(bus.get_wire_connector(red,true)))
    cargo.worker(n[1].get_inventory(defines.inventory.chest),180,0)
    colony.stock(n[1],'tg-biter-saddle',1);colony.stock(n[1],colony.feed,4)
    r.nest,r.src,r.dst=n[1],n[2],n[3]
  elseif case.method=='magnetic' then
    f.technologies['tg-magnetic-freight-rails'].researched=true
    put('electric-energy-interface',-5,6)
    for x=0,64,16 do put('substation',x,5) end
    r.src=put('tg-mag-station',.5,.5,4,{tg_mag={address=1,target=2}})
    r.dst=put('tg-mag-station',60.5,.5,12,{tg_mag={receiver=true,address=2}})
    for i=1,57 do
      for _,d in ipairs{4,12} do
        local y=d==4 and -.5 or 1.5
        if i==1 or i==57 then
          local brake=(d==4)==(i==57)
          put('tg-mag-coil',i+1.5,y,d,{tg_mag={brake=brake,speed=brake and 0 or 12}})
        else put('tg-mag-rail',i+1.5,y,d) end
      end
    end
    colony.stock(r.src,'tg-mag-shell',1)
  else
    assert(case.method=='quantum')
    f.technologies['tg-quantum-exchange'].researched=true
    f.technologies['circuit-network'].researched=true
    local function end_at(x)
      local pole=put('medium-electric-pole',x+2.5,-1.5)
      put('electric-energy-interface',x+4,-1)
      local e=put('tg-quantum-exchange-chamber',x+.5,.5,0,{tg_quantum={frequency=427,mass=40,contents=true}})
      local red=defines.wire_connector_id.circuit_red
      assert(e.get_wire_connector(red,true).connect_to(pole.get_wire_connector(red,true)))
      return e
    end
    r.src,r.dst=end_at(0),end_at(40)
  end
end

local function service(r,t,feed)
  local a,b=r.src,r.dst
  if case.method=='postal' then
    local car=r.car
    local x=car.position.x
    if x>=38 then r.direction=-1 elseif x<=2 then r.direction=1 end
    local train=car.train
    if not feed and x>=38 and b.get_item_count(mail)==8 then r.direction=0 end
    train.speed=case.active and (train.front_stock==car and -1 or 1)*r.direction*.087 or 0
    assert(a.get_item_count()+b.get_item_count()+r.rack.get_item_count()==(case.active and 8 or 0))
  elseif case.method=='quantum' then
    if b.get_item_count(iron)>0 then
      assert(a.remove_item{name=copper,count=40}==40 and b.remove_item{name=iron,count=40}==40)
      r.refill=t+36
      return 80
    elseif feed and r.refill==t then
      colony.stock(a,iron,40);colony.stock(b,copper,40)
    end
    return 0
  elseif t%30~=0 then return 0 end
  local item=case.method=='postal' and mail or case.method=='magnetic' and ore or iron
  local n=b.get_item_count(item)
  if n>0 and (feed or case.method~='postal') then
    assert(b.remove_item{name=item,count=n}==n)
    if feed then colony.stock(a,item,n) end
    return n
  end
  return 0
end

if case.suspend then return {setup=setup,service=service} end
script.on_load(function() cold=storage.ready end)

-- Quantum registers its one-tick pulse during the ninth-tick callback and
-- clears it before the companion sees the next on_tick.
if case.drain and case.method=='quantum' then
  script.on_nth_tick(9,function()
    if remote.call('tg-drain','listening','quantum') then
      assert(storage.route.tick<=9000+240)
      storage.route.seen=true
    end
  end)
end

script.on_event(defines.events.on_tick,function(event)
  if not cold then
    if event.tick==2 then
      storage.route={received=0}
      setup(storage.route)
      storage.ready=true;game.server_save('tg');log('TG_SAVED')
    end
    return
  end
  local r=storage.route
  r.tick=(r.tick or 0)+1
  local t=r.tick
  if t==1 then
    check()
    if case.active then
      if case.method=='postal' then colony.stock(r.src,mail,8)
      elseif case.method=='magnetic' then colony.stock(r.src,ore,50)
      elseif case.method=='biters' then colony.stock(r.src,iron,20)
      else r.refill=1 end
    end
  end
  local n=service(r,t,t<=9000)
  if case.drain then
    local listening=remote.call('tg-drain','listening',case.method)
    if listening then r.seen=true end
    if t>=11500 then assert(not listening,case.method..' still active') end
    if t==12000 then
      assert(r.seen,case.method..' never active')
      remote.call('tg-drain','settled',case.method,(r.nest or r.src).unit_number)
      log('TG_DRAINED '..case.method);script.finish_test(true)
    end
  end
  if t>3000 then r.received=r.received+n end
  if t==9000 then
    assert((r.received>0)==case.active,case.method..' '..r.received)
    -- A sleeping worker lives in the nest, not on the surface.
    if r.nest then
      for _,name in ipairs{'tg-biter-saddle','tg-biter-worker'} do
        assert(r.nest.get_item_count(name)+colony.bags(name)==1)
      end
      assert(r.src.get_item_count(iron)+r.dst.get_item_count(iron)+colony.bags(iron)==(case.active and 20 or 0))
    end
    log('TG_BENCH_OK '..case.method..' received='..r.received)
  end
end)
