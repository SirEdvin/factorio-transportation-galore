local cfg=require('hydraulic-flumes.settings')
local circuit={}
local ids=defines.wire_connector_id
local function signal(key) return {type='virtual',name='signal-'..key,quality='normal'} end
local target,total,empty,loaded=signal('T'),signal('C'),signal('E'),signal('L')
local function read(n,s)
  return n.entity.get_signal(s,ids.circuit_red,ids.circuit_green)
end
function circuit.request(n)
  return n.cfg.wired and math.max(0,read(n,target)) or n.cfg.target
end
function circuit.permits(n)
  if not n.cfg.enabled then return true end
  local c=n.cfg.condition
  return cfg.compare[c.op](read(n,c.signal),c.right and read(n,c.right) or c.limit)
end

-- Keep just the first five combined signals, even on a large bus.
function circuit.filters(n)
  local c=n.cfg
  if not c.set_filters then return c.use_filters and c.filters or nil end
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
local function publish(n,values)
  for _,port in pairs(n.ports) do
    port.get_or_create_control_behavior().get_section(1).filters=values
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
  if not g.dirty then return end
  local values={{value=total,min=g.afloat},{value=empty,min=g.afloat-g.loaded},{value=loaded,min=g.loaded}}
  for _,v in pairs(g.items) do values[#values+1]=v end
  publish(g.pump,values)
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
