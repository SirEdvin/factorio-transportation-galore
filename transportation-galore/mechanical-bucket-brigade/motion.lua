local direct = require('mechanical-bucket-brigade.contact')
local cfg = require('mechanical-bucket-brigade.settings')
local ports = require('mechanical-bucket-brigade.ports')
local display = require('mechanical-bucket-brigade.display')
local cargo = require('mechanical-bucket-brigade.cargo')
local dispatch = require('mechanical-bucket-brigade.dispatch')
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
  script.on_nth_tick(10, b and (b.enabled and next(b.due) or next(b.salvage)) and tick or nil)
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
  if storage.brigade.enabled and not next(due) then script.on_nth_tick(10, tick) end
  due[at] = due[at] or {}
  due[at][n.id], n.due = n, at
end

function motion.wake(n)
  if storage.brigade.enabled and not n.pair and not n.ready and ports.live(n) then
    schedule(n, following(game.tick, cadence(n)))
  end
end

local function reset(n, now, beat)
  n.ready = now + beat
  schedule(n, n.ready)
  display.pose(n)
end

function motion.cancel(n)
  local pair = n.pair
  if not pair then return end
  local a, b = pair.a, pair.b
  unschedule(a)
  a.pair = nil
  if b then b.pair = nil end
  for _, peer in ipairs{a, b} do
    if peer.entity.valid and peer.slot.valid then
      display.pose(peer)
      if peer == a and pair.coupled and not (pair.direct and pair.direct.pick) then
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
  if pair.direct then
    pair.coupled = ports.live(a) and direct.transfer(a,pair.direct)
    if not pair.coupled then display.status(a,'changed')
    elseif pair.direct.point then dispatch.advance(a,pair.direct.pick and 'take' or 'put',pair.direct.point) end
    display.pose(a)
    schedule(a,pair.finish)
    return
  end
  if pair.outlet and not dispatch.connected(pair) or not pair.outlet and not ports.connected(a,b,d)
      or not cargo.loaded(a) or cargo.loaded(b)
      or not cfg.matches(pair.allow,a) or a.fluid and b.mode == 'unload' then
    motion.cancel(a)
    return
  end
  if a.fluid then
    b.fluid,a.fluid = a.fluid,nil
  elseif not a.slot.swap_stack(b.slot) then
    motion.cancel(a)
    return
  end
  pair.coupled = true
  if pair.outlet then
    dispatch.advance(a,'put',pair.outlet)
    dispatch.advance(b,'take',pair.inlet)
  end
  if a.mode == 'split' then a.turn = (d + 8 - a.entity.direction) % 16 end
  if b.mode == 'merge' then b.turn = (d - b.entity.direction) % 16 end
  display.pose(a)
  display.pose(b)
  display.sound('latch', a, b)
  schedule(a, pair.finish)
end

local function book(a, b, d, now, allow)
  unschedule(a)
  unschedule(b)
  local beat = cadence(a)
  local pair = {a = a, b = b, direction = d, allow = allow, beat = beat, finish = now + beat}
  a.pair, b.pair = pair, pair
  a.drive.energy, b.drive.energy = a.drive.energy - cost, b.drive.energy - cost
  schedule(a, now + beat / 2)
  display.status(a)
  display.status(b)
  display.pose(a)
  display.pose(b)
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
      or cargo.loaded(target) or n.fluid and target.mode == 'unload' then return false end
  local allow
  if n.mode == 'split' then
    allow = n.cfg[side == 12 and 'left' or 'right']
    if not cfg.matches(allow,n) then return false end
  end
  if closed(n, side) or n.drive.energy < cost or target.drive.energy < cost then
    schedule(n, now + 3*cadence(n))
    return false
  end
  local previous = offers[target]
  if not previous or (d+8-target.entity.direction)%16 == target.turn then
    if previous then schedule(previous.source, now+cadence(n)) end
    offers[target] = {source = n, direction = d, allow = allow}
  else
    schedule(n, now+cadence(n))
  end
  return true
end

local function stroke(n, pick, now, beat, plan)
  plan = plan or n.drive.energy >= cost and direct.plan(n,pick)
  if not plan then
    display.status(n,n.drive.energy < cost and 'power' or pick and 'no-source' or 'no-room')
    schedule(n,now+3*beat)
    return
  end
  unschedule(n)
  n.pair = {a=n, direct=plan, beat=beat, finish=now+beat}
  n.drive.energy = n.drive.energy-cost
  schedule(n,now+beat/2)
  display.status(n)
  display.sound('lift',n,n)
  display.pose(n)
end

local function service(n, now, senders)
  if not ports.live(n) then return end
  local beat = cadence(n)
  local slot = n.slot
  if n.unloading then
    n.unloading = nil
    reset(n, now, beat)
    return
  elseif n.cfg.pick and not cargo.loaded(n) then
    stroke(n,true,now,beat)
  elseif n.cfg.drop and cargo.loaded(n) then
    stroke(n,false,now,beat)
  elseif n.mode == 'load' and not cargo.loaded(n) then
    direct.load(n,n.buffer)
    -- Staging occupies the receiving beat, even for a direct station pair.
    if slot.valid_for_read then n.ready = now + beat end
    schedule(n, n.ready or now + 3*beat)
  elseif n.mode == 'unload' and slot.valid_for_read then
    n.buffer.transfer_from_stack(slot)
    if not slot.valid_for_read then
      n.unloading, n.ready = true, now + beat
    end
    schedule(n, n.ready or now + 3*beat)
  elseif cargo.loaded(n) then
    senders[n] = true
  else
    -- An empty input wakes exactly its possible suppliers, including both merge offers.
    for _, source in pairs(n.inputs) do
      if not source.pair and not source.ready and ports.live(source) and cargo.loaded(source) then
        senders[source] = true
      end
    end
  end
  if slot.valid_for_read and slot.spoil_tick > 0 then
    schedule(n, following(math.max(now, slot.spoil_tick), beat))
  end
  display.pose(n)
end

local function boundary(list, now)
  local work, senders, offers = {}, {}, {}
  for _, n in pairs(list) do
    local pair = n.pair
    -- One alarm may contain a slow contact and a fast completion.
    if pair and now < pair.finish then
      contact(pair)
    elseif pair and pair.direct then
      n.pair = nil
      if pair.coupled and not pair.direct.pick then reset(n,now,pair.beat)
      else work[n] = true end
    elseif pair then
      local b = pair.b
      n.pair, b.pair = nil, nil
      if ports.live(n) then reset(n, now, pair.beat or 40) end
      work[b] = true
    else
      n.ready = nil
      work[n] = true
    end
  end
  local explicit={}
  for n in pairs(work) do
    if n.mode=='crane' then explicit[n]=true;display.pose(n) else service(n, now, senders) end
  end
  if next(explicit) then dispatch.run(explicit,now,cost,cadence,schedule,book,stroke) end
  for n in pairs(senders) do
    local ok
    if n.mode == 'split' then
      ok = offer(n,n.turn,offers,now) or offer(n,16-n.turn,offers,now)
    else
      ok = offer(n,0,offers,now)
    end
    if not ok then display.status(n,n.mode == 'split' and 'blocked-branch' or 'blocked') end
  end
  -- Loaded senders and empty receivers are disjoint in this snapshot.
  for target, choice in pairs(offers) do book(choice.source, target, choice.direction, now, choice.allow) end
end

tick = function(event)
  local b, now = storage.brigade, event.tick
  local list = b.enabled and b.due[now]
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

-- Freeze paid strokes in place. Move their deadlines together onto the next service boundary.
function motion.enable(enabled)
  local b = storage.brigade
  if b.enabled == enabled then return end
  b.enabled = enabled
  local now = game.tick-game.tick%10
  if enabled and b.paused then
    local delta = now-b.paused
    local due = {}
    for t,list in pairs(b.due) do
      due[t+delta] = list
      for _,n in pairs(list) do
        n.due = t+delta
        if n.ready then n.ready = n.ready+delta end
        if n.pair then n.pair.finish = n.pair.finish+delta end
      end
    end
    b.due,b.paused = due,nil
  elseif not enabled then b.paused = now end
end

function motion.stop(n)
  motion.cancel(n)
  unschedule(n)
  n.ready, n.unloading = nil, nil
end

return motion
