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
  assert(make('passive-provider-chest',-9.5,3.5).insert{name=name,count=1}==1)
  ghost(-4,true)
  local p=game.connected_players[1]
  if p then assert(p.teleport({.5,-.5}));p.zoom=1 end
end
script.on_event(defines.events.on_robot_built_entity,function(e)
  if e.entity.name~=name then return end
  assert(e.tags.tg_quantum.planetary and e.entity.get_item_count()==0)
  storage.locked=e.entity;storage.built=game.tick;log('TG_ROBOT '..game.tick)
end)
script.on_event(defines.events.on_entity_settings_pasted,function(e)
  if e.destination~=storage.a.e then return end
  assert(e.source==(storage.copied and storage.b.e or storage.locked))
  storage.copied=game.tick;log('TG_PASTE '..game.tick)
end)
local function status(e) return e.custom_status.label[1] end
script.on_event(defines.events.on_tick,function(event)
  local t=event.tick
  if t==2 then setup(game.surfaces[1]) end
  if storage.done or not storage.built or t<storage.built+40 then return end
  local a,b=storage.a,storage.b
  assert(a.e.get_item_count(iron)==100 and b.e.get_item_count(copper)==90)
  assert(status(storage.locked)=='tg-q.locked')
  if not storage.panel then
    assert(a.bank.energy==8000000 and b.bank.energy==8000000 and status(a.e)=='tg-q.funding')
    storage.panel=t;log('TG_PANEL '..t)
    if script.test_arg then log('TG_DELIVERED robot locked, local undisturbed');script.finish_test(true);return end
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