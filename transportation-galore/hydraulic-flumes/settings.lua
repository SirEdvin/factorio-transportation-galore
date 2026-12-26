local cfg={directions={'north','east','south','west'},ops={'<','≤','=','≠','≥','>'}}
function cfg.branch(n) return (n.dir+(n.reflected and 3 or 1))%4 end
function cfg.side(n)
  local side=n.cfg.side or 3
  return (n.dir+(n.entity.mirroring and -side or side))%4
end

local function signal(s,item)
  if type(s)~='table' or type(s.name)~='string' then return end
  local kind=s.type or 'item'
  if kind=='item' then
    if not prototypes.item[s.name] then return end
  elseif item then return
  elseif kind=='fluid' then
    if not prototypes.fluid[s.name] then return end
  elseif kind~='virtual' or not prototypes.virtual_signal[s.name] then return end
  if s.quality~=nil and (type(s.quality)~='string' or not prototypes.quality[s.quality]) then return end
  return {type=kind,name=s.name,quality=s.quality}
end
local function integer(x,min,max) return type(x)=='number' and x%1==0 and x>=min and x<=max end

-- Only settings travel in a plan. Invalid restrictions leave the channel on Pass.
function cfg.read(n,tag)
  local c=type(tag)=='table' and tag or {}
  if n.role=='pump' then
    local target=type(c.target)=='number' and math.floor(c.target) or 0
    return {target=math.min(2147483647,math.max(0,target)),wired=c.wired==true}
  end
  if n.role~='channel' or c.service and c.service~='pickup' and c.service~='delivery' then return {} end
  if not integer(c.side,0,3) then return {} end
  for _,key in ipairs{'use_filters','deny','set_filters','enabled'} do
    if c[key]~=nil and type(c[key])~='boolean' then return {} end
  end
  local result={service=c.service,side=c.side,filters={},use_filters=c.use_filters==true,
    deny=c.deny==true,set_filters=c.set_filters==true,enabled=c.enabled==true}
  if c.filter~=nil then
    if c.filters~=nil or c.use_filters~=nil then return {} end
    result.filters[1]=signal(c.filter,true)
    if not result.filters[1] then return {} end
    result.use_filters=true
  elseif c.filters~=nil then
    if type(c.filters)~='table' or c.use_filters==nil then return {} end
    for i,f in pairs(c.filters) do
      -- Blueprint tags stringify sparse slot indices.
      if type(i)=='string' and i:match('^[1-5]$') then i=tonumber(i) end
      if not integer(i,1,5) or result.filters[i] then return {} end
      result.filters[i]=signal(f,true)
      if not result.filters[i] then return {} end
    end
  end
  local gate=c.condition
  if gate~=nil then
    if type(gate)~='table' then return {} end
    local left=signal(gate.signal)
    local right=gate.right~=nil and signal(gate.right) or nil
    if not left or not cfg.compare[gate.op] then return {} end
    if gate.right~=nil then
      if not right or gate.limit~=nil then return {} end
    elseif not integer(gate.limit,-2147483648,2147483647) then return {} end
    result.condition={signal=left,op=gate.op,right=right,limit=gate.limit}
    result.enabled=c.enabled~=false
  elseif result.enabled then return {} end
  return result
end
cfg.compare={['<']=function(a,b) return a<b end,['≤']=function(a,b) return a<=b end,
  ['=']=function(a,b) return a==b end,['≠']=function(a,b) return a~=b end,
  ['≥']=function(a,b) return a>=b end,['>']=function(a,b) return a>b end}
return cfg
