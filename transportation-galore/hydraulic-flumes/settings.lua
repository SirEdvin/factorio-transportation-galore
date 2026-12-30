local contact=require('item-contact')
local selector=require('circuit-selector')
local cfg={directions={'north','east','south','west'},ops=selector.ops,compare=selector.compare}
function cfg.branch(n) return (n.dir+(n.reflected and 3 or 1))%4 end
cfg.services={'pickup','delivery'}
function cfg.side(n,service)
  local side=n.cfg.side or 3
  if service=='delivery' then side=-side end
  return (n.dir+(n.entity.mirroring and -side or side))%4
end

local dx,dy={[0]=0,1,0,-1},{[0]=-1,0,1,0}
function cfg.contact(n,service)
  local d=cfg.side(n,service)
  return contact(n,{n.x+dx[d],n.y+dy[d]},service=='pickup')
end

local signal=selector.signal
local function integer(x,min,max) return type(x)=='number' and x%1==0 and x>=min and x<=max end

cfg.signals={'input','total','empty','loaded'}
local defaults={input='T',total='C',empty='E',loaded='L'}
function cfg.pump(c)
  local target=type(c.target)=='number' and math.floor(c.target) or 0
  local result={target=math.min(2147483647,math.max(0,target)),wired=c.wired==true,
    read_fleet=c.read_fleet~=false,read_cargo=c.read_cargo~=false}
  for _,key in ipairs{'input_red','input_green','output_red','output_green'} do
    if c[key]~=nil and type(c[key])~='boolean' then return end
    result[key]=c[key]
  end
  local used={}
  for _,key in ipairs(cfg.signals) do
    local s
    if c[key]==nil then s={type='virtual',name='signal-'..defaults[key]} else s=signal(c[key]) end
    if not s then return end
    s.quality=s.quality or 'normal'
    if key=='input' and result.wired or key~='input' and result.read_fleet then
      local id=s.type..':'..s.name..':'..s.quality
      if used[id] or result.read_cargo and s.type=='item' then return end
      used[id]=true
    end
    result[key]=s
  end
  return result
end

-- Old single-bank conditions meant Enable if, not Disable if.
local inverse={['<']='≥',['≤']='>',['=']='≠',['≠']='=',['≥']='<',['>']='≤'}
-- Only settings travel in a plan. Reject incomplete edits before publication.
function cfg.read(n,tag)
  local c=type(tag)=='table' and tag or {}
  if n.role=='pump' then
    return cfg.pump(c) or cfg.pump{target=c.target,read_fleet=false,read_cargo=false}
  end
  if n.role~='channel' then return {} end
  if tag==nil or type(tag)=='table' and not next(tag) then c={side=3} end
  if c.side~=1 and c.side~=3 then return {} end
  for _,key in ipairs{'use_filters','deny','set_filters','enabled','pickup','delivery','input_red','input_green'} do
    if c[key]~=nil and type(c[key])~='boolean' then return {} end
  end
  local result={side=c.side,gates={},input_red=c.input_red,input_green=c.input_green,
    filters={},use_filters=c.use_filters==true,deny=c.deny==true,set_filters=c.set_filters==true}
  local gates=c.gates or {}
  if c.service~=nil or c.condition~=nil or c.enabled~=nil then
    -- Older tags stored the active bank, not the Take bank.
    if c.gates~=nil or c.pickup~=nil or c.delivery~=nil then return {} end
    local key=c.service or 'pickup'
    if key~='pickup' and key~='delivery' or c.enabled and not c.condition then return {} end
    if key=='delivery' then result.side=4-c.side end
    gates={[key]=c.condition}
  elseif c.gates~=nil and type(c.gates)~='table' then return {} end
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
  for key,gate in pairs(gates) do
    if key~='pickup' and key~='delivery' or type(gate)~='table' then return {} end
    local enabled=gate.enabled
    if c.condition then enabled=c.enabled end
    if enabled~=nil and type(enabled)~='boolean' then return {} end
    local left=signal(gate.signal)
    local right=gate.right~=nil and signal(gate.right) or nil
    if not left or not cfg.compare[gate.op] then return {} end
    if gate.right~=nil then
      if not right or gate.limit~=nil then return {} end
    elseif not integer(gate.limit,-2147483648,2147483647) then return {} end
    local op=c.condition and inverse[gate.op] or gate.op
    result.gates[key]={signal=left,op=op,right=right,limit=gate.limit,enabled=enabled~=false}
  end
  return result
end
-- A damaged restriction or obsolete front/rear contact must not enable free transfer.
function cfg.restore(n,tag)
  local c=cfg.read(n,tag)
  if n.role=='channel' and not c.side then return cfg.read(n,{side=3,use_filters=true}) end
  return c
end
return cfg
