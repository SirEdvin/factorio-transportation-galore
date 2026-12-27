local direct = require('mechanical-bucket-brigade.contact')
local cfg = require('mechanical-bucket-brigade.settings')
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
  if storage.brigade.enabled and not n.pair and not n.ready and cfg.live(n) then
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
        peer.ready = pair.finish + (pair.beat)
        schedule(peer, peer.ready)
      else
        motion.wake(peer)
      end
    end
  end
end

local function contact(pair)
  local a, b = pair.a, pair.b
  if pair.direct then
    pair.coupled = cfg.live(a) and direct.transfer(a,pair.direct)
    if not pair.coupled then display.status(a,'changed')
    else dispatch.advance(a,pair.direct.pick and 'take' or 'put',pair.direct.point) end
    display.pose(a)
    schedule(a,pair.finish)
    return
  end
  if not dispatch.connected(pair) then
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
  dispatch.advance(a,'put',pair.outlet)
  dispatch.advance(b,'take',pair.inlet)
  display.pose(a)
  display.pose(b)
  display.sound('latch', a, b)
  schedule(a, pair.finish)
end

local function book(a, b, now)
  unschedule(a)
  unschedule(b)
  local beat = cadence(a)
  local pair = {a = a, b = b, beat = beat, finish = now + beat}
  a.pair, b.pair = pair, pair
  a.drive.energy, b.drive.energy = a.drive.energy - cost, b.drive.energy - cost
  schedule(a, now + beat / 2)
  display.status(a)
  display.status(b)
  display.pose(a)
  display.pose(b)
  display.sound('lift', a, b)
end

local function stroke(n, now, beat, plan)
  unschedule(n)
  n.pair = {a=n, direct=plan, beat=beat, finish=now+beat}
  n.drive.energy = n.drive.energy-cost
  schedule(n,now+beat/2)
  display.status(n)
  display.sound('lift',n,n)
  display.pose(n)
end

local function boundary(list, now)
  local work = {}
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
      if cfg.live(n) then reset(n, now, pair.beat) end
      work[b] = true
    else
      n.ready = nil
      work[n] = true
    end
  end
  for n in pairs(work) do display.pose(n) end
  if next(work) then dispatch.run(work,now,cost,cadence,schedule,book,stroke) end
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
  n.ready = nil
end

return motion
