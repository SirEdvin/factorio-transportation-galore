local ports = require('mechanical-bucket-brigade.ports')
local display = require('mechanical-bucket-brigade.display')
local cargo = require('mechanical-bucket-brigade.cargo')
local motion = {}
local cost = 10000
local tick
local function cadence(n)
  return n.entity.force.technologies['tg-brigade-speed'].researched and 20 or 40
end
local function following(t, beat) return t - t % beat + beat end

-- Only the sender owns the alarm for a booked pair. No walking the registry on a beat.
function motion.listen()
  local b = storage.brigade
  script.on_nth_tick(10, b and (next(b.due) or next(b.salvage)) and tick or nil)
end

local function unschedule(n)
  if not n.due then return end
  local due = storage.brigade.due
  local list = due[n.due]
  list[n.id] = nil
  if not next(list) then due[n.due] = nil end
  n.due = nil
end

local function schedule(n, at)
  if n.due and n.due <= at then return end
  unschedule(n)
  local due = storage.brigade.due
  if not next(due) then script.on_nth_tick(10, tick) end
  due[at] = due[at] or {}
  due[at][n.id], n.due = n, at
end

function motion.wake(n)
  if storage.brigade.enabled and not n.pair and not n.ready and ports.live(n) then
    schedule(n, following(game.tick, cadence(n)))
  end
end

local function reset(n, now, beat, direction)
  n.ready = now + beat
  schedule(n, n.ready)
  display.pose(n, 'reset', direction, beat)
end

function motion.cancel(n)
  local pair = n.pair
  if not pair then return end
  local a, b = pair.a, pair.b
  unschedule(a)
  a.pair, b.pair = nil, nil
  for _, peer in ipairs{a, b} do
    if peer.entity.valid and peer.slot.valid then
      display.pose(peer, 'idle')
      if peer == a and pair.coupled and storage.brigade.enabled then
        -- Breaking the connection after contact doesn't waive the sender's reset.
        peer.ready = pair.finish + (pair.beat or 40)
        schedule(peer, peer.ready)
      else
        motion.wake(peer)
      end
    end
  end
end

local function contact(pair)
  local a, b, d = pair.a, pair.b, pair.direction
  if not ports.connected(a, b, d) or not a.slot.valid_for_read or b.slot.valid_for_read
      or not a.slot.swap_stack(b.slot) then
    motion.cancel(a)
    return
  end
  pair.coupled = true
  if a.mode == 'split' then a.turn = (d + 8 - a.entity.direction) % 16 end
  if b.mode == 'merge' then b.turn = (d - b.entity.direction) % 16 end
  display.pose(a, 'return', d)
  display.pose(b, 'return', (d+8)%16)
  display.sound('latch', a, b)
  schedule(a, pair.finish)
end

local function book(a, b, d, now)
  unschedule(a)
  unschedule(b)
  local beat = cadence(a)
  local pair = {a = a, b = b, direction = d, beat = beat, finish = now + beat}
  a.pair, b.pair = pair, pair
  a.drive.energy, b.drive.energy = a.drive.energy - cost, b.drive.energy - cost
  schedule(a, now + beat / 2)
  display.pose(a, 'extend', d)
  display.pose(b, 'extend', (d+8)%16)
  display.sound('lift', a, b)
end

local wire = defines.wire_connector_id
local function closed(n, side)
  return n.mode == 'split' and n.entity.get_signal(
    {type = 'virtual', name = side == 12 and 'signal-L' or 'signal-R'},
    wire.circuit_red, wire.circuit_green) > 0
end

local function offer(n, side, offers, now)
  local d = (n.entity.direction + side) % 16
  local target = n.outputs[d]
  if not target or target.pair or target.ready or not ports.connected(n, target, d)
      or target.slot.valid_for_read then return false end
  if closed(n, side) or n.drive.energy < cost or target.drive.energy < cost then
    schedule(n, now + 3*cadence(n))
    return false
  end
  local previous = offers[target]
  if not previous or (d+8-target.entity.direction)%16 == target.turn then
    if previous then schedule(previous.source, now+cadence(n)) end
    offers[target] = {source = n, direction = d}
  else
    schedule(n, now+cadence(n))
  end
  return true
end

local function service(n, now, senders)
  if not ports.live(n) then return end
  local beat = cadence(n)
  local slot = n.slot
  if n.unloading then
    n.unloading = nil
    reset(n, now, beat)
    return
  elseif n.mode == 'load' and not slot.valid_for_read then
    cargo.load(n)
    -- Staging occupies the receiving beat, even for a direct station pair.
    if slot.valid_for_read then n.ready = now + beat end
    schedule(n, n.ready or now + 3*beat)
  elseif n.mode == 'unload' and slot.valid_for_read then
    n.buffer.transfer_from_stack(slot)
    if not slot.valid_for_read then
      n.unloading, n.ready = true, now + beat
    end
    schedule(n, n.ready or now + 3*beat)
  elseif slot.valid_for_read then
    senders[n] = true
  else
    -- An empty input wakes exactly its possible suppliers, including both merge offers.
    for _, source in pairs(n.inputs) do
      if not source.pair and not source.ready and ports.live(source) and source.slot.valid_for_read then
        senders[source] = true
      end
    end
  end
  if slot.valid_for_read and slot.spoil_tick > 0 then
    schedule(n, following(math.max(now, slot.spoil_tick), beat))
  end
  display.pose(n, 'idle')
end

local function boundary(list, now)
  local work, senders, offers = {}, {}, {}
  for _, n in pairs(list) do
    local pair = n.pair
    -- One alarm may contain a slow contact and a fast completion.
    if pair and now < pair.finish then
      contact(pair)
    elseif pair then
      local b = pair.b
      n.pair, b.pair = nil, nil
      if ports.live(n) then reset(n, now, pair.beat or 40, pair.direction) end
      work[b] = true
    else
      n.ready = nil
      work[n] = true
    end
  end
  for n in pairs(work) do service(n, now, senders) end
  for n in pairs(senders) do
    if n.mode == 'split' then
      if not offer(n, n.turn, offers, now) then offer(n, 16-n.turn, offers, now) end
    else
      offer(n, 0, offers, now)
    end
  end
  -- Loaded senders and empty receivers are disjoint in this snapshot.
  for target, choice in pairs(offers) do book(choice.source, target, choice.direction, now) end
end

tick = function(event)
  local b, now = storage.brigade, event.tick
  local list = b.due[now]
  if list then
    b.due[now] = nil
    for _, n in pairs(list) do n.due = nil end
    boundary(list, now)
  end
  if now % 120 == 0 then
    for id, bucket in pairs(b.salvage) do
      if cargo.drop(bucket) then b.salvage[id] = nil end
    end
  end
  if not next(b.due) and not next(b.salvage) then motion.listen() end
end

function motion.stop(n)
  motion.cancel(n)
  unschedule(n)
  n.ready, n.unloading = nil, nil
end

return motion
