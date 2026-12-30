-- Only constant zero may send an empty courier. Recheck a signal at scoop contact.
local scene=require('courier-scene')
local put=scene.put
scene.prepare(24,36)
local iron='iron-plate'
local signal={type='virtual',name='signal-B',quality='normal'}
local cold
script.on_load(function() cold=storage.saved end)
local function lane(y,limit,stock)
  local w=put('electric',0,y,4,'player')
  w.surface.find_entity('tg-beetle-drive',w.position).energy=1600000
  local src=put('loader',1,y,4,'player',{limit=limit})
  if stock>0 then assert(src.insert{name=iron,count=stock}==stock) end
  local b=put('beetle',0,y,4,'player')
  return {src=src,b=b,box=b.surface.find_entity('tg-beetle-basket',b.position),dst=put('unloader',3,y,4,'player')}
end
local function send(bus,count)
  bus.get_or_create_control_behavior().get_section(1).set_slot(1,{value=signal,min=count})
end
local function waiting(l)
  assert(l.src.get_item_count(iron)==5 and l.box.get_item_count()==0 and l.dst.get_item_count()==0)
  assert(l.b.custom_status.label[2][1]=='tg-beetle.stock',serpent.line{game.tick,l.b.custom_status})
end
local function delivered(l,count)
  assert(l.src.get_item_count()==0 and l.box.get_item_count()==0 and l.dst.get_item_count(iron)==count)
end
script.on_event(defines.events.on_tick,function(event)
  local t=event.tick
  if t==2 then
    game.forces.player.technologies['circuit-network'].researched=true
    storage.empty=lane(4,0,0)
    storage.partial=lane(8,0,5)
    storage.live=lane(12,signal,5)
    storage.silent=lane(16,signal,5)
    storage.invalid=lane(20,{type='virtual',name='missing'},5)
    storage.red=scene.probe(storage.live.src)
    storage.quiet=scene.probe(storage.silent.src)
    send(storage.red,3)
  elseif t==160 then
    local b=storage.live.b
    assert(b.custom_status.label[2][1]=='tg-beetle.loader',serpent.line{b.position,b.custom_status})
    storage.red.destroy()
  elseif t==300 then
    assert(storage.empty.b.position.x>3.5);delivered(storage.empty,0);delivered(storage.partial,5)
    waiting(storage.live);waiting(storage.silent);waiting(storage.invalid)
    storage.red=scene.probe(storage.live.src)
    send(storage.red,-2)
    storage.saved=true;game.server_save('tg');log('TG_SAVED negative minimum')
  end
  if not cold then return end
  if t==375 then
    waiting(storage.live);waiting(storage.silent)
    assert(scene.signal(storage.live.src,'B')==-2)
    local src=storage.live.src
    local green=defines.wire_connector_id.circuit_green
    local bus=src.surface.create_entity{name='constant-combinator',position={1.5,13.5},force='player'}
    assert(bus.get_wire_connector(green,true).connect_to(src.get_wire_connector(green,true)))
    send(bus,6) -- Red + green = 4, so take all five.
    send(storage.quiet,200)
    assert(storage.silent.src.insert{name=iron,count=7}==7)
  elseif t==655 then
    delivered(storage.live,5);delivered(storage.silent,12);waiting(storage.invalid)
    log('TG_DELIVERED empty and partial zero, disconnected scoop, signed signals, capacity and reload')
    script.finish_test(true)
  end
end)
