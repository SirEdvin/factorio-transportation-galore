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
  if not game.is_multiplayer() or event.element~=storage.field then return end
  assert(not storage.committed)
  if event.text=='04' then storage.cut=event.tick end
  log('TG_DRAFT '..event.text)
end)
script.on_event(defines.events.on_gui_confirmed,function(event)
  if not game.is_multiplayer() or event.element~=storage.field then return end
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
script.on_event(defines.events.on_tick,function(event)
  local t,p=event.tick,game.connected_players[1]
  if not p or t<3 or storage.done then return end
  if game.is_multiplayer() then return multiplayer(p,game.connected_players[2],t) end
  if not storage.a then
    p.force.technologies['tg-quantum-exchange'].researched=true
    if age then p.force.technologies['tg-quantum-planetary'].researched=true end
    factory(p.surface)
    if age then factory(game.planets.vulcanus.surface) end
    storage.a=make(p.surface,-5,iron,40)
    storage.b=make(age and game.planets.vulcanus.surface or p.surface,4,copper,40)
    prefixes(age and game.planets.vulcanus.surface or p.surface)
    panel(p,storage.a);log('TG_PANEL');return
  end
  local a,b=storage.a,storage.b
  check_prefixes()
  if p.opened and p.opened.name=='tg_quantum' then
    local freq=assert(field(p.opened,'frequency')).text
    if freq~=storage.draft then storage.draft=freq;log('TG_FIELD '..freq..' '..t) end
  end
  if t==35 then capture('idle',false) end
  local status=a.e.custom_status.label[1]
  if not storage.second and status=='tg-q.alone' then
    assert(p.opened and field(p.opened,'frequency').text=='0427' and field(p.opened,'mass').text=='40')
    if age then
      for _,v in ipairs(storage.prefixes) do v.e.destroy{raise_destroy=true} end
      prefixes(p.surface)
    end
    storage.second=t;p.opened=nil;assert(p.teleport({b.e.position.x,4.5},b.e.surface))
  elseif storage.second and t==storage.second+15 then
    assert(p.can_reach_entity(b.e));p.opened=b.e;log('TG_SECOND '..t)
  elseif status=='tg-q.sync' and not storage.start then
    assert(p.opened and field(p.opened,'frequency').text=='0427' and field(p.opened,'mass').text=='40')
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
    if dt==218 then
      assert(storage.receipt);storage.done=true;log('TG_DELIVERED '..t);game.print('Done. Close Factorio.')
    end
  end
end)