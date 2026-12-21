-- One shuttle: feed the sender, pass a blocked receiver, cold-load and return.
local check_profile = require('profile')
local mail, freight = 'firearm-magazine', 'iron-ore'
local cold
script.on_init(function()
  check_profile()
  remote.call('freeplay','set_skip_intro',true)
  remote.call('freeplay','set_disable_crashsite',true)
  local s = game.surfaces[1]
  s.always_day = true
  s.request_to_generate_chunks({0,1},2)
  s.force_generate_chunk_requests()
  local tiles = {}
  for x=-35,36 do for y=-8,10 do tiles[#tiles+1]={name='stone-path',position={x,y}} end end
  s.set_tiles(tiles,true,true,true)
  for _,e in pairs(s.find_entities_filtered{area={{-35,-8},{37,11}},type={'tree','resource','simple-entity'}}) do e.destroy() end
  log('TG_SCENE_READY '..serpent.line(script.active_mods))
end)
script.on_load(function() cold=storage.saved end)

local function setup(s)
  check_profile()
  assert(settings.startup['tg-enable-railway-postal-service'].value)
  local force = game.forces.player
  force.technologies['tg-railway-postal-service'].researched = true
  assert(force.recipes['tg-postal-wagon'].enabled and force.recipes['tg-postal-station'].enabled)
  local function make(name,x,y,d,tag)
    local spec = {name=name,force=force,position={x,y},direction=d or 4,raise_built=true,orientation=.25}
    if not tag then return assert(s.create_entity(spec),name) end
    spec.name, spec.inner_name, spec.tags = 'entity-ghost',name,{tg_postal=tag}
    local ghost = assert(s.create_entity(spec),name)
    local _, e = ghost.revive{raise_revive=true}
    assert(e and e.valid,name)
    return e
  end
  for x=-33,35,2 do make('straight-rail',x,1) end
  make('electric-energy-interface',0,8)
  make('substation',0,5)
  storage.sender = make('tg-postal-station',-5,4,0,{mode='send',address='Wall',high=false})
  storage.receiver = make('tg-postal-station',5,4,0,{mode='receive',address='Wall',high=false,filter=mail})
  storage.car = make('tg-postal-wagon',-13,1,4,{route='Perimeter',addresses={'Wall'}})
  storage.other = make('cargo-wagon',-20,1)
  storage.loco = make('locomotive',-6,1)
  assert(storage.other.train==storage.car.train and storage.loco.train==storage.car.train)
  local inv = storage.car.get_inventory(defines.inventory.cargo_wagon)
  assert(#inv==#storage.other.get_inventory(defines.inventory.cargo_wagon))
  assert(storage.car.insert{name=freight,count=42}==42 and storage.other.insert{name=freight,count=33}==33)
  local box = assert(s.find_entities_filtered{name='tg-postal-rack'}[1])
  storage.rack = box.get_inventory(defines.inventory.chest)
  assert(#storage.rack==4 and not box.operable and not box.prototype.selectable_in_game)
  local slot = storage.sender.get_inventory(defines.inventory.chest)[1]
  assert(slot.set_stack{name=mail,count=8,ammo=3})
  assert(storage.receiver.insert{name='copper-plate',count=1}==1)
  log('TG_ENABLED '..serpent.line(script.active_mods))
end

script.on_event(defines.events.on_tick,function(event)
  local t,s=event.tick,game.surfaces[1]
  if t<2 or storage.done then return end
  if not storage.car then setup(s) end
  local car, rack, src, dst = storage.car,storage.rack,storage.sender,storage.receiver
  local x = car.position.x
  local a,b,c = src.get_item_count(mail),rack.get_item_count(mail),dst.get_item_count(mail)
  local block = dst.get_item_count('copper-plate')
  assert(a+b+c==8 and (a==8 or b==8 or c==8),'mail count '..t)
  assert(car.get_item_count()==42 and storage.other.get_item_count()==33 and car.train.get_item_count(freight)==75)
  assert(car.train.get_item_count(mail)==0 and #car.train.carriages==3)
  if cold and not storage.resumed then
    check_profile()
    assert(t==261 and storage.blocked and b==8 and block==1)
    storage.resumed=true
    log('TG_COLD '..t..' '..serpent.line(script.active_mods))
  end
  if t==2 then storage.forward = car.train.front_stock==storage.loco and 1 or -1 end
  -- A fixture driver supplies constant speed on each leg. Postal code never drives.
  car.train.speed=storage.forward*(t<300 and .087 or -.087)
  if b==8 and not storage.picked then
    assert(math.abs(x+5)<.2 and car.speed~=0 and rack[1].ammo==3)
    storage.picked=true
    log('TG_PICKUP '..t..' x='..x..' mail=8 freight=75')
  end
  if t==260 then
    assert(x>8 and storage.picked and b==8 and block==1 and c==0,'outward x='..x..' rack='..b)
    storage.blocked=true
    log('TG_BLOCKED '..t..' x='..x..' rack=8 copper=1')
    if game.is_multiplayer() then storage.saved=true; game.server_save('tg'); log('TG_SAVED') end
  elseif t==315 then
    assert(b==8 and dst.remove_item{name='copper-plate',count=1}==1)
  end
  if c==8 and not storage.received then
    assert(storage.blocked and t>315 and math.abs(x-5)<.2 and car.speed~=0)
    assert(dst.get_inventory(defines.inventory.chest)[1].ammo==3)
    storage.received=true
    log('TG_RECEIPT '..t..' x='..x..' mail=8 ammo=3')
  end
  if not cold and not game.is_multiplayer() and t%4==0 then
    local player = game.connected_players[1]
    if t==140 then player.opened=car end
    if t==148 then
      game.take_screenshot{player=player,path='panel.png',show_gui=true,force_render=true}
    end
    if t==152 then player.opened=nil end
    game.take_screenshot{surface=s,position={0,1.3},resolution={1024,512},zoom=1.02,
      path=string.format('%03d.png',t/4),show_gui=false,force_render=true,hide_clouds=true}
    log(string.format('TG_FRAME %d %d %d %d %d',t,a,b,c,block))
  end
  if t==520 then
    assert(storage.received and rack.is_empty() and c==8 and a==0 and (not storage.saved or storage.resumed))
    storage.done=true
    car.train.speed=0
    log('TG_DELIVERED mail=8 rack=0 freight=42+33')
    if cold then script.finish_test(true) else game.print('Wall supplied. Close Factorio.') end
  end
end)
