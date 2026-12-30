local cargo = require('clockwork-couriers.cargo')
local selector=require('circuit-selector')
local cfg = {ops={'any','=','>=','>','<=','<','!='},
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
  if n.role=='junction' then
    local exits={}
    for i=1,4 do
      local e=type(t.exits)=='table' and (t.exits[i] or t.exits[tostring(i)])
      local slots={}
      if type(e)=='table' then
        if e.rule=='item' then slots[1]=filter(e.filter)
        else
          -- Sparse blueprint slot indices arrive as strings.
          for j=1,5 do slots[j]=filter(e[j] or e[tostring(j)]) end
        end
      end
      exits[i]=slots
    end
    return {exits=exits}
  end
  local c={pass=t.pass==true,mode=cfg.modes[choice(cfg.modes,t.mode)],
    commands=t.commands==true or t.mode=='wire',filter=filter(t.filter),signals={}}
  if n.role=='loader' then
    -- Older plans stored 12 for Full and had a separate pass-through flag.
    if c.pass then c.limit=0
    elseif not t.full then
      if type(t.limit)=='number' and t.limit%1==0 and t.limit>=0 and t.limit<=48 then
        if t.limit~=12 or t.full==false then c.limit=t.limit end
      else c.limit=selector.signal(t.limit) end
    end
    c.full,c.pass=c.limit==nil,c.limit==0
  else
    c.limit=type(t.limit)=='number' and math.min(2147483647,math.max(0,math.floor(t.limit))) or 0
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
function cfg.minimum(n)
  local limit=n.cfg.limit
  if type(limit)=='number' then return limit end
  if limit and cfg.wired(n) then
    local count=selector.read(n,limit)
    if count>0 then return count end
  end
  return n.capacity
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

-- Store exits relative to the plate, including after blueprint rotation or mirroring.
function cfg.direction(e,i)
  return (e.direction/4+(e.mirroring and 1-i or i-1))%4
end

cfg.compass={'N','E','S','W'}
function cfg.live(n)
  if not cfg.wired(n) then return end
  local groups,rows={},{}
  for i=1,4 do
    local letter=cfg.compass[cfg.direction(n.entity,i)+1]
    local count=selector.read(n,{type='virtual',name='signal-'..letter})
    if count~=0 then
      groups[count]=groups[count] or {count=count}
      rows[i]=groups[count]
    end
  end
  if not next(groups) then return rows end
  for _,entry in ipairs(n.entity.get_signals(wire.circuit_red,wire.circuit_green) or {}) do
    local slots=groups[entry.count]
    if slots and (entry.signal.type or 'item')=='item' then selector.insert_item(slots,entry.signal,'=') end
  end
  return rows
end

function cfg.select(n,b,live)
  local fallback
  for i,manual in ipairs(n.cfg.exits) do
    local slots=live and live[i] or manual
    -- An active group with no items is restrictive, not a blank manual exit.
    if not fallback and not next(slots) then fallback=i end
    for j=1,5 do
      if slots[j] and cargo.matches(b.slot,slots[j]) then return cfg.direction(n.entity,i) end
    end
  end
  if fallback then return cfg.direction(n.entity,fallback) end
end

return cfg
