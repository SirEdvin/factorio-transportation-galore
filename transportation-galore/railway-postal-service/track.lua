local display = require('railway-postal-service.display')
local on_tick = require('on-tick')
local net = require('railway-postal-service.network')
local cargo = require('railway-postal-service.cargo')
local track = {}
local hosts = require('railway-postal-service.hosts')
local wires = defines.wire_connector_id
local function signal(e, name)
  return e.get_signal({type='virtual',name=name}, wires.circuit_red, wires.circuit_green)
end

function track.wired(e)
  local red = e.get_wire_connector(wires.circuit_red,false)
  local green = e.get_wire_connector(wires.circuit_green,false)
  return (red and red.real_connection_count>0) or (green and green.real_connection_count>0) or false
end

function track.permitted(a)
  return not track.wired(a.entity) or (signal(a.entity,'signal-red')<=0 and
    (not a.green or signal(a.entity,'signal-green')>0))
end

local function exact(e, point, horizontal)
  return e.position.x == point.x and e.position.y == point.y and e.direction%8 == (horizontal and 4 or 0)
end

function track.target(e, high)
  local d = display.directions[e.direction]
  if not d then return end
  local point = {x=e.position.x+3*d[1], y=e.position.y+3*d[2]}
  local horizontal = d[1]==0
  local layers = {}
  for _, r in pairs(e.surface.find_entities_filtered{position=point, radius=.1,
      type={'straight-rail','elevated-straight-rail','entity-ghost'}, force=e.force}) do
    local ghost = r.type=='entity-ghost'
    local kind = ghost and r.ghost_type or r.type
    if (kind=='straight-rail' or kind=='elevated-straight-rail') and exact(r,point,horizontal) then
      layers[kind=='elevated-straight-rail'] = r
    end
  end
  if high==nil then high = not layers[false] and layers[true]~=nil end
  local rail = layers[high]
  if not rail then return end
  local key = table.concat({e.surface_index,point.x,point.y,high and 1 or 0},':')
  local owner = storage.postal.points[key]
  if owner and owner.entity.valid and owner.entity ~= e then return end
  return {key=key, point=point, high=high, horizontal=horizontal, rail=rail}
end

-- Cache rail references, not occupancy. A signal can split either approach into several blocks.
local function approaches(a)
  a.approach = a.entity.surface.find_entities_filtered{position=a.point, radius=11,
    type={'straight-rail','elevated-straight-rail','curved-rail-a','curved-rail-b',
      'elevated-curved-rail-a','elevated-curved-rail-b','half-diagonal-rail','elevated-half-diagonal-rail','rail-ramp'}}
end

local function bind(a, r)
  if a.rail and a.rail.valid then return end
  if r.type=='entity-ghost' then return end
  local p = storage.postal
  a.rail, a.registration_rail = r, script.register_on_object_destroyed(r)
  p.rails[a.registration_rail] = a
  approaches(a)
  display.pose(a)
end

function track.detach(a)
  local p = storage.postal
  if a.key and p.points[a.key]==a then p.points[a.key] = nil end
  if a.registration_rail then p.rails[a.registration_rail] = nil end
  a.rail, a.key, a.registration_rail = nil,nil,nil
  a.near, a.approach = {}, {}
  display.clear(a)
end

function track.place(a, target)
  if a.key==target.key and a.rail==target.rail then display.pose(a,next(a.near)~=nil); return end
  track.detach(a)
  a.key, a.point, a.high, a.horizontal = target.key, target.point, target.high, target.horizontal
  storage.postal.points[a.key] = a
  bind(a, target.rail)
  display.pose(a)
end

function track.built(r)
  local p = storage.postal
  if not next(p.arms) then return end
  for _, e in pairs(r.surface.find_entities_filtered{position=r.position,radius=16,name='tg-postal-station'}) do
    local a = p.arms[e.unit_number]
    if a and a.key then
      if a.rail and a.rail.valid then approaches(a)
      elseif r.force==e.force and r.type==(a.high and 'elevated-straight-rail' or 'straight-rail')
          and exact(r,a.point,a.horizontal) then bind(a,r) end
    end
  end
end

function track.lost(reg)
  local p = storage.postal
  local a = p.rails[reg]
  p.rails[reg] = nil
  if a and a.registration_rail==reg then
    a.rail, a.registration_rail, a.near, a.approach = nil, nil, {}, {}
    if a.entity.valid then display.pose(a) end
  end
end

local function occupied(a)
  if a.rail.trains_in_block>0 then return true end
  for _, r in pairs(a.approach) do if r.valid and r.trains_in_block>0 then return true end end
end

local function on_track(a, e)
  -- The live collision layer belongs to this carriage, even on a train spanning a ramp.
  local mask = a.high and 'elevated_train' or 'train'
  local matched = false
  for _, stock in pairs(e.surface.find_entities_filtered{position=e.position, name=e.name, collision_mask=mask}) do
    if stock==e then matched = true; break end
  end
  if not matched then return false end
  local found = false
  for _, rail in pairs(e.train.get_rails()) do
    if rail==a.rail then found = true
    elseif rail.type==(a.high and 'straight-rail' or 'elevated-straight-rail') and exact(rail,a.point,a.horizontal) then
      -- A transition mask may include both layers. Never guess from train membership alone.
      for _, stock in pairs(e.surface.find_entities_filtered{position=e.position, name=e.name,
          collision_mask=a.high and 'train' or 'elevated_train'}) do if stock==e then return false end end
    end
  end
  return found
end

-- Sweep the two hook positions in travel order, even if a tick spans both.
local function sample(a, w, reach)
  local e, point = w.entity, a.point
  local x,y = e.position.x-point.x, e.position.y-point.y
  local pos, side = a.horizontal and x or y, a.horizontal and y or x
  if math.abs(pos)>10 or math.abs(side)>3 then a.near[w.id]=nil; return reach end
  local pair = a.near[w.id]
  local gap = display.hook_offset
  if not pair then
    pair = {position=pos, latched=math.abs(pos)<=gap}
    a.near[w.id] = pair
  end
  local before = pair.position
  pair.position = pos
  if math.abs(pos)>3 then pair.latched, pair.pending = false,nil end
  if pair.latched or pos==before or math.abs(pos)>3.5 then return reach end
  local dir = pos>before and 1 or -1
  if pair.pending and pair.pending~=dir then pair.latched=true; return reach end
  local from, to = before*dir, pos*dir
  if from>=gap then return reach end
  local facing = cargo.side(e,a.entity.position)
  local angle = (e.orientation + (a.horizontal and 0 or .25))%.5
  local ready = w.sides[facing] and math.abs(side)<=.24 and math.abs(angle-.25)<=.05
    and a.remaining==0 and a.slot.valid_for_read==(a.mode=='send') and net.covered(w,a.address)
    and not a.rail.to_be_deconstructed() and not a.entity.to_be_deconstructed() and not e.to_be_deconstructed()
    and w.scope==a.scope and e.force==a.entity.force and a.rail.force==e.force
    and track.permitted(a)
  if not ready then
    if (from < -gap and to >= -gap) or (from < gap and to >= gap) then pair.latched=true end
    return reach
  end
  local forward = (e.orientation + (a.horizontal and 0 or -.25))%1 < .5
  local first = forward==(dir>0) and facing or facing+1
  local second = first==facing and facing+1 or facing
  local leading = from < -gap and cargo.matches(a,w,first)
  local at = leading and -gap or gap
  if not leading and from < -gap and to >= -gap then pair.pending = dir end
  local eligible = leading or cargo.matches(a,w,second)
  if from < at and to >= at then
    pair.latched = true
    if eligible and e.speed~=0 and to-from<=1.8 and on_track(a,e) then
      cargo.exchange(a,w,leading and first or second)
    end
  elseif eligible and to<at and e.speed~=0 then
    reach = math.max(reach, math.min(8, math.floor((3.5-(at-to))*4)))
  end
  return reach
end

local function service(a, scan)
  local p = storage.postal
  if not a.entity.valid then p.active[a.id]=nil; return end
  local watching = next(a.near)~=nil
  local remaining = a.remaining
  if remaining>0 then a.remaining = remaining-1 end
  local reach = 0
  if a.rail and a.rail.valid then
    for id in pairs(a.near) do
      local w = p.nodes[id]
      if w and w.entity.valid and w.entity.surface==a.entity.surface then reach=sample(a,w,reach)
      else a.near[id]=nil end
    end
    if scan and occupied(a) then
      -- Five ticks at vanilla rocket/nuclear speed leave a sample before the line.
      for _, e in pairs(a.entity.surface.find_entities_filtered{position=a.point,radius=10,
          name=hosts,force=a.entity.force}) do
        local w = p.nodes[e.unit_number]
        if w and w.rack.valid and not a.near[w.id] then reach=sample(a,w,reach) end
      end
    end
  elseif watching then a.near = {} end
  local near = next(a.near)~=nil
  if a.remaining>0 then reach=0 end
  local bag_changed = scan and a.mode=='send' and a.rail and a.rail.valid
    and (a.art.bag~=nil)~=a.slot.valid_for_read
  if remaining~=a.remaining or watching~=near or bag_changed or reach~=(a.reach or 0) then
    a.reach = reach
    display.pose(a,near)
  end
  p.active[a.id] = (near or a.remaining>0) and a or nil
end

local function tick(event)
  local t, p = event.tick, storage.postal
  cargo.spoil(t)
  if p.enabled and t%5~=0 then
    for _, a in pairs(p.active) do service(a,false) end
  end
  track.listen()
end

local function scan()
  local p = storage.postal
  for _, a in pairs(p.arms) do service(a,p.wagons>0) end
  track.listen()
end

local function maintenance()
  local p = storage.postal
  for _, player in pairs(game.connected_players) do
    for _, w in pairs(p.alerts) do net.alert(w,player) end
  end
  for id, box in pairs(p.salvage) do
    if box.valid then cargo.drop(box) end
    if not box.valid then p.salvage[id]=nil end
  end
  track.listen()
end

local fast, slow, upkeep
function track.listen()
  local p = storage.postal
  if not p then return end
  local active = p.enabled and next(p.active)~=nil
  local f = active or next(p.due)~=nil
  local s = p.enabled and (active or (p.wagons>0 and next(p.arms)~=nil))
  local u = next(p.alerts)~=nil or next(p.salvage)~=nil
  if f~=fast then fast=f; on_tick('postal',f and tick or nil) end
  if s~=slow then slow=s; script.on_nth_tick(5,s and scan or nil) end
  if u~=upkeep then upkeep=u; script.on_nth_tick(180,u and maintenance or nil) end
end

return track
