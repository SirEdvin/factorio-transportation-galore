-- Articulate two hydraulic sections and move the bail independently of the rim.
local tau=math.pi*2
local cfg=require('mechanical-bucket-brigade.settings')
local capacity=cfg.capacity
local water={.18,.71,1}
local function part(n,key,name,x,y,layer)
  local o=n.parts[key]
  local path=key=='fill' and n.slot.valid_for_read and 'item/'..n.slot.name or 'tg-brigade-reach-'..name
  if not o or not o.valid then
    o=rendering.draw_sprite{sprite=path,target={x,y},surface=n.entity.surface,render_layer=layer}
    n.parts[key]=o
  else
    o.visible=true;o.target={x,y}
    if o.sprite~=path then o.sprite=path end
  end
  return o
end
local function beam(n,key,name,x,y,u,v,thickness,layer)
  local dx,dy=u-x,v-y
  local o=part(n,key,name,(x+u)/2,(y+v)/2,layer)
  o.orientation=(math.atan2(dy,dx)/tau)%1
  o.x_scale=math.max(.02,math.sqrt(dx*dx+dy*dy)/(name=='jet' and 1.52 or 3))
  o.y_scale=thickness
  return o
end
local function boom(n,k,x,y,u,v)
  beam(n,'shade-'..k,'shade-'..k,x+.73,y+.42,u+.73,v+.42,.76,'object-under')
  beam(n,k,k,x,y,u,v,.76,'higher-object-under')
end
local function pose(n,dest,frame,peer,side,pouring)
  local color = pouring or (n.fluid and n.fluid.name)
  local fluid = color and color ~= 'water' and prototypes.fluid[color]
  local tint = fluid and fluid.base_color or water
  local p=n.entity.position
  local x,y=p.x,p.y
  local q=math.min(1,math.min(frame,40-frame)/(peer and 18 or 16))
  local f=.5-.5*math.cos(math.pi*q)
  local dx,dy=dest.x-x,dest.y-y
  local lift=math.sin(math.pi*f)
  local rest=1-f
  local cradle=cfg.tile(n,{f=1.27,r=0})
  local cx=x+(cradle.x-x)*rest+dx*f
  local cy=y-1.10+(cradle.y-y)*rest+dy*f-.93*lift
  local sx,sy
  if peer then
    -- Both wrists use the sender's normal, even after custody swaps at the latch.
    local scale=side*.69*f/math.max(.01,math.sqrt(dx*dx+dy*dy))
    if n.pair.b==n then scale=-scale end
    sx,sy=-dy*scale,dx*scale
    cx,cy=cx+sx,cy+sy
  else
    cy=cy+.34*f
  end
  local tilt=0
  if pouring and frame>=13 and frame<29 then
    tilt=math.max(0,math.min(3,math.floor(math.min(frame-12,30-frame)/2)))
    local turn=math.min(1,math.min(frame-12,29-frame)/5)
    cx=cx-.45*f*turn;cy=cy-.65*f*turn
  end
  local px,py=x,y-1.19
  local elbow=cfg.tile(n,{f=-.49,r=-.74})
  local ex=x+(elbow.x-x)*rest+dx*.44*f-.27*dy*f
  local ey=y-2.02+(elbow.y-y)*rest+dy*.43*f-.85*lift
  -- Keep the folded elbow off the wrist on short northbound reaches.
  if dy<0 then ex=ex+.42*f end
  local tip=cy-.72
  local wx,wrist=cx,tip
  if peer then
    local slide=math.max(0,1-math.abs(frame-20)/5)
    wx,wrist=cx-sx*slide,tip-sy*slide
    if slide>0 then beam(n,'slide','heel',wx,wrist,cx,tip,.45,'higher-object-above') end
  end
  if n.parts.slide then n.parts.slide.visible=peer and math.abs(frame-20)<5 or false end
  boom(n,'heel',px,py,ex,ey);boom(n,'jib',ex,ey,wx,wrist)
  for key,o in pairs(n.parts) do
    if key=='fill' or key=='glint' or key=='stream' or key=='spray' then o.visible=false end
  end
  part(n,'axle','knuckle',px,py,'higher-object-above')
  part(n,'elbow','knuckle',ex,ey,'higher-object-above')
  part(n,'wrist','knuckle',wx,wrist,'higher-object-above')
  part(n,'shadow','shade-ladle0',cx+.52,cy+.65,'object-under')
  part(n,'pan','ladle'..tilt,cx,cy,'train-stop-top')
  if n.slot.valid_for_read then
    local fill=part(n,'fill','bundle',cx,cy-.17,'item-in-inserter-hand')
    fill.color={1,1,1};fill.x_scale=.79;fill.y_scale=.79
  elseif n.fluid or tilt>0 and frame<=23 then
    local level=(n.fluid and n.fluid.amount or 0)/capacity
    if tilt>0 then level=math.min(level+.38,math.max(0,(24-frame)/8)) end
    if level>0 then
      local fill=part(n,'fill','liquid',cx+tilt*.075,cy+.20*(1-level)+.045*tilt,'item-in-inserter-hand')
      fill.color=tint;fill.x_scale=(1-tilt*.17)*(.64+.36*level);fill.y_scale=.55+.45*level
      if tilt==0 then part(n,'glint','glint',cx,cy+.20*(1-level),'above-inserters') end
    end
  end
  if tilt>=2 and frame>=17 and frame<26 then
    local x1,y1=cx+.46,cy+.19
    local x2,y2=dest.x+.18,dest.y+.06
    local d=math.min(1,(frame-16)/3)
    local a=math.max(0,(frame-22)/4)
    local function jet(k,width,offset)
      return beam(n,k,'jet',x1+offset+(x2-x1)*a,y1+(y2-y1)*a,
        x1+offset+(x2-x1)*d,y1+(y2-y1)*d,width,'item-in-inserter-hand')
    end
    jet('stream',1.45,0).color=tint;jet('spray',.26,-.068)
  end
  part(n,'bail','bail',cx,cy,'above-inserters')
end
return pose