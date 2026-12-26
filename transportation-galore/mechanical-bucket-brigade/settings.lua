local cfg = {capacity=75, roles={'take','put'}, opposite={take='put',put='take'},
  crane='tg-brigade-crane',ops={'<','≤','=','≠','≥','>'}}

-- Local offsets from a 2×2 pivot to tile centres. Reflection negates the right axis.
function cfg.point(f, r)
  if type(f) == 'number' and type(r) == 'number' and f%1 == .5 and r%1 == .5
      and f*f+r*r <= 36 and (math.abs(f) > 1 or math.abs(r) > 1) then
    return {f=f, r=r}
  end
end

local function rotate(d, f, r)
  if d == 0 then return r, -f end
  if d == 4 then return f, r end
  if d == 8 then return -r, f end
  return -f, -r
end

function cfg.tile(n, point)
  local x,y = rotate(n.entity.direction, point.f, point.r)
  local p = n.entity.position
  return {x=p.x+x, y=p.y+y}
end

function cfg.offset(n, x, y, peer)
  local f,r = rotate((8-n.entity.direction)%16, x, y)
  if peer then return cfg.peer(f,r) end
  return cfg.point(f,r)
end

function cfg.peer(f,r)
  if type(f)=='number' and type(r)=='number' and f%1==0 and r%1==0 and f*f+r*r<=144
      and (math.abs(f)>=2 or math.abs(r)>=2) then return {f=f,r=r,peer=true} end
end

function cfg.index(list,p)
  for i,q in ipairs(list) do if q.f==p.f and q.r==p.r then return i end end
end

local function point(p, flip)
  if type(p) == 'table' and type(p.r) == 'number' then return cfg.point(p.f, flip and -p.r or p.r) end
end

local function filters(list)
  if type(list) ~= 'table' then return end
  local result = {}
  for _,v in ipairs(list) do
    if type(v) == 'table' and (v.type == 'item' or v.type == 'fluid') and type(v.name) == 'string' then
      -- Missing prototypes still restrict a branch rather than making it a wildcard.
      result[#result+1] = {type=v.type, name=v.name}
      if #result == 8 then break end
    end
  end
  if #result > 0 then return result end
end

local function signal(s)
  if type(s)~='table' or type(s.name)~='string' then return end
  local kind=s.type or 'item'
  if not (kind=='item' or kind=='fluid' or kind=='virtual') then return end
  if s.quality~=nil and type(s.quality)~='string' then return end
  return {type=kind,name=s.name,quality=s.quality}
end

function cfg.valid(s)
  return s and prototypes[s.type=='virtual' and 'virtual_signal' or s.type][s.name]
    and (not s.quality or prototypes.quality[s.quality])
end

local function crane(tag,flip)
  local c={version=1,take={},put={},filters={}}
  if type(tag)~='table' or tag.version~=1 then return c end
  for _,key in ipairs{'use_filters','deny','enabled','set_filters'} do
    if tag[key]~=nil and type(tag[key])~='boolean' then return end
    c[key]=tag[key]==true
  end
  for _,key in ipairs(cfg.roles) do
    if type(tag[key] or {})~='table' then return end
    for _,v in ipairs(tag[key] or {}) do
      if type(v)~='table' or type(v.r)~='number' then return end
      local p=(v.peer==true and cfg.peer or cfg.point)(v.f,flip and -v.r or v.r)
      if not p then return end
      if not cfg.index(c[key],p) then table.insert(c[key],p) end
    end
  end
  if type(tag.filters or {})~='table' then return end
  for i,v in pairs(tag.filters or {}) do
    if type(i)=='string' and i:match('^[1-5]$') then i=tonumber(i) end
    local s=signal(v)
    if not s or s.type=='virtual' or type(i)~='number' or i%1~=0 or i<1 or i>5 or c.filters[i] then return end
    c.filters[i]=s
  end
  local g=tag.condition
  if g~=nil then
    if type(g)~='table' or not cfg.compare[g.op] then return end
    local left,right,k=signal(g.signal),signal(g.right),g.limit
    if not left or g.right~=nil and (not right or k~=nil) then return end
    if not right and (type(k)~='number' or k%1~=0 or k< -2147483648 or k>2147483647) then return end
    c.condition={signal=left,right=right,limit=k,op=g.op}
  elseif c.enabled then return end
  return c
end

cfg.compare={['<']=function(a,b) return a<b end,['≤']=function(a,b) return a<=b end,
  ['=']=function(a,b) return a==b end,['≠']=function(a,b) return a~=b end,
  ['≥']=function(a,b) return a>=b end,['>']=function(a,b) return a>b end}
local wire=defines.wire_connector_id
local function read(n,s) return n.entity.get_signal(s,wire.circuit_red,wire.circuit_green) end
function cfg.permits(n)
  local g=n.cfg.condition
  return not n.cfg.enabled or cfg.valid(g.signal) and (not g.right or cfg.valid(g.right))
    and cfg.compare[g.op](read(n,g.signal),g.right and read(n,g.right) or g.limit)
end

function cfg.admits(n,stack,fluid)
  local c=n.cfg
  if not c.use_filters and not c.set_filters then return true end
  local kind,name,grade
  if fluid then kind,name='fluid',fluid.name else kind,name,grade='item',stack.name,stack.quality.name end
  if c.set_filters then
    return prototypes[kind][name] and read(n,{type=kind,name=name,quality=grade})>0
  end
  for _,s in pairs(c.filters) do
    if s.type==kind and s.name==name and (not grade or not s.quality or grade==s.quality) then return not c.deny end
  end
  return c.deny
end

function cfg.read(mode, tag, flip)
  if mode=='crane' then return crane(tag,flip) or crane() end
  if type(tag) ~= 'table' then return {} end
  if mode == 'arm' then return {pick=point(tag.pick,flip), drop=point(tag.drop,flip)} end
  if mode == 'split' or mode == 'merge' then
    local left,right = filters(tag.left),filters(tag.right)
    if flip then left,right = right,left end
    return {left=left,right=right}
  end
  return {}
end

function cfg.matches(list, n)
  if not list then return true end
  for _,v in ipairs(list) do
    if v.type == 'fluid' and n.fluid and v.name == n.fluid.name then return true end
    if v.type == 'item' and n.slot.valid_for_read and v.name == n.slot.name then return true end
  end
  return false
end
return cfg
