-- Only the walker moves. The shell, shadow and load follow its entity and
-- disappear with it, including on mining or destruction between ticks.
local motion={}
local function load(inv)
  for i=1,#inv do if inv[i].valid_for_read then return inv[i] end end
end
local function draw(w,sprite,layer,scale)
  return rendering.draw_sprite{sprite=sprite,target=w,surface=w.surface,render_layer=layer,
    x_scale=scale or 1,y_scale=scale or 1}
end
local function frame(v,name,height,dx,dy)
  local w,m=v.entity,v.motion
  dx,dy=dx or 0,dy or 0
  local key='tg-mimic-'..name
  if not (m.body and m.body.valid and m.shadow.valid) then
    if m.body and m.body.valid then m.body.destroy() end
    if m.shadow and m.shadow.valid then m.shadow.destroy() end
    m.body=draw(w,key,'object')
    m.shadow=draw(w,key..'-shadow','lower-object')
    m.x=nil
  elseif name~=m.pose then
    m.body.sprite=key;m.shadow.sprite=key..'-shadow'
  end
  local shifted=dx~=m.x or dy~=m.y
  if shifted then
    m.body.target={entity=w,offset={dx,dy}}
    m.shadow.target={entity=w,offset={dx,dy}}
  end
  -- A real stack can spoil in transit. Don't rebuild a manifest to show it.
  local s=m.stack
  if s and not (s.valid and s.valid_for_read) then
    m.stack=load(v.inv);s=m.stack
  end
  if s then
    if not (m.load and m.load.valid) then
      m.load=draw(w,'item/'..s.name,'higher-object-under',.45);shifted=true
    elseif m.item~=s.name then m.load.sprite='item/'..s.name end
    m.item=s.name
    if shifted or height~=m.height then m.load.target={entity=w,offset={dx,dy-.32-.30*height}} end
  elseif m.load then
    if m.load.valid then m.load.destroy() end
    m.load=nil
  end
  m.pose,m.height,m.x,m.y=name,height,dx,dy
end
local function lift(v,i,dx,dy) frame(v,'lift-'..i,i/12,dx,dy) end
function motion.start(v)
  v.motion={origin=v.entity.position,distance=0,rise=game.tick,stack=load(v.inv)}
  lift(v,0)
end
function motion.unfolding(v)
  local m=v.motion
  if not m.rise then return false end
  local i=game.tick-m.rise
  if i<=12 then
    v.entity.disabled_by_script=true;lift(v,i);return true
  end
  m.rise=nil;v.entity.disabled_by_script=false
  return false
end
function motion.stride(v,dx,dy)
  local m,p=v.motion,v.entity.position
  local x,y=p.x+(dx or 0),p.y+(dy or 0)
  local a,b=x-m.origin.x,y-m.origin.y
  if a==0 and b==0 then lift(v,12,dx,dy);return end
  m.origin={x=x,y=y}
  -- Follow actual displacement through bends, not the command's heading or age.
  m.distance=(m.distance+math.sqrt(a*a+b*b))%.96
  local heading=math.floor(math.atan2(a,-b)*4/math.pi+.5)%8
  local pose=math.floor(m.distance*16/.96+.5)%16
  frame(v,'walk-'..heading..'-'..pose,1,dx,dy)
end
function motion.stop(v)
  v.motion.rise=nil;v.motion.origin=v.entity.position;lift(v,12)
end
function motion.docked(v,b)
  -- A native unit can stop almost half a tile short. Keep the final approach
  -- on this claim, so a replacement bay never inherits a half-finished fold.
  local leg,p=v.leg,v.entity.position
  leg.fold=leg.fold or game.tick
  local t=game.tick-leg.fold
  local x,y=b.x-p.x,b.y-p.y
  if t<=6 then
    local f=1-(1-t/6)^2
    motion.stride(v,x*f,y*f);return false
  end
  local i=math.max(0,(12-t)*2)
  lift(v,i,x,y)
  return i==0
end
return motion
