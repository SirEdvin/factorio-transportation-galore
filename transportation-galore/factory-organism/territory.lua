-- Each core indexes just the buildings in reach of its existing roots. A rival
-- may watch the same target, but only arrival writes the reverse owner index.
local cfg=require('factory-organism.settings')
local tendrils=require('factory-organism.tendrils')
local sprout=require('factory-organism.sprout')
local guides=require('factory-organism.guides')
local circuit=require('factory-organism.circuit')
local panel=require('factory-organism.panel')
local territory={}
local kinds={'container','logistic-container','linked-container','infinity-container',
  'storage-tank','assembling-machine','furnace','rocket-silo'}
local public={}
for _,kind in ipairs(kinds) do public[kind]=true end
territory.kinds=kinds
local function role(e)
  if not public[e.type] or not e.unit_number or e.name:match('^tg%-') then return end
  local p=e.prototype
  if not p.is_building or not p.selectable_in_game then return end
  if e.type=='storage-tank' then return 'tank' end
  local chest=e.get_inventory_name(defines.inventory.chest)
  if chest=='chest' or chest=='linked_container_main' then return 'chest' end
  if e.get_inventory_name(defines.inventory.crafter_input)=='crafter_input' then return 'machine' end
end
local function distance(a,b)
  local x,y=a.x-b.x,a.y-b.y
  return x*x+y*y
end
function territory.reaches(a,b) return distance(a,b)<=256 end
local function node(e,kind)
  return {entity=e,id=e.unit_number,kind=kind,pos=e.position,force=e.force.index,surface=e.surface.index}
end
local function current(n)
  local e=n.entity
  return e.valid and e.force.index==n.force and e.surface.index==n.surface and distance(e.position,n.pos)==0
end
local function watch(c,e)
  local id=e.unit_number
  if not id or c.nodes[id] or c.frontier[id] then return end
  local kind=role(e)
  if kind then c.frontier[id]=node(e,kind);c.dirty=true end
end
local function discover(c,n)
  for _,e in pairs(n.entity.surface.find_entities_filtered{position=n.pos,radius=16.01,type=kinds}) do
    if territory.reaches(n.pos,e.position) then watch(c,e) end
  end
end
-- Local build and release wakes include previously claimed targets. Never pass
-- a vanilla container through a sibling's private clone or removal handler.
function territory.changed(e)
  local s=storage.organism
  if not next(s.cores) or not e.valid or not role(e) then return end
  local seen={}
  for _,a in pairs(e.surface.find_entities_filtered{position=e.position,radius=16.01}) do
    local id=a.unit_number
    local c=id and (s.cores[id] or s.owners[id])
    if c and not seen[c.id] and territory.reaches(a.position,e.position) then
      seen[c.id]=true;watch(c,e);c.dirty=true
    end
  end
end
local function release(c,n)
  local s=storage.organism
  tendrils.remove(c,n)
  s.owners[n.id]=nil;s.registered[n.reg]=nil;c.nodes[n.id]=nil
  if n.entity.valid then territory.changed(n.entity) end
end
function territory.remove(c)
  local s=storage.organism
  panel.remove(c);circuit.clear(c);sprout.clear(c)
  if c.heart and c.heart.valid then c.heart.destroy() end
  s.cores[c.id]=nil;s.registered[c.reg]=nil
  for i,id in ipairs(s.order) do if id==c.id then table.remove(s.order,i);break end end
  for id,n in pairs(c.nodes) do if id~=c.id then release(c,n) end end
  guides.changed(c)
end
-- Flood the implicit graph only on a topology change. A marked bridge still
-- exists; it cannot transact or start a new branch until its mark is cleared.
function territory.rebuild(c)
  if not c.entity.valid then territory.remove(c);return end
  tendrils.heartbeat(c,c.pose or 0)
  local root=node(c.entity,'root')
  c.rate=cfg.rate(c.entity.force,'metabolism')
  c.checked=game.tick
  c.surface=root.surface;c.nodes[c.id]=root
  local queue,connected={root},{[c.id]=true}
  local i=1
  while i<=#queue do
    local origin=queue[i];i=i+1
    for id,n in pairs(c.nodes) do
      if not connected[id] and current(n) and n.force==root.force and n.surface==root.surface
          and territory.reaches(n.pos,origin.pos) then
        connected[id]=origin;queue[#queue+1]=n
      end
    end
  end
  for id,n in pairs(c.nodes) do if not connected[id] then release(c,n) end end
  -- Keep the original growth tree unless it was cut. A surviving alternate
  -- path then gets a rooted set of links, without buying the members again.
  local cut=false
  for j=2,#queue do
    local n=queue[j]
    local p=n.branch and c.nodes[n.branch.parent]
    if not p or not territory.reaches(p.pos,n.pos) then cut=true;break end
  end
  for j=2,#queue do
    local n=queue[j]
    tendrils.attach(c,n,cut and connected[n.id] or c.nodes[n.branch.parent])
  end
  c.frontier={};c.dirty=true
  for _,n in ipairs(queue) do discover(c,n) end
  sprout.rebuild(c)
  guides.changed(c,c.entity)
end
function territory.check(c)
  for _,n in pairs(c.nodes) do
    if not current(n) then territory.rebuild(c);return end
  end
end
function territory.lost(reg)
  local s=storage.organism
  local id=s.registered[reg]
  if not id then return end
  if s.cores[id] then territory.remove(s.cores[id])
  elseif s.owners[id] then territory.rebuild(s.owners[id]) end
end
local function open(c,n)
  return not storage.organism.owners[n.id] and n.force==c.nodes[c.id].force and not n.entity.to_be_deconstructed()
end
local function better(t,rank,d,id,origin)
  if not t or rank~=t.rank then return not t or rank<t.rank end
  if d~=t.d then return d<t.d end
  if id~=t.target.id then return id<t.target.id end
  return origin<t.origin.id
end
local function choose(c)
  local tip
  for id,n in pairs(c.frontier) do
    if not current(n) then
      c.frontier[id]=nil
      if n.entity.valid then territory.changed(n.entity) end
    elseif open(c,n) then
      local rank=n.kind=='machine' and 2 or 1
      for key,a in pairs(c.nodes) do
        local d=distance(a.pos,n.pos)
        if d<=256 and better(tip,rank,d,id,key) and not a.entity.to_be_deconstructed() then
          tip={target=n,origin=a,rank=rank,d=d,length=math.sqrt(d),paid=0,steps=0}
        end
      end
    end
  end
  c.tip=tip;c.dirty=false
end
local function valid(c,t)
  return c.nodes[t.origin.id] and current(t.origin) and current(t.target)
    and not storage.organism.owners[t.target.id] and t.target.force==c.nodes[c.id].force
end
function territory.audit(c)
  territory.check(c)
  c.checked=game.tick
  for id,n in pairs(c.frontier) do
    if not current(n) then
      c.frontier[id]=nil;c.dirty=true
      if n.entity.valid then territory.changed(n.entity) end
    end
  end
end
function territory.grow(c)
  local t=c.tip
  if t and not valid(c,t) then c.tip=nil;c.dirty=true end
  if not c.expanding then return end
  if not c.tip and c.dirty then
    territory.check(c)
    if not c.entity.valid then return end
    choose(c)
  end
  t=c.tip
  if not t or t.target.entity.to_be_deconstructed() or t.origin.entity.to_be_deconstructed() then return end
  -- Integer sixtieths of a tile prevent drift on long spans and research changes.
  local goal=math.min(t.steps+cfg.rate(c.entity.force,'growth'),t.length*60)
  if goal>t.paid*60 and c.growth>=1 then t.paid=t.paid+1;c.growth=c.growth-1 end
  t.steps=math.min(goal,t.paid*60)
  if t.steps<t.length*60 then return end
  territory.check(c)
  if not c.entity.valid or not valid(c,t) then c.tip=nil;c.dirty=true;return end
  local n,s=t.target,storage.organism
  n.reg=script.register_on_object_destroyed(n.entity)
  s.registered[n.reg]=n.id;s.owners[n.id]=c;c.nodes[n.id]=n
  tendrils.attach(c,n,t.origin,t.shape)
  sprout.attach(c,n)
  guides.changed(c,n.entity)
  c.frontier[n.id]=nil;c.tip=nil;c.dirty=true
  discover(c,n)
end
return territory
