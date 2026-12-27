-- Shift-right-click the left chamber and Shift-left-click the middle one;
-- after the prompt, copy the right one back onto the middle chamber.
local check=require('profile')
local name='tg-quantum-exchange-chamber'
local iron,copper='iron-plate','copper-plate'
script.on_init(function()
  check();remote.call('freeplay','set_skip_intro',true);remote.call('freeplay','set_disable_crashsite',true)
  local s=game.surfaces[1];s.always_day=true
  s.request_to_generate_chunks({0,0},2);s.force_generate_chunk_requests()
  local tiles={}
  for x=-24,24 do for y=-12,12 do tiles[#tiles+1]={name='stone-path',position={x,y}} end end
  s.set_tiles(tiles,true,true,true)
  for _,e in pairs(s.find_entities_filtered{area={{-24,-12},{25,13}},type={'tree','resource','simple-entity','cliff'}}) do e.destroy() end
  log('TG_SCENE_READY')
end)
local function setup(s)
  local function make(kind,x,y)
    return assert(s.create_entity{name=kind,position={x,y},force='player'})
  end
  local function ghost(x,planetary)
    return assert(s.create_entity{name='entity-ghost',inner_name=name,force='player',position={x+.5,-4.5},
      tags={tg_quantum={frequency=427,planetary=planetary,remote=true}}})
  end
  local function endpoint(x,item,count)
    local _,e=ghost(x,false).revive{raise_revive=true};assert(e.insert{name=item,count=count}==count)
    local bank=assert(s.find_entity('tg-quantum-bank',e.position));bank.energy=10000000
    return {e=e,bank=bank}
  end
  storage.a=endpoint(0,iron,100);storage.b=endpoint(4,copper,90)
  make('electric-energy-interface',-19,0);make('substation',-16,0)
  local port=make('roboport',-12,0)
  assert(port.get_inventory(defines.inventory.roboport_robot).insert{name='construction-robot',count=1}==1)
  storage.supply=make('passive-provider-chest',-9.5,3.5)
  assert(storage.supply.insert{name=name,count=1}==1)
  ghost(-4,true)
  local p=game.connected_players[1]
  if p then assert(p.teleport({.5,-.5}));p.zoom=1 end
end
script.on_event(defines.events.on_robot_built_entity,function(e)
  if e.entity.name~=name then return end
  assert(e.tags.tg_quantum.planetary and e.entity.get_item_count()==0)
  if storage.early then
    assert(e.tags.tg_quantum.frequency==710 and not e.tags.tg_quantum.recharge)
    storage.copy=e.entity
    storage.copy.surface.find_entity('tg-quantum-bank',storage.copy.position).energy=10000000
    assert(storage.copy.insert{name=copper,count=10}==10);return
  end
  storage.locked=e.entity;storage.built=game.tick;log('TG_ROBOT '..game.tick)
end)
script.on_event(defines.events.on_entity_settings_pasted,function(e)
  if e.destination~=storage.a.e then return end
  assert(e.source==(storage.copied and storage.b.e or storage.locked))
  storage.copied=game.tick;log('TG_PASTE '..game.tick)
end)
local function status(e) return e.custom_status.label[1] end
-- Stagger the pairs so that retuning the earlier chamber cannot accelerate the later one.
local function retune(s,p,t)
  local v=game.planets.vulcanus.surface
  local function put(surface,x,frequency,planetary,item)
    local g=assert(surface.create_entity{name='entity-ghost',inner_name=name,position={x+.5,6.5},force=p.force,
      tags={tg_quantum={frequency=frequency,planetary=planetary,remote=true}}})
    local _,e=g.revive{raise_revive=true};assert(e,surface.name..' '..x)
    surface.find_entity('tg-quantum-bank',e.position).energy=10000000
    if item then assert(e.insert{name=item,count=10}==10) end
    return e
  end
  local a,b=storage.early,storage.late
  if t==1 then
    p.force.technologies['tg-quantum-planetary'].researched=true
    v=game.planets.vulcanus.create_surface();v.request_to_generate_chunks({0,0},2);v.force_generate_chunk_requests()
    local tiles={}
    for x=-2,15 do for y=4,8 do tiles[#tiles+1]={name='stone-path',position={x,y}} end end
    v.set_tiles(tiles,true,true,true)
    for _,e in pairs(v.find_entities_filtered{area={{-2,4},{16,9}}}) do e.destroy() end
    p.force.chart(s,{{-24,-12},{24,12}})
    storage.early=put(s,0,710,true,iron);storage.old=put(v,0,710,true,copper)
  elseif t==300 then
    assert(a.get_item_count(copper)==10 and storage.old.get_item_count(iron)==10)
    local bp=p.cursor_stack;assert(bp.set_stack{name='blueprint'})
    local map=bp.create_blueprint{surface=s,force=p.force,area={{-1,5},{2,8}},include_entities=true}
    remote.call('tg-plan-test','export',bp,map)
    local cfg=bp.get_blueprint_entity_tag(1,'tg_quantum')
    assert(cfg.frequency==710 and cfg.planetary and cfg.remote and not cfg.recharge)
    p.build_from_cursor{position={-5.5,6.5}};assert(p.clear_cursor())
    assert(storage.supply.insert{name=name,count=1}==1)
    storage.localEnd=put(s,5,714,false,iron)
    a.copy_settings(storage.localEnd,p)
    assert(a.remove_item{name=copper,count=10}==10)
    storage.other=put(s,12,712,true,iron);storage.late=put(v,12,712,true,copper)
  elseif t==345 then assert(a.insert{name=copper,count=10}==10)
  elseif t==600 then
    assert(a.get_item_count(iron)==10 and storage.localEnd.get_item_count(copper)==10,'local service')
    assert(b.get_item_count(iron)==10 and storage.other.get_item_count(copper)==10)
    a.copy_settings(storage.other,p)
    assert(storage.other.remove_item{name=copper,count=10}==10 and storage.other.destroy{raise_destroy=true})
    for _,e in ipairs{a,b,storage.old} do assert(e.remove_item{name=iron,count=10}==10) end
  elseif t==660 then
    for _,e in ipairs{a,b,storage.old} do
      e.surface.find_entity('tg-quantum-bank',e.position).energy=10000000
      assert(e.insert{name=e==a and copper or iron,count=10}==10)
    end
  elseif t==1800 then
    assert(storage.copy and status(storage.copy)=='tg-q.recharge' and status(storage.old)=='tg-q.recharge')
    assert(status(a)=='tg-q.recharge' and status(b)=='tg-q.recharge')
    assert(storage.old.remove_item{name=iron,count=10}==10 and storage.old.destroy{raise_destroy=true})
    storage.fresh=put(v,0,710,true,iron)
  elseif t==2050 then
    assert(storage.copy.get_item_count(iron)==10 and storage.fresh.get_item_count(copper)==10,'fresh frequency')
    assert(status(a)=='tg-q.recharge' and status(b)=='tg-q.recharge')
  elseif storage.last and t==storage.last+17999 then
    assert(storage.last>storage.first and status(a)=='tg-q.recharge' and status(b)=='tg-q.recharge')
  elseif storage.last and t==storage.last+18000 then assert(status(a)=='tg-q.sync' and status(b)=='tg-q.sync')
  elseif storage.last and t==storage.last+18180 then
    assert(status(a)=='tg-q.success' and a.get_item_count(iron)==10 and b.get_item_count(copper)==10)
    log('TG_DELIVERED robot copy, fresh pair, paste, local service, later expiry '..storage.last..' -> '..t)
    script.finish_test(true)
  end
  if a and not storage.first and status(a)=='tg-q.success' then storage.first=t end
  if b and not storage.last and status(b)=='tg-q.success' then storage.last=t end
end
script.on_event(defines.events.on_tick,function(event)
  local t=event.tick
  if t==2 then setup(game.surfaces[1]) end
  if storage.done or not storage.built or t<storage.built+40 then return end
  if storage.panel and script.test_arg and script.active_mods['space-age'] then
    return retune(game.surfaces[1],game.get_player(1),t-storage.panel)
  end
  local a,b=storage.a,storage.b
  assert(a.e.get_item_count(iron)==100 and b.e.get_item_count(copper)==90)
  assert(status(storage.locked)=='tg-q.locked')
  if not storage.panel then
    assert(a.bank.energy==8000000 and b.bank.energy==8000000 and status(a.e)=='tg-q.funding')
    storage.panel=t;log('TG_PANEL '..t)
    if script.test_arg then
      if not script.active_mods['space-age'] then log('TG_DELIVERED robot locked, local undisturbed');script.finish_test(true) end
      return
    end
    game.take_screenshot{surface=game.surfaces[1],position={.5,-4.5},resolution={640,320},zoom=1,
      show_gui=false,show_entity_info=true,path='locked.png'}
    game.print('Copy left to middle.')
  elseif storage.copied and t==storage.copied+35 then
    if not storage.restore then
      assert(status(a.e)=='tg-q.locked' and status(b.e)=='tg-q.alone')
      assert(a.bank.energy==8000000 and b.bank.energy==8000000)
      a.bank.energy,b.bank.energy=10000000,10000000
      storage.restore=t;log('TG_RESTORE '..t);game.print('Now copy right to middle.')
    else
      assert(a.bank.energy==8000000 and b.bank.energy==8000000 and status(a.e)=='tg-q.funding')
      storage.done=true;log('TG_DELIVERED retune, locked paste, no inherited credit');game.print('Done. Close Factorio.')
    end
  end
end)