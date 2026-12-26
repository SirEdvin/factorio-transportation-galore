local cfg=require('mechanical-bucket-brigade.settings')
local clearance=require('mechanical-bucket-brigade.clearance')
local links={}

local function relative(n,pos)
  local p=n.entity.position
  return cfg.offset(n,pos.x-p.x,pos.y-p.y,true)
end

function links.at(surface,force,q,ghosts)
  if not surface or not surface.valid then return end
  for _,e in pairs(surface.find_entities_filtered{position=q,force=force,name=ghosts and {cfg.crane,'entity-ghost'} or cfg.crane}) do
    if e.position.x==q.x and e.position.y==q.y then
      if e.name==cfg.crane then return storage.brigade.nodes[e.unit_number] end
      if e.ghost_name==cfg.crane then
        return {entity=e,ghost=true,cfg=cfg.read('crane',(e.tags or {}).tg_brigade)}
      end
    end
  end
end

function links.peer(n,key,p)
  local e=n.entity
  local other=links.at(e.surface,e.force,cfg.tile(n,p))
  if other then
    local back=relative(other,e.position)
    local i=back and cfg.index(other.cfg[cfg.opposite[key]],back)
    if i then return other,i end
  end
end

function links.blocked(n)
  for _,key in ipairs(cfg.roles) do
    for _,p in ipairs(n.cfg[key]) do
      local q=cfg.tile(n,p)
      local block=clearance.blocker(n.entity,q)
      if block then
        storage.brigade.blockers[script.register_on_object_destroyed(block)]={surface=block.surface,position=block.position}
        return {'tg-brigade.obstruction',{'tg-brigade.'..key},q.x,q.y,block.localised_name}
      end
    end
  end
end

local function write(n,c,refresh)
  n.cfg=c
  if n.ghost then
    local tags=n.entity.tags or {}
    tags.tg_brigade=c
    tags.tg_brigade_revision=(tonumber(tags.tg_brigade_revision) or 0)+1
    n.entity.tags=tags
  else refresh(n) end
end

-- Keep an old world frame for rotations and teleports, never in blueprint tags.
function links.frame(e)
  return {position=e.position,direction=e.direction,surface=e.surface,force=e.force}
end

-- A surviving endpoint is authoritative on rebuild. Explicit edits instead
-- replace both views, including a peer still waiting for its robot.
function links.replace(n,c,refresh,building)
  local e=n.entity
  local before=n.frame or links.frame(e)
  local changed={}
  local function adjust(frame,key,p,add)
    if not p.peer or not frame.force.valid then return end
    local peer=links.at(frame.surface,frame.force,cfg.tile({entity=frame},p),true)
    if not peer or peer.entity==e then return end
    local back=relative(peer,frame.position)
    if not back then return end
    local id=peer.entity.unit_number
    local other=changed[id] or peer
    local role=cfg.opposite[key]
    local i=cfg.index(other.cfg[role],back)
    if add and not i or not add and i then
      if not changed[id] then
        other.cfg=cfg.read('crane',other.cfg)
        changed[id]=other
      end
      if add then table.insert(other.cfg[role],back) else table.remove(other.cfg[role],i) end
    end
  end
  if building then
    for _,entity in pairs(e.surface.find_entities_filtered{position=e.position,radius=12,force=e.force,name=cfg.crane}) do
      local other=storage.brigade.nodes[entity.unit_number]
      if other and other~=n then
        local p,back=relative(n,entity.position),relative(other,e.position)
        for _,key in ipairs(cfg.roles) do
          if p and back and cfg.index(other.cfg[cfg.opposite[key]],back) and not cfg.index(c[key],p) then
            table.insert(c[key],p)
          end
        end
      end
    end
  else
    for _,key in ipairs(cfg.roles) do
      for _,p in ipairs(n.cfg[key]) do
        if before.surface~=e.surface or before.force~=e.force or not cfg.index(c[key],relative(n,cfg.tile({entity=before},p)) or {}) then
          adjust(before,key,p,false)
        end
      end
    end
  end
  n.frame=links.frame(e)
  for _,key in ipairs(cfg.roles) do
    for _,p in ipairs(c[key]) do adjust(n.frame,key,p,true) end
  end
  write(n,c,refresh)
  for _,peer in pairs(changed) do write(peer,peer.cfg,refresh) end
end

-- The native undo entry is committed after mining. Tag only that action,
-- not a position that might later belong to an unrelated construction.
local function tag_undo()
  local b=storage.brigade
  for _,record in ipairs(b.mined) do
    local player=game.get_player(record.player)
    local stack=player and player.undo_redo_stack
    if stack then
      for i=1,stack.get_undo_item_count() do
        local done=false
        for j,action in ipairs(stack.get_undo_item(i)) do
          local t=action.target
          if action.type=='removed-entity' and action.surface_index==record.surface and t.name==cfg.crane
            and t.position.x==record.pos.x and t.position.y==record.pos.y then
            stack.set_undo_tag(i,j,'tg_brigade',record.cfg)
            done=true;break
          end
        end
        if done then break end
      end
    end
  end
  b.mined=nil
  links.listen()
end
function links.listen()
  script.on_nth_tick(4,storage.brigade and storage.brigade.mined and tag_undo or nil)
end
function links.remember(index,n)
  local b=storage.brigade
  b.mined=b.mined or {}
  table.insert(b.mined,{player=index,surface=n.entity.surface.index,pos=n.entity.position,cfg=n.cfg})
  links.listen()
end

function links.register(refresh)
  local ev=defines.events
  local previous=script.get_event_handler(ev.on_blueprint_settings_pasted)
  script.on_event(ev.on_blueprint_settings_pasted,function(event)
    if previous then previous(event) end
    local e=event.entity
    if not e.valid or not (e.name==cfg.crane or e.type=='entity-ghost' and e.ghost_name==cfg.crane) then return end
    local n=links.at(e.surface,e.force,e.position,true)
    if not n then return end
    local tags=event.tags or e.tags or {}
    local flip=event.mirrored or storage.brigade.reflections[event.player_index]==event.tick
    links.replace(n,cfg.read('crane',tags.tg_brigade,flip),refresh)
  end)
  local function restore(event)
    for _,action in ipairs(event.actions) do
      local tag=action.tags and action.tags.tg_brigade
      if action.type=='removed-entity' and tag and action.target.name==cfg.crane then
        local n=links.at(game.surfaces[action.surface_index],game.get_player(event.player_index).force,action.target.position,true)
        if n then links.replace(n,cfg.read('crane',tag),refresh,true) end
      end
    end
  end
  script.on_event({ev.on_undo_applied,ev.on_redo_applied},restore)
end
return links
