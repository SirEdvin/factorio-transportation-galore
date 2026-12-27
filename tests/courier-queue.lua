-- Interrupt the first of two equal exits after admission. Only a completed
-- crossing advances the turn, including across a real process restart.
local scene=require('courier-scene')
local put=scene.put
scene.prepare(36,80)
local iron,copper='iron-plate','copper-plate'
local cold
script.on_load(function() cold=storage.saved end)
local function launch(x,y,d)
  local w=put('electric',x,y,d,'player',{pass=true})
  w.surface.find_entity('tg-beetle-drive',w.position).energy=1600000
  local b=put('beetle',x,y,d,'player')
  return b,b.surface.find_entity('tg-beetle-basket',b.position)
end
local function wait(l)
  local b=l.b
  assert(b.custom_status.label[2][1]=='tg-beetle.yield' and b.position.x>2.5 and b.position.x<3.5,
    serpent.line{game.tick,b.position,b.custom_status})
  assert(b.position.x==l.box.position.x and tonumber(b.custom_status.label[3])==318)
  assert(l.box.get_item_count(iron)==12 and l.tail.get_item_count(copper)==12)
  assert(l.follower.custom_status.label[2][1]=='tg-beetle.traffic')
  assert(l.follower.position.y==l.y-.5 and tonumber(l.follower.custom_status.label[3])==319)
  l.x=l.x or b.position.x;assert(b.position.x==l.x)
end
script.on_event(defines.events.on_robot_mined_entity,function(e)
  if e.entity==storage.lanes[3].b then storage.robot=true end
end)
script.on_event(defines.events.on_tick,function(event)
  local t,s=event.tick,game.surfaces[1]
  if t<2 then return end
  if t==2 then
    scene.tech(game.forces.player,'range',2)
    storage.lanes={}
    for i=1,4 do
      local y=i==4 and 72 or i*8
      assert(put('loader',1,y,4,'player').insert{name=iron,count=12}==12)
      assert(put('loader',2,y-1,8,'player').insert{name=copper,count=12}==12)
      put('junction',2,y,4,'player',{sort=true,exits={{rule='loaded'},{rule='loaded'}}})
      local l={y=y,east=put('unloader',3,y,4,'player'),south=put('unloader',2,y+1,8,'player')}
      l.b,l.box=launch(0,y,4);storage.lanes[i]=l
    end
  elseif t==20 then
    for _,l in ipairs(storage.lanes) do l.follower,l.tail=launch(2,l.y-2,8) end
  elseif t==199 then
    for _,l in ipairs(storage.lanes) do
      assert(l.b.position.x>2.5 and l.b.position.x<2.8)
      l.person=assert(s.create_entity{name='character',force='player',position={3.5,l.y+.5}})
    end
  elseif t==240 then
    for _,l in ipairs(storage.lanes) do wait(l) end
    storage.saved=t;game.server_save('tg');log('TG_SAVED queue')
  end
  if not cold then return end
  local a,b,c,d=table.unpack(storage.lanes)
  local p=game.get_player(1)
  if t==241 or t==280 then
    for _,l in ipairs(storage.lanes) do wait(l) end
    if t==241 then assert(p.teleport({4,18}));p.clear_items_inside();storage.resumed=true;return end
    assert(storage.resumed and p.mine_entity(b.b,true) and not b.b.valid)
    assert(p.get_item_count(iron)==12 and not b.box.valid)
    assert(d.b.destroy{raise_destroy=true} and not d.box.valid)
    local function make(name,x,y) return assert(s.create_entity{name=name,position={x,y},force='player'}) end
    make('electric-energy-interface',16,24);make('substation',12,24)
    local port=make('roboport',8,24)
    storage.bin=make('storage-chest',9.5,27.5)
    assert(port.get_inventory(defines.inventory.roboport_robot).insert{name='construction-robot',count=4}==4)
    assert(c.b.order_deconstruction('player'))
    for _,l in ipairs(storage.lanes) do if l~=c then l.person.destroy() end end
  end
  if t>280 and not storage.arrived and a.b.position.x==3.5 then
    assert(a.b.position.y==a.y+.5 and tonumber(a.b.custom_status.label[3])==317)
    assert(a.follower.position.y==a.y-.5);storage.arrived=t
  end
  if storage.robot and c.person.valid then c.person.destroy() end
  if t==2800 then
    assert(storage.arrived and storage.robot and not c.b.valid and not c.box.valid)
    assert(a.east.get_item_count(iron)==12 and a.south.get_item_count(copper)==12)
    for _,l in ipairs{b,c,d} do assert(l.east.get_item_count(copper)==12 and l.south.get_item_count()==0) end
    local spilled=0
    for _,v in pairs(s.find_entities_filtered{type='item-entity'}) do
      if v.stack.name==iron then spilled=spilled+v.stack.count end
    end
    assert(spilled==12 and p.get_item_count(iron)==12 and storage.bin.get_item_count(iron)==12,
      serpent.line{spilled,p.get_item_count(iron),storage.bin.get_item_count(iron)})
    scene.no_captions()
    log('TG_DELIVERED queue, rotation, mining, robot and salvage');script.finish_test(true)
  end
end)
