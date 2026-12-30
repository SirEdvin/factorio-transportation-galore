local net={reach=require('domesticated-cargo-biters.coverage')}
local delays={300,1200,4800}
function net.live(n)
  local e=n and n.entity
  return e and e.valid and storage.colony.nodes[n.id]==n and not e.to_be_deconstructed()
    and e.force==n.force and e.surface==n.surface and e.position.x==n.x and e.position.y==n.y
end
local function wired(e,id)
  local port=e.get_wire_connector(id,false)
  if port and port.real_connection_count>0 then return port.network_id end
end
function net.networks(n)
  local ids=defines.wire_connector_id
  return wired(n.entity,ids.circuit_red),wired(n.entity,ids.circuit_green)
end
function net.connected(n)
  local ids=defines.wire_connector_id
  return (wired(n.entity,ids.circuit_red) or wired(n.entity,ids.circuit_green))~=nil
end
-- Logistic containers can report disabled_by_control_behavior=false even
-- when their wired Enable if is false. Use the evaluated native condition.
function net.disabled(n)
  local b=n.entity.get_control_behavior()
  return b and b.circuit_condition_enabled and net.connected(n) and not b.circuit_condition.fulfilled or false
end
function net.station_status(n)
  local diode=defines.entity_status_diode
  n.entity.custom_status=n.disabled and {label={'entity-status.disabled-by-control-behavior'},diode=diode.red}
    or #n.group.nest==0 and {label={'tg-biter.outside'},diode=diode.yellow}
    or {label={'tg-biter.covered'},diode=diode.green}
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
-- Coverage and walking are separate: only nests can bridge colonies.
local function touches(a,b)
  local r=(a.role=='nest' and net.reach or 0)+(b.role=='nest' and net.reach or 0)
  return r>0 and math.abs(a.x-b.x)<=r and math.abs(a.y-b.y)<=r
end
local function attach(g,n)
  n.group=g
  g.all[#g.all+1]=n
  local list=g[n.role]
  list[#list+1]=n
  for _,w in pairs(n.parked) do g.parked[w.id]=w end
end
-- Repartition only the former component and any newly touching components.
function net.rebuild(a,all)
  local c=storage.colony
  local pool,seen={},{}
  local function include(n)
    if seen[n] then return end
    local g=n.group
    if g then c.dirty[g.id]=nil end
    for _,v in ipairs(g and g.all or {n}) do
      v.group=nil;seen[v]=true
      if net.live(v) then pool[#pool+1]=v end
    end
  end
  include(a)
  if net.live(a) or all then
    for _,n in pairs(c.nodes) do
      if not seen[n] and a.force==n.force and a.surface==n.surface and (all or touches(a,n)) then include(n) end
    end
  end
  table.sort(pool,by_id)
  local function component(n)
    local g={id=n.id,all={},nest={},provider={},requester={},parked={}}
    attach(g,n)
    local i=1
    while g.nest[i] do
      local home=g.nest[i];i=i+1
      for _,other in ipairs(pool) do
        if not other.group and touches(home,other) then attach(g,other) end
      end
    end
    table.sort(g.nest,by_id);table.sort(g.provider,by_id);table.sort(g.requester,by_id)
    net.wake(n)
  end
  for _,n in ipairs(pool) do if not n.group and n.role=='nest' then component(n) end end
  for _,n in ipairs(pool) do
    if not n.group then component(n) end
    if n.role~='nest' then net.station_status(n) end
    for id,edge in pairs(n.edges) do
      local peer=c.nodes[id]
      -- A coverage split is not a manual retry. Keep suspensions and recent
      -- casualties until the endpoint is removed or the connection recovers.
      if not peer or peer.group~=n.group and not edge.fault and not (edge.loss and game.tick-edge.loss<=3600) then
        net.unlink(edge)
      end
    end
  end
end
function net.open(edge) return not edge or not edge.fault or edge.trial==true end
function net.route(a,b)
  if not net.live(a) or not net.live(b) or not a.group or a.group~=b.group then return end
  if a==b then return {distance=0} end
  if net.open(a.edges[b.id]) then return {next=b,distance=net.distance(a.point,b.point)} end
end
-- Allocate shared failure state only for journeys actually attempted.
function net.approach(a,b)
  local edge=a.edges[b.id]
  if not edge then
    edge={a=a,b=b,failures=0,attempt=0}
    a.edges[b.id],b.edges[a.id]=edge,edge
  end
  return edge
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
function net.unlink(edge)
  net.schedule(edge); net.alert(edge)
  edge.a.edges[edge.b.id],edge.b.edges[edge.a.id]=nil,nil
end
function net.retry(edge)
  if edge.fault and not edge.trial then
    net.schedule(edge)
    edge.trial=true
    net.wake(edge.a)
  end
end
function net.crossed(edge,w,result)
  if not edge or edge.a.edges[edge.b.id]~=edge then return end
  if edge.fault and edge.trial~=w then return end
  if result=='success' then
    if edge.fault then net.alert(edge); net.wake(edge.a) end
    edge.fault,edge.trial,edge.failures,edge.attempt=nil,nil,0,0
  elseif result=='fail' then
    if edge.fault=='danger' then edge.trial=nil; net.wake(edge.a); return end
    edge.failures=edge.failures+1
    if edge.failures<2 and not edge.fault then return end
    if edge.fault then edge.attempt=edge.attempt+1 end
    edge.fault,edge.trial='blocked',nil
    local delay=delays[edge.attempt+1]
    if delay then net.schedule(edge,delay) end
    net.alert(edge,delay and 'blocked' or 'latched')
    net.wake(edge.a)
  elseif edge.trial==w then
    edge.trial=nil
    if edge.fault~='danger' then net.schedule(edge,delays[edge.attempt+1]) end
    net.wake(edge.a)
  end
end
function net.loss(edge)
  if not edge or edge.a.edges[edge.b.id]~=edge then return end
  if edge.fault=='danger' or edge.loss and game.tick-edge.loss<=3600 then
    edge.fault,edge.trial='danger',nil
    net.schedule(edge); net.alert(edge,'danger'); net.wake(edge.a)
  end
  edge.loss=game.tick
end
return net
