local cargo = {}
local chest = defines.inventory.chest

function cargo.helper(e, role)
  local h = assert(e.surface.create_entity{name='tg-beetle-'..role,force=e.force,position=e.position,
    create_build_effect_smoke=false})
  h.operable,h.minable_flag,h.destructible = false,false,false
  return h
end

function cargo.count(s) return s.valid_for_read and s.count or 0 end
local count = cargo.count

function cargo.matches(s,f)
  if not f then return true end
  if not s.valid_for_read or s.name~=f.name then return false end
  if not f.quality then return true end
  local a,b,op = s.quality.level,prototypes.quality[f.quality].level,f.comparator
  if op=='=' then return s.quality.name==f.quality end
  if op=='!=' then return s.quality.name~=f.quality end
  return op=='>' and a>b or op=='<' and a<b or op=='>=' and a>=b or op=='<=' and a<=b
end

local function same(a,b) return a.name==b.name and a.quality==b.quality end

-- Only fragmented loads need a trial merge. Ask the engine about metadata,
-- not just name/quality. Never keep a preview past this call.
local function batch(n,slot)
  local inv,cfg = n.inv,n.cfg
  local first = count(slot)
  local limit=cfg.full and n.capacity or cfg.limit
  if first>0 and (first>=math.min(n.capacity,slot.prototype.stack_size) or not cargo.matches(slot,cfg.filter)) then return end
  for i=1,#inv do
    local source = inv[i]
    if source.valid_for_read and (first==0 or same(source,slot)) and cargo.matches(source,cfg.filter) then
      local cap = math.min(n.capacity,source.prototype.stack_size)
      local minimum = cfg.pass and first+1 or math.min(cap,math.max(first+1,limit))
      if first==0 and source.count>=minimum then return i,cap end
      local trial = game.create_inventory(2)
      if first>0 then trial[1].set_stack(slot) end
      for j=i,#inv do
        local part = inv[j]
        if part.valid_for_read and same(source,part) then
          trial[2].set_stack(part)
          trial[1].transfer_stack(trial[2],cap-count(trial[1]))
          if count(trial[1])>=minimum then trial.destroy(); return i,cap end
        end
      end
      trial.destroy()
    end
  end
  if first<limit then return false end
end

local function move(dst,src,limit)
  local before = src.count
  dst.transfer_stack(src,math.min(before,limit))
  return before-count(src)
end

-- nil: incompatible or finished, false: backpressure, true: service available.
function cargo.visit(n,s,commit)
  local inv,cfg = n.inv,n.cfg
  if n.role=='loader' then
    local index,cap = batch(n,s)
    if not index or not commit then return index end
    for i=index,#inv do
      local part = inv[i]
      if part.valid_for_read and (not s.valid_for_read or same(part,s)) and cargo.matches(part,cfg.filter) then
        move(s,part,cap-count(s))
        if count(s)==cap then break end
      end
    end
    return
  end
  if not s.valid_for_read or not cargo.matches(s,cfg.filter) then return end
  local amount = s.count
  if cfg.limit>0 then
    local f = cfg.filter or {name=s.name,quality=s.quality.name}
    amount = math.min(amount,cfg.limit-inv.get_item_count_filtered(f))
  end
  if amount<=0 or not inv.can_insert(s) then return false end
  if not commit then return true end
  for i=1,inv.get_bar()-1 do
    local dst = inv[i]
    if not dst.valid_for_read or same(dst,s) then amount=amount-move(dst,s,amount) end
    if not s.valid_for_read or amount==0 then break end
  end
  if s.valid_for_read then return false end
end

function cargo.drop(box,buffer)
  if not box.valid then return end
  local inv = box.get_inventory(chest)
  for i=1,#inv do
    local s = inv[i]
    if buffer and s.valid_for_read then buffer.transfer_from_stack(s) end
    if s.valid_for_read then
      local left=s.count
      for _,item in pairs(box.surface.spill_item_stack{position=box.position,stack=s,enable_looted=true,
        allow_belts=false,drop_full_stack=true,max_radius=8,use_start_position_on_failure=false}) do
        left=left-item.stack.count
      end
      if left>0 then s.count=left elseif s.valid_for_read then s.clear() end
    end
  end
  local pending,id = storage.couriers.salvage,box.unit_number
  if inv.is_empty() then pending[id]=nil; box.destroy()
  elseif not pending[id] then
    pending[id]=box
    box.force.print({'tg-beetle.salvage',box.position.x,box.position.y,box.surface.name})
  end
end

function cargo.remove(n,buffer)
  if n.box then cargo.drop(n.box,buffer); return end
  if not n.entity.valid or not n.inv then return end
  -- Native mining already returns the public inventory, not pending ash.
  if not n.ash and (buffer or n.inv.is_empty()) then return end
  local box = cargo.helper(n.entity,'salvage')
  local inv = box.get_inventory(chest)
  if not buffer then
    for i=1,#n.inv do
      if n.inv[i].valid_for_read then assert(inv[i].swap_stack(n.inv[i])) end
    end
  end
  if n.ash then assert(inv.insert(n.ash)==1) end
  cargo.drop(box,buffer)
end
return cargo
