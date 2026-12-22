local net=require('domesticated-cargo-biters.network')
local cargo={}
local chest=defines.inventory.chest
local function count(s) return s.valid_for_read and s.count or 0 end
function cargo.move(to,from,amount)
  local before=count(from)
  if amount>0 and before>0 then to.transfer_stack(from,math.min(before,amount)) end
  return before-count(from)
end
-- Script inventories have no world position for hatch/explosion effects, even inside another item.
function cargo.safe(s)
  local p=s.prototype
  local seen={}
  while p and not seen[p.name] do
    if p.spoil_to_trigger_result then return false end
    seen[p.name]=true
    p=p.spoil_result
  end
  if s.is_item_with_inventory then
    local inv=s.get_inventory(defines.inventory.item_main)
    if inv then for i=1,#inv do if inv[i].valid_for_read and not cargo.safe(inv[i]) then return false end end end
  end
  return true
end
function cargo.capacity(force)
  if force.technologies['tg-biter-capacity'].researched then return 240000,48 end
  return 120000,24
end
function cargo.matches(s,f) return s.valid_for_read and s.name==f.name and s.quality.name==f.quality end
function cargo.pick(w,j,amount)
  local src,bag=j.src.inv,w.bag or game.create_inventory(12)
  local cap,limit=cargo.capacity(w.home.force)
  local total,slot=0,1
  j.slots={}
  for i=1,#src do
    local s=src[i]
    if cargo.matches(s,j.f) and cargo.safe(s) then
      while slot<=#bag and bag[slot].valid_for_read do slot=slot+1 end
      if slot>#bag then break end
      local count_before=bag.get_item_count()
      local fit=math.floor((cap-bag.weight)/math.max(1,s.prototype.weight))
      if count_before==0 then fit=math.max(fit,1) end
      fit=math.min(fit,limit-count_before,amount-total)
      if fit<=0 then break end
      local taken=cargo.move(bag[slot],s,fit)
      if bag.weight>cap and count_before+taken>1 then
        -- Equipment and nested inventories can make a stack heavier than its prototype.
        assert(cargo.move(s,bag[slot],taken)==taken)
        if count_before>0 then break end
        taken=cargo.move(bag[slot],s,1)
      end
      if taken>0 then
        j.slots[#j.slots+1]=slot
        total=total+taken
        if total==amount then break end
      end
    end
  end
  if bag.is_empty() then bag.destroy(); w.bag=nil else w.bag=bag end
  return total
end
-- Entries never share a slot, even for identical goods from different loaders.
function cargo.held(w,j)
  local left=0
  for i=#j.slots,1,-1 do
    local s=w.bag[j.slots[i]]
    if not s.valid_for_read then table.remove(j.slots,i)
    elseif cargo.matches(s,j.f) then left=left+s.count end
  end
  return left
end
function cargo.give(w,j,inv,limit)
  local moved=0
  for _,slot in ipairs(j.slots) do
    local s=w.bag[slot]
    if s.valid_for_read and not limit then moved=moved+inv.transfer_from_stack(s)
    elseif cargo.matches(s,j.f) and moved<limit then
      if s.count<=limit-moved then moved=moved+inv.transfer_from_stack(s)
      else
        for i=1,inv.get_bar()-1 do
          moved=moved+cargo.move(inv[i],s,limit-moved)
          if moved==limit then break end
        end
      end
    end
  end
  cargo.held(w,j)
  return moved
end
function cargo.empty(inv,target)
  target.transfer_from_inventory(inv)
  return inv.is_empty()
end
function cargo.worker(inv,hp,energy)
  local s=assert(inv.find_empty_stack())
  assert(s.set_stack{name='tg-biter-worker',count=1})
  s.tags={hp=hp,energy=energy}
end
local function unregister(o)
  local c=storage.colony
  c.regs[o.reg],c.salvage[o.id]=nil,nil
  net.alert(o)
end
local function register(e,hidden)
  local c=storage.colony
  e.destructible=false
  if hidden then e.minable_flag,e.operable=false,false end
  local o={entity=e,id=e.unit_number,reg=script.register_on_object_destroyed(e),hidden=hidden,inv=e.get_inventory(chest)}
  c.regs[o.reg],c.salvage[o.id]=o,o
  return o
end
-- Park every remainder on the original surface, including when a wreck won't fit.
function cargo.cache(surface,pos,force)
  return register(assert(surface.create_entity{name='tg-biter-cache',position=pos,force=force,create_build_effect_smoke=false}),true)
end
function cargo.expose(o,buffer)
  if buffer and buffer.valid then cargo.empty(o.inv,buffer) end
  if not o.inv.is_empty() then
    local e=o.entity
    local pos=e.surface.find_non_colliding_position('tg-biter-wreck',e.position,4,.5,true)
    if pos and e.surface.can_place_entity{name='tg-biter-wreck',position=pos,force=e.force} then
      local box=e.surface.create_entity{name='tg-biter-wreck',position=pos,force=e.force,create_build_effect_smoke=false}
      if box then
        local wreck=register(box,false)
        cargo.empty(o.inv,wreck.inv)
        net.alert(wreck,'wreck')
      end
    end
  end
  if not o.inv.is_empty() then net.alert(o,'cache'); return end
  unregister(o); o.entity.destroy()
end
function cargo.removed(o,buffer)
  unregister(o)
  if not buffer and o.inv.valid and not o.inv.is_empty() then
    local e=o.entity
    local cache=cargo.cache(e.surface,e.position,e.force)
    assert(cargo.empty(o.inv,cache.inv))
    cargo.expose(cache)
  end
end
return cargo
