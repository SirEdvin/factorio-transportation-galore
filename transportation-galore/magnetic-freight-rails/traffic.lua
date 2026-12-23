local path=require('magnetic-freight-rails.path')
local C=require('magnetic-freight-rails.cargo')
local E=require('magnetic-freight-rails.energy')
local T={}
local function unlock(b,n)
  if n and n.lock==b then
    n.lock,b.locks[n.id]=nil,nil
    if n.blocked then storage.mag.wake=true; n.blocked=nil end
  end
end
local function leave(b)
  b.transfer=nil
  if b.berth then b.berth.docked=nil; C.watch(b.berth); b.berth=nil end
  for _,n in pairs(b.locks) do unlock(b,n) end
  b.route,b.tail,b.gate,b.wait,b.park,b.denied=nil,nil,nil,nil,nil,nil
  local g=storage.mag
  g.moving[b.id],g.parked[b.id],g.power[b.id]=nil,nil,nil
  g.wake=true
end
function T.retire(b,why,destroyed)
  leave(b)
  b.k,b.hits=0,nil
  C.salvage(b,why,destroyed)
end
function T.derail(b,why,ignore)
  if not b.hits then
    local support=b.route and b.route[b.i].n
    leave(b)
    b.hits={}
    if support then b.hits['e'..support.id]=true end
    b.mass=b.mass or b.inv.weight
    storage.mag.moving[b.id]=b
  end
  b.accident=why
  b.ignore=ignore
  C.label(b,why)
end
function T.broken(n)
  local b=n.lock
  if not b then return end
  unlock(b,n)
  if b.transfer and (b.transfer.station==n or b.route[b.i].n==n) then
    T.retire(b,'unsupported')
  elseif b.route[b.i].n==n then
    if b.park then T.retire(b,'unsupported') else T.derail(b,'gap',n.entity) end
  end
end
local function park(b,why)
  local g=storage.mag
  if not b.park then C.place(b); g.wake=true end
  b.park=why
  g.moving[b.id],g.parked[b.id]=nil,b
  g.power[b.id]=why=='power' and b or nil
  C.label(b,why)
end
local function brake(step)
  return step.n.role=='coil' and step.n.cfg.brake
end
-- Acquire the entire exit run together with the conflict. Adjacent conflicts form one throat.
local function reserve(b,first)
  local route=b.route
  local gate=first+1
  while route[gate] and (not route[gate].gate or route[gate-1].gate and route[gate].len>0) do
    gate=gate+1
  end
  local last=gate-1
  for j=first,last do
    local step=route[j]
    local n=step.n
    if n.lock and n.lock~=b or n.docked then n.blocked=true; return 'traffic' end
    if not path.support(step) or n.force~=b.force then return 'gap' end
    if n.inv and not path.matches(n,b.address,b.home) then return 'wrong' end
  end
  for j=first,last do
    local n=route[j].n
    n.lock,b.locks[n.id]=b,n
  end
  local start=gate
  while start>first and brake(route[start-1]) do start=start-1 end
  b.gate,b.approach,b.wait,b.denied=gate,start,nil,nil
end
local function ask(b)
  local step=b.route[b.gate]
  if not step then return end
  -- Adjacent switches commit together; edits behind that commitment cannot redirect it.
  for i=b.gate,#b.route do
    local s=b.route[i]
    if not s.gate then break end
    if s.n.role=='branch' and s.n.rev==s.rev then
      local rule=s.n.cfg[b.address]
      if rule==1 then return 'rule' end
      if s.exit~=s.n.ports[rule==3 and 3 or 2] then
        local err=path.redirect(b,i)
        if err then return err end
        break
      end
    end
  end
  return reserve(b,b.gate)
end
local function priority(a,b)
  return a.wait<b.wait or a.wait==b.wait and a.id<b.id
end
local function transfer(b,n,port,launch)
  b.transfer={station=n,rev=n.rev,port=port,launch=launch,start=game.tick,duration=12,lift=launch and 1 or 0}
  -- The paid boost belongs to the guideway, not a collision on the deck.
  b.k=0
  n.lock,b.locks[n.id]=b,n
end
local function start(n,b)
  local cfg=n.cfg
  local home=cfg.receiver and b.origin or nil
  local address=cfg.receiver and b.sender or cfg.target
  local route,err=path.route(n,address,home)
  if err then return err end
  local first=route[1].n
  if first.role~='coil' or first.cfg.brake or first.cfg.speed==0 then return 'first' end
  if not (n.feed.valid and first.feed.valid and n.feed.energy>=E.fee and first.feed.energy>=E.cost(1)) then return 'power' end
  b.address,b.home,b.route=address,home,route
  err=reserve(b,1)
  if err then b.route=nil; return err end
  b.mass=b.inv.weight
  b.k=E.power(first,first.cfg.speed,b.mass,0)
  if b.k==0 then leave(b); b.berth,n.docked=n,b; C.watch(n); return 'power' end
  n.feed.energy=n.feed.energy-E.fee
  if not home then b.origin,b.sender=n.id,cfg.address end
  n.docked,b.berth,b.since=nil,nil,nil
  C.watch(n)
  local p=route[1].entry
  transfer(b,n,p,b.k)
  b.transfer.turn=(p.h-b.h)%8
  b.i,b.dist,b.h=1,0,p.h
  storage.mag.moving[b.id]=b
  storage.mag.wake=true
  C.label(b,nil); C.place(b)
  return 'ready'
end
function T.service(bucket)
  local departures={}
  for _,n in pairs(bucket or {}) do
    if path.live(n) and not n.lock then
      local reason
      if n.cfg.receiver then reason=C.unload(n) else reason=C.load(n) end
      local b=n.docked
      if reason then
        C.status(n,reason)
        if b then b.wait=nil; C.label(b,reason=='full' and reason or nil) end
      else
        b.wait=b.wait or game.tick
        departures[#departures+1]=b
      end
    end
  end
  table.sort(departures,priority)
  for _,b in ipairs(departures) do
    local n=b.berth
    local reason=start(n,b)
    C.status(n,reason)
    if n.docked then C.label(b,reason) end
  end
end
function T.transferred(b)
  local t=b.transfer
  local n=t.station
  if t.launch then
    b.k,b.x,b.y=t.launch,t.port.x,t.port.y
    b.transfer=nil
    unlock(b,n)
    return
  end
  leave(b)
  n.docked,b.berth=b,n
  C.watch(n)
  b.mass,b.x,b.y,b.k=nil,n.x,n.y,0
  C.place(b); C.label(b,nil)
  C.status(n,'ready')
end
local function enter(b)
  local j=b.i+1
  local step=b.route[j]
  local n=step.n
  if not path.support(step) or n.force~=b.force then T.derail(b,'gap',b.route[b.i].n.entity); return end
  if n.lock~=b or b.denied and j>=b.gate then T.derail(b,'collision',b.route[b.i].n.entity); return end
  if n.inv then
    if b.k>E.catch or not path.matches(n,b.address,b.home) or n.docked then
      T.derail(b,'overrun',b.route[b.i].n.entity)
    else
      b.i,b.x,b.y=j,step.entry.x,step.entry.y
      transfer(b,n,step.entry)
    end
    return
  end
  if step.limit and b.k>E.target(b.mass,step.limit) then
    T.derail(b,'overspeed',n.entity); return
  end
  b.tail=b.route[b.i].n
  b.i,b.dist,b.h=j,0,step.entry.h
  b.x,b.y=step.entry.x,step.entry.y
  if n.role=='coil' and not n.cfg.brake then b.k=E.power(n,n.cfg.speed,b.mass,b.k) end
end
local function restart(b)
  local here=b.route[b.i]
  local n=here.n
  if not path.support(here) then T.retire(b,'unsupported'); return end
  if not b.denied and n.cfg.brake and b.park~='power' then return end
  local automatic=b.denied or b.auto
  local target=automatic and 6 or n.cfg.speed
  if not n.feed.valid or n.feed.energy<E.cost(1) then park(b,'power'); return end
  if b.denied then
    local err=ask(b)
    if err then park(b,err); return end
  end
  -- A paid release at the station throat must still fit its passive catch.
  local catch=b.route[b.i+1].n.inv and E.cost(E.catch) or nil
  b.k=E.power(n,target,b.mass,0,catch)
  if b.k==0 then park(b,'power'); return end
  local g=storage.mag
  g.parked[b.id],g.power[b.id],g.moving[b.id]=nil,nil,b
  b.park,b.auto,b.wait=nil,nil,nil
  C.label(b,nil)
  enter(b)
end
function T.wake(power)
  local g=storage.mag
  if not g.wake and not power then return end
  local requests={}
  for _,b in pairs(g.wake and g.parked or g.power) do
    b.wait=b.wait or game.tick
    requests[#requests+1]=b
  end
  g.wake=false
  table.sort(requests,priority)
  for _,b in ipairs(requests) do restart(b) end
end
-- Stage simultaneous approach entries before granting any of them.
function T.request(list)
  local requests={}
  for _,b in ipairs(list) do
    if b.route and not b.transfer and not b.park and b.gate<=#b.route and b.i>=b.approach-1 and not b.denied then
      local step=b.route[b.i]
      if b.i>=b.approach or b.dist>=step.len*60000 then
        b.wait=b.wait or game.tick
        requests[#requests+1]=b
      end
    end
  end
  table.sort(requests,priority)
  for _,b in ipairs(requests) do b.denied=ask(b) end
end
function T.boundary(b)
  local step=b.route[b.i]
  local n=step.n
  if not path.support(step) then T.derail(b,'gap',n.entity); return end
  if b.dist==step.mid*60000 then
    unlock(b,b.tail); b.tail=nil
    b.h=step.exit.h
    b.x,b.y=n.x,n.y
    return
  end
  if brake(step) then
    local count=b.denied and b.gate-b.i-1 or nil
    E.stop(n,b,count)
    if b.k==0 then
      if b.denied then b.auto=true; park(b,b.denied); return end
      if not b.route[b.i+1].n.inv then park(b,'stopped'); return end
    end
  end
  enter(b)
end
return T
