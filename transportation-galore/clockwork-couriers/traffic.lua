local cfg=require('clockwork-couriers.settings')
local display=require('clockwork-couriers.display')
local net=require('clockwork-couriers.network')
local cargo=require('clockwork-couriers.cargo')
local drive=require('clockwork-couriers.drive')
local traffic={}
local delta=display.delta
local function key(x,y) return x*2097152+y end
local function ahead(x,y,d)
  local v=delta[d+1]
  return x+v[1],y+v[2]
end
local function live(n) return n and n.entity.valid and not n.entity.to_be_deconstructed() end
local function instruction(b,k)
  local n=b.grid.plates[k]
  if live(n) and n.entity.force==b.entity.force then return n end
end
local function state(b,value,wait)
  if b.state==value and b.wait==wait then return end
  if b.wait=='unmatched' then display.alert(b,true) end
  net.count(b,value)
  b.wait=wait
  if wait=='unmatched' then display.alert(b) end
  display.beetle(b)
end
local function poll(b,yes)
  local c=storage.couriers
  c.slow[b.id%5+1][b.id]=yes and b or nil
end
local function wake(b)
  if b.blocker then b.blocker.followers[b.id]=nil; b.blocker=nil end
  poll(b,false)
  storage.couriers.active[b.id]=b
end
local function release(b,k)
  if b.grid.owners[k]~=b then return end
  b.grid.owners[k]=nil
  for _,f in pairs(b.followers) do wake(f) end
end
local function stop(b,reason,blocker)
  if b.blocker then b.blocker.followers[b.id]=nil; b.blocker=nil end
  storage.couriers.active[b.id]=nil
  if blocker then
    poll(b,false)
    blocker.followers[b.id]=b
    b.blocker=blocker
  else poll(b,true) end
  state(b,'waiting',reason)
end
local function cancel_crossing(b)
  if b.after and b.after~=b.key and b.after~=b.to then release(b,b.after) end
  b.after,b.ticket,b.leaving=nil,nil,nil
end
local function collapse(b,cause)
  cancel_crossing(b)
  if b.to and b.progress==0 then release(b,b.to); b.to,b.progress=nil,nil end
  b.cause,b.pose,b.ready=cause,0,nil
  wake(b)
  state(b,'collapsed')
  if not storage.couriers.enabled then return end
  display.alert(b)
  b.entity.surface.play_sound{path='tg-beetle-fold',position=b.entity.position}
end
local function ready(b)
  b.action,b.timer,b.engaged,b.service=nil,nil,nil,nil
  b.target,b.duration=nil,nil
  if b.joules<5000 then collapse(b,'exhausted'); return end
  b.ready=true
  wake(b)
  state(b,'waiting','depart')
end
local function leave(b)
  local n=b.service
  if n and n.entity.valid then
    b.dir=n.entity.direction/4
    display.tool(n)
    net.update(n)
  end
  ready(b)
end

-- A visitor remains visible to the station until it actually departs.
local function undock(b)
  if not b.dock then return end
  local n=b.dock
  b.dock,n.visitor=nil,nil
  if n.entity.valid then
    display.tool(n)
    if not n.winder then display.dock_status(n) end
    net.update(n)
  end
end

local function service(b,elapsed)
  local n=b.service
  if not live(n) or n.entity.force~=b.entity.force then undock(b); ready(b); return end
  local pass=n.cfg.pass
  if n.winder and cfg.mode(n)=='collect' and not b.slot.valid_for_read then
    b.timer,b.action=nil,nil
    display.tool(n)
    if drive.collect(n.inv,b) then
      traffic.remove(b)
      b.entity.destroy()
    else stop(b,'reserve-full') end
    return
  end
  if n.winder then
    -- Finish a booked wind at its original price and pace, even across research.
    -- An old save has a timer but no explicit terms.
    local target=b.target or (b.timer and 320000 or n.spring)
    local duration=b.duration or (b.timer and 120 or n.ticks)
    local missing=target-b.joules
    if missing<=0 then leave(b); return end
    local available=drive.energy(n)
    if not b.timer then
      if available<1 then
        if pass then leave(b) else stop(b,'power') end
        return
      end
      b.target,b.duration=target,duration
      b.timer,b.allowance,b.action=0,pass and math.min(missing,available) or missing,'wind'
      state(b,'working')
      return
    end
    if not elapsed then return end
    local want=pass and math.min(b.allowance,missing) or missing
    local amount=math.min(available,math.floor(want/(duration-b.timer)))
    if b.timer==duration-1 then amount=math.min(want,available) end
    if available<=0 then
      if pass then leave(b) else stop(b,'power') end
      return
    end
    state(b,'working')
    drive.pay(n,amount)
    b.joules,b.allowance=b.joules+amount,want-amount
    if n.cfg.spring or n.cfg.flywheel then net.update(n) end
    b.timer=b.timer+1
    display.tool(n,b.timer/duration)
    if b.timer==duration then
      if b.joules>=target or pass then
        leave(b)
      else b.timer=duration-1; stop(b,'power') end
    end
  else
    if b.timer then
      if not elapsed then return end
      b.timer=b.timer+1
      display.tool(n,b.timer/60)
      if b.timer<60 then return end
      b.timer,b.engaged=nil,true
      display.tool(n)
    end
    local before=cargo.count(b.slot)
    local result=cargo.visit(n,b.slot,b.engaged,n.role=='loader' and cfg.minimum(n))
    if before~=cargo.count(b.slot) then
      display.beetle(b)
      if n.cfg.cargo then net.update(n) end
    end
    if result==nil or (not result and pass) then leave(b)
    elseif not result then stop(b,n.role=='loader' and 'stock' or 'full')
    else
      b.timer,b.action=0,n.role
      if n.role=='loader' then display.tool(n,0,result) end
      state(b,'working')
    end
  end
end

local function dock(b,n)
  wake(b)
  n.visitor,b.dock,b.service=b,n,n
  if n.winder then poll(n,true); n.launch,n.target,n.duration=nil,nil,nil end
  b.dir=n.entity.direction/4
  service(b,false)
  if n.entity.valid then net.update(n) end
end

local function temporary(e)
  return e.type=='character' or (e.type=='car' and e.name~='tg-beetle') or e.train~=nil
end

local function blocked_tile(surface,x,y)
  local tile=surface.get_tile(x,y)
  return not tile.valid or tile.collides_with('player')
end

-- Check the swept footprint, including new obstacles during a leg. Native
-- car collision layers include ground trains and players but not belts.
local function clear(b,x,y,landing)
  local e=b.entity
  local s,p=e.surface,landing and {x=x,y=y} or e.position
  local l,r=math.min(x,p.x)-.29,math.max(x,p.x)+.29
  local t,u=math.min(y,p.y)-.29,math.max(y,p.y)+.29
  for tx=math.floor(l),math.floor(r) do for ty=math.floor(t),math.floor(u) do
    if blocked_tile(s,tx,ty) then return false end
  end end
  for _,other in pairs(s.find_entities_filtered{area={{l,t},{r,u}},collision_mask={'player','train','car'}}) do
    if other~=e and other.type~='entity-ghost' then return false,temporary(other) end
  end
  return true
end
local function open(e,x,y)
  return not blocked_tile(e.surface,x,y) and
    e.surface.can_place_entity{name='tg-beetle',position={x+.5,y+.5},force=e.force,
    build_check_type=defines.build_check_type.manual}
end

local function admit(b,x,y,ticket)
  undock(b)
  b.ready,b.to,b.progress=nil,key(x,y),0
  local span=math.abs(x-b.x)+math.abs(y-b.y)
  -- Round cumulative motion up to a tick. Only a completed leg earns the excess.
  local stride=cfg.stride(b.entity.force)
  local duration=(span>1 and span*stride/2 or stride)-(b.carry or 0)
  local last=b.leg
  b.leg=math.ceil(duration/4)
  b.excess=b.leg*4-duration
  if span>1 then
    b.joules=b.joules-span*10000
    b.flight={x=x,y=y,plate=instruction(b,b.to)}
  end
  b.interrupted=b.dir
  b.grid.owners[b.to]=b
  b.leaving,b.ticket=b.ticket,ticket
  b.after=ticket and ticket.exit
  if b.after then b.grid.owners[b.after]=b end
  b.entity.orientation=b.dir/4
  wake(b)
  if b.state=='moving' and (b.flight or last~=b.leg) then display.beetle(b) end
  state(b,'moving')
end

-- Only jump over a continuous row of buildings, never a queue or a route instruction.
local function obstruction(b,x,y)
  local s=b.entity.surface
  if blocked_tile(s,x,y) then return 'blocked' end
  local found=false
  for _,v in pairs(s.find_entities_filtered{area={{x+.21,y+.21},{x+.79,y+.79}},collision_mask={'player','train','car'}}) do
    if v.type~='entity-ghost' then
      if temporary(v) then return 'yield' end
      if not v.has_flag('player-creation') or v.type=='car' or v.type=='gate' then return 'blocked' end
      found=true
    end
  end
  if found and not b.grid.plates[key(x,y)] then return 'building' end
  return 'blocked'
end

-- Collect both walking and flying approaches before awarding the landing and exit.
local function crossing(n,offers)
  local grid=n.grid
  local winner=grid.owners[n.key]
  local live=cfg.live(n)
  for turn=1,4 do
    local d=(n.last+turn)%4
    local b=offers[d]
    if b and b.ready then
      if winner and winner~=b then stop(b,'traffic',winner)
      else
        local out=cfg.select(n,b,live)
        if not out then
          stop(b,'unmatched')
        else
          local ex,ey=ahead(n.x,n.y,out)
          local exit=key(ex,ey)
          local owner=grid.owners[exit]
          if owner==b or (not owner and open(n.entity,ex,ey)) then
            admit(b,n.x,n.y,{plate=n,dir=out,incoming=d,exit=exit})
            winner=b
          elseif not owner and obstruction(b,ex,ey)=='yield' then stop(b,'yield')
          else stop(b,'exit') end
        end
      end
    end
  end
end

local function depart(b,requests)
  local x,y=b.x,b.y
  for span=1,6 do
    x,y=ahead(x,y,b.dir)
    local k=key(x,y)
    local owner=b.grid.owners[k]
    if owner and owner~=b then
      if (span==1 or owner.blocker==b) and owner.ready and owner.key==k and owner.dir==(b.dir+2)%4 and live(owner) then
        collapse(owner,'head-on'); collapse(b,'head-on')
      else stop(b,'traffic',owner) end
      return
    end
    if open(b.entity,x,y) then
      if span>1 and b.joules<span*10000 then collapse(b,'exhausted'); return end
      local n=instruction(b,k)
      if n and n.role=='junction' then
        requests[n]=requests[n] or {}
        requests[n][b.dir]=b
      else admit(b,x,y) end
      return
    end
    local cause=obstruction(b,x,y)
    if cause=='yield' then stop(b,'yield'); return end
    if b.ticket or cause~='building' then break end
  end
  collapse(b,'blocked')
end

local function arrive(b,x,y)
  local previous=b.key
  b.carry=b.excess
  b.x,b.y,b.key,b.progress,b.to=x,y,b.to,nil,nil
  if previous~=b.after then release(b,previous) end
  if b.flight then b.flight=nil else b.joules=b.joules-5000 end
  local ticket=b.leaving
  if ticket and ticket.plate.entity.valid then
    local n=ticket.plate
    n.last=ticket.incoming
  end
  b.leaving=nil
  local n=instruction(b,b.key)
  if b.ticket then b.dir=b.ticket.dir
  elseif n and n.role=='arrow' then b.dir=n.entity.direction/4
  elseif n and n.inv then dock(b,n); return end
  if b.joules<5000 then collapse(b,'exhausted'); return end
  b.ready=true
  display.beetle(b)
end

local function cancel_flight(b)
  local e=b.entity
  display.flight(b,nil)
  b.flight,b.progress=nil,0
  if open(e,b.x,b.y) and e.teleport({b.x+.5,b.y+.5},nil,false,false) then
    assert(b.box.teleport(e.position,nil,false,false))
    collapse(b,'blocked')
    return
  end
  -- A building can occupy the launch site too. Use the existing retryable spill.
  local box=cargo.helper(e,'salvage')
  assert(drive.collect(box.get_inventory(defines.inventory.chest),b))
  traffic.remove(b)
  cargo.remove(b)
  e.destroy()
  cargo.drop(box)
end

local function fly(b)
  local f=b.flight
  local t=b.progress+1
  local u=t/b.leg
  if t==b.leg then
    local n=instruction(b,b.to)
    if not clear(b,f.x+.5,f.y+.5,true) or n~=f.plate then cancel_flight(b); return end
    if b.ticket then
      local x,y=ahead(f.x,f.y,b.ticket.dir)
      if b.grid.owners[b.after]~=b or not open(b.entity,x,y) then cancel_flight(b); return end
    end
  end
  local p={b.x+.5+u*(f.x-b.x),b.y+.5+u*(f.y-b.y)}
  if not b.entity.teleport(p,nil,false,false) then cancel_flight(b); return end
  assert(b.box.teleport(b.entity.position,nil,false,false))
  b.progress=t
  if t==b.leg then
    display.flight(b,nil)
    arrive(b,f.x,f.y)
  else display.flight(b,u) end
end

local function step(b)
  local x,y=ahead(b.x,b.y,b.dir)
  local t=b.progress+1
  local px,py=b.x+.5+(x-b.x)*t/b.leg,b.y+.5+(y-b.y)*t/b.leg
  local free,yielding=clear(b,px,py)
  if yielding then stop(b,'yield'); return end
  if not free or not b.entity.teleport({px,py},nil,false,false) then
    collapse(b,'blocked'); return
  end
  assert(b.box.teleport(b.entity.position,nil,false,false))
  b.progress=t
  if b.wait then state(b,'moving') end
  if t==b.leg then arrive(b,x,y) end
end

function traffic.turn(b)
  if b.to and not b.cause then return end
  if b.state=='moving' or b.action or b.service then return end
  cancel_crossing(b)
  b.dir=(b.dir+1)%4
  if b.ready then wake(b) end
  b.entity.orientation=b.dir/4
  display.beetle(b)
end
function traffic.wind(b)
  if b.to and not b.cause then return end
  if b.service and b.wait=='power' then
    display.tool(b.service)
    b.action,b.service=nil,nil
  end
  if b.state=='moving' or b.action or b.service then return end
  display.alert(b,true)
  b.target=cfg.spring(b.entity.force)
  b.rising,b.cause,b.ready,b.action,b.timer=b.cause~=nil,nil,nil,'hand',0
  wake(b)
  state(b,'working')
end

local function crank(b)
  b.timer=b.timer+1
  if b.rising and b.timer%4==0 then
    b.pose=math.max(0,b.pose-1)
    b.rising=b.pose>0
    display.beetle(b)
  end
  -- A blocked partial leg never paid for a tile. Retrace it before a new heading.
  if b.to then
    local v=delta[b.interrupted+1]
    b.progress=math.max(0,b.progress-1)
    local x,y=b.x+.5+v[1]*b.progress/b.leg,b.y+.5+v[2]*b.progress/b.leg
    if not clear(b,x,y) or not b.entity.teleport({x,y},nil,false,false) then
      b.progress=b.progress+1; b.action=nil; collapse(b,'blocked'); return
    end
    assert(b.box.teleport(b.entity.position,nil,false,false))
    if b.progress==0 then release(b,b.to); b.to,b.progress,b.interrupted=nil,nil,nil end
  end
  if b.timer>=180 then
    b.joules=b.target or 320000
    if b.dock then net.update(b.dock) end
    ready(b)
  end
end

function traffic.tick()
  local c=storage.couriers
  local requests={}
  for _,b in pairs(c.active) do
    if live(b) and b.ready then depart(b,requests) end
  end
  for n,offers in pairs(requests) do crossing(n,offers) end
  for _,b in pairs(c.active) do
    if not live(b) then c.active[b.id]=nil
    elseif b.cause then
      b.pose=math.min(7,b.pose+.25)
      b.art.body.animation_frame=b.pose
      if b.pose==7 then c.active[b.id]=nil end
    elseif b.action=='hand' then crank(b)
    elseif b.flight then fly(b)
    elseif b.to then step(b)
    elseif b.service then service(b,true) end
  end
  net.flush()
end

function traffic.free(b) return not b.grid.owners[key(b.x,b.y)] end

function traffic.resume(b)
  if not storage.couriers.enabled then return end
  if b.wait=='unmatched' then display.alert(b,not live(b)) end
  if not live(b) then
    storage.couriers.active[b.id]=nil
    poll(b,false)
  elseif b.ready or b.service or b.action or (b.to and not b.cause) or (b.cause and b.pose<7) then
    wake(b)
  end
end

function traffic.relocate(b,locate,event)
  local e=b.entity
  local grid=storage.couriers.grids[e.surface.index]
  local x,y=math.floor(e.position.x),math.floor(e.position.y)
  local other=grid and grid.owners[key(x,y)]
  if b.flight or b.box.surface~=e.surface or other and other~=b then
    assert(e.teleport(event.old_position,event.old_surface_index,false,false))
    return
  end
  undock(b)
  cancel_crossing(b)
  release(b,b.key)
  if b.to then release(b,b.to) end
  local state=b.state
  net.count(b,nil)
  locate(b)
  net.count(b,state)
  b.key,b.to,b.progress,b.service,b.action=key(x,y),nil,nil,nil,nil
  b.grid.owners[b.key]=b
  assert(e.teleport({x+.5,y+.5},nil,false,false))
  assert(b.box.teleport(e.position,nil,false,false))
  if state~='parked' and not b.cause then collapse(b,'blocked') end
end

function traffic.add(b,launch)
  local e=b.entity
  e.speed,e.operable,e.rotatable=0,false,false
  b.dir=math.floor(e.orientation*4+.5)%4
  b.key,b.joules,b.followers=key(b.x,b.y),0,{}
  b.grid.owners[b.key]=b
  b.box=cargo.helper(e,'basket')
  b.slot=b.box.get_inventory(defines.inventory.chest)[1]
  state(b,'parked')
  local n=instruction(b,b.key)
  if launch then b.joules=launch; ready(b)
  elseif n and n.winder and storage.couriers.enabled then dock(b,n) end
end

function traffic.remove(b)
  local c=storage.couriers
  undock(b)
  cancel_crossing(b)
  release(b,b.key)
  if b.to then release(b,b.to) end
  wake(b)
  c.active[b.id],c.nodes[b.id],c.regs[b.reg]=nil,nil,nil
  display.alert(b,true)
  net.count(b,nil)
  display.cancel_expiry(b)
  display.clear(b)
  if b.box.valid and not b.slot.valid_for_read then b.box.destroy() end
end

function traffic.plate(n)
  n.key=key(n.x,n.y)
  n.grid.plates[n.key]=n
end
function traffic.watch(n)
  if not n.inv then return end
  local c=n.cfg
  local work=n.winder and (drive.energy(n)<2*n.spring or n.visitor or n.launch or c.commands or c.mode=='deploy')
  poll(n,(work or net.reports(c)) and live(n))
end
function traffic.detach(n)
  local b=n.visitor
  if b then
    undock(b)
    if b.service then ready(b) end
  end
  if n.grid.plates[n.key]==n then n.grid.plates[n.key]=nil end
end

function traffic.slow(t,build)
  local c=storage.couriers
  for _,n in pairs(c.slow[t%5+1]) do
    if live(n) then
      if n.slot then wake(n)
      elseif not n.winder then net.refresh(n)
      else
        drive.charge(n)
        local target=n.target or (n.launch and 320000 or n.spring)
        local duration=n.duration or (n.launch and 120 or n.ticks)
        local item=cfg.mode(n)=='deploy' and not n.grid.owners[n.key] and drive.energy(n)>=target and drive.reserve(n)
        local x,y=ahead(n.x,n.y,n.entity.direction/4)
        if item and not n.grid.owners[key(x,y)] and open(n.entity,x,y) and open(n.entity,n.x,n.y) then
          n.target,n.duration=target,duration
          n.launch=(n.launch or -15)+15
          display.tool(n,n.launch/duration)
          if n.launch>=duration then
            local e=n.entity.surface.create_entity{name='tg-beetle',position=n.entity.position,
              force=n.entity.force,quality=item.quality.name,orientation=n.entity.direction/16}
            if e and build(e,target) then
              e.health=e.max_health*item.health
              item.count=item.count-1
              drive.pay(n,target)
            end
            n.launch,n.target,n.duration=nil,nil,nil
            display.tool(n)
          end
        elseif n.launch then n.launch,n.target,n.duration=nil,nil,nil; display.tool(n)
        end
        if n.cfg.flywheel or n.cfg.reserve then net.update(n) else net.refresh(n) end
        traffic.watch(n)
      end
    end
  end
end
return traffic
