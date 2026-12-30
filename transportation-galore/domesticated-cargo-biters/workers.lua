local net=require('domesticated-cargo-biters.network')
local market=require('domesticated-cargo-biters.market')
local cargo=require('domesticated-cargo-biters.custody')
local display=require('domesticated-cargo-biters.display')
local workers={}
local housing=require('domesticated-cargo-biters.housing')
local selector=require('circuit-selector')
local function stop_service(w)
  local n=w.service
  if n then
    n.serving,w.service,w.action=nil,nil,nil
    display.service(n,n.phase=='incubating')
    net.wake(n)
  end
end
local function unpark(w)
  local n=w.at
  n.parked[w.id]=nil
  if n.group then n.group.parked[w.id]=nil end
  if w.alert then net.alert(w) end
end
local function park(w,why)
  local n=w.at
  n.parked[w.id]=w
  if n.group then n.group.parked[w.id]=w end
  if why then net.alert(w,why) end
  display.worker(w)
end
local function finish_leg(w,result)
  local leg,c=w.leg,storage.colony
  if not leg then return end
  w.leg,c.moving[w.id]=nil,nil
  net.schedule(w)
  local u=w.entity
  if u.valid then
    u.disabled_by_script=true
    w.position=u.position
  end
  local travelled=leg.length
  if result~='success' then travelled=math.min(travelled,net.distance(leg.start,w.position)) end
  w.energy=math.max(0,w.energy-travelled*leg.rate)
  net.crossed(leg.edge,w,result)
  if result=='success' then w.at=leg.to end
end
local function forget(w)
  local c=storage.colony
  stop_service(w); unpark(w); net.schedule(w)
  if w.timer then net.schedule(w.timer) end
  c.workers[w.id],c.regs[w.reg],w.home.away[w.id]=nil,nil,nil
  if w.entity.valid then w.entity.destroy() end
  net.wake(w.home)
end
function workers.recover(w,dead,buffer)
  if not storage.colony.workers[w.id] then return end
  local u=w.entity
  if dead and w.leg then net.loss(w.leg.edge) end
  finish_leg(w,'interrupted')
  market.release(w)
  local surface=w.home.surface
  if u.valid and u.surface==surface then w.position=u.position end
  local cache=cargo.cache(surface,w.position,w.home.force)
  if dead then
    assert(cache.inv.insert{name='tg-biter-broken',quality=w.gear[2].quality.name,count=1}==1)
    w.gear.clear()
  else
    local tags=w.gear[1].tags or {}
    tags.hp,tags.energy=u.valid and u.health or w.hp,w.energy
    w.gear[1].tags=tags
    assert(cargo.empty(w.gear,cache.inv))
  end
  w.gear.destroy()
  if w.bag then assert(cargo.empty(w.bag,cache.inv)); w.bag.destroy() end
  forget(w)
  cargo.expose(cache,buffer)
end
-- Keep the original home responsible until a physical handoff succeeds.
local function alternate(w)
  local a=w.at
  local best,distance
  for _,n in ipairs(a.group.nest) do
    if n~=a then
      local path=net.route(a,n)
      if path and (not distance or path.distance<distance) and housing.fits(n,w.gear) then
        best,distance=n,path.distance
      end
    end
  end
  return best
end
local function rest(w)
  local a=w.at
  local tags=w.gear[1].tags or {}
  tags.hp,tags.energy=w.entity.health,w.energy
  w.gear[1].tags=tags
  if housing.dock(a,w.gear) then
    forget(w)
    workers.observe(a)
    return
  end
  w.return_to=alternate(w)
  if not w.return_to then
    w.return_to=a
    park(w,'nest-full')
    return
  end
  return w.return_to
end
local function send(w,to,edge)
  local u,c=w.entity,storage.colony
  if u.force.is_pathfinder_busy() then net.schedule(w,60); return end
  local ratio=w.bag and market.ratio(w.bag.weight,cargo.capacity(u.force)) or 0
  local rate=40+ratio*20
  local distance=net.distance(edge and w.at.point or u.position,to.point)
  local slow=w.energy<rate*distance
  if slow and not w.bag and not w.eat and w.round then
    market.release(w); net.schedule(w,6); return
  end
  if edge and edge.trial then edge.trial=w; net.wake(edge.a) end
  local speed=slow and .0125 or .05/(1+ratio*.5)
  u.speed=speed
  w.leg={to=to,edge=edge,start=u.position,length=distance,rate=rate,tick=game.tick,last=u.position}
  c.moving[w.id]=w
  u.disabled_by_script=false
  u.commandable.set_command{type=defines.command.go_to_location,destination=to.point,radius=.18,
    distraction=defines.distraction.none,pathfind_flags={cache=not edge or edge.failures==0,
      allow_paths_through_own_entities=false,allow_destroy_friendly_entities=false}}
  net.schedule(w,600+distance*2/speed)
  display.worker(w)
end
local function near_queue(w)
  local u=w.entity
  -- Two stranded animals beside a wall are not evidence of a moving queue.
  if net.distance(u.position,w.leg.to.point)<2 and w.leg.to.serving then return true end
  for _,other in pairs(u.surface.find_entities_filtered{name='tg-cargo-biter',position=u.position,radius=1.5}) do
    local peer=storage.colony.moving[other.unit_number]
    if peer and peer~=w and net.distance(other.position,peer.leg.last)>.25 then return true end
  end
end
local function valid_leg(w)
  local leg=w.leg
  return net.live(leg.to) and net.live(w.at) and (not leg.edge or
    w.at.edges[leg.to.id]==leg.edge and (not leg.edge.fault or leg.edge.trial==w))
end
function workers.arrived(event)
  local w=storage.colony.moving[event.unit_number]
  if not w or event.was_distracted or not w.entity.valid then return end
  -- A sealed path can fail on the issue tick, before the unit starts wandering.
  if event.tick<w.leg.tick or event.tick==w.leg.tick and event.result~=defines.behavior_result.fail then return end
  local u=w.entity
  if u.commandable.has_command then return end
  local result='interrupted'
  if valid_leg(w) then
    if event.result==defines.behavior_result.success and net.docked(u,w.leg.to) then result='success'
    elseif (event.result==defines.behavior_result.fail or event.result==defines.behavior_result.success)
        and not u.force.is_pathfinder_busy() and not near_queue(w) then
      result='fail'
    end
  end
  local edge=w.leg.edge
  finish_leg(w,result)
  display.worker(w)
  if not edge and result=='fail' then park(w,'stranded')
  else net.schedule(w,result=='success' and 1 or 90) end
end
local function watchdog(w)
  local u,leg=w.entity,w.leg
  if valid_leg(w) and (net.distance(u.position,leg.last)>.25 or near_queue(w) or u.force.is_pathfinder_busy()) then
    leg.last=u.position; net.schedule(w,600); return
  end
  -- A timeout isn't a path failure. Keep the worker collectable rather than guessing arrival.
  finish_leg(w,'interrupted'); park(w,'stranded')
end
local function begin(w,action)
  local n=w.at
  if n.serving then park(w); return end
  w.service,w.action,n.serving=n,action,w
  display.service(n,true)
  net.schedule(w,action=='eat' and 90 or 60)
end
local function release_spoiled(w)
  if w.bag then market.reconcile(w) end
  if w.timer then net.schedule(w.timer) end
  if not w.bag then return end
  if w.bag.is_empty() then w.bag.destroy(); w.bag=nil; return end
  local due
  for i=1,#w.bag do
    local s=w.bag[i]
    if s.valid_for_read and s.spoil_tick>0 and (not due or s.spoil_tick<due) then due=s.spoil_tick end
  end
  if due then
    w.timer=w.timer or {expiry=w}
    net.schedule(w.timer,due+1-game.tick)
  end
end
function workers.expired(w)
  release_spoiled(w)
  if not w.leg and not w.service then unpark(w); net.schedule(w,1) end
  display.worker(w)
end
local function complete(w)
  local n,action=w.at,w.action
  stop_service(w)
  if not net.docked(w.entity,n) then return end
  if action=='eat' then
    local needed=market.portions(n,w.energy)
    if needed>0 then w.energy=w.energy+market.pellet*housing.meal(n,needed) end
    w.eat=nil
    if n.role=='nest' then workers.observe(n) end
  else
    local moved=market.service(w)
    if moved>0 then display.retract(n,w) end
  end
  display.worker(w)
end
local function advance(w)
  local u,a=w.entity,w.at
  if not u.valid then workers.recover(w,true); return end
  if not net.live(w.home) or not net.live(a) or u.force~=a.force or u.surface~=a.surface then
    workers.recover(w,false); return
  end
  if w.leg then watchdog(w); return end
  unpark(w)
  if w.service then
    if w.bag then market.reconcile(w) end
    complete(w)
  end
  release_spoiled(w)
  if not net.docked(u,a) then send(w,a); return end
  local s=market.next(w)
  if not s and w.bag then park(w,'stranded');return end
  if not s and not w.return_to and market.assign(w) then s=market.next(w) end
  local target=s and s.node or w.return_to or w.home
  if w.eat and (not market.food(w.eat) or not net.route(a,w.eat)) then w.eat=w.round and market.refuel(w,w.round) end
  -- A refused delivery costs a loaded trip back, not the empty one we budgeted.
  if s and s.action=='return' and a~=target and not w.eat and w.energy<market.full and market.hungry(w) then
    w.eat=market.refuel(w,w.round)
  end
  if s and not w.bag and w.energy<=0 and not w.eat and s.action~='eat' then
    market.release(w); s,target=nil,w.home
  end
  if a.role=='nest' and market.food(a) and w.energy<market.full and a~=target and market.hungry(w) then w.eat=a end
  if w.eat then target=w.eat end
  if a==target then
    if w.eat then begin(w,'eat');return end
    if s then begin(w,s.action);return end
    target=rest(w)
    if not target then return end
  end
  local path=net.route(a,target)
  if not path and (w.return_to or not s and not w.bag) then
    if a.role=='nest' then
      w.return_to=a
      target=rest(w)
      if not target then return end
    else
      w.return_to=alternate(w)
      target=w.return_to or w.home
    end
    path=net.route(a,target)
  end
  if not path then park(w,'stranded'); return end
  local edge=net.approach(a,path.next)
  if not net.open(edge) or not net.live(path.next) then park(w,'stranded'); return end
  send(w,path.next,edge)
end
workers.advance=advance
function workers.changed()
  -- Only topology edits need to invalidate already moving workers.
  for _,w in pairs(storage.colony.workers) do
    if not net.live(w.home) then workers.recover(w,false)
    elseif not net.live(w.at) then
      -- Losing the last physical stop must not invent a new one.
      workers.recover(w,false)
    elseif w.leg and not valid_leg(w) then finish_leg(w,'interrupted'); net.schedule(w,1)
    elseif not w.leg and not w.service then net.wake(w.at) end
  end
end
local function deploy(n)
  local c=storage.colony
  if #n.group.provider==0 or #n.group.requester==0 then return end
  -- Inserters can fill the reserve between polls, just before a departure.
  n.wait_energy=nil
  workers.observe(n)
  while n.inside>0 and n.saddles>0 do
    local resident,saddle,energy=housing.ready(n)
    if not resident then return end
    local hp=(resident.tags or {}).hp
    local w={at=n,home=n,energy=math.min(market.full+market.pellet,energy),
      hp=type(hp)=='number' and math.min(180,math.max(1,hp)) or 180}
    if not market.assign(w) then
      if w.unfunded then n.wait_energy=energy end
      return
    end
    local spawn={name='tg-cargo-biter',force=n.force,position=n.point}
    local u=n.surface.can_place_entity(spawn) and n.surface.create_entity(spawn)
    if not u then
      market.release(w); w.eat=nil
      n.door=n.door or {entrance=n}
      net.schedule(n.door,90); return
    end
    -- A failed spawn never touches either public stack.
    w.gear=game.create_inventory(2)
    assert(cargo.move(w.gear[1],resident,1)==1 and cargo.move(w.gear[2],saddle,1)==1)
    w.entity,w.id,w.position=u,u.unit_number,u.position
    w.reg=script.register_on_object_destroyed(u)
    c.regs[w.reg],c.workers[w.id],n.away[w.id]=w,w,w
    u.health=w.hp
    u.disabled_by_script=true
    display.worker(w)
    advance(w)
    workers.observe(n)
    if not u.valid then return end
  end
end
function workers.dispatch(g)
  local ready=g.parked
  g.parked={}
  for _,w in pairs(ready) do
    if storage.colony.workers[w.id] and w.at.group==g then
      advance(w)
    end
  end
  for _,n in ipairs(g.nest) do
    if net.live(n) and not (n.door and n.door.due) then deploy(n) end
  end
end
local function permitted(n)
  local gate=n.cfg.breed
  if not gate.enabled or not net.connected(n) then return true end
  return selector.compare[gate.op](selector.read(n,gate.signal),gate.right and selector.read(n,gate.right) or gate.limit)
end
local function state(n,key)
  if n.phase==key then return end
  n.phase=key
  local diode=defines.entity_status_diode
  n.entity.custom_status={label={'tg-biter.'..key},diode=key=='paused' and diode.red or (key=='food-low' or key=='no-space') and diode.yellow or diode.green}
  display.service(n,key=='incubating' or n.serving~=nil)
end
function workers.observe(n)
  if n.role~='nest' then market.observe(n); return end
  local inside,saddles,food=housing.count(n)
  if inside~=n.inside or saddles~=n.saddles or food~=n.food then
    n.inside,n.saddles,n.food=inside,saddles,food
    n.wait_energy=nil
    net.wake(n)
  elseif n.wait_energy then
    -- Only a rejected, underfunded booking needs to watch for same-count swaps.
    local _,_,energy=housing.ready(n)
    if energy~=n.wait_energy then n.wait_energy=nil;net.wake(n) end
  end
  if inside>=50 then n.breeding=false
  elseif inside<20 then n.breeding=true end
  if n.paid and (inside>=50 or n.refunding) then
    net.schedule(n)
    if not cargo.empty(n.paid,n.inv) then
      n.refunding=true
      state(n,'no-space');return
    end
    n.paid.destroy()
    n.paid,n.remaining,n.refunding=nil,nil,nil
  end
  if not n.breeding then state(n,'dormant'); return end
  if not permitted(n) then
    if n.paid then net.schedule(n) end
    state(n,'paused');return
  end
  if not n.paid then
    -- Give a newly dispatched worker its first meal before prepaying another birth.
    if n.serving or n.born==game.tick then
      state(n,n.serving and 'feeding' or 'ready');return
    end
    if food<2 then state(n,'food-low');return end
    if not n.inv.can_insert{name='tg-biter-worker',count=1} then state(n,'no-space');return end
    n.paid,n.remaining=housing.reserve(n),180
  elseif n.due then return
  elseif n.phase=='incubating' then
    -- Only a scheduled slice advances paid work, not a simultaneous inventory refresh.
    n.remaining=n.remaining-6
  end
  if n.remaining==0 then
    if not n.inv.can_insert{name='tg-biter-worker',count=1} then state(n,'no-space');return end
    cargo.worker(n.inv,180,0)
    n.paid.destroy()
    n.paid,n.remaining,n.born=nil,nil,game.tick
    workers.observe(n)
    return
  end
  state(n,'incubating')
  net.schedule(n,6)
end
local function evacuate(n,inv,buffer)
  if buffer and buffer.valid then cargo.empty(inv,buffer) end
  while not inv.is_empty() do
    local cache=cargo.cache(n.surface,{n.x,n.y},n.force)
    cargo.empty(inv,cache.inv)
    assert(not cache.inv.is_empty())
    cargo.expose(cache)
  end
end
-- Drain storage from preview saves once; it is never a return destination.
function workers.retire_rooms(n,buffer)
  if not n.rooms then return end
  for _,room in ipairs(n.rooms) do
    if room.valid then evacuate(n,room,buffer);room.entity_owner.destroy() end
  end
  n.rooms=nil
end
function workers.evacuate(n,buffer,stock)
  net.schedule(n)
  if n.door then net.schedule(n.door) end
  if n.serving then
    local w=n.serving
    stop_service(w); net.schedule(w,1)
  end
  display.service(n,false)
  if n.away then for _,w in pairs(n.away) do workers.recover(w,false,buffer) end end
  if n.paid then evacuate(n,n.paid,buffer); n.paid.destroy(); n.paid,n.remaining=nil,nil end
  workers.retire_rooms(n,buffer)
  n.phase,n.refunding=nil,nil
  if stock then evacuate(n,stock,buffer) end
end
return workers
