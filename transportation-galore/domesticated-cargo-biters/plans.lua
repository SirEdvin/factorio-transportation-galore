local net=require('domesticated-cargo-biters.network')
local selector=require('circuit-selector')
local plans={}
function plans.settings(role,input)
  local v=type(input)=='table' and input or {}
  if role=='nest' then
    local c=type(v.breed)=='table' and v.breed or {}
    local right=selector.signal(c.right)
    local limit=type(c.limit)=='number' and c.limit%1==0 and c.limit>=-2147483648 and c.limit<=2147483647 and c.limit or 0
    local gate={enabled=c.enabled==true,signal=selector.signal(c.signal) or {type='virtual',name='signal-G'},
      op=selector.compare[c.op] and c.op or '>',right=right}
    if not right then gate.limit=limit end
    return {breed=gate,input_red=v.input_red~=false,input_green=v.input_green~=false}
  end
  return {}
end
-- Factorio owns the sections and circuit settings. Only disable robot service.
function plans.isolate(n)
  if n.role=='requester' then
    n.logistic=n.entity.get_logistic_point(defines.logistic_member_index.logistic_container)
    n.logistic.enabled=false
  end
end
function plans.blueprint(e,plan,index)
  local n=storage.colony.nodes[e.unit_number]
  if n and n.role=='nest' then plan.set_blueprint_entity_tag(index,'tg_colony',{cfg=n.cfg}) end
end
local function location(e)
  return e.surface.index..':'..e.position.x..':'..e.position.y
end
function plans.forget(g)
  local c=storage.colony
  c.regs[g.reg]=nil
  if c.ghosts[g.key]==g then c.ghosts[g.key]=nil end
end
function plans.place(e,event,n)
  if n and n.role~='nest' then plans.isolate(n);net.wake(n);return end
  if not n and (e.type~='entity-ghost' or e.ghost_name~='tg-biter-nest') then return end
  local c=storage.colony
  local key=location(e)
  local pending=c.ghosts[key]
  local tag=event.tags or e.tags
  tag=type(tag)=='table' and tag.tg_colony
  if pending then
    if n and pending.force==e.force and pending.name==e.name and not pending.ghost.valid then
      tag=pending.tag
    end
    plans.forget(pending)
  end
  if type(tag)~='table' then return end
  if n then n.cfg=plans.settings(n.role,tag.cfg); net.wake(n) end
  if not n then
    local g={ghost=e,force=e.force,name=e.ghost_name,key=key,tag=tag,reg=script.register_on_object_destroyed(e)}
    c.ghosts[key]=g;c.regs[g.reg]=g
  end
end
return plans
