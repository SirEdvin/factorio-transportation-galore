local cfg=require('hydraulic-flumes.settings')
local cargo=require('hydraulic-flumes.cargo')
local view=require('hydraulic-flumes.display')
local circuit=require('hydraulic-flumes.circuit')
local net={}
local dx,dy={[0]=0,1,0,-1},{[0]=-1,0,1,0}
local volume=4

function net.key(n,x,y)
  return n.surface.index..':'..n.force.index..':'..x..':'..y
end
local function near(n,d,k)
  return storage.flumes.grid[net.key(n,n.x+k*dx[d],n.y+k*dy[d])]
end
local function link(a,b,port,d)
  a.outputs[port]=b
  -- Rear, then left, then right. Never use entity creation order to arbitrate.
  local index=(d-b.dir)%4
  b.inputs[index==0 and 1 or index==1 and 2 or 3]=a
end
local function surface_link(a,d,port)
  local b=near(a,d,1)
  if not b or not b.live or b.role=='exit' then return end
  if b.dir==d or b.role=='channel' and (b.dir-d)%4~=2 then link(a,b,port,d) end
end

function net.discard(n,buffer)
  for _,seat in ipairs(n.span) do cargo.rescue(seat,buffer) end
  n.span,n.peer,n.length={},nil,nil
end
local function crossing(n,exit,k)
  if n.peer~=exit then net.discard(n) end
  n.peer,n.length,exit.length=exit,k,k
  local prev=n
  for i=1,k-1 do
    local seat=n.span[i] or {id=-5*n.id-i,x=n.x+i*dx[n.dir],y=n.y+i*dy[n.dir],
      dir=n.dir,role='covered',surface=n.surface,force=n.force,fill=0}
    seat.inputs,seat.outputs,seat.group={},{},nil
    n.span[i]=seat
    link(prev,seat,1,n.dir)
    prev=seat
  end
  link(prev,exit,1,n.dir)
end

-- A pump is a boundary: a branch must both leave its outlet and reach its intake.
local function walk(pump,edges,wet)
  local reached,queue,i={}, {pump},1
  while queue[i] do
    local a=queue[i]; i=i+1
    if not wet or a.fill==volume then
      for _,b in pairs(a[edges]) do
        if not reached[b] and (not wet or b.fill==volume) then
          reached[b]=true
          if b~=pump then queue[#queue+1]=b end
        end
      end
    end
  end
  return reached
end
local function paths(g,wet)
  local out,back=walk(g.pump,'outputs',wet),walk(g.pump,'inputs',wet)
  for _,n in ipairs(g.nodes) do
    local ok=out[n] and back[n] or false
    if wet then n.wet=ok
    else
      n.route=ok
      if ok and n.fill<volume then
        g.dry[#g.dry+1]=n
        g.need=g.need+volume-n.fill
      end
    end
  end
end
local function refresh(g)
  g.free,g.ready,g.lifts,g.afloat,g.capacity=0,{},{},0,0
  for _,n in ipairs(g.nodes) do
    local reason
    if not storage.flumes.enabled then reason='off'
    elseif g.conflict then reason='conflict'
    elseif g.mixed then reason='mixed'
    elseif g.locked then reason='locked'
    elseif not n.route then reason='open'
    elseif g.stop then reason=g.stop
    elseif not g.power then reason='power'
    elseif g.starved then reason=g.wrong and 'wrong' or 'starved'
    elseif not n.wet then reason=g.wrong and 'wrong' or g.pump.mode=='lubricant' and 'dry-lubricant' or 'dry' end
    n.fault,n.wait=reason,nil
    if n.boat then g.afloat=g.afloat+1 end
    if n.route then g.capacity=g.capacity+1 end
    if reason and n.boat and storage.flumes.moving[n.boat.id] then
      -- Keep the exact partial edge while the return path or method is disabled.
      storage.flumes.moving[n.boat.id]=nil
      n.boat.paused=game.tick-n.boat.start
    end
    if not reason then
      if n.boat then g.ready[n.id]=n else g.free=g.free+1 end
    end
    -- Input slots are relative to the actual sending port, including sluice branches.
    local a=n.inputs
    n.corner=nil
    if n.role=='channel' and not a[1] then
      if a[2] and not a[3] then n.corner=(n.dir+3)%4
      elseif a[3] and not a[2] then n.corner=n.dir end
    end
    view.section(n)
    if n.boat then view.boat(n,true) end
  end
end
local function component(first)
  local g={nodes={first},dry={},cursor=1,need=0}
  first.group=g
  local i=1
  while g.nodes[i] do
    local n=g.nodes[i]; i=i+1
    if n.fill>0 then
      n.fluid=n.fluid or 'water'
      if g.fluid and g.fluid~=n.fluid then g.mixed=true end
      g.fluid=n.fluid
    end
    if n.role=='pump' then
      if g.pump then g.conflict=true end
      g.pump=n
    end
    n.route,n.wet=false,false
    for _,field in ipairs{'inputs','outputs'} do
      for _,other in pairs(n[field]) do
        if not other.group then other.group=g; g.nodes[#g.nodes+1]=other end
      end
    end
  end
  if g.pump and not g.conflict then
    local pump=g.pump
    g.pulse=pump.pulse or 0
    local upgrades=(pump.advanced and 1 or 0)+(pump.mode=='lubricant' and 1 or 0)
    g.period=48/(2+upgrades)
    -- Check on the first even tick at or after a legacy 15-tick payment ends.
    g.due=pump.paid_until or game.tick
    local tech=pump.force.technologies
    g.locked=pump.advanced and not tech['tg-flume-pump-engineering'].researched
    if not pump.mode then g.stop='select'
    elseif pump.mode=='lubricant' and not tech['tg-flume-lubricant'].researched then g.stop='research'
    elseif g.fluid and g.fluid~=pump.mode then g.stop='incompatible' end
    paths(g,false)
    if g.pump.route and not g.locked and not g.stop and not g.mixed then
      g.power=(g.pump.paid_until or 0)>game.tick
      paths(g,true)
      table.sort(g.dry,function(a,b) return a.y<b.y or a.y==b.y and a.x<b.x or a.y==b.y and a.x==b.x and a.dir<b.dir end)
      if storage.flumes.enabled then storage.flumes.pumps[g.pump.id]=g end
    end
  end
  refresh(g)
  circuit.rebuild(g)
  -- A broken or unprimed loop can still own cargo and gain or lose a reader.
  if g.items and g.afloat>0 and not storage.flumes.pumps[g.pump.id] then
    g.report_only=true
    storage.flumes.pumps[g.pump.id]=g
  end
end

-- Collect the old halves of a cut plus possible new neighbours. No world searches.
function net.rebuild(seed)
  local state=storage.flumes
  local queue,seen,old={},{},{}
  local function add(n)
    if not n or seen[n] or not n.entity then return end
    seen[n]=true
    queue[#queue+1]=n
  end
  for _,n in pairs(seed) do add(n) end
  local i=1
  while queue[i] do
    local n=queue[i]; i=i+1
    local g=n.group
    if g and not old[g] then
      old[g]=true
      if g.pump then state.pumps[g.pump.id]=nil end
      for _,other in ipairs(g.nodes) do add(other) end
    end
    for d=0,3 do add(near(n,d,1)) end
    if n.span or n.role=='exit' then
      for d=0,3 do for k=2,5 do
        local other=near(n,d,k)
        if other and (other.span or other.role=='exit') then add(other) end
      end end
    end
    n.inputs,n.outputs,n.group,n.length={},{},nil,nil
    n.live=state.nodes[n.id]==n and n.entity.valid and not n.entity.to_be_deconstructed()
  end
  -- Nearest free aligned pair first, including rebuilds in reversed robot order.
  for k=1,5 do
    for _,n in ipairs(queue) do
      if n.span and not n.length and state.nodes[n.id] then
        local other=near(n,n.dir,k)
        if other and other.role=='exit' and other.dir==n.dir and not other.length then
          crossing(n,other,k)
        end
      end
    end
  end
  for _,n in ipairs(queue) do
    if n.span and not n.length and n.peer then net.discard(n) end
    if n.live and not n.span then
      surface_link(n,n.dir,1)
      if n.role=='sluice' then surface_link(n,cfg.branch(n),2) end
    end
  end
  for _,n in ipairs(queue) do if state.nodes[n.id] and not n.group then component(n) end end
end

function net.select(pump,mode)
  if mode~='water' and mode~='lubricant' then return end
  if mode=='lubricant' and not pump.force.technologies['tg-flume-lubricant'].researched then return end
  local g=pump.group
  if g.mixed or g.fluid and g.fluid~=mode or pump.mode==mode then return end
  pump.mode=mode
  net.rebuild({pump})
end

function net.flush(pump)
  for _,n in ipairs(pump.group.nodes) do
    n.fill,n.fluid=0,nil
    -- Require a fresh choice, even if the old supply is still connected.
    if n.role=='pump' then n.mode,n.credit,n.paid_until=false,nil,nil end
  end
  net.rebuild({pump})
end

local function draw(pump,amount)
  local total,wrong=0,false
  for i=1,2 do
    local e=i==1 and pump.entity or pump.inlet
    local supply=e and e.valid and e.get_fluid_segment_fluid(1)
    if supply and supply.name==pump.mode then
      local removed=e.remove_fluid_segment_fluid(1,math.min(amount-total,supply.amount))
      if removed then total=total+removed.amount end
      if total>=amount then break end
    elseif supply then wrong=true end
  end
  return total,wrong and total==0
end

local function prime(g)
  local left,wrong=draw(g.pump,math.min(g.need,32))
  local changed=g.wrong~=wrong
  g.wrong=wrong
  g.need=g.need-left
  local first=g.cursor
  while left>0 do
    local n=g.dry[g.cursor]
    local take=math.min(left,volume-n.fill)
    n.fluid,g.fluid=g.pump.mode,g.pump.mode
    n.fill,left=n.fill+take,left-take
    if n.fill==volume then g.cursor=g.cursor+1 end
  end
  if first~=g.cursor then paths(g,true);return true end
  return changed
end

function net.pulse(g)
  local pump=g.pump
  local motor=pump.motor
  local power=motor.valid and pump.entity.valid and motor.energy>=24000
  local changed,starved=g.power~=power,false
  g.power=power
  if power then
    local running=pump.wet
    if not running and g.dry[g.cursor] then changed=prime(g) or changed end
    if pump.wet then
      -- Carry partial payments and native rounding on the pump, not the rebuilt route.
      local due=g.period/60-(pump.credit or 0)
      local paid,wrong=draw(pump,due)
      pump.credit=paid-due
      -- Native removals round down to a fluid quantum; carry the difference into the next bill.
      if pump.credit < -1e-6 then
        pump.credit=pump.credit+g.period/60
        starved=true
        changed=changed or g.wrong~=wrong
        g.wrong=wrong
      else
        pump.paid_until=g.due
        if running and g.dry[g.cursor] then changed=prime(g) or changed end
      end
    end
    if not running or not starved then motor.energy=motor.energy-24000 end
  end
  if changed or starved~=g.starved then g.starved=starved;refresh(g) end
  return power and pump.wet and not starved
end
return net
