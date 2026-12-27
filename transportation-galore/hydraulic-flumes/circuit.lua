local cfg=require('hydraulic-flumes.settings')
local circuit={}
local ids=defines.wire_connector_id
local function external(n,id)
  local wire=n.entity.get_wire_connector(id,false)
  if not wire or wire.real_connection_count==0 then return end
  local port=n.ports and n.ports[id]
  if port and wire.real_connection_count==1 and wire.real_connections[1].target.owner==port then return end
  return wire.network_id
end
function circuit.networks(n)
  return external(n,ids.circuit_red),external(n,ids.circuit_green)
end
function circuit.connected(n)
  return external(n,ids.circuit_red) or external(n,ids.circuit_green)
end
local function read(n,s)
  return n.entity.get_signal(s,ids.circuit_red,ids.circuit_green)
end
function circuit.request(n)
  return n.cfg.wired and circuit.connected(n) and math.max(0,read(n,n.cfg.input)) or n.cfg.target
end
function circuit.permits(n)
  if not n.cfg.enabled or not circuit.connected(n) then return true end
  local c=n.cfg.condition
  return cfg.compare[c.op](read(n,c.signal),c.right and read(n,c.right) or c.limit)
end

-- Keep just the first five combined signals, even on a large bus.
function circuit.filters(n)
  local c=n.cfg
  if not c.set_filters or not circuit.connected(n) then return c.use_filters and c.filters or nil end
  local slots={}
  for _,entry in ipairs(n.entity.get_signals(ids.circuit_red,ids.circuit_green) or {}) do
    local s=entry.signal
    if entry.count>0 and (s.type or 'item')=='item' then
      local q=s.quality or 'normal'
      for i=1,5 do
        local f=slots[i]
        if not f or s.name<f.name or s.name==f.name and q<f.quality then
          table.insert(slots,i,{name=s.name,quality=q})
          slots[6]=nil
          break
        end
      end
    end
  end
  return slots
end

-- A distinct output on each wire keeps a red input off the green bus.
function circuit.bind(n,helper)
  n.entity.get_or_create_control_behavior().circuit_exclusive_mode_of_operation=
    defines.control_behavior.single_fluid_box.exclusive_mode.none
  n.ports=n.ports or {}
  for _,id in ipairs{ids.circuit_red,ids.circuit_green} do
    local port=n.ports[id]
    if not port or not port.valid then port=helper(n,'port');n.ports[id]=port end
    local wire=n.entity.get_wire_connector(id,true)
    local output=port.get_wire_connector(id,true)
    local origin=defines.wire_origin.script
    if not wire.is_connected_to(output,origin) then assert(wire.connect_to(output,false,origin)) end
  end
end
function circuit.remove(n)
  for _,port in pairs(n.ports or {}) do if port.valid then port.destroy() end end
  n.ports=nil
end
local function publish(n,values,red,green)
  for id,port in pairs(n.ports) do
    local connected=id==ids.circuit_red and red or id==ids.circuit_green and green
    port.get_or_create_control_behavior().get_section(1).filters=connected and values or {}
  end
end

-- Recount on a topology change. Travel only changes ownership of a seat,
-- not the ledger. A slot keeps its previous contribution until it changes.
local function adjust(g,key,id,delta)
  local f=g.items[key]
  local count=(f and f.min or 0)+delta
  if count==0 then g.items[key]=nil
  elseif f then f.min=count
  else g.items[key]={value=id,min=count} end
end
function circuit.changed(g,b)
  if not g.items then return end
  if b.report then
    adjust(g,b.report,nil,-b.report_count)
    g.loaded=g.loaded-1
    b.report=nil
  end
  local s=b.slot
  if s.valid_for_read then
    local name,q=s.name,s.quality.name
    b.report,b.report_count=name..':'..q,s.count
    adjust(g,b.report,{type='item',name=name,quality=q},s.count)
    g.loaded=g.loaded+1
  end
  g.dirty=true
end
function circuit.flush(g)
  if not g.items then return end
  local n=g.pump
  local c=n.cfg
  local red,green=circuit.networks(n)
  if not g.dirty and g.red==red and g.green==green and g.mapping==c then return end
  local values={}
  if red or green then
    if c.read_fleet then
      values={{value=c.total,min=g.afloat},{value=c.empty,min=g.afloat-g.loaded},{value=c.loaded,min=g.loaded}}
    end
    if c.read_cargo then for _,v in pairs(g.items) do values[#values+1]=v end end
  end
  publish(n,values,red,green)
  g.red,g.green,g.mapping=red,green,c
  g.dirty=nil
end
function circuit.rebuild(g)
  if not g.pump then return end
  if g.conflict or not storage.flumes.enabled then
    for _,n in ipairs(g.nodes) do if n.motor then publish(n,{}) end end
    return
  end
  g.items,g.loaded,g.dirty={},0,true
  for _,n in ipairs(g.nodes) do
    if n.boat then n.boat.report=nil;circuit.changed(g,n.boat) end
  end
  circuit.flush(g)
end
return circuit
