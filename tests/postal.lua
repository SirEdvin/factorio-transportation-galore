-- Parallel shuttles: feed the sender, pass a blocked receiver, cold-load and return.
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
  for x=-45,46 do for y=-28,30 do tiles[#tiles+1]={name='stone-path',position={x,y}} end end
  s.set_tiles(tiles,true,true,true)
  for _,e in pairs(s.find_entities_filtered{area={{-45,-28},{47,31}},type={'tree','resource','simple-entity'}}) do e.destroy() end
  log('TG_SCENE_READY '..serpent.line(script.active_mods))
end)
script.on_load(function() cold=storage.saved end)

local function role(e,mode,state)
  local count=0
  for _,o in pairs(rendering.get_all_objects('transportation-galore')) do
    if o.type=='text' then assert(not serpent.line(o.text):find('tg%-postal%.'),'obsolete postal caption') end
    if o.type=='sprite' and (o.sprite=='tg-postal-send' or o.sprite=='tg-postal-receive') and o.target.entity==e then
      assert(o.sprite=='tg-postal-'..mode and o.visible and not o.only_in_alt_mode)
      count=count+1
    end
  end
  assert(count==1 and e.custom_status.label[1]=='tg-postal.'..state,serpent.line{count,e.custom_status,state})
end

local function setup(s,y,host)
  check_profile()
  assert(settings.startup['tg-enable-railway-postal-service'].value)
  local force = game.forces.player
  local line = {}
  local function make(name,x,dy,d,tag)
    local spec = {name=name,force=force,position={x,y+dy},direction=d or 4,raise_built=true,orientation=.25}
    if not tag then return assert(s.create_entity(spec),name) end
    spec.name, spec.inner_name, spec.tags = 'entity-ghost',name,{tg_postal=tag}
    local ghost = assert(s.create_entity(spec),name)
    local _, e = ghost.revive{raise_revive=true}
    assert(e and e.valid,name)
    return e
  end
  for x=-43,45,2 do make('straight-rail',x,1) end
  line.opposite = make('tg-postal-station',1,-2,8,{mode='receive',address='Wall',high=false})
  line.sender = make('tg-postal-station',-5,4,0,{mode='send',address='Wall',high=false,green=true})
  line.receiver = make('tg-postal-station',5,4,0,{mode='receive',address='Wall',high=false,filter=mail})
  local car = make(host,-13,1)
  line.car, line.other = car,make('cargo-wagon',-20,1)
  line.loco = host=='locomotive' and car or make('locomotive',-6,1)
  line.freight = host=='cargo-wagon' and car or make('cargo-wagon',host=='locomotive' and -6 or -27,1)
  assert(line.other.train==car.train and line.loco.train==car.train and line.freight.train==car.train)
  assert(line.freight.insert{name=freight,count=42}==42 and line.other.insert{name=freight,count=33}==33)
  assert(line.loco.insert{name='coal',count=5}==5)
  if host=='fluid-wagon' then assert(car.insert_fluid{name='water',amount=1234}==1234) end
  car.train.schedule={current=1,records={{station='Quarry',wait_conditions={{type='empty'}}}}}
  line.schedule = serpent.line(car.train.schedule)
  line.id, line.count = car.unit_number,#car.train.carriages
  local box = remote.call('tg-postal-test','fit',car)
  line.rack = box.get_inventory(defines.inventory.chest)
  assert(#line.rack==4 and not box.operable and not box.prototype.selectable_in_game)
  local slot = line.sender.get_inventory(defines.inventory.chest)[1]
  assert(slot.set_stack{name=mail,count=8,ammo=3})
  if host=='locomotive' then
    remote.call('tg-postal-test','restrict',line.receiver,line.sender,car,true)
  else assert(line.receiver.insert{name='copper-plate',count=1}==1) end
  return line
end

local function gate(line,t)
  local e = line.sender
  local function check(connected,allowed) remote.call('tg-postal-test','gate',e,connected,allowed) end
  local red = defines.wire_connector_id.circuit_red
  if t==2 then
    check(false,true)
    storage.bus=assert(e.surface.create_entity{name='constant-combinator',position={-8.5,4.5},force=e.force})
    storage.signals=storage.bus.get_or_create_control_behavior().get_section(1)
    storage.port=e.get_wire_connector(red,true)
    storage.output=storage.bus.get_wire_connector(red,true)
    assert(storage.port.connect_to(storage.output))
  elseif t==8 then
    check(true,false)
    storage.signals.set_slot(1,{value={type='virtual',name='signal-green',quality='normal'},min=1})
  elseif t==14 then
    check(true,true)
    storage.signals.set_slot(2,{value={type='virtual',name='signal-red',quality='normal'},min=1})
  elseif t==20 then
    check(true,false)
    assert(storage.port.disconnect_from(storage.output));storage.signals.filters={}
  elseif t==26 then check(false,true);assert(storage.port.connect_to(storage.output))
  elseif t==32 then
    check(true,false);assert(storage.port.disconnect_from(storage.output))
    log('TG_GATE green, red veto, manual fallback, silent reconnect')
  end
end

local function drive(line,t)
  local car, rack, src, dst = line.car,line.rack,line.sender,line.receiver
  local x = car.position.x
  local a,b,c = src.get_item_count(mail),rack.get_item_count(mail),dst.get_item_count(mail)
  local block = dst.get_item_count('copper-plate')
  assert(line.opposite.get_item_count()==0 and not rack[3].valid_for_read and not rack[4].valid_for_read)
  assert(a+b+c==8 and (a==8 or b==8 or c==8),'mail count '..t)
  assert(line.freight.get_item_count()==42 and line.other.get_item_count()==33 and car.train.get_item_count(freight)==75)
  assert(car.train.get_item_count(mail)==0 and #car.train.carriages==line.count and car.unit_number==line.id)
  assert(serpent.line(car.train.schedule)==line.schedule and car.train.manual_mode)
  if car.type=='fluid-wagon' then assert(car.get_fluid_count('water')==1234) end
  assert(line.loco.get_fuel_inventory().get_item_count('coal')>0)
  if cold and not line.resumed then
    check_profile()
    assert(t==261 and line.blocked and b==8 and block==1)
    car.train.speed=0
    local back = line.other
    local dir = defines.rail_direction
    assert(back.disconnect_rolling_stock(dir.front) and back.train~=car.train)
    assert(back.connect_rolling_stock(dir.front) and back.train==car.train)
    assert(serpent.line(car.train.schedule)==line.schedule)
    line.resumed=true
    log('TG_COLD '..t..' '..serpent.line(script.active_mods))
  end
  local forward = car.train.front_stock.position.x>car.train.back_stock.position.x and 1 or -1
  -- A fixture driver supplies constant speed on each leg. Postal code never drives.
  car.train.speed=forward*(t<300 and .087 or -.087)
  if b==8 and not line.picked then
    assert(math.abs(x+.74+5)<.2 and car.speed~=0 and rack[1].ammo==3)
    line.picked=true
    log('TG_PICKUP '..car.name..' '..t..' x='..x..' mail=8 freight=75')
  end
  if t==260 then
    if car.type=='locomotive' then
      -- Empty, in reach and correctly addressed: only the item filter refused it.
      assert(x>8 and line.picked and b==8 and dst.get_item_count()==0)
      remote.call('tg-postal-test','restrict',dst,src,car,false)
      block=dst.insert{name='copper-plate',count=1}
      log('TG_FILTER rejected magazines; cleared before reload')
    end
    assert(x>8 and line.picked and b==8 and block==1 and c==0,'outward x='..x..' rack='..b)
    line.blocked=true
    log('TG_BLOCKED '..t..' x='..x..' rack=8 copper=1')
  elseif t==315 then
    assert(b==8 and dst.remove_item{name='copper-plate',count=1}==1)
  end
  if c==8 and not line.received then
    assert(line.blocked and t>315 and math.abs(x+.74-5)<.2 and car.speed~=0)
    assert(dst.get_inventory(defines.inventory.chest)[1].ammo==3)
    line.received=true
    log('TG_RECEIPT '..car.name..' '..t..' x='..x..' mail=8 ammo=3')
  end
  if car.type=='cargo-wagon' and not cold and not game.is_multiplayer() and t%4==0 then
    local player = game.connected_players[1]
    if t==140 then player.opened=car end
    if t==148 then
      game.take_screenshot{player=player,path='panel.png',show_gui=true,force_render=true}
    end
    if t==152 then player.opened=nil end
    game.take_screenshot{surface=car.surface,position={0,1.3},resolution={1024,512},zoom=1.02,
      path=string.format('%03d.png',t/4),show_gui=false,force_render=true,hide_clouds=true}
    log(string.format('TG_FRAME %d %d %d %d %d',t,a,b,c,block))
  end
  if t==520 then
    assert(line.received and rack.is_empty() and c==8 and a==0 and (not storage.saved or line.resumed))
    car.train.speed=0
  end
end

-- Cross again during the saved reset, then fill the trailing hook at speed.
local function fast_pass(line,t)
  local car, rack, src = line.car,line.rack,line.sender
  local x = car.position.x
  local tr = car.train
  local forward = tr.front_stock.position.x>tr.back_stock.position.x and 1 or -1
  if t<220 then return end
  if t==250 then
    assert(rack[1].ammo==3 and src.get_item_count()==0 and x>-2)
    assert(src.insert{name=mail,count=1}==1)
  end
  if t==290 then
    assert(x< -9 and src.get_item_count()==1 and rack.get_item_count()==8)
    log('TG_RESET_MISS '..t)
  end
  if rack[2].valid_for_read and not line.second then
    -- On each fifth tick the station samples after the fixture's on_tick.
    local contact = t%5==1 and line.last_x or x
    assert(t>290 and contact-.74>=-5 and contact-.74-car.speed< -5 and car.speed>.4)
    line.second=true
    log('TG_TRAILING_HOOK '..t..' contact x='..contact)
  end
  line.last_x=x
  if t==330 then
    assert(line.second and rack.get_item_count()==9 and src.get_item_count()==0)
    assert(line.receiver.remove_item{name='copper-plate',count=1}==1)
  end
  if t>365 and not line.pouch and line.receiver.get_item_count(mail)==1 then
    assert(rack.get_item_count()==8 and rack[1].ammo==3)
    assert(line.receiver.remove_item{name=mail,count=1}==1)
    for _,obj in pairs(rendering.get_all_objects('transportation-galore')) do
      if obj.type=='sprite' and obj.sprite=='tg-postal-bag' and obj.target.entity==line.receiver then
        assert(not line.pouch)
        line.pouch=obj
      end
    end
    assert(line.pouch,'missing pouch at receipt')
    role(line.receiver,'receive','returning')
    line.caught=t
  end
  if line.caught then
    local age=t-line.caught
    if age<60 then
      assert(line.pouch.valid and line.pouch.visible,'pouch vanished during spring return at '..age)
      local offset=line.pouch.target.offset
      if age==0 then assert(offset[2]<-2,'pouch did not start at the wagon') end
      if age==59 then
        assert(math.abs(offset[1])<.05 and math.abs(offset[2])<.3,'pouch did not reach the post base')
      end
    elseif age==60 then
      assert(not line.pouch.valid,'pouch remained after reset')
      log('TG_POUCH_RETURN '..t)
    end
  end
  if t==520 then
    assert(line.caught and rack.is_empty() and line.receiver.get_item_count(mail)==8)
    assert(line.receiver.get_inventory(defines.inventory.chest)[1].ammo==3)
  end
  local speed=0
  if t<250 or (t>=290 and t<335) or (t>=410 and t<449) then speed=.45
  elseif (t>=265 and t<290) or (t>=365 and t<405) then speed=-.45 end
  tr.speed=forward*speed
end

-- Native sorting combines partly used magazines. Count rounds, not stacks.
local function rounds(inv)
  local count=0
  for i=1,#inv do
    local stack=inv[i]
    if stack.valid_for_read and stack.name==mail then
      count=count+(stack.count-1)*stack.prototype.magazine_size+stack.ammo
    end
  end
  return count
end

-- Graphical load of the warm tg.zip, with the player package and no setup hook.
-- Each stopped vehicle retains its actual, already-addressed mail.
local function inspect(p)
  if not p then return end
  if not storage.inspect then
    storage.inspect=1;p.zoom=1
    storage.bag=p.character.get_main_inventory()
    storage.initial=rounds(storage.bag)
    storage.payload=7*prototypes.item[mail].magazine_size+3
    for _,line in ipairs(storage.lines) do line.car.train.speed=0 end
    storage.fast.car.train.speed=0
    assert(p.teleport({-5,7}))
    log('TG_INSPECT post');return
  end
  local line=storage.lines[storage.inspect]
  if not line then return end
  if not storage.vehicle then
    if storage.lines[1].sender.get_item_count('iron-plate')==0 or p.opened then return end
    local pos=line.car.position
    assert(p.teleport({pos.x,pos.y+4},line.car.surface))
    storage.vehicle=true;log('TG_INSPECT '..line.car.type)
  end
  local received=rounds(storage.bag)-storage.initial
  local expected=storage.payload*storage.inspect
  if line.rack.valid then
    assert(line.rack.get_item_count()==line.rack.get_item_count(mail))
    assert(rounds(line.rack)+received==expected,serpent.line{rounds(line.rack),received,expected})
  else
    assert(received==expected and storage.bag.get_item_count('tg-postal-rack-kit')==2*storage.inspect)
    storage.inspect=storage.inspect+1;storage.vehicle=nil
    if not storage.lines[storage.inspect] then log('TG_INSPECT_DONE '..received..' rounds, 6 kits');storage.done=true end
  end
end

script.on_event(defines.events.on_tick,function(event)
  local t,s=event.tick,game.surfaces[1]
  if t<2 or storage.done then return end
  if cold and not script.test_arg and not game.is_multiplayer() then return inspect(game.connected_players[1]) end
  if t==2 then
    local force=game.forces.player
    force.technologies['tg-railway-postal-service'].researched=true
    assert(force.recipes['tg-postal-rack-kit'].enabled and force.recipes['tg-postal-station'].enabled)
    assert(not force.recipes['tg-postal-wagon'] and not prototypes.entity['tg-postal-drive'])
    storage.fast=setup(s,-10,'cargo-wagon')
    storage.lines={setup(s,0,'cargo-wagon'),setup(s,-20,'locomotive'),setup(s,20,'fluid-wagon')}
  end
  if t==261 then
    role(storage.fast.sender,'send','returning')
    role(storage.fast.receiver,'receive','receive')
  elseif t==520 then
    role(storage.lines[1].sender,'send','send')
    role(storage.lines[1].receiver,'receive','receive')
  end
  if t<=32 then gate(storage.lines[1],t) end
  fast_pass(storage.fast,t)
  for _,line in ipairs(storage.lines) do drive(line,t) end
  if t==260 and game.is_multiplayer() then storage.saved=true; game.server_save('tg'); log('TG_SAVED') end
  if t==520 then
    storage.done=true
    log('TG_DELIVERED hosts=3 mail=8 each rack=0 freight=42+33 each')
    if cold then script.finish_test(true) else game.print('Wall supplied. Close Factorio.') end
  end
end)
