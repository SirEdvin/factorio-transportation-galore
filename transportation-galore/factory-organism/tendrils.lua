-- Ground sprites are consumers of territory and dispatch results, never a
-- source of connectivity or custody. Only changing branches need tick work.
local shapes=require('factory-organism.tissue')
local tendrils={}
local beat,heart={},{}
for tick=0,59 do
  local swell=(.5-.5*math.cos(tick/60*math.pi*2))^1.7
  beat[tick]=math.floor(12*swell+.5)
  heart[tick]=math.floor(3*swell+.5)
end

-- Anchor to the actual entity: mining and surface changes retire its render
-- object automatically. Rebuild only when the target has changed surfaces.
function tendrils.heartbeat(c,k)
  if not c.heart or not c.heart.valid then
    if not c.entity.valid then return end
    c.heart=rendering.draw_sprite{sprite='tg-organism-heart-'..k,target=c.entity,
      surface=c.entity.surface,render_layer='object'}
  elseif c.pose~=k then
    c.heart.sprite='tg-organism-heart-'..k
  end
  c.pose=k
end

function tendrils.choose(c,n)
  local p=n.entity.prototype
  if math.max(p.tile_width,p.tile_height)==1 then
    c.small=(c.small or c.pattern)%3+1
    return shapes[c.small*3]
  end
  c.wide=((c.wide or c.pattern*2)%6)+1
  return shapes[c.wide+math.floor((c.wide-1)/2)]
end

local function paint(a,k)
  if a.frame~=k then
    a.frame=k
    a.sprite.sprite=a.prefix..k
  end
  if a.tint~=a.rot then
    local r=a.rot
    a.sprite.color={r=1-.835*r*(1.35-.35*r),g=1-.665*r,b=1-.59*r*(1.30-.30*r),a=1}
    a.tint=r
  end
end

function tendrils.attach(c,n,parent,shape)
  local a=n.branch
  if not a then
    a={prefix='tg-organism-'..(shape or tendrils.choose(c,n)),mode='idle',rot=0,frame=0}
    n.branch=a
  end
  local p,q=parent.pos,n.pos
  if a.sprite and a.sprite.valid then
    if a.parent==parent.id and a.x==p.x and a.y==p.y then return end
    a.sprite.destroy()
  end
  a.parent=parent.id;a.x=p.x;a.y=p.y
  local x,y=q.x-p.x,q.y-p.y
  local length=math.sqrt(x*x+y*y)
  a.sprite=rendering.draw_sprite{sprite=a.prefix..a.frame,surface=n.entity.surface,
    target={(p.x+q.x)/2,(p.y+q.y)/2},render_layer='lower-object',
    orientation=length>0 and (math.atan2(y,x)/(2*math.pi))%1 or 0,x_scale=math.max(.1,length/6)}
  a.tint=nil
  paint(a,a.frame)
end

function tendrils.remove(c,n)
  local a=n.branch
  if a and a.sprite.valid then a.sprite.destroy() end
  c.changing[n.id]=nil;c.active[n.id]=nil
end

local function change(c,id,mode)
  local a=c.nodes[id].branch
  if a.mode==mode then return end
  a.mode=mode;a.since=game.tick;a.start=a.rot
  c.changing[id]=a
end

function tendrils.settle(c,working,blocked)
  for id in pairs(c.active) do
    if not working[id] and not (blocked and blocked[id]) then change(c,id,'idle') end
  end
  for id in pairs(working) do change(c,id,'work') end
  if blocked then
    for id in pairs(blocked) do
      if not working[id] then change(c,id,'starve');working[id]=true end
    end
  end
  c.active=working
end

function tendrils.stop(c)
  tendrils.heartbeat(c,0)
  for id in pairs(c.active) do change(c,id,'idle') end
  c.active={}
  for id,a in pairs(c.changing) do
    a.rot=0
    if a.sprite.valid then paint(a,0) end
    c.changing[id]=nil
  end
end

function tendrils.tick(c,now)
  local phase=(now-c.planted)%60
  local frame=beat[phase]
  local pose=c.served>0 and heart[phase] or 0
  if c.pose~=pose then tendrils.heartbeat(c,pose) end
  for id,a in pairs(c.changing) do
    local target=a.mode=='starve' and 1 or 0
    local u=math.min(1,(now-a.since)/(target==1 and 240 or 32))
    a.rot=a.start+(target-a.start)*u*u*(3-2*u)
    if a.sprite.valid then paint(a,a.mode=='work' and frame or 0) end
    if a.mode~='work' and a.rot==target then c.changing[id]=nil end
  end
end
return tendrils
