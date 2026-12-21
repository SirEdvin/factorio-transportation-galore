local cargo=require('quantum-exchange.cargo')
local X={duration=180,capacity=10000000}
local wire=defines.wire_connector_id

-- Latches belong to endpoints, not a frequency. Funding and balance never reset them.
function X.observe(n)
  local c=n.cfg
  n.mass=n.inv.weight
  n.count=c.item and n.inv.get_item_count_filtered{name=c.item} or 0
  n.signal=c.gate and n.entity.get_signal({type='virtual',name='signal-'..c.gate},wire.circuit_red,wire.circuit_green) or 0
  n.bill,n.percent,n.ratio=nil,0,nil
  local request=(not c.item or n.count>=c.count) and n.mass>=c.mass*1000 and (not c.gate or n.signal>0)
  if not c.item and not c.gate and c.mass==0 then request=not n.inv.is_empty() end
  if not request then n.armed=true end
  n.ready=request and n.armed
  if not n.armed then return 'reset' end
  if c.item and n.count<c.count then return 'item' end
  if n.mass<c.mass*1000 then return 'mass' end
  if c.gate and n.signal<=0 then return 'gate' end
  if n.inv.is_empty() then return 'empty' end
  if not cargo.capacity(n.inv) then return 'capacity' end
end

local factors={3,2,1.5,1.25,1}
local function price(a,b)
  local light,heavy=math.min(a.mass,b.mass),math.max(a.mass,b.mass)
  a.ratio,b.ratio=light/heavy,light/heavy
  if not cargo.balanced(light,heavy) then return end
  local fraction=(10*light-9*heavy)*4/heavy
  local i=math.min(4,math.floor(fraction)+1)
  local factor=factors[i]+(factors[i+1]-factors[i])*(fraction-i+1)
  local p,q=a.entity.position,b.entity.position
  local distance=math.sqrt((p.x-q.x)^2+(p.y-q.y)^2)
  if distance>0 then return 5*distance*(light+heavy)*factor end -- half of 10 J per gram-tile
end

local function fund(n,base,requested)
  local bill=math.ceil(base*(1-.05*math.min(5,n.entity.quality.level)))
  n.bill=bill
  local energy=n.bank.energy
  -- Bank only the part that cannot fit in a physical capacitor. No free tick credit.
  local extra=math.min(energy,bill-X.capacity-n.credit)
  if requested and extra>0 then
    n.bank.energy=energy-extra
    n.credit=n.credit+(energy-n.bank.energy)
  end
  local total=n.credit+n.bank.energy
  n.percent=math.min(100,math.floor(100*total/bill))
  return total>=bill
end
local function debit(n)
  local used=math.min(n.credit,n.bill)
  n.credit=n.credit-used
  n.bank.energy=math.max(0,n.bank.energy-(n.bill-used))
  n.armed,n.ready=false,false
end

-- The exact same eligibility pass starts, sustains and commits a live attempt.
function X.step(pair,a,b)
  local left,right=X.observe(a),X.observe(b)
  if a.mass>0 and b.mass>0 then
    local base=price(a,b)
    if base then
      local requested=not left and not right
      local paidA,paidB=fund(a,base,requested),fund(b,base,requested)
      if requested and (not paidA or not paidB) then
        left,right=not paidA and 'funding' or 'partner-funding',not paidB and 'funding' or 'partner-funding'
      end
    elseif not left and not right then left,right='balance','balance' end
  end
  if left or right then
    pair.due=nil
    return left or 'partner',right or 'partner'
  end
  pair.due=pair.due or game.tick+X.duration
  if game.tick<pair.due then return 'sync','sync' end
  pair.due=nil
  if not cargo.exchange(a.inv,b.inv) then return 'fault','fault' end
  debit(a); debit(b)
  X.observe(a); X.observe(b)
  price(a,b)
  return 'success','success'
end
return X
