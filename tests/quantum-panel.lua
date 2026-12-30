local check=require('profile')
local age=script.active_mods['space-age']
local name='tg-quantum-exchange-chamber'
local iron,copper='iron-plate','copper-plate'
local function prepare(s,x)
  s.always_day=true;s.request_to_generate_chunks({x,0},2);s.force_generate_chunk_requests()
  local tiles={}
  for i=x-12,x+11 do for j=-9,15 do tiles[#tiles+1]={name='stone-path',position={i,j}} end end
  s.set_tiles(tiles,true,true,true)
  for _,e in pairs(s.find_entities_filtered{area={{x-12,-9},{x+12,16}},type={'tree','resource','simple-entity','cliff'}}) do e.destroy() end
end
script.on_init(function()
  check();remote.call('freeplay','set_skip_intro',true);remote.call('freeplay','set_disable_crashsite',true)
  prepare(game.surfaces[1],0)
  if age then prepare(game.planets.vulcanus.create_surface(),0) end
  log('TG_SCENE_READY')
end)
local function make(s,x,item,count)
  local e=assert(s.create_entity{name=name,position={x+.5,.5},force='player',raise_built=true})
  local bank=assert(s.find_entity('tg-quantum-bank',e.position));bank.energy=10000000
  assert(e.insert{name=item,count=count}==count)
  return {e=e,bank=bank}
end
local function factory(s)
  local function make(name,x,y,d)
    return assert(s.create_entity{name=name,force='player',position={x,y},direction=d or 0})
  end
  for x=-11,10 do make('transport-belt',x+.5,-3.5,4) end
  for _,x in ipairs{-9,8} do
    make('assembling-machine-2',x+.5,.5).set_recipe('iron-gear-wheel')
    make('inserter',x+.5,-1.5)
    make('medium-electric-pole',x<0 and -10.5 or 10.5,2.5)
    make('electric-energy-interface',x,5)
  end
end
local function capture(tag,alt)
  for _,n in ipairs{storage.a,storage.b} do
    local s=n.e.surface
    game.take_screenshot{surface=s,position={0,0},resolution={768,384},zoom=1,show_gui=false,
      show_entity_info=alt,hide_clouds=true,force_render=true,path=s.name..'-'..tag..'.png'}
    if not age then break end
  end
end
local function panel(p,n)
  p.opened=nil;assert(p.teleport({n.e.position.x,4.5},n.e.surface));p.zoom=1
  p.opened=n.e
  assert(p.opened and p.opened.name=='tg_quantum')
end
local function field(root,key)
  if root.name==key then return root end
  for _,child in ipairs(root.children) do
    local found=field(child,key)
    if found then return found end
  end
end
-- Loaded prefix partners would start a paid exchange if a partial edit leaked.
local function prefixes(s)
  storage.prefixes={}
  for i,freq in ipairs{4,42} do
    local pos={-8.5+i*5,12.5}
    local ghost=assert(s.create_entity{name='entity-ghost',inner_name=name,position=pos,force='player',
      tags={tg_quantum={frequency=freq,planetary=age~=nil}}})
    local _,e=ghost.revive{raise_revive=true};assert(e,'prefix partner '..freq)
    local bank=assert(s.find_entity('tg-quantum-bank',e.position));bank.energy=10000000
    assert(e.insert{name=copper,count=40}==40)
    storage.prefixes[i]={e=e,bank=bank}
  end
end
local function check_prefixes()
  for _,v in ipairs(storage.prefixes or {}) do
    assert(v.e.custom_status.label[1]~='tg-q.sync' and v.e.get_item_count(copper)==40 and v.bank.energy==10000000)
  end
end
-- Two disposable clients: leave a partial edit in focus while the other player rewires.
local red=defines.wire_connector_id.circuit_red
local function toggle(p)
  assert(p.clear_cursor() and p.cursor_stack.set_stack{name='red-wire',count=1})
  for _,e in ipairs{storage.pole,storage.a.e} do
    p.selected=e
    assert(p.selected==e and p.drag_wire{position=e.position})
  end
  p.cursor_stack.clear()
  assert(p.is_cursor_empty())
end
local function report(connected)
  local w=storage.pole.get_wire_connector(red,true)
  local e=storage.a.e
  local port=e.get_wire_connector(red,true)
  if connected then
    assert(w.real_connection_count==1 and w.network_id~=0 and w.network_id==port.network_id)
    assert(e.get_signal({type='virtual',name='signal-L'},red)==e.get_inventory(defines.inventory.chest).weight)
  else assert(w.real_connection_count==0 and port.real_connection_count==0) end
  log('TG_WIRE '..w.network_id..' opened='..tostring(storage.reader.opened~=nil))
end
script.on_event(defines.events.on_gui_text_changed,function(event)
  if storage.limit=='deny' and event.text=='33' then
    local p=game.get_player(event.player_index)
    assert(p.gui.screen.tg_value_picker)
    local g=game.permissions.create_group('observer');g.add_player(p)
    g.set_allows_action(defines.input_action.paste_entity_settings,false)
    storage.limit='denied';log('TG_LIMIT confirm')
  elseif storage.limit=='reach' and event.text=='44' then
    local p=game.get_player(event.player_index)
    assert(p.gui.screen.tg_value_picker and p.teleport({24,5}))
    storage.away=event.tick
  end
  if not game.is_multiplayer() or event.element~=storage.field then return end
  assert(not storage.committed)
  if event.text=='04' then storage.cut=event.tick end
  log('TG_DRAFT '..event.text)
end)
script.on_event(defines.events.on_gui_confirmed,function(event)
  if event.element~=storage.field then return end
  if not game.is_multiplayer() then storage.confirmed=event.tick;return end
  assert(event.player_index==storage.reader.index and event.element.text=='0427' and storage.rewired)
  storage.committed=event.tick
end)
local function multiplayer(p,other,t)
  if not other then return end
  if not storage.a then
    p.force.technologies['tg-quantum-exchange'].researched=true
    storage.a=make(p.surface,-5,iron,40)
    storage.pole=assert(p.surface.create_entity{name='medium-electric-pole',position={-1.5,.5},force=p.force})
    assert(other.teleport({-2.5,3.5},p.surface))
    storage.reader=p;panel(p,storage.a);toggle(other)
    storage.root=p.opened;storage.field=assert(field(p.opened,'frequency'))
    storage.field.select_all();storage.field.focus()
    log('TG_TYPE 04');return
  end
  if not storage.cut then return end
  if not storage.committed then
    assert(p==storage.reader and p.opened==storage.root and storage.field.valid and other~=p)
    local dt=t-storage.cut
    if dt==30 then report(true);toggle(other)
    elseif dt==60 then report(false);toggle(other)
    elseif dt==90 then report(true);storage.rewired=true;log('TG_TYPE 27 then Enter') end
  else
    local dt=t-storage.committed
    if dt==1 then assert(storage.field.text=='0427');p.opened=nil;toggle(other)
    elseif dt==30 then report(false);toggle(other)
    elseif dt==60 then
      assert(not p.opened);report(true);storage.done=true;log('TG_DELIVERED two players, wire wake and field focus')
    end
  end
end
local function screenshot(p,key)
  game.take_screenshot{player=p,show_gui=true,path=key..'.png',force_render=true}
end
local function inspect(p,key,expect,absent)
  local info=serpent.line({field(p.opened,'state_label').caption,field(p.opened,'report').caption})
  assert(info:find(expect,1,true) and not (absent and info:find(absent,1,true)),info)
  screenshot(p,key);log('TG_VIEW '..key..' '..info)
end
local function cooling(p,a,b,dt)
  local w=red
  local function wire_to_pole(connected)
    local x,y=b.e.get_wire_connector(w,true),storage.bus.get_wire_connector(w,true)
    if connected then assert(x.connect_to(y)) else assert(x.disconnect_from(y)) end
  end
  local function extra(surface,x)
    local g=assert(surface.create_entity{name='entity-ghost',inner_name=name,position={x,8.5},force=p.force,
      tags={tg_quantum={frequency=444,planetary=true,mass=40}}})
    local _,e=g.revive{raise_revive=true};assert(e)
    surface.find_entity('tg-quantum-bank',e.position).energy=10000000
    assert(e.insert{name=copper,count=40}==40);return e
  end
  if dt==0 then
    for _,o in pairs(rendering.get_all_objects('transportation-galore')) do assert(o.type~='text') end
    if age then
      inspect(p,'both','5:00')
      storage.far=extra(a.e.surface,7.5);storage.near=extra(b.e.surface,7.5)
    else inspect(p,'local','tg-q.success','wait') end
  -- The second pair first samples at +9, exchanges at +189 and resets at +207.
  -- Even instant typing must leave time for that last sample before the paste.
  elseif dt==78 then
    storage.bus=assert(b.e.surface.create_entity{name='medium-electric-pole',position={-.5,3.5},force=p.force})
    wire_to_pole(true)
    storage.field=field(p.opened,'frequency');storage.root=p.opened
    storage.field.focus();storage.field.select_all();log('TG_TYPE 04')
  elseif dt>78 and not storage.wired and storage.field.text=='04' then storage.wired=game.tick
  elseif storage.wired and not storage.edited then
    local elapsed=game.tick-storage.wired
    assert(storage.field.valid and p.opened==storage.root)
    if elapsed==30 then
      assert(storage.bus.get_signal({type='virtual',name='signal-L'},w)==40000)
      wire_to_pole(false)
    elseif elapsed==60 then
      assert(storage.bus.get_wire_connector(w,true).real_connection_count==0);wire_to_pole(true)
    elseif elapsed==90 then
      assert(storage.field.text=='04' and storage.bus.get_signal({type='virtual',name='signal-L'},w)==40000)
      inspect(p,'draft','tg-q.reset');log('TG_TYPE 27')
    elseif elapsed>90 and storage.field.text=='0427' and storage.confirmed then
      storage.edited=dt;p.opened=nil
    end
  elseif storage.edited then
    local d=dt-storage.edited
    if d==20 then p.opened=b.e
    elseif d==50 then
      assert(field(p.opened,'frequency').text=='0427')
      inspect(p,'reopen','tg-q.reset','5:00')
      if not age then storage.done=true;log('TG_DELIVERED local, draft and wiring');return end
      assert(storage.far.get_item_count(copper)==40 and storage.near.custom_status.label[1]=='tg-q.reset')
      b.e.copy_settings(storage.near,p);assert(storage.near.destroy{raise_destroy=true})
    elseif d==85 then
      inspect(p,'partner','tg-q.peer-limit');assert(storage.far.destroy{raise_destroy=true})
    elseif d==125 then
      inspect(p,'lost','tg-q.own-limit','tg-q.sites');assert(b.e.custom_status.label[1]=='tg-q.alone')
      game.speed=64
    elseif dt==17970 then game.speed=1;inspect(p,'last','0:01')
    elseif dt==18020 then
      inspect(p,'expired','tg-q.alone','tg-q.own-limit')
      assert(b.e.get_item_count(iron)==40 and b.bank.energy==6000000)
      p.opened=nil;p.open_technology_gui('tg-quantum-planetary');screenshot(p,'planetary-research')
      storage.done=true;log('TG_DELIVERED planetary countdown and live edits')
    end
  end
end
-- Exercise exact operands before pairing. An uncommon plate contributes to the same threshold.
local function limits(p,a)
  local root=storage.owner
  if storage.away then
    if game.tick-storage.away<20 then return end
    assert(not p.can_reach_entity(a.e) and not p.opened and not root.valid and not p.gui.screen.tg_value_picker)
    panel(p,a);storage.owner=p.opened
    assert(field(p.opened,'mass').caption=='0' and field(p.opened,'frequency').text=='0000')
    storage.limit=nil;log('TG_PANEL');return
  end
  if not p.opened then return end -- Escape restores the same window on the next sample.
  assert(root==p.opened and field(root,'frequency').text=='0000' and a.bank.energy==10000000)
  local m,c,item=field(root,'mass'),field(root,'count'),field(root,'sample')
  local step=storage.limit
  local function next_step(key) storage.limit=key;log('TG_LIMIT '..key) end
  local popup=p.gui.screen.tg_value_picker
  if step=='max' and m.caption=='1000' then next_step('cancel')
  elseif step=='cancel' and popup then next_step('escape')
  elseif step=='escape' and not popup then assert(m.caption=='1000');next_step('off')
  elseif step=='off' and m.caption=='0' then assert(not c.enabled);next_step('item')
  elseif step=='item' and item.elem_value==iron then
    local report=field(root,'report').caption
    if type(report)~='table' then return end -- first sample after changing item
    for _,line in ipairs(report) do
      if type(line)=='table' and line[1]=='tg-q.check-item' and tonumber(line[3])==(age and 41 or 40) then
        assert(c.enabled and c.caption=='1');next_step('count');return
      end
    end
  elseif step=='count' and c.caption=='2147483647' then screenshot(p,'threshold');next_step('one')
  elseif step=='one' and c.caption=='1' then next_step('wide')
  elseif step=='wide' and c.caption=='2147483647' then next_step('clear')
  elseif step=='clear' and not item.elem_value then
    assert(not c.enabled and c.caption=='' and c.style.minimal_width==40 and c.style.maximal_width==40 and m.caption=='0')
    if age then assert(a.e.remove_item{name=iron,count=1,quality='uncommon'}==1) end
    assert(a.e.get_item_count(iron)==40)
    next_step('deny')
  elseif step=='denied' and not popup then
    assert(m.caption=='0' and not p.permission_group.allows_action(defines.input_action.paste_entity_settings))
    p.permission_group.set_allows_action(defines.input_action.paste_entity_settings,true)
    panel(p,a);storage.owner=p.opened
    assert(field(p.opened,'mass').caption=='0');next_step('reach')
  end
end
script.on_event(defines.events.on_tick,function(event)
  local t,p=event.tick,game.connected_players[1]
  if not p or t<3 or storage.done then return end
  if game.is_multiplayer() then return multiplayer(p,game.connected_players[2],t) end
  if not storage.a then
    p.force.technologies['tg-quantum-exchange'].researched=true
    if age then
      local tech=p.force.technologies['tg-quantum-planetary']
      assert(tech.prerequisites['tg-quantum-exchange'] and tech.prerequisites['electromagnetic-science-pack'])
      tech.researched=true
    end
    factory(p.surface)
    if age then factory(game.planets.vulcanus.surface) end
    storage.a=make(p.surface,-5,iron,40)
    storage.b=make(age and game.planets.vulcanus.surface or p.surface,4,copper,40)
    prefixes(age and game.planets.vulcanus.surface or p.surface)
    if age then assert(storage.a.e.insert{name=iron,count=1,quality='uncommon'}==1) end
    panel(p,storage.a);storage.owner=p.opened;storage.limit='max';log('TG_LIMIT max');return
  end
  local a,b=storage.a,storage.b
  check_prefixes()
  if p.opened and p.opened.name=='tg_quantum' then
    local freq=assert(field(p.opened,'frequency')).text
    if freq~=storage.draft then storage.draft=freq;log('TG_FIELD '..freq..' '..t) end
  end
  if t==35 then capture('idle',false) end
  if not storage.start and b.e.get_item_count(copper)==0 and p.cursor_stack.valid_for_read and p.cursor_stack.name==copper then
    storage.picked=p.cursor_stack.count
  end
  if storage.limit then return limits(p,a) end
  local status=a.e.custom_status.label[1]
  if not storage.second and status=='tg-q.alone' then
    assert(p.opened and field(p.opened,'frequency').text=='0427' and field(p.opened,'mass').caption=='40')
    if age then
      for _,v in ipairs(storage.prefixes) do v.e.destroy{raise_destroy=true} end
      prefixes(p.surface)
    end
    storage.second=t;p.opened=nil;assert(p.teleport({b.e.position.x,4.5},b.e.surface))
  elseif storage.second and t==storage.second+15 then
    assert(p.can_reach_entity(b.e));p.opened=b.e;log('TG_SECOND '..t)
  elseif status=='tg-q.sync' and not storage.start then
    assert(p.opened and field(p.opened,'frequency').text=='0427' and field(p.opened,'mass').caption=='40')
    assert(storage.picked==40 and b.e.get_item_count(copper)==40 and p.is_cursor_empty())
    storage.start=t;log('TG_SYNC '..t)
  elseif status=='tg-q.success' and not storage.receipt then
    assert(t==storage.start+180 and a.e.get_item_count(copper)==40 and b.e.get_item_count(iron)==40)
    assert(a.bank.energy==6000000 and b.bank.energy==6000000)
    storage.receipt=t;log('TG_RECEIPT '..t..' 40/40 4 MJ per end')
  end
  if storage.start then
    local dt=t-storage.start
    if dt==96 then capture('working',false);capture('alt',true) end
    if dt<=216 and dt%2==0 then capture(string.format('%03d',dt/2),false) end
    if storage.receipt then cooling(p,a,b,t-storage.receipt) end
  end
end)