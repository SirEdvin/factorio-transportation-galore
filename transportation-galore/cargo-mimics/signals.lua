local selector=require('circuit-selector')
local wire=defines.wire_connector_id
local signals={}
local function external(b,id)
  local c=b.entity.get_wire_connector(id,false)
  if not c or c.real_connection_count==0 then return end
  for _,connection in pairs(c.real_connections) do
    if connection.target.owner~=b.port then return true end
  end
end
function signals.wired(b)
  return external(b,wire.circuit_red) or external(b,wire.circuit_green) or false
end
function signals.read(b,s,wired)
  if type(s)=='number' then return s end
  if wired then
    -- Private feedback alone on the other colour is not a second bus.
    local red,green=external(b,wire.circuit_red),external(b,wire.circuit_green)
    if red and green then return b.entity.get_signal(s,wire.circuit_red,wire.circuit_green) end
    return b.entity.get_signal(s,red and wire.circuit_red or wire.circuit_green)
  end
  if not b.visitor or s.type~='item' then return 0 end
  return b.visitor.inv.get_item_count{name=s.name,quality=s.quality or 'normal'}
end
function signals.open(b)
  local c=b.cfg.gate
  if not c or not signals.wired(b) then return true end
  return selector.compare[c.op](signals.read(b,c.left,true),signals.read(b,c.right,true))
end
function signals.clear(b)
  if b.port and b.port.valid then b.port.destroy() end
  b.port,b.values,b.ready=nil,nil,nil
end
function signals.report(b)
  local e,v,c=b.entity,b.visitor,b.cfg
  if not (v and (c.contents or c.id) and signals.wired(b)) then
    if b.port then signals.clear(b) end
    return
  end
  if not (b.port and b.port.valid) then
    local h=e.surface.create_entity{name='tg-mimic-port',position=e.position,force=e.force,create_build_effect_smoke=false}
    h.destructible,h.operable,h.minable_flag=false,false,false
    for _,id in ipairs{wire.circuit_red,wire.circuit_green} do
      assert(e.get_wire_connector(id,true).connect_to(h.get_wire_connector(id,true),false,defines.wire_origin.script))
    end
    b.port,b.values=h,nil
  end
  local values={}
  if c.contents then
    for _,stack in ipairs(v.inv.get_contents()) do
      values[#values+1]={value={type='item',name=stack.name,quality=stack.quality},min=stack.count}
    end
  end
  if c.id then
    local merged=false
    for _,f in ipairs(values) do
      if c.id.type=='item' and f.value.name==c.id.name and f.value.quality==(c.id.quality or 'normal') then
        f.min=f.min+v.id;merged=true;break
      end
    end
    if not merged then values[#values+1]={value=c.id,min=v.id} end
  end
  if b.values and #b.values==#values then
    local changed=false
    for i,f in ipairs(values) do
      local p=b.values[i]
      if p.min~=f.min or p.value.type~=f.value.type or p.value.name~=f.value.name or p.value.quality~=f.value.quality then changed=true;break end
    end
    if not changed then return end
  end
  local behavior=b.port.get_or_create_control_behavior()
  local section=behavior.sections_count>0 and behavior.get_section(1) or behavior.add_section()
  section.filters=values
  if not b.values then b.ready=game.tick+1 end
  b.values=values
end
local function predicate(b,c,wired)
  if c.station then return (b.name==c.station)~=c.negate end
  return selector.compare[c.op](signals.read(b,c.left,wired),signals.read(b,c.right,wired))
end
function signals.winner(b,rows)
  local wired=signals.wired(b)
  if wired and b.ready and game.tick<b.ready then return end
  for i,row in ipairs(rows) do
    local group=true
    for j,c in ipairs(row.conditions) do
      if j>1 and c.join=='or' then
        if group then break end
        group=true
      end
      group=group and predicate(b,c,wired)
    end
    if group then return row.name,i end
  end
end
local function operand(v)
  if type(v)=='number' and v>=-2147483648 and v<=2147483647 and v%1==0 then return v end
  return selector.signal(v)
end
function signals.condition(c)
  if type(c)~='table' then return end
  local join=c.join=='or' and 'or' or 'and'
  if type(c.station)=='string' and c.station~='' then return {station=c.station,negate=c.negate==true,join=join} end
  local l,r=selector.signal(c.left),operand(c.right)
  if l and r and selector.compare[c.op] then return {left=l,right=r,op=c.op,join=join} end
end
function signals.program(rows)
  local result={}
  if type(rows)~='table' then return result end
  for _,row in ipairs(rows) do
    if type(row)~='table' or type(row.name)~='string' or row.name=='' or type(row.conditions)~='table' then return {} end
    local conditions={}
    for i,c in ipairs(row.conditions) do
      conditions[i]=signals.condition(c)
      if not conditions[i] then return {} end
    end
    if #conditions==0 then return {} end
    result[#result+1]={name=row.name,conditions=conditions}
  end
  return result
end
function signals.settings(cfg)
  cfg=type(cfg)=='table' and cfg or {}
  local gate=signals.condition(cfg.gate)
  if gate and gate.station then gate=nil end
  return {contents=cfg.contents==true,id=selector.signal(cfg.id),gate=gate}
end
return signals
