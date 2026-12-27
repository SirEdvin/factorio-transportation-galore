local net=require('domesticated-cargo-biters.network')
local cargo=require('domesticated-cargo-biters.custody')
local plans=require('domesticated-cargo-biters.plans')
local market={pellet=32000}
market.full=4*market.pellet
local feed='tg-biter-feed'
local function positive(n,letter)
  local wire=defines.wire_connector_id
  return n.entity.get_signal({type='virtual',name='signal-'..letter},wire.circuit_red,wire.circuit_green)>0
end
function market.open(n)
  return net.live(n) and not n.cfg.disabled and (not n.cfg.gate or not net.connected(n) or positive(n,'G'))
end
local function urgent(n) return n.cfg.emergency and net.connected(n) and positive(n,'E') end
local function key(f) return f.name..'/'..f.quality end
function market.ratio(mass,cap)
  if mass<=cap then return mass/cap end
  return 2- cap/mass
end
function market.food(n)
  return net.live(n) and n.inv.get_item_count(feed)>0
end
function market.nearest(a)
  local best,d
  for _,n in ipairs(a.group.trough) do
    if market.food(n) then
      local path=net.route(a,n)
      if path and (not d or path.distance<d) then best,d=n,path.distance end
    end
  end
  return best,d
end
function market.portions(n,energy)
  return math.min(math.max(0,math.ceil((market.full-energy)/market.pellet)),n.inv.get_item_count(feed))
end
-- Project service along the cached route. An empty delivery target is never a fuel source.
local function budget(a,b,energy,rate,meals)
  while a~=b do
    local path=net.route(a,b)
    if not path then return end
    if meals and a.role=='trough' then
      local used=meals[a] or 0
      local count=math.min(market.portions(a,energy),a.inv.get_item_count(feed)-used)
      meals[a]=used+count
      energy=energy+market.pellet*count
    end
    energy=energy-rate*net.distance(a.point,path.next.point)
    if energy<0 then return end
    a=path.next
  end
  return energy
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
  return amount-(src.promised[key(f)] or 0)
end
local function demand(dst,f,own)
  if not market.open(dst) or not dst.cfg.item or key(dst.cfg.item)~=key(f) or dst.rejected==key(f) then return 0 end
  local present=dst.inv.get_item_count(f)
  if dst.role=='trough' and not dst.refill and present>=4 then return 0 end
  return dst.cfg.target-present-(dst.incoming[key(f)] or 0)+(own or 0)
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
function market.migrate(w)
  local j=w.job
  if not j and not w.bag then return end
  local r={jobs={},cursor=1}
  local src=j and j.src or w.source
  if j then
    r.jobs[1]=j
    if not j.loaded then stop(r,src,'pick').jobs={j} end
    stop(r,j.dst,'drop').jobs={j}
  else
    j={src=src,amount=0,f={},loaded=true};r.jobs[1]=j
  end
  if w.bag then
    j.slots={}
    for i=1,#w.bag do if w.bag[i].valid_for_read then table.insert(j.slots,i) end end
  end
  stop(r,src,'return').jobs={j}
  w.round,w.job,w.source=r,nil,nil
  w.at.blocked[w.id]=nil
  if w.action=='drop' then w.action=r[1].action end
end
local function needed(s)
  if s.action=='eat' then return market.food(s.node) end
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
  if first then
    energy=math.max(0,energy-net.route(a,first).distance*40)
    a=first
  end
  local cap=cargo.capacity(w.home.force)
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
function market.hungry(w)
  return w.energy<market.pellet or w.round and not funded(w,w.round,nil,true)
end
function market.service(w)
  local r,n=w.round,w.at
  local s=r[r.cursor]
  assert(s.node==n)
  local moved=0
  local paid=s.action~='pick' or w.energy>0 and market.open(n) and funded(w,r)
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
      local room=math.min(j.amount,math.max(0,n.cfg.target-n.inv.get_item_count(j.f)))
      local got=n.cfg.item and key(n.cfg.item)==j.key and cargo.give(w,j,n.inv,room) or 0
      if got<room and n.cfg.item and key(n.cfg.item)==j.key then n.rejected=j.key end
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
local function allocate(r,pick,drop,f,need,quota)
  local src,dst=pick.node,drop.node
  if need<=0 or r.count==0 or #r.jobs>=12 or not market.open(src) or not net.route(src,dst) then return end
  local k=key(f)
  local stock=available(src,f)
  if stock<=0 then src.since[k]=nil; return end
  local weight=math.max(1,prototypes.item[f.name].weight)
  local fit=math.floor(r.mass/weight)
  if #r.jobs==0 then fit=math.max(1,fit) end
  local limit=math.min(fit,r.count,quota or need,need)
  if limit<=0 then return end
  local amount=math.min(stock,limit)
  src.since[k]=src.since[k] or game.tick
  local delay=src.cfg.wait*60+src.since[k]-game.tick
  if amount<limit and delay>0 and not urgent(src) then
    if not src.due or game.tick+delay<src.due then net.schedule(src,delay) end
    return
  end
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
    eat=market.nearest(w.at)
    if not eat or w.energy>=market.full or not funded(w,r,eat) then
      for _,j in ipairs(r.jobs) do settle(j,0,true) end
      return false
    end
  end
  for _,j in ipairs(r.jobs) do j.src.since[j.key]=nil end
  returns(r)
  w.round,w.eat=r,eat
  return true
end
local function ordered(w,rows)
  if not plans.valid(w.home,rows) then return false end
  local r,picks=round(w),{}
  for _,row in ipairs(rows) do
    local n=storage.colony.nodes[row.id]
    if n.role=='trough' then stop(r,n,'eat')
    elseif n.role=='loader' then
      picks[#picks+1]={stop=stop(r,n,'pick'),key=key(row.item),left=row.amount}
    else
      local drop=stop(r,n,'drop')
      local left=row.amount
      for _,p in ipairs(picks) do
        if p.key==key(row.item) and p.left>0 then
          local take=math.min(p.left,left)
          allocate(r,p.stop,drop,row.item,demand(n,row.item),take)
          p.left,left=p.left-take,left-take
          if left==0 then break end
        end
      end
    end
  end
  return accept(w,r)
end
local function rotate(list,last)
  for i,n in ipairs(list) do if n.id==last then return i end end
  return 0
end
function market.assign(w)
  local g=w.at.group
  if not g or not net.route(w.at,w.home) then return false end
  if w.home.route_enabled then return ordered(w,w.home.route) end
  local requests,sources=g.requests,g.loader
  local ri,si=rotate(requests,g.request),rotate(sources,g.supplier)
  -- Protect one refill run before ordinary freight. Other requests still rotate.
  for pass=1,2 do
    for i=1,#requests do
      local dst=requests[(ri+i-1)%#requests+1]
      local f=dst.cfg.item
      local refill=dst.role=='trough' and not next(dst.incoming)
      if f and (pass==1)==refill and demand(dst,f)>0 then
        for j=1,#sources do
          local src=sources[(si+j-1)%#sources+1]
          if net.route(w.at,src) then
            local r=round(w)
            local pick=stop(r,src,'pick')
            allocate(r,pick,stop(r,dst,'drop'),f,demand(dst,f))
            if #r.jobs>0 then
              for k=1,#requests-1 do
                if r.count==0 or r.mass<=0 or #r.jobs==12 then break end
                local other=requests[(ri+i+k-1)%#requests+1]
                local item=other.cfg.item
                if item and demand(other,item)>0 then
                  allocate(r,pick,stop(r,other,'drop'),item,demand(other,item))
                end
              end
              if not accept(w,r) and #r.jobs>1 then
                -- An optional detour must not starve a funded single delivery.
                r=round(w)
                local single=stop(r,src,'pick')
                allocate(r,single,stop(r,dst,'drop'),f,demand(dst,f))
                accept(w,r)
              end
              if w.round then g.request,g.supplier=dst.id,src.id;return true end
            end
          end
        end
      end
    end
  end
end
-- Inserters and wires can change silently. Only changed stations wake the component.
function market.observe(n)
  if not net.live(n) then return end
  local open=market.open(n)
  local changed=n.open~=open
  n.open=open
  if n.role=='loader' then
    local now,emergency={},urgent(n)
    if emergency~=n.urgent then changed=true; n.urgent=emergency end
    for _,f in pairs(n.inv.get_contents()) do
      local k=key(f)
      now[k]=f.count
      if open and f.count>(n.promised[k] or 0) then n.since[k]=n.since[k] or game.tick end
      if n.stock[k]~=f.count then changed=true end
    end
    for k in pairs(n.stock) do if not now[k] then changed=true; n.since[k]=nil end end
    if changed then
      n.stock=now
      if not open then n.since={} end
      if n.alert then net.alert(n) end
    end
  elseif n.role~='nest' then
    local f=n.cfg.item
    local stock=f and n.inv.get_item_count(f) or 0
    if n.present~=stock then n.present=stock; changed=true end
    if n.role=='trough' then
      if stock<4 then n.refill=true elseif stock>=n.cfg.target then n.refill=false end
    end
  end
  if n.rejected then
    local f=n.cfg.item
    if not f or key(f)~=n.rejected or n.inv.can_insert{name=f.name,quality=f.quality,count=1} then
      n.rejected=nil; changed=true
    end
  end
  if changed then net.wake(n) end
end
return market
