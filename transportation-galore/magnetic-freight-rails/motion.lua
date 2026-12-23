local T=require('magnetic-freight-rails.traffic')
local C=require('magnetic-freight-rails.cargo')
local E=require('magnetic-freight-rails.energy')
local path=require('magnetic-freight-rails.path')
local M={}
-- 60,000 time units/s. Millitiles/s times elapsed time gives exact fixed-point progress.
local scale=60000000
local drag=180000 -- joules per tile off track
-- Sweep the same deck-to-socket chord for every substep of this tick.
local function station_motion(b,t,left)
  local n,p=t.station,t.port
  local u=(game.tick-t.start)/t.duration
  if not t.launch then u=1-u end
  local dx,dy=path.unit(p.h)
  local forward=(t.launch and 1.5 or -1.5)*u*u
  local side=u*u*(3-2*u)
  local x,y=n.x+dx*forward+dy*side,n.y+dy*forward-dx*side
  b.vx,b.vy,b.due=(x-b.x)/left,(y-b.y)/left,left
  t.lift=1-side
end
local function moving(list,left)
  for _,b in ipairs(list) do
    if b.transfer then
      station_motion(b,b.transfer,left)
    else
      if b.route and not path.support(b.route[b.i]) then T.derail(b,'gap',b.route[b.i].n.entity) end
      local speed=E.speed(b.mass,b.k)
      local x,y=path.unit(b.h)
      b.rate,b.vx,b.vy=speed,x*speed/scale,y*speed/scale
      if b.hits then
        b.due=speed>0 and math.ceil((b.k*scale-(b.drag or 0))/(drag*speed)) or 0
      else
        local step=b.route[b.i]
        local mid=step.mid*60000
        b.edge=b.dist<mid and mid or step.len*60000
        b.due=math.ceil((b.edge-b.dist)/speed)
      end
    end
  end
end
local function advance(b,dt)
  b.x,b.y=b.x+dt*b.vx,b.y+dt*b.vy
  if b.transfer then return end
  if b.hits then
    local cost=dt*b.rate*drag+(b.drag or 0)
    b.k=math.max(0,b.k-math.floor(cost/scale))
    b.drag=cost%scale
  else
    b.dist=math.min(b.edge,b.dist+dt*b.rate)
    if b.dist==b.edge then
      local step=b.route[b.i]
      local p=b.dist==step.mid*60000 and step.n or step.exit
      b.x,b.y=p.x,p.y
    end
  end
end
-- Slab intersection in the actual box frame; the shell has a .24 tile half-width.
local function slab(x,v,r,lo,hi)
  if v==0 then if math.abs(x)<=r then return lo,hi end; return end
  local a,z=(-r-x)/v,(r-x)/v
  return math.max(lo,math.min(a,z)),math.min(hi,math.max(a,z))
end
local function hit(b,box,dt)
  local a,z=box.left_top,box.right_bottom
  local x,y=b.x-(a.x+z.x)/2,b.y-(a.y+z.y)/2
  local vx,vy=b.vx,b.vy
  if box.orientation then
    local angle=box.orientation*2*math.pi
    local c,s=math.cos(angle),math.sin(angle)
    x,y,vx,vy=x*c+y*s,y*c-x*s,vx*c+vy*s,vy*c-vx*s
  end
  local lo,hi=slab(x,vx,(z.x-a.x)/2+.24,0,dt)
  if lo and lo<=hi then
    lo,hi=slab(y,vy,(z.y-a.y)/2+.24,lo,hi)
    if lo and lo<=hi then return lo end
  end
end
local function contact(b,o,dt)
  local moving=storage.mag.moving[o.id]
  local x,y=b.x-o.x,b.y-o.y
  local dx,dy=b.vx-(moving and o.vx or 0),b.vy-(moving and o.vy or 0)
  local v=dx*dx+dy*dy
  local u=x*dx+y*dy
  local c=x*x+y*y-.48*.48
  if c<=0 then return 0 end
  if v==0 or u>=0 or u*u<v*c then return end
  local t=(-u-math.sqrt(u*u-v*c))/v
  if t<=dt then return t end
end
local function sweep(list,dt)
  local best
  local function consider(t,b,key,e,o)
    if t and (not best or t<best.time or t==best.time and (b.id<best.b.id or b.id==best.b.id and key<best.key)) then
      best={time=t,b=b,key=key,entity=e,other=o}
    end
  end
  for _,b in ipairs(list) do
    if b.hits and b.k>0 then
      local x,y=b.x+b.vx*dt,b.y+b.vy*dt
      local area={{math.min(x,b.x)-.25,math.min(y,b.y)-.25},{math.max(x,b.x)+.25,math.max(y,b.y)+.25}}
      for _,e in pairs(b.surface.find_entities_filtered{area=area}) do
        if e.valid and e~=b.ignore and e.is_entity_with_health and e.health>0 and e.type~='entity-ghost'
          and (e.destructible or not e.prototype.hidden) and e.type~='item-entity' then
          local key='e'..(e.unit_number or (e.name..':'..e.position.x..':'..e.position.y))
          if not b.hits[key] then
            consider(hit(b,e.bounding_box,dt),b,key,e)
            if e.secondary_bounding_box then consider(hit(b,e.secondary_bounding_box,dt),b,key,e) end
          end
        end
      end
      for _,o in pairs(storage.mag.shells) do
        local key='b'..o.id
        if o~=b and b.surface==o.surface and not b.hits[key] then consider(contact(b,o,dt),b,key,nil,o) end
      end
    end
  end
  return best
end
local function impact(event)
  local b,o,e=event.b,event.other,event.entity
  b.hits[event.key]=true
  if b.k>=1300000 then b.crushed=true end
  if o then
    local transfer=math.floor(b.k*.5)
    b.k=0
    if transfer>0 then
      if o.berth then o.h=b.h end
      T.derail(o,'collision',o.route and o.route[o.i].n.entity)
      o.hits['b'..b.id]=true
      o.k=o.k+math.min(transfer,math.max(0,E.target(o.mass,120)-o.k))
    end
  elseif e.valid then
    local spent=math.min(b.k,450000)
    b.k=b.k-spent
    if e.destructible then e.damage(spent/1000,b.force,'impact') end
    if e.valid and e.health and e.health>0 then b.k=0 end
  end
end
local function before(a,b) return a.id<b.id end
function M.step()
  local g=storage.mag
  local left=1000
  while left>0 and next(g.moving) do
    local list={}
    for _,b in pairs(g.moving) do
      local t=b.transfer
      if t and (t.rev~=t.station.rev or not path.live(t.station) or not path.support(b.route[b.i])) then
        T.retire(b,'unsupported')
      else list[#list+1]=b end
    end
    table.sort(list,before)
    moving(list,left)
    local dt=left
    for _,b in ipairs(list) do dt=math.min(dt,b.due) end
    local event=sweep(list,dt)
    if event then dt=math.ceil(event.time) end
    for _,b in ipairs(list) do advance(b,dt) end
    left=left-dt
    if event then impact(event) end
    T.request(list)
    for _,b in ipairs(list) do
      if g.moving[b.id] then
        if b.hits then
          if b.k<=0 or b.rate==0 then
            C.place(b)
            T.retire(b,b.crushed and 'destroyed' or b.accident,b.crushed)
          end
        elseif b.transfer then
          if left==0 and game.tick-b.transfer.start>=b.transfer.duration then T.transferred(b) end
        elseif b.dist==b.edge then T.boundary(b) end
      end
    end
    T.wake()
  end
  for _,b in pairs(g.moving) do C.place(b) end
end
return M
