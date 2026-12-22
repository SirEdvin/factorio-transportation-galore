local display=require('clockwork-couriers.display')
local drive={}

function drive.energy(n) return n.drive and n.drive.energy or n.energy end
function drive.pay(n,amount)
  if n.drive then n.drive.energy=n.drive.energy-amount else n.energy=n.energy-amount end
  display.energy(n)
end

-- The chuck draws from the flywheel, not the firebox. Bank only one real
-- fuel item at a time; keep its burnt result until the outlet has space.
local function feed(n)
  if n.ash then
    if n.inv.insert(n.ash)==0 then return end
    n.ash=nil
  end
  for i=1,#n.inv do
    local s=n.inv[i]
    if s.valid_for_read then
      local p=s.prototype
      for _,category in pairs(p.fuel_categories or {}) do
        if category=='chemical' and p.fuel_value>0 then
          n.fuel=p.fuel_value
          if p.burnt_result then n.ash={name=p.burnt_result.name,quality=s.quality.name,count=1} end
          s.count=s.count-1
          return
        end
      end
    end
  end
end

function drive.charge(n)
  if not n.drive and n.energy<2*n.spring then
    if n.fuel==0 then feed(n) end
    local amount=math.min(2400000/n.ticks,n.fuel,2*n.spring-n.energy)
    if amount>0 then
      n.energy,n.fuel=n.energy+amount,n.fuel-amount
      local p=n.entity.position
      n.entity.surface.create_trivial_smoke{name='smoke-fast',position={p.x-.32,p.y-.65}}
    end
  end
  display.energy(n)
end

function drive.reserve(n)
  for i=1,#n.inv do
    local s=n.inv[i]
    if s.valid_for_read and s.name=='tg-beetle' then return s end
  end
end

function drive.collect(n,b)
  local e=b.entity
  return n.inv.insert{name='tg-beetle',count=1,quality=e.quality.name,health=e.health/e.max_health}==1
end

return drive
