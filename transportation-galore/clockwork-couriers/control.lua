local traffic=require('clockwork-couriers.traffic')
local display=require('clockwork-couriers.display')
local cfg=require('clockwork-couriers.settings')
local cargo=require('clockwork-couriers.cargo')
local net=require('clockwork-couriers.network')
local ui=require('clockwork-couriers.gui')
local enabled=settings.startup['tg-enable-clockwork-couriers'].value
local ev=defines.events
local roles={['tg-beetle']='beetle'}
for _,role in ipairs{'arrow','junction','loader','unloader','burner','electric'} do roles['tg-beetle-'..role]=role end
local helpers={}
for _,role in ipairs{'drive','drive-160','drive-320','output','basket','salvage'} do helpers['tg-beetle-'..role]=true end
local build,listen

local function tick()
  local due=storage.couriers.due
  local batch=due[game.tick]
  if batch then
    due[game.tick]=nil
    for _,b in pairs(batch) do
      if b.entity.valid and b.box.valid then
        display.beetle(b)
        if b.dock then net.update(b.dock) end
      end
    end
  end
  traffic.tick()
  listen()
end
local function slow(event)
  traffic.slow(event.tick,build)
  ui.refresh()
  listen()
end
local function maintain()
  local c=storage.couriers
  for _,n in pairs(c.alerts) do display.alert(n) end
  for id,box in pairs(c.salvage) do
    if box.valid then cargo.drop(box) else c.salvage[id]=nil end
  end
  listen()
end
-- Own separate periods; in particular never unregister the postal on_tick.
local fast,polling,upkeep
listen=function()
  local c=storage.couriers
  if not c then return end
  local f=not not (enabled and (next(c.active) or next(c.dirty) or next(c.due)))
  local s=not not next(c.views)
  if enabled then for _,bucket in ipairs(c.slow) do if next(bucket) then s=true; break end end end
  local u=not not (next(c.salvage) or enabled and next(c.alerts))
  if fast~=f then fast=f; script.on_nth_tick(1,f and tick or nil) end
  if polling~=s then polling=s; script.on_nth_tick(3,s and slow or nil) end
  if upkeep~=u then upkeep=u; script.on_nth_tick(179,u and maintain or nil) end
end

local function recipes(force)
  local root=force.technologies['tg-clockwork-couriers']
  root.enabled=enabled
  for _,kind in ipairs{'basket','winding','range'} do
    for level=1,2 do force.technologies['tg-beetle-'..kind..'-'..level].enabled=enabled end
  end
  for name,role in pairs(roles) do
    local tech=role=='electric' and force.technologies.electronics or root
    force.recipes[name].enabled=enabled and tech.researched
  end
end
local function upgrade(n)
  local force=n.entity.force
  if n.role=='loader' then n.capacity=12*cfg.factor(force,'basket'); return end
  n.spring=cfg.spring(force)
  n.ticks=120/cfg.factor(force,'winding')
  if n.role~='electric' then return end
  -- The grid keeps the prototype rate even after writing input_flow_limit.
  local role=n.ticks==120 and 'drive' or n.ticks==60 and 'drive-160' or 'drive-320'
  local old=n.drive and n.drive.valid and n.drive
  local joules=old and old.energy or 0
  if not old or old.name~='tg-beetle-'..role then n.drive=cargo.helper(n.entity,role) end
  n.drive.electric_buffer_size=math.max(joules,2*n.spring)
  n.drive.energy=joules
  if old and old~=n.drive then old.destroy() end
end

local function locate(n)
  local e,grids=n.entity,storage.couriers.grids
  local index=e.surface.index
  if not grids[index] or grids[index].surface~=e.surface then
    grids[index]={surface=e.surface,plates={},owners={}}
  end
  n.grid,n.scope=grids[index],net.scope(e)
  n.x,n.y=math.floor(e.position.x),math.floor(e.position.y)
end
local function refund(e,event)
  local box=cargo.helper(e,'salvage')
  local inv=box.get_inventory(defines.inventory.chest)
  if event and event.consumed_items then
    for i=1,#event.consumed_items do
      local s=event.consumed_items[i]
      if s.valid_for_read then assert(inv.insert(s)==s.count) end
    end
  elseif event and (event.robot or event.platform) then
    assert(inv.insert{name=e.name,quality=e.quality.name,count=1,health=e.health/e.max_health}==1)
  end
  e.destroy()
  local p=event and event.player_index and game.get_player(event.player_index)
  cargo.drop(box,p and p.get_main_inventory())
  listen()
end

build=function(e,launch,event)
  local c,id=storage.couriers,e.unit_number
  if c.nodes[id] then return end
  local n={entity=e,id=id,role=roles[e.name],art={}}
  locate(n)
  if not enabled or n.role=='beetle' and (not traffic.free(n) or not e.teleport({n.x+.5,n.y+.5})) then
    refund(e,event); return
  end
  n.reg=script.register_on_object_destroyed(e)
  c.nodes[id],c.regs[n.reg]=n,n
  if n.role=='beetle' then traffic.add(n,launch)
  else
    traffic.plate(n)
    local tag=event and event.tags and event.tags.tg_courier
    if event and event.source then
      local src=c.nodes[event.source.unit_number]
      tag=src and src.cfg
      local inv=e.get_inventory(defines.inventory.chest)
      if inv then inv.clear() end
    end
    if n.role~='arrow' then n.cfg=cfg.read(n,tag) end
    if n.role=='junction' then n.last=3 end
    if n.role~='junction' and n.role~='arrow' then
      n.inv=e.get_inventory(defines.inventory.chest)
      -- Old blueprint tags predate the native stock checkbox.
      if type(tag)=='table' and type(tag.contents)=='boolean' then
        e.get_or_create_control_behavior().read_contents=tag.contents
      elseif not tag then e.get_or_create_control_behavior().read_contents=false end
      n.winder=n.role=='burner' or n.role=='electric'
      if n.role=='loader' then upgrade(n) end
      if n.winder then
        n.energy,n.fuel=0,0
        n.inv.set_filter(1,{name='tg-beetle'})
        upgrade(n)
      end
      net.update(n)
      traffic.watch(n)
    end
    display.station(n)
  end
  listen()
  return n
end

local function remove(n,buffer)
  if not n then return end
  local c=storage.couriers
  if n.slot then traffic.remove(n)
  else
    traffic.detach(n)
    net.detach(n)
    if n.drive and n.drive.valid then n.drive.destroy() end
    c.slow[n.id%5+1][n.id]=nil
    display.clear(n)
    c.nodes[n.id],c.regs[n.reg]=nil,nil
  end
  cargo.remove(n,buffer)
  listen()
end

local function configure()
  storage.couriers=storage.couriers or {version=2,nodes={},regs={},grids={},scopes={},dirty={},alerts={},
    views={},salvage={},active={},slow={{},{},{},{},{}}}
  local c=storage.couriers
  if c.version==1 then
    -- Starter recipes were free on these forces, even if upgrading with couriers switched off.
    for _,force in pairs(game.forces) do force.technologies['tg-clockwork-couriers'].researched=true end
    c.version=2
  end
  c.enabled,c.due=enabled,{}
  c.active,c.slow={},{{},{},{},{},{}}
  for _,grid in pairs(c.grids) do grid.owners,grid.plates={},{} end
  for _,force in pairs(game.forces) do recipes(force) end
  for _,p in pairs(game.players) do ui.close(p) end
  for _,n in pairs(c.nodes) do
    if not n.entity.valid then remove(n)
    else
      display.clear(n)
      if n.scope.force~=n.entity.force then
        if n.slot then
          local state=n.state
          net.count(n,nil)
          n.scope=net.scope(n.entity)
          net.count(n,state)
        else net.detach(n); n.scope=net.scope(n.entity) end
      end
      if n.slot then
        n.followers,n.blocker={},nil
        if enabled then
          n.grid.owners[n.key]=n
          if n.to then n.grid.owners[n.to]=n end
          if n.after then n.grid.owners[n.after]=n end
          traffic.resume(n)
        end
        display.beetle(n)
        if n.cause or not enabled and n.wait=='unmatched' then display.alert(n,not enabled) end
      else
        traffic.plate(n)
        if n.inv and n.cfg.contents~=nil then n.entity.get_or_create_control_behavior().read_contents=n.cfg.contents end
        if n.cfg then n.cfg=cfg.read(n,n.cfg) end
        if n.winder or n.role=='loader' then upgrade(n) end
        display.station(n)
        net.update(n)
        if enabled then traffic.watch(n) end
      end
    end
  end
  net.flush()
  listen()
end

-- Extend the existing filtered registrations, including postal rail filters.
local function register(event,fn,filtered,clones)
  local previous=script.get_event_handler(event)
  local filters
  if filtered then
    filters=script.get_event_filter(event) or {}
    for name in pairs(roles) do filters[#filters+1]={filter='name',name=name} end
    if clones then for name in pairs(helpers) do filters[#filters+1]={filter='name',name=name} end end
  end
  script.on_event(event,function(data)
    if filtered then
      local e=data.source or data.entity
      if not e.valid then return end
      if roles[e.name] then fn(data); return end
      if clones and helpers[e.name] then data.destination.destroy(); return end
    end
    if previous then previous(data) end
    if not filtered then fn(data) end
  end,filters)
end
for _,event in ipairs{ev.on_built_entity,ev.on_robot_built_entity,ev.on_space_platform_built_entity,
    ev.script_raised_built,ev.script_raised_revive,ev.on_entity_cloned} do
  register(event,function(data) build(data.destination or data.entity,false,data) end,true,event==ev.on_entity_cloned)
end
for _,event in ipairs{ev.on_player_mined_entity,ev.on_robot_mined_entity,ev.on_space_platform_mined_entity,
    ev.script_raised_destroy,ev.on_entity_died} do
  register(event,function(data) remove(storage.couriers.nodes[data.entity.unit_number],data.buffer) end,true)
end
register(ev.on_object_destroyed,function(event) remove(storage.couriers.regs[event.registration_number]) end)
register(ev.on_force_created,function(event) recipes(event.force) end)
register(ev.on_forces_merged,configure)
for _,event in ipairs{ev.on_research_finished,ev.on_research_reversed} do
  register(event,function(data)
    local name=data.research.name
    if name=='circuit-network' or name:find('^tg%-beetle%-') then
      for _,n in pairs(storage.couriers.nodes) do
        if n.inv and n.entity.valid and n.entity.force==data.research.force then
          if n.role=='loader' then upgrade(n)
          elseif n.winder and name~='circuit-network' and not name:find('basket') then
            upgrade(n); n.kj=nil; display.energy(n); traffic.watch(n)
          end
          net.update(n)
        end
      end
      listen()
    end
  end)
end
local function changed(data)
  local e=data.destination or data.entity
  if not e.valid then return end
  local n=storage.couriers.nodes[e.unit_number]
  if not n then return end
  if data.name==ev.script_raised_teleported then
    if n.slot then traffic.relocate(n,locate,data)
    else
      traffic.detach(n); net.detach(n); locate(n); traffic.plate(n)
      if n.drive then n.drive.teleport(e.position) end
    end
  end
  if n.slot then traffic.resume(n)
  else
    if n.cfg and data.source and data.source.valid and data.source.name==e.name then
      local src=storage.couriers.nodes[data.source.unit_number]
      if src then n.cfg=cfg.read(n,src.cfg) end
    end
    display.station(n)
    net.update(n)
    traffic.watch(n)
  end
  listen()
end
for _,event in ipairs{ev.on_marked_for_deconstruction,ev.on_cancelled_deconstruction,ev.script_raised_teleported} do
  register(event,changed,true)
end
for _,event in ipairs{ev.on_player_rotated_entity,ev.on_player_flipped_entity,ev.on_entity_settings_pasted} do register(event,changed) end
register(ev.on_gui_opened,function(event)
  local e=event.entity
  if e and e.valid then ui.open(game.get_player(event.player_index),storage.couriers.nodes[e.unit_number]);listen() end
end)
local function edit(event)
  local n=ui.edit(event)
  if n then traffic.watch(n);listen() end
end
for _,event in ipairs{ev.on_gui_click,ev.on_gui_text_changed,ev.on_gui_confirmed,ev.on_gui_checked_state_changed,
    ev.on_gui_selection_state_changed,ev.on_gui_elem_changed,ev.on_gui_value_changed} do register(event,edit) end
for _,event in ipairs{ev.on_gui_closed,ev.on_player_changed_force,ev.on_player_changed_surface,ev.on_player_left_game} do
  register(event,function(data)
    if storage.couriers.views[data.player_index] then
      ui.closed(game.get_player(data.player_index),data);listen()
    end
  end)
end
for _,action in ipairs{'wind','turn','panel'} do
  script.on_event('tg-beetle-'..action,function(event)
    if not enabled then return end
    local p=game.get_player(event.player_index)
    local e=p.selected
    if not e then return end
    local n=storage.couriers.nodes[e.unit_number]
    if action=='panel' then ui.open(p,n);listen();return end
    if n and n.visitor then n=n.visitor end
    if not n or not n.slot then
      local pos=event.cursor_position
      local beetle=p.surface.find_entities_filtered{position=pos,radius=.65,name='tg-beetle',limit=1}[1]
      n=beetle and storage.couriers.nodes[beetle.unit_number]
    end
    if n and ui.allowed(p,n.entity,'rotate_entity') then traffic[action](n); listen() end
  end)
end
local function blueprint(e,plan,index)
  local n=storage.couriers.nodes[e.unit_number]
  if n and n.cfg and n.role~='arrow' then plan.set_blueprint_entity_tag(index,'tg_courier',n.cfg) end
end
return {configure=configure,load=listen,blueprint=blueprint}
