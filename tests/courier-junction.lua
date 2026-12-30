-- Restart with a full basket and no route. A changing circuit cannot redirect a booked exit.
local scene=require('courier-scene')
local put=scene.put
scene.prepare(36,48)
local cold
script.on_load(function() cold=storage.saved end)
local iron='iron-plate'
local function send(bus,i,key,value)
  local kind=key:find('^signal%-') and 'virtual' or 'item'
  local section=bus.get_or_create_control_behavior().get_section(1)
  section.set_slot(i,{value={type=kind,name=key,quality='normal'},min=value})
end
local function lane(y,d,exits)
  local w=put('electric',0,y,4,'player')
  w.surface.find_entity('tg-beetle-drive',w.position).energy=1600000
  assert(put('loader',1,y,4,'player').insert{name=iron,count=12}==12)
  local plate=put('junction',3,y,d,'player',exits and {exits=exits})
  local b=put('beetle',0,y,4,'player')
  return {plate=plate,b=b,box=b.surface.find_entity('tg-beetle-basket',b.position),
    east=put('unloader',4,y,4,'player'),south=put('unloader',3,y+1,8,'player')}
end
local function held(l,reason)
  assert(l.b.custom_status.label[2][1]=='tg-beetle.'..reason and l.b.position.x==2.5
    and tonumber(l.b.custom_status.label[3])==318 and l.box.get_item_count(iron)==12,
    serpent.line{game.tick,l.b.position,l.b.custom_status})
end
script.on_event(defines.events.on_tick,function(event)
  local t=event.tick
  if t==2 then
    game.forces.player.technologies['circuit-network'].researched=true
    local coal,plates={{name='coal'}},{{name=iron}}
    storage.fresh=lane(0,8)
    storage.fallback=lane(8,4,{coal,{},{},{}})
    storage.busy=lane(16,4,{plates,plates,{},{}})
    storage.blocker=put('beetle',4,16,4,'player')
    storage.live=lane(24,8,{coal,coal,coal,coal})
    local j=storage.live.plate
    storage.red=scene.probe(j)
    local g=j.surface.create_entity{name='constant-combinator',position={5.5,23.5},force='player'}
    local green=defines.wire_connector_id.circuit_green
    assert(g.get_wire_connector(green,true).connect_to(j.get_wire_connector(green,true)))
    storage.green=g
    send(g,1,'signal-E',1024)
    send(storage.red,1,iron,1023);send(g,2,iron,1)
    for i,k in ipairs{'battery','coal','copper-ore','copper-plate','iron-ore'} do send(storage.red,i+1,k,1024) end
  elseif t==360 then
    held(storage.live,'unmatched');held(storage.busy,'exit')
    assert(storage.fresh.south.get_item_count(iron)==12 and storage.fallback.south.get_item_count(iron)==12)
    storage.saved=t;game.server_save('tg');log('TG_SAVED no route')
  end
  if not cold then return end
  local l=storage.live
  if t==430 then
    held(l,'unmatched');held(storage.busy,'exit')
    assert(storage.blocker.destroy{raise_destroy=true})
    send(storage.red,2,'battery',-1) -- Iron enters the first five.
  elseif t>430 and not storage.booked and l.b.position.x>2.5 then
    assert(l.b.position.x<3.5)
    storage.booked=true
    send(storage.green,1,'signal-S',1024)
  elseif t==630 then
    assert(storage.booked and l.east.get_item_count(iron)==12 and l.south.get_item_count()==0 and l.box.get_item_count()==0)
    assert(storage.busy.east.get_item_count(iron)==12 and storage.busy.south.get_item_count()==0)
    log('TG_DELIVERED first blank, blocked winner, combined signals, sixth excluded, no-route restart, ticket preserved')
    script.finish_test(true)
  end
end)