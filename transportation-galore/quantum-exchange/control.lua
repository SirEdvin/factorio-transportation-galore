local X=require('quantum-exchange.exchange')
local io=require('quantum-exchange.io')
local display=require('quantum-exchange.display')
local ui=require('quantum-exchange.gui')
local ev=defines.events
local enabled=settings.startup['tg-enable-quantum-exchange-chambers'].value
local name='tg-quantum-exchange-chamber'
local private={['tg-quantum-port']=true,['tg-quantum-bank']=true}
local listen

-- A third member cancels the deadline, but not the original pair's paid excess.
local function invalidate(group)
  group.a,group.b,group.due=nil,nil,nil
  if group.size~=2 then return end
  local i,a=next(group.members)
  local j,b=next(group.members,i)
  if j<i then a,b=b,a end
  group.a,group.b=a,b
  if a.owner~=b or b.owner~=a then
    a.credit,b.credit,a.owner,b.owner=0,0,b,a
  end
end
local function leave(n)
  local group=n.group
  if not group then return end
  if n.owner and n.owner.owner==n then n.owner.credit,n.owner.owner=0,nil end
  n.owner,n.credit,n.group=nil,0,nil
  group.members[n.id]=nil
  group.size=group.size-1
  if group.size==0 then storage.quantum.slots[group.slot][group.key]=nil else invalidate(group) end
end
local function join(n)
  local e,c=n.entity,n.cfg
  n.surface,n.force,n.position=e.surface,e.force,e.position
  local scope=e.surface.index
  n.block=nil
  if c.planetary then
    scope='planetary'
    if not ui.unlocked(e.force) then n.block='locked'
    elseif not e.surface.planet or e.surface.platform then n.block='nonplanet' end
  end
  local key=(c.frequency==0 or n.block) and ('untuned:'..n.id) or scope..':'..e.force.index..':'..c.frequency
  local slot=(c.frequency==0 and n.id or c.frequency)%2
  local groups=storage.quantum.slots[slot]
  local group=groups[key] or {members={},size=0,key=key,slot=slot}
  groups[key],n.group=group,group
  group.size=group.size+1
  group.members[n.id]=n
  invalidate(group)
end
local function stop(n)
  io.clear(n)
  display.clear(n)
  if n.bank and n.bank.valid then n.bank.destroy() end
  n.bank=nil
end
local function update(n,cfg)
  local old=n.cfg
  if n.group and not n.block and old.frequency==cfg.frequency and old.planetary==cfg.planetary and old.gate==cfg.gate
    and old.mass==cfg.mass and old.item==cfg.item and old.count==cfg.count then
    n.cfg=cfg
    return -- reporting choices cannot restart a spin or cancel a completion pulse
  end
  if n.cfg.frequency~=cfg.frequency or n.cfg.planetary~=cfg.planetary or n.block then leave(n) end
  n.cfg=cfg
  n.mass=nil
  io.clear(n); display.clear(n)
  if not n.group then join(n) else n.group.due=nil end
  display.update(n,'waiting')
end
local function remove(n)
  local g=storage.quantum
  if not n or not g.nodes[n.id] then return end
  leave(n); stop(n)
  g.nodes[n.id],g.regs[n.reg]=nil,nil
  for index,v in pairs(g.views) do if v.n==n then ui.close(index) end end
end
local function build(event)
  local e=event.destination or event.entity
  if private[e.name] then e.destroy(); return end
  local g=storage.quantum
  if e.name~=name or g.nodes[e.unit_number] then return end
  local source=event.source and g.nodes[event.source.unit_number]
  local cfg=ui.settings(source and source.cfg or event.tags and event.tags.tg_quantum)
  local n={entity=e,id=e.unit_number,reg=script.register_on_object_destroyed(e),inv=e.get_inventory(defines.inventory.chest),
    cfg=cfg or ui.settings{frequency=0},art={},credit=0,armed=true}
  if event.source then n.inv.clear() end -- discard only a clone's native duplicate
  g.nodes[n.id],g.regs[n.reg]=n,n
  io.quiet(n)
  if enabled then join(n); io.power(n) end
  display.update(n,enabled and 'waiting' or 'off')
end
local function relocated(n)
  local e=n.entity
  if not e.valid then remove(n); return true end
  if n.surface==e.surface and n.force==e.force and n.position.x==e.position.x and n.position.y==e.position.y then return false end
  local energy=n.bank and n.bank.valid and n.bank.energy or 0
  leave(n); stop(n); join(n); io.power(n)
  n.bank.energy=energy
  return true
end
local function publish(n,status,peer)
  io.report(n,peer,status)
  display.update(n,status,n.group.due)
end
local function sample(group)
  local revoked=false
  for _,n in pairs(group.members) do
    if relocated(n) then return end
    if n.cfg.planetary and not n.block and not ui.unlocked(n.force) then revoked=true end
    if not n.bank.valid then group.due=nil; io.power(n) end
  end
  if revoked then
    -- Membership is force-scoped. Isolate every endpoint in the same sample.
    for _,n in pairs(group.members) do
      leave(n);io.clear(n);join(n);display.update(n,n.block)
    end
    return
  end
  local a,b=group.a,group.b
  local same=a and a.cfg.planetary and a.surface.planet==b.surface.planet
  if a and not same and not a.entity.to_be_deconstructed() and not b.entity.to_be_deconstructed() then
    local left,right=X.step(group,a,b)
    publish(a,left,b); publish(b,right,a)
    return
  end
  group.due=nil
  for _,n in pairs(group.members) do
    X.observe(n)
    local status=n.block or group.size>2 and 'interference' or same and 'same' or n.entity.to_be_deconstructed() and 'marked'
      or a and 'unavailable' or n.cfg.frequency==0 and 'untuned' or 'alone'
    publish(n,status)
  end
end
local batch={}
local function beat()
  -- Two staggered buckets: 180 ticks is exactly ten samples, including across reload.
  -- Relocation and research reversal can add frequencies while sampling.
  local count=0
  for _,group in pairs(storage.quantum.slots[game.tick%2]) do
    count=count+1
    batch[count]=group
  end
  for i=1,count do
    sample(batch[i])
    batch[i]=nil
  end
  ui.refresh()
  listen()
end
local running
listen=function()
  local g=storage.quantum
  if not g then return end
  local need=enabled and next(g.nodes)~=nil
  if need~=running then running=need; script.on_nth_tick(9,need and beat or nil) end
end
local function configure()
  storage.quantum=storage.quantum or {nodes={},regs={},slots={[0]={},{}},views={},pulses={}}
  local g=storage.quantum
  for index in pairs(g.views) do ui.close(index) end
  for _,n in pairs(g.nodes) do
    if not n.entity.valid then remove(n)
    else
      -- Retire old Alt labels without resetting an in-flight animation.
      for _,key in ipairs{'digits','symbol'} do
        local label=n.art[key]
        if label and label.valid then label.destroy() end
        n.art[key]=nil
      end
      n.inv=n.entity.get_inventory(defines.inventory.chest)
      io.quiet(n)
      local cfg=ui.settings(n.cfg)
      if not enabled then
        leave(n); stop(n); display.update(n,'off')
      else
        if not g.enabled then n.armed=false end
        if n.group then relocated(n) end
        io.power(n)
        -- Reprice on the next sample without restarting an unchanged pair's spin.
        if n.group and cfg then n.cfg=cfg
        else update(n,cfg or ui.settings{frequency=0}) end
      end
    end
  end
  g.enabled=enabled
  for _,f in pairs(game.forces) do
    local tech=f.technologies['tg-quantum-exchange']
    tech.enabled=enabled
    local child=f.technologies['tg-quantum-planetary']
    if child then child.enabled=enabled end
    f.recipes[name].enabled=enabled and tech.researched
    f.recipes['tg-counterweight'].enabled=enabled and tech.researched
  end
  listen()
end

-- Extend the existing filtered chain, never replace another method's subscription.
local function register(event,fn,filtered)
  local prev=script.get_event_handler(event)
  local filters
  if filtered then
    filters=script.get_event_filter(event) or {}
    filters[#filters+1]={filter='name',name=name}
    if event==ev.on_entity_cloned then
      for key in pairs(private) do filters[#filters+1]={filter='name',name=key} end
    end
  end
  script.on_event(event,function(data)
    if filtered then
      local e=data.source or data.entity
      if e.valid and (e.name==name or private[e.name]) then fn(data); listen(); return end
    end
    if prev then prev(data) end
    if not filtered and storage.quantum then fn(data); listen() end
  end,filters)
end
for _,event in ipairs{ev.on_built_entity,ev.on_robot_built_entity,ev.on_space_platform_built_entity,
    ev.script_raised_built,ev.script_raised_revive,ev.on_entity_cloned} do register(event,build,true) end
for _,event in ipairs{ev.on_player_mined_entity,ev.on_robot_mined_entity,ev.on_space_platform_mined_entity,
    ev.script_raised_destroy,ev.on_entity_died} do
  register(event,function(data) remove(storage.quantum.nodes[data.entity.unit_number]) end,true)
end
register(ev.on_object_destroyed,function(event) remove(storage.quantum.regs[event.registration_number]) end)
for _,event in ipairs{ev.on_marked_for_deconstruction,ev.on_cancelled_deconstruction,ev.script_raised_teleported} do
  register(event,function(data)
    local n=storage.quantum.nodes[data.entity.unit_number]
    if n and n.group then n.group.due=nil; relocated(n) end
  end,true)
end
register(ev.on_forces_merged,function()
  if enabled then for _,n in pairs(storage.quantum.nodes) do relocated(n) end end
end)
for _,event in ipairs{ev.on_pre_surface_deleted,ev.on_pre_surface_cleared} do
  register(event,function(data)
    for _,n in pairs(storage.quantum.nodes) do
      if not n.entity.valid or n.entity.surface.index==data.surface_index then remove(n) end
    end
  end)
end
register(ev.on_entity_settings_pasted,function(data)
  local a,b=data.source,data.destination
  if not enabled or not a.valid or not b.valid or a.name~=name or b.name~=name or a.force~=b.force then return end
  local src,dst=storage.quantum.nodes[a.unit_number],storage.quantum.nodes[b.unit_number]
  if src and dst then io.quiet(dst); update(dst,ui.settings(src.cfg)) end
end)
register(ev.on_gui_opened,function(data)
  local e=data.entity
  if e and e.valid and e.name==name then ui.open(game.get_player(data.player_index),storage.quantum.nodes[e.unit_number]) end
end)
for _,event in ipairs{ev.on_gui_click,ev.on_gui_confirmed,ev.on_gui_text_changed,ev.on_gui_selection_state_changed,
    ev.on_gui_checked_state_changed,ev.on_gui_elem_changed,ev.on_gui_inventory_action} do
  register(event,function(data) ui.edit(data,update) end)
end
for _,event in ipairs{ev.on_gui_closed,ev.on_player_left_game,ev.on_player_changed_surface,ev.on_player_changed_force} do
  register(event,function(data) ui.close(data.player_index) end)
end
local function blueprint(e,plan,index)
  local n=e.name==name and storage.quantum.nodes[e.unit_number]
  if n then plan.set_blueprint_entity_tag(index,'tg_quantum',n.cfg) end
end
local function load()
  listen()
  if storage.quantum then io.load() end
end
return {configure=configure,load=load,blueprint=blueprint}
