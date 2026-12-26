-- Only due arms and their immediate contenders participate in this boundary.
local cfg=require('mechanical-bucket-brigade.settings')
local links=require('mechanical-bucket-brigade.links')
local direct=require('mechanical-bucket-brigade.contact')
local clearance=require('mechanical-bucket-brigade.clearance')
local cargo=require('mechanical-bucket-brigade.cargo')
local ports=require('mechanical-bucket-brigade.ports')
local display=require('mechanical-bucket-brigade.display')
local dispatch={}

local function rank(n,key,i)
  return (i-(n[key] or 1))%#n.cfg[key]
end

function dispatch.advance(n,key,p)
  local list=n.cfg[key]
  local i=cfg.index(list,p)
  if i then n[key]=i%#list+1 end
end

function dispatch.connected(pair)
  local a,b=pair.a,pair.b
  if not ports.live(a) or not ports.live(b) or not cargo.loaded(a) or cargo.loaded(b)
    or not cfg.index(a.cfg.put,pair.outlet) or links.peer(a,'put',pair.outlet)~=b
    or clearance.blocker(a.entity,b.entity.position) then return false end
  if a.fluid then return pair.fluid==a.fluid.name end
  return pair.name==a.slot.name and pair.grade==a.slot.quality.name
end

local function available(n)
  return n and not n.pair and not n.ready and ports.live(n)
end

local function destination(n,stack,fluid,source,deadline,cost)
  if not cfg.admits(n,stack,fluid) then return false end
  for _,p in ipairs(n.cfg.put) do
    if p.peer then
      local b=links.peer(n,'put',p)
      if b and not b.pair and (not b.ready or b.ready<=deadline) and ports.live(b) and not cargo.loaded(b)
        and b.drive.energy>=cost and cfg.permits(b) and cfg.admits(b,stack,fluid)
        and not clearance.blocker(n.entity,b.entity.position) then return true end
    else
      local plan=direct.plan(n,false,nil,p,nil,{slot=stack,fluid=fluid})
      if plan and plan.e~=source then return true end
    end
  end
  return false
end

function dispatch.run(work,now,cost,cadence,schedule,book,stroke)
  local queue,seen,choices={},{},{}
  local function enqueue(n)
    if not seen[n] then
      seen[n]=true
      queue[#queue+1]={n=n,step=0}
    end
  end
  local function retry(n,reason)
    display.status(n,reason)
    schedule(n,now+cadence(n))
  end
  local function powered(n)
    if n.drive.energy<cost then retry(n,'power');return false end
    if not cfg.permits(n) then retry(n,'gated');return false end
    return true
  end
  local function receiver(n)
    if choices[n] then return choices[n] end
    local choice={rank=math.huge}
    choices[n]=choice
    local function accept(s,f,e) return destination(n,s,f,e,now+cadence(n),cost) end
    for k=0,#n.cfg.take-1 do
      local i=((n.take or 1)-1+k)%#n.cfg.take+1
      local p=n.cfg.take[i]
      if not p.peer and #n.cfg.put>0 then
        local plan=direct.plan(n,true,nil,p,accept)
        if plan then choice.plan,choice.rank=plan,k;break end
        choice.poll=true
      end
    end
    return choice
  end
  for n in pairs(work) do
    if available(n) then
      if cargo.loaded(n) then enqueue(n)
      else
        local external=false
        for _,p in ipairs(n.cfg.take) do
          if p.peer then
            local a=links.peer(n,'take',p)
            if available(a) and cargo.loaded(a) then enqueue(a) end
          else external=true end
        end
        if external and #n.cfg.put>0 and powered(n) then receiver(n) end
      end
      if n.slot.valid_for_read and n.slot.spoil_tick>0 then
        local t=math.max(now,n.slot.spoil_tick)
        schedule(n,t-t%cadence(n)+cadence(n))
      end
    end
  end
  table.sort(queue,function(a,b) return a.n.id<b.n.id end)
  -- Deferred acceptance: a displaced sender continues after the rejected outlet.
  local function propose(offer)
    local a=offer.n
    if not powered(a) then return end
    local list=a.cfg.put
    while offer.step<#list do
      local p=list[((a.put or 1)-1+offer.step)%#list+1]
      offer.step=offer.step+1
      if not p.peer then
        local plan=direct.plan(a,false,nil,p)
        if plan then return stroke(a,false,now,cadence(a),plan) end
        offer.poll=true
      else
        local b,i=links.peer(a,'put',p)
        if available(b) and not cargo.loaded(b) and not clearance.blocker(a.entity,b.entity.position) then
          if b.drive.energy<cost or not cfg.permits(b) or not cfg.admits(b,a.slot,a.fluid) then
            if b.drive.energy<cost or b.cfg.enabled or b.cfg.set_filters then offer.poll=true end
          else
            local best=receiver(b)
            local priority=rank(b,'take',i)
            if priority<best.rank then
              if best.offer then queue[#queue+1]=best.offer end
              best.rank,best.offer,best.outlet,best.inlet=priority,offer,p,b.cfg.take[i]
              return
            end
          end
        end
      end
    end
    if offer.poll then retry(a,'no-room') else display.status(a,'blocked') end
  end
  for _,offer in ipairs(queue) do propose(offer) end
  for b,best in pairs(choices) do
    if best.offer then
      local a=best.offer.n
      book(a,b,nil,now)
      local pair=a.pair
      pair.inlet,pair.outlet=best.inlet,best.outlet
      if a.fluid then pair.fluid=a.fluid.name else pair.name,pair.grade=a.slot.name,a.slot.quality.name end
    elseif best.plan then stroke(b,true,now,cadence(b),best.plan)
    elseif best.poll then retry(b,'no-source') end
  end
end
return dispatch
