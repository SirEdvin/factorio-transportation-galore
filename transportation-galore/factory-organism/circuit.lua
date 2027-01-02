local selector=require('circuit-selector')
local ids=defines.wire_connector_id
local circuit={}
local colors={'red','green'}
local outputs={'G','T','M','S','R'}
local function sig(letter) return {type='virtual',name='signal-'..letter,quality='normal'} end
local function gate(q,letter)
  if type(q)~='table' then return {enabled=false,left=sig(letter),right=0,op=6} end
  local right=q.right
  if type(right)~='number' or right%1~=0 or right< -2147483648 or right>2147483647 then
    right=selector.signal(right) or 0
  end
  return {enabled=q.enabled==true,left=selector.signal(q.left),right=right,op=selector.ops[q.op] and q.op or 6}
end
-- Only copy choices. A blueprint never conveys a live decision or a manual veto.
function circuit.settings(tags)
  if type(tags)~='table' then tags={} end
  local x={run=gate(tags.run,'A'),expand=gate(tags.expand,'B'),report=tags.report==true,signals={}}
  for _,key in ipairs{'input_red','input_green','output_red','output_green'} do x[key]=tags[key]~=false end
  for i,letter in ipairs(outputs) do
    if type(tags.signals)=='table' then
      -- Blueprint tags serialize a sparse row as a dictionary with string keys.
      x.signals[i]=selector.signal(tags.signals[i] or tags.signals[tostring(i)])
    else x.signals[i]=sig(letter) end
  end
  return x
end
local function external(e,id,port)
  local w=e.get_wire_connector(id,false)
  if not w or w.real_connection_count==0 then return end
  if port and w.real_connection_count==1 and w.real_connections[1].target.owner==port then return end
  return w.network_id
end
function circuit.connected(c)
  local e,net=c.entity,c.net
  net.input_red=external(e,ids.combinator_input_red)
  net.input_green=external(e,ids.combinator_input_green)
  net.output_red=external(e,ids.combinator_output_red,c.ports.red)
  net.output_green=external(e,ids.combinator_output_green,c.ports.green)
  return (net.input_red or net.input_green or net.output_red or net.output_green)~=nil
end
local function read(c,s)
  if type(s)=='number' then return s end
  local red=c.net.input_red and c.cfg.input_red
  local green=c.net.input_green and c.cfg.input_green
  if not red and not green then return 0 end
  if red and green then return c.entity.get_signal(s,ids.combinator_input_red,ids.combinator_input_green) end
  return c.entity.get_signal(s,red and ids.combinator_input_red or ids.combinator_input_green)
end
local function allows(c,q)
  if not c.wired or not q.enabled then return true end
  return q.left~=nil and selector.compare[selector.ops[q.op]](read(c,q.left),read(c,q.right))
end
function circuit.evaluate(c)
  -- Mere attachment has no effect until a condition, a report or the
  -- open window needs it. Never reuse yesterday's reading for a gate.
  local x=c.cfg
  c.wired=(x.run.enabled or x.expand.enabled or x.report or c.viewers>0) and circuit.connected(c)
  c.marked=c.entity.to_be_deconstructed()
  c.awake=not c.marked and allows(c,c.cfg.run)
  c.expanding=c.awake and allows(c,c.cfg.expand)
end
function circuit.readings(c)
  local machines,stores=0,0
  for id,n in pairs(c.nodes) do
    if id~=c.id then
      if n.kind=='machine' then machines=machines+1 else stores=stores+1 end
    end
  end
  return {c.growth,c.transfer,machines,stores,c.served}
end
local function remove(c,color)
  local port=c.ports[color]
  if port and port.valid then port.destroy() end
  c.ports[color]=nil
end
function circuit.clear(c)
  for _,color in ipairs(colors) do remove(c,color) end
  c.published=nil
end
-- Native arithmetic output cannot publish five unrelated values. Bind a
-- private constant combinator only to each external output that needs one.
local function bind(c,color)
  local port,e=c.ports[color],c.entity
  if port and port.valid and (port.surface~=e.surface or port.force~=e.force or
      port.position.x~=e.position.x or port.position.y~=e.position.y) then
    remove(c,color);port=nil
  end
  if not port or not port.valid then
    port=assert(e.surface.create_entity{name='tg-organism-meter',position=e.position,force=e.force})
    port.destructible=false;port.operable=false;c.ports[color]=port;c.published=nil
  end
  local wire=e.get_wire_connector(ids['combinator_output_'..color],true)
  local output=port.get_wire_connector(ids['circuit_'..color],true)
  local origin=defines.wire_origin.script
  if not wire.is_connected_to(output,origin) then assert(wire.connect_to(output,false,origin)) end
end
function circuit.publish(c)
  if not c.wired or not c.cfg.report then
    if next(c.ports) then circuit.clear(c) end
    return
  end
  for _,color in ipairs(colors) do
    local key='output_'..color
    if c.net[key] and c.cfg[key] then bind(c,color) else remove(c,color) end
  end
  if not next(c.ports) then return end
  local values=circuit.readings(c)
  local changed=not c.published
  for i,value in ipairs(values) do
    values[i]=math.floor(value)
    if c.published and c.published[i]~=values[i] then changed=true end
  end
  if not changed then return end
  local rows={}
  for i,value in ipairs(values) do
    local signal=c.cfg.signals[i]
    if signal then rows[#rows+1]={value=signal,min=value} end
  end
  for _,port in pairs(c.ports) do port.get_or_create_control_behavior().get_section(1).filters=rows end
  c.published=values
end
return circuit
