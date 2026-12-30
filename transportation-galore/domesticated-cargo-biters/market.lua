local net=require('domesticated-cargo-biters.network')
local cargo=require('domesticated-cargo-biters.custody')
local housing=require('domesticated-cargo-biters.housing')
local market={pellet=32000}
market.full=4*market.pellet
local function key(f) return f.name..'/'..f.quality end
function market.ratio(mass,cap)
  if mass<=cap then return mass/cap end
  return 2- cap/mass
end
function market.food(n)
  return net.live(n) and housing.food(n)>0
end
function market.portions(n,energy)
  return math.min(math.max(0,math.ceil((market.full-energy)/market.pellet)),housing.food(n))
end
-- Project service along the cached route. An empty delivery target is never a fuel source.
local function budget(a,b,energy,rate,meals)
  while a~=b do
    local path=net.route(a,b)
    if not path then return end
    if meals and a.role=='nest' then
      local used=meals[a] or 0
      local count=math.min(market.portions(a,energy),housing.food(a)-used)
      meals[a]=used+count
      energy=energy+market.pellet*count
    end
    energy=energy-rate*net.distance(a.point,path.next.point)
    if energy<0 then return end
    a=path.next
  end
  return energy
end
-- Read Factorio's compiled totals, including local and shared sections,
-- multipliers and the additive circuit section. Never publish editor drafts.
local function requests(n)
  -- Silent removal can invalidate the point before on_object_destroyed runs.
  return n.logistic and n.logistic.valid and n.logistic.filters or {}
end
local function wanted(f)
  return f.name and (not f.type or f.type=='item') and f.count>0 and f.quality and f.comparator=='='
end
local function target(n,k)
  for _,f in ipairs(requests(n)) do if wanted(f) and key(f)==k then return f.count end end
  return 0
end
local function available(src,f)
  local amount,unsafe=0,false
  for i=1,#src.inv do
    local s=src.inv[i]
    if cargo.matches(s,f) then
      if cargo.safe(s) then amount=amount+s.count else unsafe=true end
    end
  end
  if unsafe and not src.alert then net.alert(src,'unsafe') end
  local k=key(f)
  return amount-(src.promised[k] or 0)
end
local function demand(dst,f,own,total)
  if not net.live(dst) then return 0 end
  local k=key(f)
  if dst.rejected[k] then return 0 end
  return (total or target(dst,k))-dst.inv.get_item_count(f)-(dst.incoming[k] or 0)+(own or 0)
end
local function adjust(n,field,k,delta,quiet)
  local value=(n[field][k] or 0)+delta
  assert(value>=0)
  n[field][k]=value>0 and value or nil
  if not quiet then net.wake(n) end
end
local function settle(j,left,quiet)
  if not j.loaded then adjust(j.src,'promised',j.key,-j.amount,quiet) end
  adjust(j.dst,'incoming',j.key,left-j.amount,quiet)
  j.amount,j.loaded=left,true
end
function market.release(w)
  if w.round then
    for _,j in ipairs(w.round.jobs) do if j.amount>0 then settle(j,0) end end
  end
  w.round,w.eat=nil,nil
end
function market.reconcile(w)
  for _,j in ipairs(w.round.jobs) do
    if j.slots then
      local held=cargo.held(w,j)
      if held<j.amount then settle(j,held) end
    end
  end
end
local function stop(r,n,action)
  local last=r[#r]
  if last and last.node==n and last.action==action then return last end
  local s={node=n,action=action,jobs={}}
  r[#r+1]=s
  return s
end
local function add(r,pick,drop,f,count)
  local j={src=pick.node,dst=drop.node,amount=count,f=f,key=key(f)}
  table.insert(r.jobs,j);table.insert(pick.jobs,j);table.insert(drop.jobs,j)
end
local function returns(r)
  for i=1,#r do
    local s=r[i]
    if s.action=='pick' then
      local back=stop(r,s.node,'return')
      for _,j in ipairs(s.jobs) do table.insert(back.jobs,j) end
    end
  end
end
local function needed(s)
  for _,j in ipairs(s.jobs) do
    if s.action=='return' then
      if j.slots and #j.slots>0 then return true end
    elseif j.amount>0 then return true end
  end
end
function market.next(w)
  local r=w.round
  if not r then return end
  while r[r.cursor] do
    local s=r[r.cursor]
    if needed(s) and net.route(w.at,s.node) then return s end
    for _,j in ipairs(s.jobs) do if j.amount>0 then settle(j,0) end end
    r.cursor=r.cursor+1
  end
  if not w.bag then market.release(w) end
end
-- Pending drops still expect to empty their slots. Settled jobs can hold rejected or spoiled cargo.
local function returning(w,s)
  local weight
  for _,j in ipairs(s.jobs) do
    if j.slots and (j.amount==0 or not net.live(j.dst)) then
      for _,slot in ipairs(j.slots) do
        local stack=w.bag[slot]
        if stack.valid_for_read then weight=(weight or 0)+stack.count*stack.prototype.weight end
      end
    end
  end
  return weight
end
-- Project remaining legs with the mass after each planned transfer, including the walk home.
local function funded(w,r,first,dry)
  local a,energy,mass=w.at,w.energy,w.bag and w.bag.weight or 0
  local cap=cargo.capacity(w.home.force)
  if first then
    energy=math.max(0,energy-net.route(a,first).distance*(40+market.ratio(mass,cap)*20))
    a=first
  end
  local meals=not dry and {}
  for i=r.cursor,#r do
    local s=r[i]
    local back=s.action=='return' and returning(w,s)
    if (back or s.action~='return' and needed(s)) and net.live(s.node) then
      energy=budget(a,s.node,energy,40+market.ratio(mass,cap)*20,meals)
      if not energy then return false end
      a=s.node
      if back then mass=math.max(0,mass-back)
      else
        for _,j in ipairs(s.jobs) do
          local weight=j.amount*prototypes.item[j.f.name].weight
          mass=math.max(0,mass+(s.action=='pick' and weight or -weight))
        end
      end
    end
  end
  return budget(a,w.home,energy,40,meals)~=nil
end
-- A closer nest with one pellet must not mask a usable meal farther away.
function market.refuel(w,r)
  local best,d
  for _,n in ipairs(w.at.group.nest) do
    local path=market.food(n) and net.route(w.at,n)
    if path and (not d or path.distance<d) and funded(w,r,n) then best,d=n,path.distance end
  end
  return best
end
function market.hungry(w)
  return w.energy<market.pellet or w.round and not funded(w,w.round,nil,true)
end
function market.service(w)
  local r,n=w.round,w.at
  local s=r[r.cursor]
  assert(s.node==n)
  local moved=0
  local paid=s.action~='pick' or w.energy>0 and net.route(n,w.home) and funded(w,r)
  for _,j in ipairs(s.jobs) do
    if s.action=='pick' then
      local got=0
      if paid and net.route(n,j.dst) then
        local amount=math.min(j.amount,demand(j.dst,j.f,j.amount),available(n,j.f)+j.amount)
        if amount>0 then got=cargo.pick(w,j,amount) end
        if got>0 then n.stock[j.key]=nil end
      end
      settle(j,got)
    elseif s.action=='drop' and j.amount>0 then
      local room=math.min(j.amount,math.max(0,target(n,j.key)-n.inv.get_item_count(j.f)))
      local got=room>0 and cargo.give(w,j,n.inv,room) or 0
      if got<room then n.rejected[j.key]=j.f end
      moved=moved+got
      settle(j,0)
    elseif s.action=='return' and j.slots then
      cargo.give(w,j,n.inv)
      if j.key then n.stock[j.key]=nil end
    end
  end
  r.cursor=r.cursor+1
  return moved
end
local function allocate(r,pick,drop,f,need)
  local src,dst=pick.node,drop.node
  if need<=0 or r.count==0 or #r.jobs>=12 or src==dst or not net.route(src,dst) then return end
  local k=key(f)
  local stock=available(src,f)
  if stock<=0 then return end
  local weight=math.max(1,prototypes.item[f.name].weight)
  local fit=math.floor(r.mass/weight)
  if #r.jobs==0 then fit=math.max(1,fit) end
  local limit=math.min(fit,r.count,need)
  if limit<=0 then return end
  local amount=math.min(stock,limit)
  add(r,pick,drop,f,amount)
  r.mass,r.count=r.mass-weight*amount,r.count-amount
  adjust(src,'promised',k,amount,true)
  adjust(dst,'incoming',k,amount,true)
end
local function round(w)
  local mass,count=cargo.capacity(w.home.force)
  return {cursor=1,jobs={},mass=mass,count=count}
end
local function accept(w,r)
  if #r.jobs==0 then return false end
  local eat
  if w.energy<=0 or not funded(w,r) then
    if w.energy<market.full then eat=market.refuel(w,r) end
    if not eat then
      w.unfunded=true
      for _,j in ipairs(r.jobs) do settle(j,0,true) end
      return false
    end
  end
  returns(r)
  w.round,w.eat=r,eat
  return true
end
local function rotate(list,last)
  for i,n in ipairs(list) do if n.id==last then return i end end
  return 0
end
-- Rotate the first booking, then fill the same saddle from that supplier.
local function book(w,src,orders,first,mixed)
  local r=round(w)
  local pick=stop(r,src,'pick')
  for offset=0,(mixed and #orders-1 or 0) do
    local o=orders[(first+offset-1)%#orders+1]
    local dst,f=o.node,o.item
    local prev=r[#r].node
    if net.route(prev,dst) and net.route(dst,w.home) then
      local drop=stop(r,dst,'drop')
      allocate(r,pick,drop,f,demand(dst,f,nil,o.total))
      if #drop.jobs==0 then r[#r]=nil end
    end
    if #r.jobs==0 then return false end
    if r.count==0 or r.mass<=0 or #r.jobs==12 then break end
  end
  return accept(w,r),#r.jobs>1
end
function market.assign(w)
  local g=w.at.group
  if not g or #g.provider==0 or #g.requester==0 or not net.route(w.at,w.home) then return false end
  local orders={}
  for _,n in ipairs(g.requester) do
    for _,f in ipairs(requests(n)) do
      if wanted(f) then
        orders[#orders+1]={id=n.id..':'..key(f),node=n,total=f.count,item={name=f.name,quality=f.quality}}
      end
    end
  end
  local ri,si=rotate(orders,g.request),rotate(g.provider,g.supplier)
  for i=1,#orders do
    local index=(ri+i-1)%#orders+1
    local o=orders[index]
    if demand(o.node,o.item,nil,o.total)>0 then
      for j=1,#g.provider do
        local src=g.provider[(si+j-1)%#g.provider+1]
        if net.route(w.at,src) and net.route(src,w.home) then
          local ok,mixed=book(w,src,orders,index,true)
          if ok or mixed and book(w,src,orders,index,false) then
            g.request,g.supplier=o.id,src.id
            return true
          end
        end
      end
    end
  end
end
-- Silent inserter transfers and bar changes wake only the local colony.
function market.observe(n)
  local now,changed={},false
  if n.role=='requester' then
    local disabled=net.disabled(n)
    if disabled~=n.disabled then n.disabled=disabled;net.station_status(n);changed=true end
    for _,f in ipairs(requests(n)) do
      if wanted(f) then
        local k='request:'..key(f)
        now[k]=f.count
        if n.stock[k]~=f.count then changed=true end
      end
    end
  end
  for _,f in pairs(n.inv.get_contents()) do
    local k=key(f)
    now[k]=f.count
    if n.stock[k]~=f.count then changed=true end
  end
  for k in pairs(n.stock) do if not now[k] then changed=true end end
  for k,f in pairs(n.rejected) do
    if not now['request:'..k] or n.inv.can_insert{name=f.name,quality=f.quality,count=1} then
      n.rejected[k]=nil;changed=true
    end
  end
  if changed then
    n.stock=now
    if n.alert then net.alert(n) end
    net.wake(n)
  end
end
return market
