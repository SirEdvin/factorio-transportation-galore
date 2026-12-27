local on_tick=require('on-tick')
local wire=defines.wire_connector_id
local io={}

local function helper(n,name,quality)
  local e=n.entity
  local h=assert(e.surface.create_entity{name=name,position=e.position,force=e.force,quality=quality,
    create_build_effect_smoke=false})
  h.destructible,h.minable_flag,h.operable=false,false,false
  return h
end

function io.power(n)
  -- The grid uses the helper's quality, not a runtime input_flow_limit override.
  local quality=n.entity.quality
  local energy=0
  if n.bank and n.bank.valid then
    if n.bank.quality==quality then return end
    energy=n.bank.energy
    n.bank.destroy()
  end
  n.bank=helper(n,'tg-quantum-bank',quality)
  n.bank.energy=energy
end

local function unplug(n,key)
  local port=n[key]
  if port and port.entity.valid then port.entity.destroy() end
  n[key]=nil
end
function io.clear(n)
  storage.quantum.pulses[n.id]=nil
  n.pulse_port=nil
  unplug(n,'red'); unplug(n,'green')
end
function io.quiet(n)
  local behavior=n.entity.get_or_create_control_behavior()
  -- Native chest broadcasts would mix local cargo into the partner channel.
  if behavior.read_contents then behavior.read_contents=false end
  if behavior.read_empty_slots then behavior.read_empty_slots=false end
end

local function external(n,key,id)
  local connector=n.entity.get_wire_connector(id,false)
  if not connector or connector.real_connection_count==0 then return end
  local port=n[key]
  if port and connector.real_connection_count==1 and connector.real_connections[1].target.owner==port.entity then return end
  return connector
end
function io.wired(n)
  return external(n,'red',wire.circuit_red)~=nil or external(n,'green',wire.circuit_green)~=nil
end
local function connected(n,key,id)
  local connector=external(n,key,id)
  local port=n[key]
  if port and (not port.entity.valid or not port.connector.valid or not connector
      or not connector.is_connected_to(port.connector,defines.wire_origin.script)) then
    unplug(n,key); port=nil
  end
  if not connector then return end
  if not port then
    local h=helper(n,'tg-quantum-port')
    local output=h.get_wire_connector(id,true)
    if not connector.connect_to(output,false,defines.wire_origin.script) then h.destroy(); return end
    local b=h.get_or_create_control_behavior()
    port={entity=h,connector=output,section=b.sections_count>0 and b.get_section(1) or b.add_section()}
    n[key]=port
  end
  return port
end
local function publish(port,values)
  local old=port.values
  if old and #old==#values then
    local same=true
    for i,f in ipairs(values) do
      local prev=old[i]
      if prev.min~=f.min or prev.value.name~=f.value.name or prev.value.quality~=f.value.quality or prev.value.type~=f.value.type then
        same=false; break
      end
    end
    if same then return end
  end
  port.section.filters=values
  port.values=values
end
local function contents(values,inv)
  for _,v in ipairs(inv.get_contents()) do
    values[#values+1]={value={type='item',name=v.name,quality=v.quality},min=v.count}
  end
end
local function clear_pulse()
  local pending=storage.quantum.pulses
  for id,n in pairs(pending) do
    if game.tick>n.pulse then
      local port=n.pulse_port or n[n.cfg.flip and 'green' or 'red']
      n.pulse_port=nil
      if port and port.entity.valid then
        local values=port.values
        port.section.clear_slot(#values)
        values[#values]=nil
      end
      pending[id]=nil
    end
  end
  if not next(pending) then on_tick('quantum',nil) end
end
function io.load()
  if next(storage.quantum.pulses) then on_tick('quantum',clear_pulse) end
end
function io.report(n,peer,status)
  io.quiet(n)
  local c=n.cfg
  local localKey,remoteKey='red','green'
  if c.flip then localKey,remoteKey=remoteKey,localKey end
  local port=connected(n,localKey,wire['circuit_'..localKey])
  if port then
    local values={}
    local function signal(letter,count)
      if count~=0 then values[#values+1]={value={type='virtual',name='signal-'..letter,quality='normal'},min=count} end
    end
    signal('L',n.mass); signal('F',n.percent); signal('A',n.ready and 1 or 0)
    signal('I',status=='interference' and 1 or 0)
    if peer then
      signal('P',peer.mass); signal('D',n.mass-peer.mass); signal('B',peer.ready and 1 or 0)
      signal('E',math.floor((n.ratio or 0)*10000))
    end
    if c.contents then contents(values,n.inv) end
    if status=='success' then
      signal('S',1) -- last slot; retire independently of the next observation
      n.pulse,n.pulse_port=game.tick,port
      storage.quantum.pulses[n.id]=n
      io.load()
    end
    publish(port,values)
  end
  if not c.remote or not peer then unplug(n,remoteKey); return end
  local partner=connected(n,remoteKey,wire['circuit_'..remoteKey])
  if partner then
    local values={}
    contents(values,peer.inv)
    publish(partner,values)
  end
end
return io
