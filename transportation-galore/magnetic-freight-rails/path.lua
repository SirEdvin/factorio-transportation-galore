-- Each socket is a point on the edge (or corner) and a travel heading in eighth turns.
local path={}
local vectors={{0,-1},{1,-1},{1,0},{1,1},{0,1},{-1,1},{-1,0},{-1,-1}}
local shapes={rail={0,0},coil={0,0},diagonal={1,1},left={0,-2},right={0,2},
  ['arc-left']={0,-1},['arc-right']={0,1},['join-left']={1,0},['join-right']={-1,0},
  branch={0,0},merge={0,0},crossing={0,0},station={4,0}}
path.names={}
for role in pairs(shapes) do path.names['tg-mag-'..role]=role end

local function number(v,lo,hi,default)
  if type(v)=='number' and v>=lo and v<=hi and v%1==0 then return v end
  return default
end
function path.settings(role,t)
  if type(t)~='table' then t={} end
  if role=='station' then
    return {receiver=t.receiver==true,address=number(t.address,1,8,1),target=number(t.target,1,8,2)}
  elseif role=='coil' then
    return {brake=t.brake==true,speed=number(t.speed,0,120,t.brake==true and 0 or 60)}
  elseif role=='branch' then
    local rules={}
    for i=1,8 do rules[i]=number(t[i],1,3,1) end -- unset, ahead, right
    return rules
  end
end
local function key(s,x,y) return s.index..':'..(x*2)..':'..(y*2) end
local function socket(n,h,out)
  local v=vectors[h+1]
  local r=out and .5 or -.5
  local x,y=n.x+r*v[1],n.y+r*v[2]
  if n.role=='station' then
    x,y=x+2*r*v[1]+v[2],y+2*r*v[2]-v[1]
  end
  return {x=x,y=y,h=h,key=key(n.surface,x,y)}
end
function path.live(n)
  local e=n.entity
  return not n.removed and e.valid and e.force==n.force and e.surface==n.surface and e.direction==n.dir
    and not e.to_be_deconstructed() and e.position.x==n.x and e.position.y==n.y
end

-- Invalidate only traces touching the edited socket, including failed gap traces.
function path.forget(n)
  if not n.cache then return end
  local watchers=storage.mag.watchers
  for k in pairs(n.cache.keys) do
    watchers[k][n.id]=nil
    if not next(watchers[k]) then watchers[k]=nil end
  end
  n.cache=nil
end
function path.edit(n,remove)
  local g=storage.mag
  path.forget(n)
  local function invalidate(k)
    for _,src in pairs(g.watchers[k] or {}) do path.forget(src) end
  end
  for _,port in ipairs(n.ports or {}) do
    local group=g.ports[port.key]
    group[n.id]=nil
    if not next(group) then g.ports[port.key]=nil end
    invalidate(port.key)
  end
  n.ports={}
  g.wake=true
  if remove then return end
  local function add(offset,out)
    local p=socket(n,(n.dir/2+offset)%8,out)
    p.out=out
    table.insert(n.ports,p)
    g.ports[p.key]=g.ports[p.key] or {}
    g.ports[p.key][n.id]=n
    invalidate(p.key)
  end
  local a=shapes[n.role]
  add(a[1],false); add(a[2],true)
  if n.role=='merge' or n.role=='crossing' then add(2,false) end
  if n.role=='branch' or n.role=='crossing' then add(2,true) end
end
local function peer(n,p)
  local other
  for id,m in pairs(storage.mag.ports[p.key] or {}) do
    if id~=n.id then
      if other then return nil,'overlap' end
      other=m
    end
  end
  if other and n.force==other.force and path.live(other) then
    for _,q in ipairs(other.ports) do
      if not q.out and q.h==p.h and q.key==p.key then return other,q end
    end
  end
  return nil,'gap'
end
function path.support(step)
  local n=step.n
  return n.rev==step.rev and path.live(n) and (step.entry.h%2==0 or peer(step.prev,step.entry)==n)
end
function path.matches(n,address,home)
  return n.role=='station' and n.cfg.address==address and
    ((not home and n.cfg.receiver) or (n.id==home and not n.cfg.receiver))
end
local function trace(n,p,address,home,route,cache)
  local seen={}
  local distance=0
  for _,step in ipairs(route) do seen[step.entry.key..':'..step.entry.h]=true; distance=distance+step.len end
  while true do
    if cache then
      local w=storage.mag.watchers
      w[p.key]=w[p.key] or {}; w[p.key][cache.id]=cache
      cache.cache.keys[p.key]=true
    end
    local next_node,q=peer(n,p)
    if not next_node then return q end
    local k=q.key..':'..q.h
    if seen[k] then return 'loop' end
    seen[k]=true
    local prev=n
    n=next_node
    local role=n.role
    if role=='station' then
      if not path.matches(n,address,home) then return 'wrong' end
      route[#route+1]={n=n,entry=q,rev=n.rev,prev=prev,len=0,gate=true,start=distance}
      break
    end
    p=n.ports[2]
    if role=='branch' then
      local rule=n.cfg[address]
      if rule==1 then return 'rule' end
      if rule==3 then p=n.ports[3] end
    elseif role=='crossing' and q==n.ports[3] then p=n.ports[4] end
    local turn=math.min((p.h-q.h)%8,(q.h-p.h)%8)
    local mid=q.h%2==0 and 500 or 707
    local len=mid+(p.h%2==0 and 500 or 707)
    route[#route+1]={n=n,prev=prev,entry=q,exit=p,rev=n.rev,start=distance,len=len,mid=mid,
      limit=turn==2 and 30 or turn==1 and 75 or nil,gate=#n.ports>2}
    distance=distance+len
  end
end
-- Cache the selected runs, their constituent break distances and relative exits, never cargo or charge.
function path.route(src,address,home)
  local cache=src.cache
  if not cache or cache.address~=address or cache.home~=home then
    path.forget(src)
    cache={address=address,home=home,keys={},route={}}
    src.cache=cache
    cache.error=trace(src,src.ports[2],address,home,cache.route,src)
  end
  return cache.route,cache.error
end
function path.preview(src,address,home)
  local route={}
  local err=trace(src,src.ports[2],address,home,route)
  return route,err
end
function path.redirect(b,i)
  local route={}
  for j=1,i-1 do route[j]=b.route[j] end
  local prev=route[i-1]
  local err=trace(prev.n,prev.exit,b.address,b.home,route)
  if err then return err end
  b.route=route
end
function path.unit(h)
  local d=vectors[h+1]
  local r=h%2==1 and .70710678118655 or 1
  return d[1]*r,d[2]*r
end
return path
