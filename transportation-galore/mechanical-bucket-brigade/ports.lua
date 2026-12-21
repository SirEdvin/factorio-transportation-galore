local display = require('mechanical-bucket-brigade.display')
local ports = {}
local dx = {[0] = 0, [4] = 6, [8] = 0, [12] = -6}
local dy = {[0] = -6, [4] = 0, [8] = 6, [12] = 0}

function ports.live(n)
  return n.entity.valid and n.slot.valid and n.drive.valid and not n.entity.to_be_deconstructed()
end

local function sends(n, d)
  if n.mode == 'unload' then return false end
  if n.mode == 'split' then return (d - n.entity.direction) % 8 == 4 end
  return d == n.entity.direction
end

local function accepts(n, d)
  local relative = (d - n.entity.direction) % 16
  if n.mode == 'arm' then return relative ~= 0 end
  if n.mode == 'merge' then return relative == 4 or relative == 12 end
  return n.mode ~= 'load' and relative == 8
end

local function aligned(a, b, d)
  local x, y = a.entity, b.entity
  return ports.live(a) and ports.live(b) and x.force == y.force and x.surface == y.surface
    and x.position.x + dx[d] == y.position.x and x.position.y + dy[d] == y.position.y
    and sends(a, d) and accepts(b, (d + 8) % 16)
end

function ports.connected(a, b, d)
  return a.outputs[d] == b and aligned(a, b, d)
end

-- Only positions occupied by real machines are indexed. Direction never affects adjacency.
function ports.attach(n)
  local p = n.entity.position
  for d = 0, 12, 4 do
    local x, y = p.x + dx[d], p.y + dy[d]
    for _, entity in pairs(n.entity.surface.find_entities_filtered{position = {x, y}, type = 'container'}) do
      local other = storage.brigade.nodes[entity.unit_number]
      if other and other.entity.position.x == x and other.entity.position.y == y then
        n.near[d], other.near[(d+8)%16] = other, n
      end
    end
  end
end

-- Rebuild the affected *inputs*, including competing senders on the other side of a corner.
function ports.refresh(n, detach, wake, enabled)
  local affected = {[n] = true}
  for d, peer in pairs(n.near) do
    affected[peer] = true
    if detach and peer.near[(d+8)%16] == n then peer.near[(d+8)%16] = nil end
  end
  if detach then n.near = {} end
  local changed = {}
  for target in pairs(affected) do
    changed[target] = true
    for d, source in pairs(target.inputs) do
      local output = (d+8)%16
      if source.outputs[output] == target then source.outputs[output] = nil end
      changed[source] = true
    end
    target.inputs = {}
    local count = 0
    for d, source in pairs(target.near) do
      if aligned(source, target, (d+8)%16) then
        target.inputs[d] = source
        count = count + 1
      end
    end
    target.conflict = target.mode == 'arm' and count > 1
    if target.conflict then target.inputs = {} end
    for d, source in pairs(target.inputs) do
      source.outputs[(d+8)%16] = target
      changed[source] = true
    end
  end
  for peer in pairs(changed) do
    if peer.entity.valid and not (detach and peer == n) then
      display.ports(peer, enabled)
      wake(peer)
    end
  end
end

return ports
