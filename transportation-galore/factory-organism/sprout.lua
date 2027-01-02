-- Each sheet row adds a disjoint set of fibres to the resting pose. Keep
-- completed rows fixed; only the row at the growing edge changes sprite.
local layers=require('factory-organism.layers')
local cfg=require('factory-organism.settings')
local tendrils=require('factory-organism.tendrils')
local sprout={}
local function drop(v)
  if not v then return end
  for _,o in pairs(v.pieces) do if o.valid then o.destroy() end end
end
local function span(a,b,shape)
  local x,y=b.pos.x-a.pos.x,b.pos.y-a.pos.y
  local length=math.sqrt(x*x+y*y)
  return {a=a,b=b,length=length,x=x/length,y=y/length,angle=(math.atan2(y,x)/(math.pi*2))%1,
    shape=shape,pieces={},steps=0,stage=0}
end
local function draw(v,steps)
  local shape=v.shape
  local stage=math.floor(192*steps/(60*v.length))
  if stage==v.stage then return end
  local w,h=math.max(.1,v.length/6),shape=='Runner' and .93 or 1
  for i=1+math.floor(v.stage/12),math.ceil(stage/12) do
    local id='tg-organism-sprout-'..shape..'-'..math.min(stage,i*12)
    local patch=v.pieces[i]
    if patch then patch.sprite=id
    else
      local p=layers[shape][i]
      local d,o=v.length*.5+p[4]*w/64,p[5]*h/64
      v.pieces[i]=rendering.draw_sprite{sprite=id,surface=v.a.surface,
        target={v.a.pos.x+d*v.x-o*v.y,v.a.pos.y+d*v.y+o*v.x},
        render_layer='lower-object',orientation=v.angle,x_scale=w,y_scale=h}
    end
  end
  v.stage=stage
end

-- Reserve at most one spare connection per endpoint. Check neighbours on
-- attachment, never on a settled tick. Don't trace the tree or cross the core.
function sprout.attach(c,n)
  if n.vein or not n.branch then return end
  local p=c.nodes[c.id].pos
  local best,limit=nil,256
  for id,b in pairs(c.nodes) do
    if b~=n and b.branch and not b.vein and n.branch.parent~=id and b.branch.parent~=n.id then
      local x,y=b.pos.x-n.pos.x,b.pos.y-n.pos.y
      local d=x*x+y*y
      local cross=(p.x-n.pos.x)*y-(p.y-n.pos.y)*x
      if cross*cross>4*d and (d<limit or d==limit and (not best or id<best.id)) then
        best,limit=b,d
      end
    end
  end
  if best then
    local v=best.id<n.id and span(best,n,'Runner') or span(n,best,'Runner')
    n.vein=v;best.vein=v;c.pending[v.a.id]=v
  end
end
function sprout.rebuild(c)
  for _,links in ipairs{c.veins,c.pending} do
    for id,v in pairs(links) do
      if c.nodes[id]~=v.a or c.nodes[v.b.id]~=v.b or v.a.branch.parent==v.b.id or v.b.branch.parent==id then
        drop(v);links[id]=nil;v.a.vein=nil;v.b.vein=nil
      end
    end
  end
  for _,n in pairs(c.nodes) do sprout.attach(c,n) end
  c.resting=nil
end
function sprout.clear(c)
  drop(c.shoot);c.shoot=nil
  for _,v in pairs(c.pending) do drop(v) end
  for _,v in pairs(c.veins) do drop(v) end
end
local function reinforce(c)
  local key,v=next(c.pending)
  v.steps=v.steps+cfg.rate(c.entity.force,'growth')
  if v.steps<v.length*60 then draw(v,v.steps);return end
  drop(v)
  local p,q=v.a.pos,v.b.pos
  v.pieces={rendering.draw_sprite{sprite='tg-organism-vein',surface=v.a.surface,
    target={(p.x+q.x)/2,(p.y+q.y)/2},render_layer='lower-object',orientation=v.angle,
    x_scale=v.length/6,y_scale=.93}}
  c.pending[key]=nil;c.veins[key]=v
end
local function tint(v,color)
  if v then for _,o in pairs(v.pieces) do if o.valid then o.color=color end end end
end
function sprout.tick(c)
  local t=c.tip
  if c.shoot and (not t or t.target~=c.shoot.b or t.origin~=c.shoot.a) then
    drop(c.shoot);c.shoot=nil
  end
  if t and t.steps>0 then
    t.shape=t.shape or tendrils.choose(c,t.target)
    c.shoot=c.shoot or span(t.origin,t.target,t.shape)
    draw(c.shoot,t.steps)
  elseif not t and c.expanding and next(c.pending) then reinforce(c) end
  local asleep=not c.awake
  if c.resting==asleep then return end
  c.resting=asleep
  local color=asleep and {.54,.73,.96,1} or {1,1,1,1}
  c.heart.color=color
  tint(c.shoot,color)
  for _,v in pairs(c.pending) do tint(v,color) end
  for _,v in pairs(c.veins) do tint(v,color) end
  for _,n in pairs(c.nodes) do
    local a=n.branch
    if a and a.sprite.valid and a.rot==0 then a.sprite.color=color end
  end
end
return sprout
