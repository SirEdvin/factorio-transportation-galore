local net={}
local delays={300,1200,4800}
function net.live(n)
  local e=n and n.entity
  return e and e.valid and storage.colony.nodes[n.id]==n and not e.to_be_deconstructed()
    and e.force==n.force and e.surface==n.surface and e.position.x==n.x and e.position.y==n.y
end
local function wired(e,id)
  local port=e.get_wire_connector(id,false)
  return port and port.real_connection_count>0
end
function net.connected(n)
  local ids=defines.wire_connector_id
  return wired(n.entity,ids.circuit_red) or wired(n.entity,ids.circuit_green) or false
end
function net.distance(a,b)
  return math.sqrt((a.x-b.x)^2+(a.y-b.y)^2)
end
function net.docked(u,n)
  if not net.live(n) or not u.valid or n.surface~=u.surface or n.force~=u.force then return false end
  local p=u.position
  -- Native success can be short of its radius. Require the actual apron, not the far side of a wall.
  return math.abs(p.x-n.x)<n.half+.14 and p.y>=n.y+n.half and p.y<n.y+n.half+1
    and net.distance(p,n.point)<.91
end
function net.wake(n)
  if n and n.group then storage.colony.dirty[n.group.id]=n.group end
end
function net.schedule(o,delay)
  local c=storage.colony
  if o.due and c.due[o.due] then
    local list=c.due[o.due]
    list[o.ticket]=nil
    if not next(list) then c.due[o.due]=nil end
  end
  o.due=nil
  if not delay then return end
  c.sequence=c.sequence+1
  o.ticket=c.sequence
  o.due=math.ceil((game.tick+math.max(1,delay))/6)*6
  c.due[o.due]=c.due[o.due] or {}
  c.due[o.due][o.ticket]=o
end
local function by_id(a,b) return a.id<b.id end
-- Repartition just the former components. Suspensions affect routing, not link ownership.
function net.rebuild(a,b)
  local c=storage.colony
  local function invalidate(n)
    local g=n and n.group
    if not g then return end
    c.dirty[g.id]=nil
    for _,v in ipairs(g.all) do v.group=nil end
  end
  local left,right=a.group and a.group.all or {a},b and b.group and b.group.all or b and {b} or {}
  invalidate(a); invalidate(b)
  for _,set in ipairs{left,right} do
    for _,n in ipairs(set) do
      if not n.group and net.live(n) then
        local g={id=n.id,all={n},nest={},loader={},trough={},requests={},routes={},parked={}}
        n.group=g
        local i=1
        while g.all[i] do
          local v=g.all[i]; i=i+1
          if g[v.role] then table.insert(g[v.role],v) end
          if v.role=='trough' or v.role=='unloader' then table.insert(g.requests,v) end
          for _,w in pairs(v.parked) do g.parked[w.id]=w end
          v.neighbors={}
          for id,edge in pairs(v.edges) do
            local z=c.nodes[id]
            if net.live(z) and z.force==v.force and z.surface==v.surface then
              table.insert(v.neighbors,z)
              if not z.group then z.group=g; table.insert(g.all,z) end
            end
          end
          table.sort(v.neighbors,by_id)
        end
        for _,list in ipairs{g.nest,g.loader,g.trough,g.requests} do table.sort(list,by_id) end
        net.wake(n)
      end
    end
  end
end
function net.invalidate(edge)
  local g=edge.a.group
  if g then g.routes={}; net.wake(edge.a) end
end
function net.open(edge) return edge and (not edge.fault or edge.trial==true) end
function net.route(a,b)
  if not net.live(a) or not net.live(b) or not a.group or a.group~=b.group then return end
  local cache=a.group.routes
  if not cache[b.id] then
    local paths,queue={[b.id]={distance=0}}, {b}
    local i=1
    while queue[i] do
      local v=queue[i]; i=i+1
      for _,n in ipairs(v.neighbors) do
        if not paths[n.id] and net.open(v.edges[n.id]) and net.live(n) then
          paths[n.id]={next=v,distance=paths[v.id].distance+net.distance(n.point,v.point)}
          queue[#queue+1]=n
        end
      end
    end
    cache[b.id]=paths
  end
  return cache[b.id][a.id]
end
function net.link(a,b)
  if a==b or not net.live(a) or not net.live(b) or a.force~=b.force or a.surface~=b.surface then return end
  local edge={a=a,b=b,failures=0,attempt=0}
  a.edges[b.id],b.edges[a.id]=edge,edge
  net.rebuild(a,b)
end
function net.alert(o,why)
  local c=storage.colony
  local e=o.entity or o.a.entity
  if o.alert and e.valid then e.force.remove_alert{type=defines.alert_type.custom,entity=e,message=o.alert} end
  o.alert=nil
  if why and e.valid then
    o.alert={'tg-biter.'..why,o.b and o.b.x or e.position.x,o.b and o.b.y or e.position.y}
    if not o.alert_id then c.sequence=c.sequence+1; o.alert_id=c.sequence end
    c.alerts[o.alert_id]=o
    e.force.add_custom_alert(e,{type='item',name='tg-biter-saddle'},o.alert,true)
  elseif o.alert_id then c.alerts[o.alert_id]=nil end
end
function net.unlink(a,b)
  local edge=a.edges[b.id]
  if not edge then return end
  net.schedule(edge); net.alert(edge)
  a.edges[b.id],b.edges[a.id]=nil,nil
  net.rebuild(a,b)
end
function net.retry(edge)
  if edge.fault and not edge.trial then
    net.schedule(edge)
    edge.trial=true
    net.invalidate(edge)
  end
end
function net.crossed(edge,w,result)
  if not edge or edge.a.edges[edge.b.id]~=edge then return end
  if edge.fault and edge.trial~=w then return end
  if result=='success' then
    if edge.fault then net.alert(edge); net.invalidate(edge) end
    edge.fault,edge.trial,edge.failures,edge.attempt=nil,nil,0,0
  elseif result=='fail' then
    if edge.fault=='danger' then edge.trial=nil; net.invalidate(edge); return end
    edge.failures=edge.failures+1
    if edge.failures<2 and not edge.fault then return end
    if edge.fault then edge.attempt=edge.attempt+1 end
    edge.fault,edge.trial='blocked',nil
    local delay=delays[edge.attempt+1]
    if delay then net.schedule(edge,delay) end
    net.alert(edge,delay and 'blocked' or 'latched')
    net.invalidate(edge)
  elseif edge.trial==w then
    edge.trial=nil
    if edge.fault~='danger' then net.schedule(edge,delays[edge.attempt+1]) end
    net.invalidate(edge)
  end
end
function net.loss(edge)
  if not edge or edge.a.edges[edge.b.id]~=edge then return end
  if edge.fault=='danger' or edge.loss and game.tick-edge.loss<=3600 then
    edge.fault,edge.trial='danger',nil
    net.schedule(edge); net.alert(edge,'danger'); net.invalidate(edge)
  end
  edge.loss=game.tick
end
return net
