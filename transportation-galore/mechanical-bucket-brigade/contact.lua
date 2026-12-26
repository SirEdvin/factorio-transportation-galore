local resolve = require('item-contact')
local cfg = require('mechanical-bucket-brigade.settings')
local clearance = require('mechanical-bucket-brigade.clearance')
local contact = {}

local function reservoir(e)
  -- The native tank orientation field is shared with generators and two-box reactors.
  local p=e.prototype
  return e.fluids_count==1 and p.two_direction_only~=nil and not p.maximum_temperature
    and p.fluid_capacity>0
end

local function direction(e, i, wanted, bulk)
  local box = e.get_fluid_box_prototype(i)
  if not box then return false end
  if bulk then return box.production_type=='none' or box.production_type=='input-output' end
  if box.production_type then return box.production_type == wanted end
  -- A merged storage can have several constituent ports.
  for _,part in ipairs(box) do if part.production_type ~= wanted then return false end end
  return #box > 0
end

local function recipe_port(recipe,pick,name,batch)
  for _,v in pairs(pick and recipe.products or recipe.ingredients) do
    if v.type=='fluid' and v.name==name then
      return not batch or (not v.minimum_temperature or batch.temperature>=v.minimum_temperature)
        and (not v.maximum_temperature or batch.temperature<=v.maximum_temperature)
    end
  end
  return false
end

local function fluid_port(e, recipe, pick, batch, selecting, accept, booked)
  -- Keep the batch intact until its provider is installed again.
  if batch and not prototypes.fluid[batch.name] then return end
  local bulk=not recipe and reservoir(e)
  if not recipe and not bulk then return end
  for i=1,e.fluids_count do
    if direction(e,i,pick and 'output' or 'input',bulk) then
      local filter=e.get_fluid_filter(i)
      if bulk or filter and recipe_port(recipe,pick,filter.name,batch) then
        if selecting then return i end
        local f=e.get_fluid(i)
        local name=pick and f and f.name or batch and batch.name
        if name and (not booked or booked.port==i) and (not filter or filter.name==name)
            and (not accept or accept(nil,f,e)) and (pick and f and f.amount>0 or
            not pick and (not f or f.name==name and f.amount<e.get_fluid_capacity(i))) then return i,name end
      end
    end
  end
end

local function selectable(e,recipe,pick) return fluid_port(e,recipe,pick,nil,true) end
function contact.resolve(owner,pos,pick) return resolve(owner,pos,pick,selectable) end

function contact.load(n,inv,first)
  local slot = n.slot
  local limit_slot = inv.supports_bar() and inv.get_bar()-1 or #inv
  for i = first or 1, limit_slot do
    local stack = inv[i]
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

local function item_port(slot, inv, pick, accept, booked, e)
  if not inv then return end
  if not pick then
    if slot and slot.valid_for_read and inv.can_insert(slot) then return true,slot end
    return
  end
  local limit = inv.supports_bar() and inv.get_bar()-1 or #inv
  if booked then
    local i=booked.item
    if i and i<=limit and inv[i].valid_for_read then return i,inv[i] end
    return
  end
  for i=1,limit do
    if inv[i].valid_for_read and (not accept or accept(inv[i],nil,e)) then return i,inv[i] end
  end
end

-- A booking owns no goods. Resolve the same live building, recipe and port twice.
function contact.plan(n, pick, booked, point, accept, sample)
  point=point or booked and booked.point
  if point and not cfg.index(pick and n.cfg.take or n.cfg.put,point) then return end
  local pos = cfg.tile(n,point or (pick and n.cfg.pick or n.cfg.drop))
  if point and clearance.blocker(n.entity,pos) then return end
  local e,inv,recipe,q = contact.resolve(n.entity,pos,pick)
  if not e then return end
  local plan = {e=e, pos=pos, pick=pick, point=point, capacity=cfg.capacity, recipe=recipe and recipe.name, quality=q and q.name}
  if booked and (booked.e ~= e or booked.recipe ~= plan.recipe or booked.quality ~= plan.quality
      or booked.pos.x ~= pos.x or booked.pos.y ~= pos.y) then return end
  local load=sample or n
  local liquid = not pick and load.fluid or pick and n.prefer_fluid
  if pick and point then liquid=n.prefer and n.prefer[point.f..':'..point.r] end
  if booked then liquid = booked.fluid end
  if not liquid then plan.item,plan.stack = item_port(load.slot,inv,pick,accept,booked,e) end
  if not plan.item and (pick or load.fluid) then
    plan.port,plan.fluid = fluid_port(e,recipe,pick,load.fluid,false,accept,booked)
  end
  if not plan.item and not plan.port and pick and liquid then plan.item,plan.stack = item_port(load.slot,inv,true,accept,booked,e) end
  if not plan.item and not plan.port then return end
  if plan.item then
    if e.get_inventory_name(defines.inventory.chest)=='linked_container_main' then plan.link=e.link_id end
    plan.name,plan.grade = plan.stack.name,plan.stack.quality.name
    plan.stack = nil
  end
  if booked and (booked.port ~= plan.port or booked.fluid ~= plan.fluid or booked.item ~= plan.item
      or booked.link ~= plan.link or booked.name ~= plan.name or booked.grade ~= plan.grade) then return end
  return plan,inv
end

local function pour(e, i, f)
  local accepted = e.add_fluid(i,f)
  f.amount = f.amount-accepted
  return accepted > 0
end

function contact.transfer(n, booked)
  local p,inv = contact.plan(n,booked.pick,booked)
  if not p then return false end
  if p.pick then
    if p.port then
      n.fluid = p.e.remove_fluid(p.port,booked.capacity or 50)
    else
      contact.load(n,inv,p.item)
    end
    if not n.fluid and not n.slot.valid_for_read then return false end
    if p.point then
      n.prefer=n.prefer or {}
      n.prefer[p.point.f..':'..p.point.r]=not n.fluid
    else n.prefer_fluid = not n.fluid end
    return true
  elseif p.port then
    local ok = pour(p.e,p.port,n.fluid)
    if n.fluid.amount <= 0 then n.fluid = nil end
    return ok
  end
  local before = n.slot.count
  inv.transfer_from_stack(n.slot)
  return not n.slot.valid_for_read or n.slot.count < before
end

-- Keep custody at the old pivot even when there is no space to place a tank.
function contact.strand(n)
  local box = n.bucket
  local sprite = prototypes.fluid[n.fluid.name] and 'fluid/'..n.fluid.name or 'utility/warning_icon'
  local marker = rendering.draw_sprite{sprite=sprite,target=box.position,
    surface=box.surface,forces={box.force},render_layer='above-inserters'}
  storage.brigade.reclaim[n.id] = {fluid=n.fluid, marker=marker, surface=box.surface,
    force=box.force, position=box.position}
  box.force.print({'tg-brigade.stranded',n.fluid.amount,n.fluid.name,box.position.x,box.position.y,box.surface.name})
  n.fluid = nil
end

function contact.reclaim(player, tank)
  if not tank or not tank.valid or not reservoir(tank) or tank.name:match('^tg%-') or not tank.operable
      or not tank.prototype.selectable_in_game
      or tank.force ~= player.force or tank.surface ~= player.surface or tank.to_be_deconstructed()
      or not player.can_reach_entity(tank) or player.controller_type == defines.controllers.spectator
      or player.permission_group and not player.permission_group.allows_action(defines.input_action.rotate_entity) then return end
  local chosen,best
  for id,r in pairs(storage.brigade.reclaim) do
    if r.force == tank.force and r.surface == tank.surface then
      local d = (r.position.x-tank.position.x)^2+(r.position.y-tank.position.y)^2
      if d <= 36 and (not best or d < best) and fluid_port(tank,nil,false,r.fluid) then chosen,best = id,d end
    end
  end
  if not chosen then return player.print({'tg-brigade.no-reclaim'}) end
  local r = storage.brigade.reclaim[chosen]
  pour(tank,fluid_port(tank,nil,false,r.fluid),r.fluid)
  player.print({'tg-brigade.remaining',r.fluid.amount,r.fluid.name})
  if r.fluid.amount <= 0 then
    if r.marker.valid then r.marker.destroy() end
    storage.brigade.reclaim[chosen] = nil
  end
end
return contact
