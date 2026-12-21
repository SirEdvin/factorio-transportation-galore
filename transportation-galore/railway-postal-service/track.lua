local display = require('railway-postal-service.display')
local on_tick = require('on-tick')
local net = require('railway-postal-service.network')
local cargo = require('railway-postal-service.cargo')
local track = {}
local wires = defines.wire_connector_id
local function signal(e, name)
  return e.get_signal({type='virtual',name=name}, wires.circuit_red, wires.circuit_green)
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

local function cross(a, w, supplied)
  local e, car = a.entity, w.entity
  if a.remaining>0 or not supplied or not a.address or not a.rail.valid or a.rail.to_be_deconstructed()
    or e.to_be_deconstructed() or car.to_be_deconstructed() or car.force~=e.force or car.surface~=e.surface
    or w.scope~=a.scope or a.rail.force~=e.force or not on_track(a,car)
    or signal(e,'signal-red')>0 or (a.green and signal(e,'signal-green')<=0) then return end
  cargo.exchange(a,w)
end

local function sample(a, w, supplied, reach)
  local e, point = w.entity, a.point
  local x,y = e.position.x-point.x, e.position.y-point.y
  local pos, side = a.horizontal and x or y, a.horizontal and y or x
  if math.abs(pos)>10 or math.abs(side)>3 then a.near[w.id]=nil; return reach end
  local pair = a.near[w.id]
  if not pair then
    pair = {position=pos, latched=pos==0}
    a.near[w.id] = pair
  end
  local before = pair.position
  pair.position = pos
  if math.abs(pos)>3 then pair.latched=false end
  -- Pose only over the postal car, not the locomotive ahead of it. Reuse this
  -- sample; the longest reach wins if two wagons share the approach window.
  if math.abs(side)<=.24 and math.abs(pos)<3.5 then
    reach = math.max(reach, math.min(16, math.floor((3.5-math.abs(pos))*5)))
  end
  if pair.latched or not ((before<0 and pos>=0) or (before>0 and pos<=0)) then return reach end
  pair.latched = true
  local angle = (e.orientation + (a.horizontal and 0 or .25))%.5
  if math.abs(side)>.24 or math.abs(angle-.25)>.05 or e.speed==0 or math.abs(pos-before)>1.8 then return reach end
  cross(a,w,supplied)
  return reach
end

local function service(a, scan)
  local p = storage.postal
  if not a.entity.valid or not a.drive.valid then p.active[a.id]=nil; return end
  local watching = next(a.near)~=nil
  local drive = a.drive
  local supplied = watching and drive.electric_network_id and drive.energy>0
  local remaining = a.remaining
  if remaining>0 then
    a.remaining = math.max(0, a.remaining-drive.energy)
    drive.energy = 0
    if a.remaining==0 then drive.electric_buffer_size = 2 end
  end
  local reach = 0
  if a.rail and a.rail.valid then
    for id in pairs(a.near) do
      local w = p.nodes[id]
      if w and w.entity.valid and w.entity.surface==a.entity.surface then reach=sample(a,w,supplied,reach)
      else a.near[id]=nil end
    end
    if scan and occupied(a) then
      -- Five ticks at vanilla rocket/nuclear speed leave a sample before the line.
      for _, e in pairs(a.entity.surface.find_entities_filtered{position=a.point,radius=10,
          name='tg-postal-wagon',force=a.entity.force}) do
        local w = p.nodes[e.unit_number]
        if w and not a.near[w.id] then reach=sample(a,w,false,reach) end
      end
    end
  elseif watching then a.near = {} end
  local near = next(a.near)~=nil
  -- A catch needs fresh supply, never the idle buffer left over from before a blackout.
  if near and a.remaining==0 then drive.energy=0 end
  if reach>0 and (a.remaining>0 or (a.mode=='receive')==a.slot.valid_for_read) then reach=0 end
  local bag_changed = scan and near and a.mode=='send' and a.remaining==0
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
