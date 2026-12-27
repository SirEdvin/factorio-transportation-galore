local scene=require('courier-scene')
local put=scene.put
scene.prepare(48,50)
local function station(x,y,d,j,pass)
  local w=put('electric',x,y,d,'player',{pass=pass,occupied=true,spring=true})
  local bank=w.surface.find_entity('tg-beetle-drive',w.position)
  bank.energy=j
  return w,bank
end
local function go(x,y,d,j)
  station(x,y,d,j or 1600000,true)
  return put('beetle',x,y,d,'player')
end
local function setup(s)
  game.forces.player.technologies['circuit-network'].researched=true
  game.get_player(1).teleport({-8,-8})
  local function at(name,x,y)
    return assert(s.create_entity{name=name,position={x+.5,y+.5},force='player'})
  end
  for _,y in ipairs{0,4,8,12,16,20,24,28} do at('assembling-machine-1',2,y) end
  -- Unwired, prefer the exact item to a loaded basket or Otherwise. A silent
  -- wire gates just that exit, leaving the next strongest match.
  storage.rank={}
  for i,y in ipairs{0,8} do
    local load=put('loader',17,y,4,'player')
    assert(load.insert{name='iron-plate',count=12}==12)
    local junction=put('junction',19,y,4,'player',{sort=true,exits={
      {rule='otherwise'},{rule='item',filter={name='iron-plate'},gate='A',positive=true},
      {rule='closed'},{rule='loaded'}}})
    if i==2 then
      local bus=at('constant-combinator',21,y)
      local id=defines.wire_connector_id.circuit_green
      assert(bus.get_wire_connector(id,true).connect_to(junction.get_wire_connector(id,true)))
    end
    storage.rank[i]=go(16,y,4)
  end
  storage.loop=go(0,0,4,40000)
  storage.endstop,storage.bank=station(4,0,12,3200000)
  scene.probe(storage.endstop)
  storage.short=go(0,4,4,35000)
  storage.turn=go(0,8,4);put('arrow',4,8,8,'player')
  storage.jumper=go(0,12,4);storage.walker=go(4,13,0);put('junction',4,12,4,'player')
  storage.gated=go(0,16,4)
  local junction=put('junction',4,16,4,'player',{sort=true,exits={{rule='otherwise',gate='A',positive=true}}})
  storage.probe=scene.probe(junction)
  storage.exit=go(0,20,4);put('junction',4,20,4,'player');storage.parked=put('beetle',5,20,4,'player')
  storage.none=go(0,24,4);put('junction',4,24,4,'player',{sort=true})
  storage.cancel=go(0,28,4)
  storage.water=go(0,32,4);s.set_tiles({{name='water',position={1,32}}},true)
  storage.car=go(0,36,4);at('car',1,36)
  storage.gate=go(0,40,4);at('gate',1,40)
  storage.left=go(0,44,4);storage.right=go(1,44,12);storage.queue=go(-1,44,4)
  at('steel-chest',11,44);storage.east=go(10,44,4);storage.west=go(12,44,12)
  at('steel-chest',1,48);storage.clear=go(0,48,4)
end
local function expect(b,x,state,tiles)
  local l=b.custom_status.label
  assert(b.position.x==x+.5 and l[2][1]=='tg-beetle.'..state and tonumber(l[3])==tiles,
    serpent.line{b.position,l,state,tiles})
end
script.on_event(defines.events.on_tick,function(event)
  local t,s=event.tick,game.surfaces[1]
  if t==2 then setup(s)
  elseif t==130 then
    expect(storage.short,0,'exhausted',7)
    expect(storage.jumper,0,'traffic',320)
    assert(storage.walker.position.y<13.5)
    expect(storage.gated,0,'gate',320);expect(storage.none,0,'unmatched',320)
    expect(storage.exit,0,'exit',320)
    for _,v in ipairs{'water','car','gate'} do expect(storage[v],0,'blocked',320) end
    expect(storage.left,0,'head-on',320);expect(storage.right,1,'head-on',320);expect(storage.queue,-1,'traffic',320)
    expect(storage.east,10,'head-on',320);expect(storage.west,12,'head-on',320)
    scene.no_captions()
    local alert=defines.alert_type.custom
    local found=false
    for _,types in pairs(game.get_player(1).get_alerts{type=alert}) do
      for _,a in pairs(types[alert] or {}) do
        if a.target==storage.left and a.message[1]=='tg-beetle.head-on' then found=true end
      end
    end
    assert(found,'missing head-on alert')
    assert(storage.parked.destroy{raise_destroy=true})
    for _,x in ipairs{0,4} do assert(s.create_entity{name='steel-chest',position={x+.5,28.5},force='player'}) end
  elseif t==162 then
    expect(storage.loop,4,'wind',0)
    assert(storage.bank.energy==3200000 and storage.turn.position.x==4.5)
    assert(storage.clear.position.x==3.5 and tonumber(storage.clear.custom_status.label[3])==315)
    assert(not storage.cancel.valid)
    local count=0
    for _,v in pairs(s.find_entities_filtered{type='item-entity'}) do if v.stack.name=='tg-beetle' then count=count+v.stack.count end end
    assert(count==1,count)
  elseif t==170 then
    assert(scene.signal(storage.endstop,'O')==1 and scene.signal(storage.endstop,'S')>0)
    assert(storage.turn.position.y>8.5 and storage.turn.position.x==4.5)
  elseif t==282 then
    assert(storage.bank.energy==1600000 and storage.loop.position.x==4.5)
    assert(storage.jumper.position.x>5.5 and storage.exit.position.x>5.5)
  elseif t==322 then
    assert(storage.loop.position.x==.5 and tonumber(storage.loop.custom_status.label[3])==312)
  elseif t==482 then
    assert(storage.loop.position.x==4.5 and storage.bank.energy==1520000)
    expect(storage.short,0,'exhausted',7);expect(storage.gated,0,'gate',320)
    storage.probe.destroy()
  elseif t==545 then
    assert(storage.gated.position.x>.5)
    for i,b in ipairs(storage.rank) do
      assert(b.position.x==19.5 and (i==1 and b.position.y>1 or i==2 and b.position.y<8),serpent.line(b.position))
      assert(s.find_entity('tg-beetle-basket',b.position).get_item_count('iron-plate')==12)
    end
    log('TG_DELIVERED 40 kJ last-joule dock, 80 kJ repeat, crossing, refusals, salvage')
    script.finish_test(true)
  end
end)
