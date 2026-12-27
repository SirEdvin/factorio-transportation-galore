local cargo = require('clockwork-couriers.cargo')
local cfg = {ops={'any','=','>=','>','<=','<','!='}, rules={'closed','item','loaded','empty','otherwise'},
  modes={'wind','deploy','collect'}, directions={'north','east','south','west'},
  local_keys={'occupied','spring','flywheel','reserve'}, fleet_keys={'total','moving','working','waiting','parked','collapsed'},
  signals={occupied='O',spring='S',flywheel='J',reserve='R',total='T',moving='M',working='W',waiting='Q',parked='P',collapsed='C'}}

function cfg.factor(force,kind)
  local tech=force.technologies
  local key='tg-beetle-'..kind..'-'
  return tech[key..2].researched and 4 or tech[key..1].researched and 2 or 1
end

function cfg.spring(force) return 1600000*cfg.factor(force,'range') end

-- Quarter-ticks per tile at 4, 6 and 8 tiles/s. A jump takes half as long.
local stride={[1]=60,[2]=40,[4]=30}
function cfg.stride(force) return stride[cfg.factor(force,'range')] end

local function choice(list,value)
  for i,name in ipairs(list) do if name==value then return i end end
  return 1
end
cfg.choice=choice
local function filter(f)
  if type(f)~='table' or type(f.name)~='string' or not prototypes.item[f.name] then return end
  local result={name=f.name}
  if script.feature_flags.quality and type(f.quality)=='string' and prototypes.quality[f.quality]
    and choice(cfg.ops,f.comparator)>1 then
    result.quality,result.comparator=f.quality,f.comparator
  end
  return result
end
local function letter(value,default)
  return type(value)=='string' and value:match('^[A-Z]$') or default
end

-- Only copy player choices. Blueprint tags are not runtime state.
function cfg.read(n,tag)
  local t=type(tag)=='table' and tag or {}
  local c={pass=t.pass==true,sort=t.sort==true,mode=cfg.modes[choice(cfg.modes,t.mode)],
    commands=t.commands==true or t.mode=='wire',filter=filter(t.filter),exits={},signals={}}
  local maximum=n.role=='loader' and 48 or 2147483647
  local minimum=n.role=='loader' and 1 or 0
  c.limit=type(t.limit)=='number' and math.min(maximum,math.max(minimum,math.floor(t.limit))) or minimum*12
  -- Old plans stored 12 for the default. New explicit 12 carries full=false.
  if n.role=='loader' then c.full=t.full==true or (t.full==nil and c.limit==12) end
  for i=1,4 do
    local e=type(t.exits)=='table' and t.exits[i]
    if type(e)~='table' then e={} end
    c.exits[i]={rule=cfg.rules[choice(cfg.rules,e.rule)],filter=filter(e.filter),gate=letter(e.gate),positive=e.positive==true}
  end
  for k,default in pairs(cfg.signals) do c.signals[k]=letter(type(t.signals)=='table' and t.signals[k],default) end
  for _,k in ipairs{'occupied','cargo','spring','flywheel','reserve','fleet'} do c[k]=t[k]==true end
  return c
end

local wire=defines.wire_connector_id
local function external(n,id)
  local port=n.entity.get_wire_connector(id,false)
  if not port or port.real_connection_count==0 then return false end
  return not n.output or port.real_connection_count>1 or port.real_connections[1].target.owner~=n.output
end
function cfg.wired(n)
  return n.entity.force.technologies['circuit-network'].researched
    and (external(n,wire.circuit_red) or external(n,wire.circuit_green))
end
local function active(n,key)
  return n.entity.get_signal({type='virtual',name='signal-'..key},wire.circuit_red,wire.circuit_green)>0
end
function cfg.mode(n)
  if not n.cfg.commands or not cfg.wired(n) then return n.cfg.mode end
  local deploy,collect=active(n,'D'),active(n,'C')
  if deploy==collect then return 'wind' end
  return deploy and 'deploy' or 'collect'
end

local function rank(exit,s)
  if exit.rule=='otherwise' then return 1 end
  if exit.rule=='empty' and not s.valid_for_read or exit.rule=='loaded' and s.valid_for_read then return 2 end
  local f=exit.filter
  if exit.rule=='item' and f and cargo.matches(s,f) then
    return not f.quality and 3 or f.comparator=='=' and 5 or 4
  end
end

-- Store exits relative to the plate, including after blueprint rotation or mirroring.
function cfg.direction(e,i)
  return (e.direction/4+(e.mirroring and 1-i or i-1))%4
end

function cfg.select(n,b)
  if not n.cfg.sort then return b.dir end
  local best,mask,matched = 0,0,false
  for i,exit in ipairs(n.cfg.exits) do
    local score=rank(exit,b.slot)
    if score then
      matched=true
      if not exit.gate or not cfg.wired(n) or active(n,exit.gate)==exit.positive then
        if score>best then best,mask=score,0 end
        if score==best then mask=mask+2^cfg.direction(n.entity,i) end
      end
    end
  end
  if mask==0 then return nil,matched and 'gate' or 'unmatched' end
  for i=1,4 do
    local d=((n.turns[mask] or 3)+i)%4
    if bit32.band(mask,2^d)~=0 then return d,mask end
  end
end

return cfg
