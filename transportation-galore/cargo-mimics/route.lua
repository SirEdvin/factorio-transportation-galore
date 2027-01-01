local cargo=require('cargo-mimics.cargo')
local motion=require('cargo-mimics.motion')
local signals=require('cargo-mimics.signals')
local enabled=settings.startup['tg-enable-cargo-mimics'].value
local route={}
local diode=defines.entity_status_diode
local function status(v,key,name)
  if v.status==key and v.display==name then return end
  v.status,v.display=key,name
  v.entity.custom_status={label={'tg-mimic.'..key,name},diode=key=='blocked' and diode.red or
    (key=='rest' or key=='moving') and diode.green or diode.yellow}
end
local function scope(e,name) return e.force.index..':'..e.surface.index..':'..name end
local function available(b)
  local e=b.entity
  return e.valid and not e.to_be_deconstructed() and e.force==b.force and e.surface==b.surface
    and e.position.x==b.x and e.position.y==b.y and storage.mimics.bays[b.id]==b
end
function route.watch(v)
  local g=storage.mimics
  g.observe[v.id]=enabled and v.bay and (v.manual or v.auto and #v.rows>0) and v or nil
end
function route.track(v)
  local g=storage.mimics
  v.reg=script.register_on_object_destroyed(v.entity)
  v.unit=v.entity.unit_number
  g.objects[v.unit],g.regs[v.reg]=v,v
end
function route.update(b,name,cfg)
  local g=storage.mimics
  if b.key then
    local group=g.names[b.key];group[b.id]=nil
    if not next(group) then g.names[b.key]=nil end
  end
  b.name,b.cfg=name,signals.settings(cfg)
  b.key=scope(b.entity,name)
  local group=g.names[b.key] or {};g.names[b.key]=group;group[b.id]=b
  g.report[b.id]=enabled and (b.cfg.contents or b.cfg.id) and b.visitor and b or nil
  if enabled then signals.report(b) else signals.clear(b) end
  if b.visitor then status(b.visitor,enabled and 'rest' or 'off',name) end
end
local function occupied(v,b)
  v.motion=nil
  v.bay,b.visitor,b.claim=b,v,nil
  b.entity.minable_flag=false;b.entity.custom_status=nil
  v.manual,v.leg,v.target,v.failed,v.failures,v.due,v.winner=nil,nil,nil,nil,nil,nil,nil
  v.status=nil
  route.track(v);route.watch(v);route.update(b,b.name,b.cfg)
end
function route.place(e,b,rows)
  local g=storage.mimics
  repeat g.serial=g.serial%2147483647+1 until not g.visitors[g.serial]
  local v={entity=e,inv=e.get_inventory(defines.inventory.chest),id=g.serial,rows=signals.program(rows),auto=false}
  g.visitors[v.id]=v
  occupied(v,b)
  return v
end
function route.free(b)
  if b.entity.valid then b.entity.minable_flag=true;b.entity.custom_status=nil end
  storage.mimics.report[b.id]=nil
  signals.clear(b)
end
function route.release(v)
  local leg=v.leg
  if v.motion and v.entity.valid then motion.stop(v) end
  if leg and leg.bay.claim==leg then leg.bay.claim=nil;route.free(leg.bay) end
  v.leg=nil
end
local function eligible(b,v)
  return available(b) and not b.visitor and not b.claim and not b.order and b.entity.force==v.entity.force
    and b.entity.surface==v.entity.surface and signals.open(b)
end
local function book(v,name)
  local candidates=storage.mimics.names[scope(v.entity,name)]
  if not candidates then return nil,'missing' end
  local p=v.entity.position
  local best,min
  for id,b in pairs(candidates) do
    if not (v.failed and v.failed[id]) and eligible(b,v) then
      local d=(p.x-b.x)^2+(p.y-b.y)^2
      if not best or d<min or d==min and id<best.id then best,min=b,d end
    end
  end
  if not best then return nil,'busy' end
  local leg={bay=best,owner=v,attempt=0}
  v.leg,best.claim=leg,leg
  best.entity.minable_flag=false
  best.entity.custom_status={label={'tg-mimic.reserved'},diode=diode.yellow}
  return leg
end
local function authorized(v)
  local leg=v.leg
  local b=leg and leg.bay
  return b and b.claim==leg and not b.visitor and available(b) and b.name==v.target
    and b.force==v.entity.force and b.surface==v.entity.surface
end
function route.alert(v,show)
  local w=v.entity
  if v.alert and w.valid then w.force.remove_alert{type=defines.alert_type.custom,entity=w,message=v.alert} end
  v.alert=nil
  if show and w.valid then
    v.alert={'tg-mimic.blocked',v.target}
    v.renew=game.tick+180
    w.force.add_custom_alert(w,{type='item',name='tg-cargo-mimic'},v.alert,true)
  end
end
local function issue(v)
  local w,b=v.entity,v.leg.bay
  w.minable_flag,w.disabled_by_script=false,false
  v.due,v.result,v.leg.paused=nil,nil,nil
  v.leg.tick,v.leg.last,v.leg.check=game.tick,w.position,game.tick+180
  status(v,'moving',v.target)
  w.commandable.set_command{type=defines.command.go_to_location,destination=b.entity.position,radius=.1,
    distraction=defines.distraction.none,pathfind_flags={cache=false,allow_paths_through_own_entities=false,
      allow_destroy_friendly_entities=false}}
end
local function divert(v,failed)
  if failed and v.leg then
    v.failed=v.failed or {};v.failed[v.leg.bay.id]=true
  end
  route.release(v)
  if book(v,v.target) then issue(v);return end
  v.entity.disabled_by_script,v.entity.minable_flag=true,true
  v.failures=math.min((v.failures or 0)+1,5)
  v.due=game.tick+30*2^v.failures
  if failed or v.failed then
    if not v.alert then route.alert(v,true) end
    status(v,'blocked',v.target)
  else status(v,storage.mimics.names[scope(v.entity,v.target)] and 'busy' or 'missing',v.target) end
end
function route.evaluate(v)
  local b,e=v.bay,v.entity
  if not enabled or not b or not available(b) or not e.valid or e.force~=b.force or e.surface~=b.surface
      or e.to_be_deconstructed() or v.remainder or not e.force.technologies['tg-cargo-mimics'].researched then return end
  local name,i=v.manual
  if v.auto then name,i=signals.winner(b,v.rows) end
  v.winner,v.request=i,name
  if not name or name==b.name then
    v.manual=nil;route.watch(v);status(v,'rest',b.name);return
  end
  local leg,why=book(v,name)
  if not leg then status(v,why,name);return end
  v.target=name
  if not authorized(v) or not cargo.depart(v) then
    route.release(v);v.target=nil;status(v,'waiting');return
  end
  local g=storage.mimics
  b.visitor,v.bay,v.manual=nil,nil,nil
  route.free(b);route.track(v);route.watch(v)
  g.moving[v.unit]=v
  motion.start(v)
  issue(v)
end
function route.order(v,name)
  if not enabled or v.auto or not v.bay or type(name)~='string' or not name:find('%S') then return false end
  v.manual=name;route.watch(v);route.evaluate(v)
  return true
end
function route.mode(v,auto)
  if not enabled then return end
  v.manual,v.auto=nil,auto==true
  route.watch(v)
  if v.bay then route.evaluate(v) end
end
function route.program(v,rows)
  v.rows=signals.program(rows);route.watch(v)
  if v.bay and v.auto then route.evaluate(v) end
end
function route.completed(event)
  local v=storage.mimics.moving[event.unit_number]
  if not v or not v.leg or event.was_distracted or not v.entity.valid or v.entity.commandable.has_command then return end
  if event.tick>v.leg.tick or event.tick==v.leg.tick and event.result==defines.behavior_result.fail then
    v.result=event.result
  end
end
local function queued(w,p)
  for _,e in pairs(w.surface.find_entities_filtered{type={'character','unit','car','spider-vehicle'},position=p,radius=1.25}) do
    if e~=w then return true end
  end
  return false
end
function route.step(v)
  local w=v.entity
  if not w.valid or not v.pack.valid or v.remainder then return end
  if v.alert and game.tick>=v.renew then
    w.force.add_custom_alert(w,{type='item',name='tg-cargo-mimic'},v.alert,true)
    v.renew=game.tick+180
  end
  if v.due then
    if game.tick>=v.due then v.failed=nil;divert(v,false) end
    return
  end
  assert(v.pack.teleport(w.position))
  if not authorized(v) then divert(v,false);return end
  if motion.unfolding(v) then return end
  local leg,p=v.leg,w.position
  local b=leg.bay
  if math.abs(p.x-b.x)<.5 and math.abs(p.y-b.y)<.5 then
    if v.alert then route.alert(v,false) end
    w.disabled_by_script=true
    if not motion.docked(v,b) then return end
    if cargo.land(v,b) then
      occupied(v,b)
    else
      status(v,'waiting')
    end
    return
  end
  leg.fold=nil
  motion.stride(v)
  if not v.result and game.tick<leg.check then return end
  -- The native fallback after a failed order can be wander. Its movement
  -- isn't progress towards this booking, even when has_command is true.
  local command=w.commandable.command
  if not leg.paused and not v.result and command and command.type==defines.command.go_to_location and
      (math.abs(p.x-leg.last.x)+math.abs(p.y-leg.last.y)>.25 or w.force.is_pathfinder_busy()) then
    leg.check,leg.last=game.tick+180,p;return
  end
  if w.force.is_pathfinder_busy() or queued(w,p) or queued(w,b.entity.position) then
    w.disabled_by_script=true;leg.paused=true
    leg.check=game.tick+60;v.result=nil;status(v,'waiting');return
  end
  if leg.paused then issue(v);return end
  if leg.attempt==0 then leg.attempt=1;issue(v) else divert(v,true) end
end
return route
