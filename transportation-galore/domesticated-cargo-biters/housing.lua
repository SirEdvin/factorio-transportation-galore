local housing={}
local worker,feed,saddle='tg-biter-worker','tg-biter-feed','tg-biter-saddle'
-- The nest has an ordinary chest with a bar, not filtered or private slots.
function housing.count(n)
  local residents,gear,food=0,0,0
  for _,f in pairs(n.inv.get_contents()) do
    if f.name==worker then residents=residents+f.count
    elseif f.name==saddle then gear=gear+f.count
    elseif f.name==feed and f.quality=='normal' then food=food+f.count end
  end
  return residents,gear,food
end
function housing.food(n) return n.inv.get_item_count(feed) end
function housing.meal(n,amount) return n.inv.remove{name=feed,count=amount} end
function housing.reserve(n)
  local paid=game.create_inventory(2)
  while paid.get_item_count()<2 do
    local stack=assert(n.inv.find_item_stack(feed))
    local slot=paid.get_item_count()+1
    assert(paid[slot].transfer_stack(stack,3-slot))
  end
  return paid
end
function housing.ready(n)
  local inv,best,equipment,energy=n.inv,nil,nil,-1
  for i=1,#inv do
    local stack=inv[i]
    if stack.valid_for_read then
      if stack.name==worker then
        local credit=(stack.tags or {}).energy
        credit=type(credit)=='number' and math.max(0,credit) or 0
        if credit>energy then best,energy=stack,credit end
      elseif not equipment and stack.name==saddle then equipment=stack end
    end
  end
  if best and equipment then return best,equipment,energy end
end
function housing.fits(n,gear)
  local inv=n.inv
  local free=inv.count_empty_stacks(false,false)
  if free~=1 then return free>=2 end
  -- A tagged worker needs its own slot. The saddle must merge below the bar.
  local equipment=gear[2]
  for i=1,inv.get_bar()-1 do
    local stack=inv[i]
    if stack.valid_for_read and stack.name==saddle and stack.quality==equipment.quality
        and stack.health==equipment.health and stack.count<stack.prototype.stack_size then return true end
  end
  return false
end
function housing.dock(n,gear)
  if not housing.fits(n,gear) then return false end
  local slot=n.inv.find_empty_stack()
  if not slot or not slot.transfer_stack(gear[1]) then return false end
  if n.inv.transfer_from_stack(gear[2])~=1 then
    assert(gear[1].transfer_stack(slot))
    return false
  end
  gear.destroy()
  return true
end
return housing
