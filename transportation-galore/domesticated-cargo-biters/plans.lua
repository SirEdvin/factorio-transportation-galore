local net=require('domesticated-cargo-biters.network')
local plans={}
function plans.settings(role,input)
  local v=type(input)=='table' and input or {}
  local function value(x,default,max)
    if type(x)=='number' and x>=0 and x<=max then return math.floor(x) end
    return default
  end
  if role=='vent' then return {} end
  if role=='trough' then return {item={name='tg-biter-feed',quality='normal'},target=16} end
  local cfg={disabled=v.disabled==true,gate=v.gate==true}
  if role=='nest' then cfg.target=value(v.target,1,8)
  elseif role=='loader' then cfg.wait=value(v.wait,10,3600); cfg.emergency=v.emergency==true
  else
    cfg.target=value(v.target,4,1000000)
    local f=v.item
    if type(f)=='table' and type(f.name)=='string' and prototypes.item[f.name] and
        type(f.quality or 'normal')=='string' and prototypes.quality[f.quality or 'normal'] then
      cfg.item={name=f.name,quality=f.quality or 'normal'}
    end
  end
  return cfg
end
-- Route rows store local node IDs. Only stamp-local indices cross a blueprint boundary.
function plans.valid(home,rows)
  if type(rows)~='table' or #rows==0 then return false end
  local balance,drops={},0
  for _,row in ipairs(rows) do
    local n=storage.colony.nodes[row.id]
    if not net.live(n) or not home.group or n.group~=home.group or n.role~=row.role then return false end
    if n.role~='trough' then
      local f=row.item
      if not f or not prototypes.item[f.name] or not prototypes.quality[f.quality] or
          not row.amount or row.amount<1 or row.amount>1000000 or row.amount%1~=0 then return false end
      local k=f.name..'/'..f.quality
      if n.role=='loader' then balance[k]=(balance[k] or 0)+row.amount
      elseif n.role=='unloader' and n.cfg.item and n.cfg.item.name==f.name and n.cfg.item.quality==f.quality then
        drops=drops+1
        balance[k]=(balance[k] or 0)-row.amount
        if balance[k]<0 then return false end
      else return false end
    end
  end
  for _,left in pairs(balance) do if left~=0 then return false end end
  return drops>0
end
function plans.blueprint(e,plan,index,indices)
  local n=storage.colony.nodes[e.unit_number]
  if not n then return end
  local links={}
  for id in pairs(n.edges) do if indices[id] then links[#links+1]=indices[id] end end
  local tag={index=index,links=links,cfg=n.cfg}
  if n.route then
    tag.route,tag.enabled={},n.route_enabled
    for i,row in ipairs(n.route) do
      tag.route[i]={index=indices[row.id] or 0,role=row.role,item=row.item,amount=row.amount}
    end
  end
  plan.set_blueprint_entity_tag(index,'tg_colony',tag)
end
-- The stamp, not a blueprint tag or geometric proximity, owns the endpoint namespace.
function plans.start(event)
  if event.flip_horizontal~=nil then storage.colony.prints[event.player_index]=nil end
end
local function location(e)
  return e.surface.index..':'..e.position.x..':'..e.position.y
end
function plans.forget(g)
  local c=storage.colony
  c.regs[g.reg]=nil
  if c.ghosts[g.key]==g then c.ghosts[g.key]=nil end
end
local function valid(index) return type(index)=='number' and index>=1 and index%1==0 end
function plans.check(n)
  local missing=n.route_enabled and not plans.valid(n,n.route)
  if missing and not n.alert then net.alert(n,'incomplete')
  elseif not missing and n.alert then net.alert(n) end
  return not missing
end
local function restore(stamp,home,tag)
  home.route_enabled=tag.enabled==true
  home.route={}
  if type(tag.route)~='table' then return end
  for i,t in ipairs(tag.route) do
    if type(t)~='table' then home.route={};return end
    local row={id=0,role=type(t.role)=='string' and t.role or '',
      item=plans.settings('unloader',t).item,amount=type(t.amount)=='number' and t.amount or 0}
    home.route[i]=row
    if valid(t.index) then
      local peer=stamp.members[t.index]
      if peer then row.id=peer.node.id
      else
        stamp.waiting=stamp.waiting or {}
        local list=stamp.waiting[t.index] or {}
        list[#list+1]=row;stamp.waiting[t.index]=list
      end
    end
  end
end
function plans.place(e,event,n)
  local c=storage.colony
  local key=location(e)
  local pending=c.ghosts[key]
  local tag=event.tags or e.tags
  tag=type(tag)=='table' and tag.tg_colony
  local stamp
  if pending then
    if n and pending.force==e.force and pending.name==e.name and not pending.ghost.valid then
      tag,stamp=pending.tag,pending.stamp
    end
    plans.forget(pending)
  end
  if type(tag)~='table' then return end
  if n then n.cfg=plans.settings(n.role,tag.cfg); net.wake(n) end
  if not valid(tag.index) or type(tag.links)~='table' then return end
  if not stamp then
    local player=event.player_index or 0
    stamp=c.prints[player]
    if not stamp or stamp.tick~=event.tick or stamp.seen[tag.index] then
      stamp={seen={},members={},tick=event.tick}; c.prints[player]=stamp
    end
    stamp.seen[tag.index]=true
  end
  if not n then
    local g={ghost=e,force=e.force,name=e.ghost_name,key=key,tag=tag,stamp=stamp,reg=script.register_on_object_destroyed(e)}
    c.ghosts[key],c.regs[g.reg]=g,g
    return
  end
  local links={}
  stamp.members[tag.index]={node=n,links=links}
  if stamp.waiting and stamp.waiting[tag.index] then
    for _,row in ipairs(stamp.waiting[tag.index]) do row.id=n.id end
    stamp.waiting[tag.index]=nil
  end
  if n.role=='nest' and (tag.route or tag.enabled) then restore(stamp,n,tag) end
  for _,id in ipairs(tag.links) do
    if valid(id) then
      links[id]=true
      local peer=stamp.members[id]
      if peer and peer.links[tag.index] and not n.edges[peer.node.id] then net.link(n,peer.node) end
    end
  end
end
return plans
