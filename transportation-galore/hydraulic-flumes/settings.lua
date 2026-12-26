local cfg={directions={'north','east','south','west'}}
function cfg.branch(n) return (n.dir+(n.reflected and 3 or 1))%4 end
function cfg.side(n)
  local side=n.cfg.side
  return (n.dir+(n.entity.mirroring and -side or side))%4
end

-- Only settings travel in a plan. Invalid filters must not turn into unrestricted pickup.
function cfg.read(n,tag)
  local c=type(tag)=='table' and tag or {}
  if n.role=='pump' then
    local target=type(c.target)=='number' and math.floor(c.target) or 0
    return {target=math.min(2147483647,math.max(0,target)),wired=c.wired==true}
  end
  if n.role~='channel' or c.service~='pickup' and c.service~='delivery' then return {} end
  if type(c.side)~='number' or c.side%1~=0 or c.side<0 or c.side>3 then return {} end
  local result={service=c.service,side=c.side}
  local f=c.filter
  if f then
    if type(f)~='table' or type(f.name)~='string' or not prototypes.item[f.name] then return {} end
    if f.quality and (type(f.quality)~='string' or not prototypes.quality[f.quality]) then return {} end
    result.filter={name=f.name,quality=f.quality}
  end
  if c.condition then
    local gate=c.condition
    local s=type(gate)=='table' and gate.signal
    if type(s)~='table' or type(s.name)~='string' or type(gate.limit)~='number' then return {} end
    local kind=s.type or 'item'
    local types={item=prototypes.item,virtual=prototypes.virtual_signal,fluid=prototypes.fluid}
    if not types[kind] or not types[kind][s.name] then return {} end
    if s.quality and (type(s.quality)~='string' or not prototypes.quality[s.quality]) then return {} end
    if gate.op~='<' and gate.op~='>' and gate.op~='=' then return {} end
    result.condition={signal={type=kind,name=s.name,quality=s.quality},op=gate.op,
      limit=math.max(-2147483648,math.min(2147483647,math.floor(gate.limit)))}
  end
  return result
end
return cfg
