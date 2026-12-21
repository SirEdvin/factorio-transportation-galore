local net=require('domesticated-cargo-biters.network')
local cargo=require('domesticated-cargo-biters.custody')
local market={}
local feed='tg-biter-feed'
local function positive(n,letter)
  local wire=defines.wire_connector_id
  return n.entity.get_signal({type='virtual',name='signal-'..letter},wire.circuit_red,wire.circuit_green)>0
end
function market.open(n)
  return net.live(n) and not n.cfg.disabled and (not n.cfg.gate or positive(n,'G'))
end
local function urgent(n) return n.cfg.emergency and positive(n,'E') end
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
  return math.min(math.max(0,math.ceil((12800-energy)/3200)),n.inv.get_item_count(feed))
end
-- Project service along the cached route. An empty delivery target is never a fuel source.
local function budget(a,b,energy,rate)
  while a~=b do
    local path=net.route(a,b)
    if not path then return end
    if a.role=='trough' then energy=energy+3200*market.portions(a,energy) end
    energy=energy-rate*net.distance(a.point,path.next.point)
    if energy<0 then return end
    a=path.next
  end
  return energy
end
local function funded(w,src,dst,amount,item,first)
  local start=w.energy
  if first then start=math.max(0,start-net.route(w.at,first).distance*40) end
  local energy=budget(first or w.at,src,start,40)
  if not energy then return end
  local ratio=market.ratio(amount*item.weight,cargo.capacity(src.force))
  energy=budget(src,dst,energy,40+ratio*20)
  if not energy then return end
  local _,back=market.nearest(dst)
  -- The last diner may still fund a refill and a safe return without eating its load.
  if not back and dst.role=='trough' then
    local home=net.route(dst,w.home)
    back=home and home.distance
  end
  return back and energy>=40*back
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
  if not market.open(dst) or not dst.cfg.item or key(dst.cfg.item)~=key(f) or next(dst.blocked) then return 0 end
  local present=dst.inv.get_item_count(f)
  if dst.role=='trough' and not dst.refill and present>=4 then return 0 end
  return dst.cfg.target-present-(dst.incoming[key(f)] or 0)+(own or 0)
end
local function adjust(n,field,k,delta)
  local value=(n[field][k] or 0)+delta
  assert(value>=0)
  n[field][k]=value>0 and value or nil
  net.wake(n)
end
function market.release(w,left)
  local j=w.job
  if not j then return end
  if not j.loaded then adjust(j.src,'promised',j.key,-j.amount) end
  adjust(j.dst,'incoming',j.key,(left or 0)-j.amount)
  j.amount=left or 0
  if j.amount==0 then w.job=nil else j.loaded=true end
end
function market.pick(w)
  local j=w.job
  local got=0
  if market.open(j.src) and net.route(j.src,j.dst) then
    local amount=math.min(j.amount,demand(j.dst,j.f,j.amount),available(j.src,j.f)+j.amount)
    if amount>0 and w.energy>0 and funded(w,j.src,j.dst,amount,prototypes.item[j.f.name]) then
      got=cargo.pick(w,j.f,amount)
      if got>0 then j.src.stock[j.key]=nil end
    end
  end
  market.release(w,got)
end
local function candidate(w,src,dst,f,need)
  if not market.open(src) or not net.route(w.at,src) or not net.route(src,dst) then return end
  local k=key(f)
  local stock=available(src,f)
  if stock<=0 then src.since[k]=nil; return end
  local item=prototypes.item[f.name]
  local limit=math.max(1,math.min(12,math.floor(cargo.capacity(src.force)/math.max(1,item.weight))))
  local amount=math.min(need,stock,limit)
  src.since[k]=src.since[k] or game.tick
  local delay=src.cfg.wait*60+src.since[k]-game.tick
  if amount<need and amount<limit and delay>0 and not urgent(src) then
    if not src.due or game.tick+delay<src.due then net.schedule(src,delay) end
    return
  end
  local eat
  if w.energy<=0 or not funded(w,src,dst,amount,item) then
    eat=market.nearest(w.at)
    if not eat or w.energy>=12800 or not funded(w,src,dst,amount,item,eat) then return end
  end
  return {src=src,dst=dst,amount=amount,f=f,key=k},eat
end
local function rotate(list,last)
  for i,n in ipairs(list) do if n.id==last then return i end end
  return 0
end
function market.assign(w)
  local g=w.at.group
  if not g or not net.route(w.at,w.home) then return false end
  local requests,sources=g.requests,g.loader
  local ri,si=rotate(requests,g.request),rotate(sources,g.supplier)
  -- Protect one refill run before ordinary freight. Other requests still rotate.
  for pass=1,2 do
    for i=1,#requests do
      local dst=requests[(ri+i-1)%#requests+1]
      local f=dst.cfg.item
      local reserve=dst.role=='trough' and not next(dst.incoming)
      if f and (pass==1)==reserve then
        local need=demand(dst,f)
        if need>0 then
          for j=1,#sources do
            local src=sources[(si+j-1)%#sources+1]
            local job,eat=candidate(w,src,dst,f,need)
            if job then
              g.request,g.supplier=dst.id,src.id
              adjust(src,'promised',job.key,job.amount)
              adjust(dst,'incoming',job.key,job.amount)
              src.since[job.key]=nil
              w.job,w.eat=job,eat
              return true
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
  for _,w in pairs(n.blocked) do
    if w.bag then for i=1,#w.bag do
      local s=w.bag[i]
      if s.valid_for_read and (not w.job or cargo.matches(s,w.job.f)) and n.inv.can_insert(s) then
        w.ready=true; changed=true; break
      end
    end end
  end
  if changed then net.wake(n) end
end
return market
