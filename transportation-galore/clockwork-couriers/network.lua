local cfg=require('clockwork-couriers.settings')
local cargo=require('clockwork-couriers.cargo')
local net={}
local wire=defines.wire_connector_id

function net.scope(e)
  local scopes=storage.couriers.scopes
  local key=e.surface.index..':'..e.force.index
  if not scopes[key] or scopes[key].force~=e.force or scopes[key].surface~=e.surface then
    scopes[key]={force=e.force,surface=e.surface,readers={},total=0,moving=0,working=0,waiting=0,parked=0,collapsed=0}
  end
  return scopes[key]
end

function net.count(b,state)
  local f=b.scope
  if state==b.state then return end
  if b.state then f[b.state]=f[b.state]-1 else f.total=f.total+1 end
  if state then f[state]=f[state]+1 else f.total=f.total-1 end
  b.state=state
  if next(f.readers) then storage.couriers.dirty[f]=true end
end

function net.detach(n)
  n.scope.readers[n.id]=nil
  if n.output and n.output.valid then n.output.destroy() end
  n.output=nil
end

function net.reports(c)
  return c.occupied or c.spring or c.cargo or c.fleet or c.flywheel or c.reserve
end

-- Only reporting stations need to wake without a visitor or an open window.
function net.refresh(n)
  if n.connected~=cfg.wired(n) then net.update(n) end
end

function net.update(n)
  local e,c=n.entity,n.cfg
  if not e.valid or not n.inv then return end
  local live=storage.couriers.enabled and not e.to_be_deconstructed() and cfg.wired(n)
  n.connected=live
  -- The public chest owns Read contents. Never overwrite a player's native edits.
  local available=storage.couriers.enabled and e.force.technologies['circuit-network'].researched
  if not available or n.suspended then
    local native=e.get_or_create_control_behavior()
    if available then
      native.read_contents,native.read_empty_slots=n.suspended.contents,n.suspended.empty
      n.suspended=nil
    elseif not n.suspended then
      n.suspended={contents=native.read_contents,empty=native.read_empty_slots}
      native.read_contents,native.read_empty_slots=false,false
    end
  end
  if not live or not net.reports(c) then
    net.detach(n); return
  end
  n.scope.readers[n.id]=c.fleet and n or nil
  if not (n.output and n.output.valid) then
    n.output=cargo.helper(e,'output')
    for _,id in ipairs{wire.circuit_red,wire.circuit_green} do
      assert(e.get_wire_connector(id,true).connect_to(n.output.get_wire_connector(id,true),false,defines.wire_origin.script))
    end
  end
  local signals,totals={},{}
  local function add(k,value)
    local key=c.signals[k]
    totals[key]=(totals[key] or 0)+value
  end
  if c.fleet then for _,k in ipairs(cfg.fleet_keys) do add(k,n.scope[k]) end end
  local b=n.visitor
  if b then
    if c.occupied then add('occupied',1) end
    if c.spring then add('spring',math.floor(b.joules/5000)) end
    if c.cargo and b.slot.valid_for_read then
      signals[1]={value={type='item',name=b.slot.name,quality=b.slot.quality.name},min=b.slot.count}
    end
  end
  if n.winder then
    if c.flywheel then add('flywheel',math.floor((n.drive and n.drive.energy or n.energy)/1000)) end
    if c.reserve then add('reserve',n.inv.get_item_count_filtered{name='tg-beetle'}) end
  end
  for key,value in pairs(totals) do
    if value~=0 then signals[#signals+1]={value={type='virtual',name='signal-'..key,quality='normal'},min=value} end
  end
  local behavior=n.output.get_or_create_control_behavior()
  local section=behavior.sections_count>0 and behavior.get_section(1) or behavior.add_section()
  section.filters=signals
end

function net.flush()
  local dirty=storage.couriers.dirty
  for f in pairs(dirty) do
    for _,reader in pairs(f.readers) do net.update(reader) end
    dirty[f]=nil
  end
end
return net
