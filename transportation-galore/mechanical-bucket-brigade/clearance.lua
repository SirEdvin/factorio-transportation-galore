local cfg=require('mechanical-bucket-brigade.settings')
local clearance={names={'big-electric-pole','substation','tg-brigade-arm',cfg.crane}}

-- Intersect open parameter intervals. A corner or a run along an edge is clear.
local function clip(lo,hi,start,delta,center,half)
  local x=center-start
  if delta==0 then return lo,math.abs(x)<half and hi or lo end
  local a,b=(x-half)/delta,(x+half)/delta
  return math.max(lo,math.min(a,b)),math.min(hi,math.max(a,b))
end

function clearance.blocker(e,q)
  local p=e.position
  local area={{math.min(p.x,q.x)-1,math.min(p.y,q.y)-1},{math.max(p.x,q.x)+1,math.max(p.y,q.y)+1}}
  for _,other in pairs(e.surface.find_entities_filtered{area=area,name=clearance.names}) do
    local c=other.position
    if other~=e and not (other.name==cfg.crane and q.x==c.x and q.y==c.y) then
      local a,b=clip(0,1,p.x,q.x-p.x,c.x,other.tile_width/2)
      a,b=clip(a,b,p.y,q.y-p.y,c.y,other.tile_height/2)
      if a<b then return other end
    end
  end
end
return clearance
