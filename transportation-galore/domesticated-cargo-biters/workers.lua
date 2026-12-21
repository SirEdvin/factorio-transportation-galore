local net=require('domesticated-cargo-biters.network')
local market=require('domesticated-cargo-biters.market')
local cargo=require('domesticated-cargo-biters.custody')
local display=require('domesticated-cargo-biters.display')
local workers={}
local feed='tg-biter-feed'
local function stop_service(w)
  local n=w.service
  if n then
    n.serving,w.service,w.action=nil,nil,nil
    display.service(n,false)
    net.wake(n)
  end
end
local function unpark(w)
  local n=w.at
  w.ready=nil
  n.parked[w.id],n.blocked[w.id]=nil,nil
  if n.group then n.group.parked[w.id]=nil end
  if w.alert then net.alert(w) end
end
local function park(w,why)
  local n=w.at
  n.parked[w.id]=w
  if n.group then n.group.parked[w.id]=w end
  if why=='full' then n.blocked[w.id]=w end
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
  if dead then assert(cache.inv.insert{name='tg-biter-broken',count=1}==1)
  else cargo.worker(cache.inv,u.valid and u.health or w.hp,w.energy) end
  if w.bag then assert(cargo.empty(w.bag,cache.inv)); w.bag.destroy() end
  w.home.population=w.home.population-1
  forget(w)
  cargo.expose(cache,buffer)
end
local function rest(home,hp,energy)
  -- Leave the best-fed worker on top; dispatch need not scan sleeping animals.
  local list=home.sleepers
  local i=#list+1
  while i>1 and list[i-1].energy>energy do i=i-1 end
  table.insert(list,i,{hp=hp,energy=energy})
end
local function sleep(w)
  rest(w.home,w.entity.health,w.energy)
  forget(w)
end
local function send(w,to,edge)
  local u,c=w.entity,storage.colony
  if u.force.is_pathfinder_busy() then net.schedule(w,60); return end
  local ratio=w.bag and market.ratio(w.bag.weight,cargo.capacity(u.force)) or 0
  local rate=40+ratio*20
  local distance=net.distance(edge and w.at.point or u.position,to.point)
  local slow=w.energy<rate*distance
  if slow and not w.bag and not w.eat and w.job then
    market.release(w); net.schedule(w,6); return
  end
  if edge and edge.trial then edge.trial=w; net.invalidate(edge) end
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
  if not w or event.was_distracted or not w.entity.valid or event.tick<=w.leg.tick then return end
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
  if w.job and w.bag then
    local left=w.bag.get_item_count(w.job.f)
    if left<w.job.amount then market.release(w,left) end
  end
  if w.timer then net.schedule(w.timer) end
  if not w.bag then return end
  if w.bag.is_empty() then w.bag.destroy(); w.bag=nil; w.source=nil; return end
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
  local job=w.job
  release_spoiled(w)
  if not w.bag or job and not w.job then
    if w.service and w.action=='drop' then stop_service(w) end
    if not w.leg and not w.service then unpark(w); net.schedule(w,1) end
  end
  display.worker(w)
end
local function complete(w)
  local n,action=w.at,w.action
  stop_service(w)
  if not net.docked(w.entity,n) then return end
  n.present=nil -- Notice consumption even if an inserter restores the last observed count.
  if action=='eat' then
    local needed=market.portions(n,w.energy)
    if needed>0 then w.energy=w.energy+3200*n.inv.remove{name=feed,count=needed} end
    w.eat=nil
  elseif action=='pick' then
    market.pick(w)
    if w.bag then w.source=n end
  else
    -- Spoiled products go back to the source, never to the requested stock.
    for i=1,#w.bag do
      local s=w.bag[i]
      if s.valid_for_read and (not w.job or cargo.matches(s,w.job.f)) then n.inv.transfer_from_stack(s) end
    end
    release_spoiled(w)
    if n.role=='unloader' and not w.bag then display.retract(n,w) end
    if w.job or w.bag and w.source==n then park(w,'full'); return true end
  end
  display.worker(w)
end
local function can_return(w)
  return net.live(w.source) and net.route(w.at,w.source)
end
local function advance(w)
  local u,a=w.entity,w.at
  if not u.valid then workers.recover(w,true); return end
  if not net.live(w.home) or not net.live(a) or u.force~=a.force or u.surface~=a.surface then
    workers.recover(w,false); return
  end
  if w.leg then watchdog(w); return end
  unpark(w)
  if w.service and complete(w) then return end
  release_spoiled(w)
  local j=w.job
  if j and (not net.live(j.dst) or not j.loaded and not net.live(j.src)) then
    market.release(w); w.eat=nil; j=nil
  end
  if not net.docked(u,a) then send(w,a); return end
  if not j and not w.bag and not w.eat then market.assign(w) end
  j=w.job
  local target=j and (j.loaded and j.dst or j.src) or w.bag and w.source or w.home
  if w.bag and not j and not can_return(w) then park(w,'stranded'); return end
  if w.eat and (not market.food(w.eat) or not net.route(a,w.eat)) then w.eat=market.nearest(a) end
  if j and not j.loaded and w.energy<=0 and not w.eat then
    market.release(w); park(w,'hungry'); return
  end
  if a.role=='trough' and market.food(a) and w.energy<12800 and a~=target and (j or w.energy<3200) then w.eat=a end
  if w.eat then target=w.eat end
  if a==target then
    if w.eat then begin(w,'eat')
    elseif w.bag then begin(w,'drop')
    elseif w.job then begin(w,'pick')
    else sleep(w) end
    return
  end
  local path=net.route(a,target)
  if not path then
    if j and not j.loaded then market.release(w); w.eat=nil end
    -- Keep a claim while a suspended edge is under repair, not after a real split.
    if j and j.loaded and a.group~=target.group then
      market.release(w); w.eat=nil
      if can_return(w) then net.schedule(w,1); return end
    end
    park(w,'stranded'); return
  end
  local edge=a.edges[path.next.id]
  if not net.open(edge) or not net.live(path.next) then park(w,'stranded'); return end
  send(w,path.next,edge)
end
workers.advance=advance
function workers.changed()
  -- Only topology edits need to invalidate already moving workers.
  for _,w in pairs(storage.colony.workers) do
    if not net.live(w.home) then workers.recover(w,false)
    elseif not net.live(w.at) then
      -- Retreat along a former incident link, never across a newly split colony.
      local goal=w.bag and w.source or w.home
      local exit
      for _,n in ipairs(w.at.exits or {}) do
        if net.route(n,goal) then exit=n; break end
      end
      if not exit then workers.recover(w,false)
      else
        finish_leg(w,'interrupted'); stop_service(w); unpark(w); market.release(w)
        w.at,w.eat=exit,nil
        net.schedule(w,1)
      end
    elseif w.leg and not valid_leg(w) then finish_leg(w,'interrupted'); net.schedule(w,1)
    elseif not w.leg and not w.service then net.wake(w.at) end
  end
end
local function deploy(n)
  local c=storage.colony
  while #n.sleepers>0 do
    local w=n.sleepers[#n.sleepers]
    w.at,w.home=n,n
    if not market.assign(w) then return end
    local spawn={name='tg-cargo-biter',force=n.force,position=n.point}
    local u=n.surface.can_place_entity(spawn) and n.surface.create_entity(spawn)
    if not u then
      market.release(w); w.eat=nil
      n.door=n.door or {entrance=n}
      net.schedule(n.door,90); return
    end
    table.remove(n.sleepers)
    w.entity,w.id,w.position=u,u.unit_number,u.position
    w.reg=script.register_on_object_destroyed(u)
    c.regs[w.reg],c.workers[w.id],n.away[w.id]=w,w,w
    u.health=w.hp
    u.disabled_by_script=true
    display.worker(w)
    advance(w)
  end
end
function workers.dispatch(g)
  local ready=g.parked
  g.parked={}
  for _,w in pairs(ready) do
    if storage.colony.workers[w.id] and w.at.group==g then
      if w.at.blocked[w.id] and not w.ready then g.parked[w.id]=w else advance(w) end
    end
  end
  for _,n in ipairs(g.nest) do
    if net.live(n) and not (n.door and n.door.due) then deploy(n) end
  end
end
function workers.observe(n)
  if n.role~='nest' then market.observe(n); return end
  if n.population>=8 then return end
  local inv=n.inv
  local s=inv.find_item_stack('tg-biter-worker')
  if s then
    local tags=s.tags or {}
    local hp=type(tags.hp)=='number' and math.min(180,math.max(1,tags.hp)) or 180
    local energy=type(tags.energy)=='number' and math.min(16000,math.max(0,tags.energy)) or 0
    s.clear()
    rest(n,hp,energy)
    n.population=n.population+1; net.wake(n); return
  end
  if n.paid or n.population>=n.cfg.target or not market.open(n) then return end
  local saddle=inv.find_item_stack('tg-biter-saddle')
  if not saddle or inv.get_item_count(feed)<2 then return end
  n.paid=game.create_inventory(3)
  assert(cargo.move(n.paid[1],saddle,1)==1)
  local remaining=2
  for i=2,3 do
    if remaining>0 then remaining=remaining-cargo.move(n.paid[i],inv.find_item_stack(feed),remaining) end
  end
  assert(remaining==0)
  n.population=n.population+1
  display.service(n,true); net.schedule(n,180)
end
function workers.hatch(n)
  n.paid.clear(); n.paid.destroy(); n.paid=nil
  rest(n,180,0)
  display.service(n,false); net.wake(n)
end
function workers.evacuate(n,buffer,stock)
  n.exits={}
  for _,peer in ipairs(n.neighbors or {}) do
    local edge=n.edges[peer.id]
    if edge and not edge.fault then table.insert(n.exits,peer) end
  end
  net.schedule(n)
  if n.door then net.schedule(n.door) end
  if n.serving then
    local w=n.serving
    stop_service(w); net.schedule(w,1)
  end
  display.service(n,false)
  if n.away then for _,w in pairs(n.away) do workers.recover(w,false,buffer) end end
  if not (n.paid or n.sleepers and #n.sleepers>0 or stock and not stock.is_empty()) then return end
  local cache=cargo.cache(n.surface,{n.x,n.y},n.force)
  if n.paid then assert(cargo.empty(n.paid,cache.inv)); n.paid.destroy(); n.paid=nil end
  if n.sleepers then
    for _,w in ipairs(n.sleepers) do cargo.worker(cache.inv,w.hp,w.energy) end
    n.sleepers,n.population={},0
  end
  if stock then assert(cargo.empty(stock,cache.inv)) end
  cargo.expose(cache,buffer)
end
return workers
