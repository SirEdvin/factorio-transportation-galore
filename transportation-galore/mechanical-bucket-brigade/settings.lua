local cfg = {}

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

function cfg.offset(n, x, y)
  local f,r = rotate((8-n.entity.direction)%16, x, y)
  return cfg.point(f,r)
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

function cfg.read(mode, tag, flip)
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
