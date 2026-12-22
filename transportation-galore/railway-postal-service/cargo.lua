local net = require('railway-postal-service.network')
local display = require('railway-postal-service.display')
local cargo = {}

function cargo.helper(e)
  local helper = assert(e.surface.create_entity{name='tg-postal-rack', position=e.position,
    force=e.force, create_build_effect_smoke=false})
  helper.destructible, helper.operable, helper.minable_flag = false, false, false
  return helper
end

local function cancel(w)
  if not w.due then return end
  local due = storage.postal.due
  due[w.due][w.id] = nil
  if not next(due[w.due]) then due[w.due] = nil end
  w.due = nil
end

function cargo.update(w)
  cancel(w)
  for i=1,4 do
    local stack = w.slots[i]
    if not stack.valid_for_read then w.mail[i] = nil
    elseif stack.spoil_tick > 0 then
      -- Put the native inventory at the wagon before a position-dependent hatch.
      local tick = stack.spoil_tick
      local due = tick > game.tick+1 and tick-1 or game.tick+1
      w.due = math.min(w.due or due, due)
    end
  end
  if w.due then
    local due = storage.postal.due
    due[w.due] = due[w.due] or {}
    due[w.due][w.id] = w
  end
  w.revision = w.revision+1
  net.warn(w)
  display.rack(w)
end

function cargo.spoil(t)
  local jobs = storage.postal.due[t]
  if not jobs then return end
  for _, w in pairs(jobs) do
    if w.entity.valid and w.rack.valid then
      w.rack.teleport(w.entity.position)
      cargo.update(w)
    else cancel(w) end
  end
end

-- First slot of the physical right or left pair. Train velocity can reverse.
function cargo.side(e, point, center)
  local angle = e.orientation*2*math.pi
  local pos = center or e.position
  local lateral = (point.x-pos.x)*math.cos(angle) + (point.y-pos.y)*math.sin(angle)
  if lateral > .04 then return 1 end
  if lateral < -.04 then return 3 end
end

function cargo.matches(a, w, i)
  local slot = w.slots[i]
  if a.mode=='send' then return not slot.valid_for_read end
  return w.mail[i]==a.address and slot.valid_for_read and (not a.filter or slot.name==a.filter)
end

function cargo.exchange(a, w, i)
  if not w.slots[i].swap_stack(a.slot) then return end
  w.mail[i] = a.mode=='send' and a.address or nil
  -- Inserters can empty the station before the hook has returned.
  a.received = a.mode=='receive'
  a.remaining = display.reset_ticks
  w.rack.teleport(w.entity.position)
  cargo.update(w)
end

function cargo.retrieve(player, w, shown, revision)
  local i = shown.index
  if w.revision ~= revision or not w.rack.valid or not w.mail[i] then return end
  local src = w.slots[i]
  local inv = player.character.get_main_inventory()
  if not inv or not src.valid_for_read or src.name~=shown.item or src.count~=shown.count
    or src.quality.name~=shown.quality then return end
  local dest = inv.find_empty_stack{name=src.name,quality=src.quality.name}
  if not dest or not dest.swap_stack(src) then return end
  cargo.update(w)
  return true
end

-- A failed spill keeps its actual stack in an inaccessible-to-inserters box for retry.
function cargo.drop(box, buffer)
  local slots = box.get_inventory(defines.inventory.chest)
  for i=1,#slots do
    local stack = slots[i]
    if buffer and stack.valid_for_read then buffer.transfer_from_stack(stack) end
    if stack.valid_for_read then
      local left = stack.count
      local drops = box.surface.spill_item_stack{position=box.position,stack=stack,enable_looted=true,
        allow_belts=false,drop_full_stack=true,max_radius=8,use_start_position_on_failure=false}
      for _, item in pairs(drops) do left = left-item.stack.count end
      if left>0 then stack.count = left elseif stack.valid_for_read then stack.clear() end
    end
  end
  if slots.is_empty() then box.destroy(); return end
  local salvage = storage.postal.salvage
  if not salvage[box.unit_number] then
    salvage[box.unit_number] = box
    box.force.print({'tg-postal.salvage',box.position.x,box.position.y,box.surface.name})
  end
end

function cargo.remove(n, buffer)
  if n.rack then
    cancel(n)
    net.warn(n, true)
    if n.rack.valid then
      if n.entity.valid then n.rack.teleport(n.entity.position)
      elseif next(n.sides) or not n.slots.is_empty() then
        -- A delayed destruction notice provides no final position. Point at the actual drop.
        local box = n.rack
        box.force.print({'tg-postal.recovered',box.position.x,box.position.y,box.surface.name})
      end
      if next(n.sides) then
        -- All four slots can be occupied. Keep both kits retryable separately from mail.
        local box = cargo.helper(n.rack)
        for _, quality in pairs(n.sides) do
          assert(box.insert{name='tg-postal-rack-kit',quality=quality,count=1}==1)
        end
        cargo.drop(box,buffer)
      end
      cargo.drop(n.rack, buffer)
    end
  else
    -- Native mining already collects the public slot. Death does not.
    if not buffer and n.entity.valid and n.slot.valid_for_read then
      local box = cargo.helper(n.entity)
      assert(box.get_inventory(defines.inventory.chest)[1].swap_stack(n.slot))
      cargo.drop(box)
    end
  end
end

return cargo
