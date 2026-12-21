local cargo = {}
local chest = defines.inventory.chest

function cargo.helper(owner, kind)
  local e = assert(owner.surface.create_entity{name = 'tg-brigade-' .. kind,
    position = owner.position, force = owner.force, create_build_effect_smoke = false})
  e.operable, e.destructible, e.minable_flag = false, false, false
  return e
end

function cargo.load(n)
  local slot = n.slot
  for i = 1, #n.buffer do
    local stack = n.buffer[i]
    if stack.valid_for_read and (not slot.valid_for_read or
        (slot.name == stack.name and slot.quality == stack.quality)) then
      local limit = math.min(30, stack.prototype.stack_size)
      local amount = limit - (slot.valid_for_read and slot.count or 0)
      -- Native transfer also checks metadata and computes merged freshness.
      slot.transfer_stack(stack, math.min(stack.count, amount))
      if not slot.valid_for_read or slot.count >= limit then break end
    end
  end
end

-- One whole real stack per drop. A refusal leaves the native slot and spoil clock intact.
function cargo.drop(bucket)
  if not bucket.valid then return true end
  local stack = bucket.get_inventory(chest)[1]
  if stack.valid_for_read then
    local remaining = stack.count
    local drops = bucket.surface.spill_item_stack{position = bucket.position, stack = stack,
      allow_belts = false, drop_full_stack = true, enable_looted = true,
      max_radius = 8, use_start_position_on_failure = false}
    for _, drop in pairs(drops) do remaining = remaining - drop.stack.count end
    if remaining > 0 then
      stack.count = remaining
      return false
    end
    if stack.valid_for_read then stack.clear() end
  end
  bucket.destroy()
  return true
end

local function recover(bucket, buffer)
  local stack = bucket.get_inventory(chest)[1]
  if buffer and stack.valid_for_read then buffer.transfer_from_stack(stack) end
  if not cargo.drop(bucket) then
    local p = bucket.position
    storage.brigade.salvage[bucket.unit_number] = bucket
    bucket.force.print({'tg-brigade.salvage', p.x, p.y, bucket.surface.name})
  end
end

function cargo.remove(n, buffer)
  if n.drive.valid then n.drive.destroy() end
  if n.bucket.valid then recover(n.bucket, buffer) end
  -- Mining already collects the public chest. Rescue its contents before death/script removal.
  if not buffer and n.entity.valid and n.buffer and n.buffer.valid then
    for i = 1, #n.buffer do
      if n.buffer[i].valid_for_read then
        local box = cargo.helper(n.entity, 'bucket')
        assert(box.get_inventory(chest)[1].swap_stack(n.buffer[i]))
        recover(box)
      end
    end
  end
end

return cargo
