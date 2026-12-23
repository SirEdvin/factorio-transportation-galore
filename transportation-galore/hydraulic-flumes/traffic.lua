local cargo=require('hydraulic-flumes.cargo')
local view=require('hydraulic-flumes.display')
local traffic={}
local wires=defines.wire_connector_id
local signal={type='virtual',name='signal-S'}

-- NE, SE, SW, NW. Offset from the straight path vanishes at the shared edge.
local cx,cy={[0]=1,1,-1,-1},{[0]=-1,1,1,-1}
-- Admissions own the downstream seat and its paid duration, even across upgrades.
function traffic.move()
  local moving=storage.flumes.moving
  for id,b in pairs(moving) do
    local p=math.min(1,(game.tick-b.start)/(b.period or 15))
    local x,y=b.x+p*b.dx,b.y+p*b.dy
    local corner=b.first
    if p>=.5 then corner=b.last end
    if corner then
      local q=.5*(p-.5)^2
      x,y=x+q*cx[corner],y+q*cy[corner]
    end
    if b.box.valid then assert(b.box.teleport({x,y},nil,false,false)) end
    if p==1 or not b.box.valid then moving[id]=nil end
  end
end
local function depart(n,target)
  local b=n.boat
  b.x,b.y,b.start=n.x,n.y,game.tick
  b.period=n.group.period
  -- Depart from the seat actually reached, even after a rebuild or a legacy straight hop.
  b.first,b.last=b.last,target.corner
  b.dx,b.dy=target.x-n.x,target.y-n.y
  storage.flumes.moving[b.id]=b
  n.boat,n.wait=nil,nil
  if n.role=='sluice' then
    local port=n.outputs[1]==target and 1 or 2
    n.turn=3-port
    view.gate(n,port)
  end
  if target.role=='channel' then
    for i,src in pairs(target.inputs) do
      if src==n then target.merge=i%3+1 end
    end
  end
  view.status(n)
  return b
end
local function gate(n)
  local s=n.entity.get_signal(signal,wires.circuit_red,wires.circuit_green)
  local port=s>0 and 1 or s<0 and 2 or n.turn or 1
  return n.outputs[port],s==0 and n.outputs[3-port] or nil,port
end
local function service(n)
  local b=n.boat
  if storage.flumes.moving[b.id] then return 'resuming' end
  if b.paused then
    b.start,b.paused=game.tick-b.paused,nil
    storage.flumes.moving[b.id]=b
    return 'resuming'
  end
  local slot=b.slot
  if n.role=='collector' and slot.valid_for_read then
    if n.inv.transfer_from_stack(slot)>0 then view.lift(n) end
    if slot.valid_for_read then return 'full' end
  elseif n.role=='loader' and not slot.valid_for_read then
    if cargo.load(n) then view.lift(n) end
  end
end
local function launch(n,g)
  if n.boat or g.free<=1 then return end
  local back,front=n.inputs[1],n.outputs[1]
  if back.boat or front.boat then return end
  if cargo.load(n) then
    view.lift(n)
    g.ready[n.id]=n
    view.boat(n)
  end
  view.status(n)
end

-- Each output grants one request in local port order. Prune chains ending
-- at a stationary crate; closed trains can rotate into one another's seats.
local function grant(requests,moves,taken)
  local rejected={}
  for dst in pairs(requests) do
    if not taken[dst] and not dst.fault then
      for k=0,2 do
        local src=dst.inputs[((dst.merge or 1)-1+k)%3+1]
        if src and src.want==dst then
          taken[dst],moves[src]=src,dst
          break
        end
      end
    end
  end
  for dst in pairs(requests) do
    if dst.boat and not moves[dst] then rejected[#rejected+1]=dst end
  end
  for _,dst in ipairs(rejected) do
    local src=taken[dst]
    if src then
      moves[src],taken[dst]=nil,nil
      rejected[#rejected+1]=src
    end
  end
end
function traffic.step(g)
  for id,n in pairs(g.lifts) do
    n.machine.animation_speed=0
    n.machine.animation_frame=n.selected==1 and 7 or 0
    g.lifts[id]=nil
  end
  for _,n in pairs(g.loaders) do launch(n,g) end
  if not next(g.ready) then return end
  local requests,moves,taken={},{},{}
  for _,n in pairs(g.ready) do
    local old,choice=n.wait,n.choice
    n.wait=service(n)
    if not n.wait then
      if n.role=='sluice' then n.want,n.alternate,n.choice=gate(n)
      else n.want=n.outputs[1] end
      if n.want then requests[n.want]=true end
      -- A cut can leave a completely occupied cycle. Retry the train once
      -- when its head clears, not on every beat of a stationary queue.
      n.release=old=='full' or old=='resuming' or old=='gate' and choice~=n.choice
    end
  end
  grant(requests,moves,taken)
  local retry={}
  for _,n in pairs(g.ready) do
    if not moves[n] and n.alternate then
      n.want=n.alternate
      retry[n.want]=true
    end
  end
  if next(retry) then grant(retry,moves,taken) end
  local ready,arrivals={},{}
  for _,n in pairs(g.ready) do
    if n.release and not moves[n] then
      local a=n.want
      while a and a.boat and a.wait=='queue' and not ready[a.id] and not g.ready[a.id] do
        ready[a.id]=a
        a=a.outputs[1]
      end
      ready[n.id]=n
    end
    if taken[n.want] and not moves[n] then ready[n.id]=n end
    n.release=nil
    n.want,n.alternate=nil,nil
    if moves[n] then arrivals[moves[n]]=depart(n,moves[n])
    else
      n.wait=n.wait or (n.role=='sluice' and 'gate' or 'queue')
      if n.wait=='gate' then view.gate(n,n.choice) end
      view.status(n)
      view.boat(n)
      if n.wait~='queue' then ready[n.id]=n end
    end
  end
  for n,b in pairs(arrivals) do
    n.boat=b
    ready[n.id]=n
    view.boat(n)
  end
  -- Wake only the immediate followers of a vacated seat.
  for src in pairs(moves) do
    for _,a in pairs(src.inputs) do if a.boat and not a.fault then ready[a.id]=a end end
  end
  g.ready=ready
end
return traffic
