-- Graphical client: press Ctrl+Z only after TG_UNDO_READY. The robot must
-- return salvage, never a reusable organism. Undo must wait for a fresh core.
local s=require('organism-scene')
local gear='iron-gear-wheel'
script.on_event(defines.events.on_robot_mined_entity,function(event)
  if event.entity.name~=s.core then return end
  assert(not storage.mined and event.buffer.get_item_count()==5 and event.buffer.get_item_count(gear)==5)
  storage.mined=game.tick
end)
script.on_event(defines.events.on_undo_applied,function(event)
  assert(storage.ready and not storage.undo and event.player_index==1)
  storage.undo=game.tick;log('TG_UNDONE')
end)
script.on_event(defines.events.on_robot_built_entity,function(event)
  if event.entity.name~=s.core then return end
  assert(storage.paid and not storage.rebuilt and event.entity.unit_number~=storage.id)
  local c=s.read(event.entity)
  assert(c.transfer==5000 and c.growth==100 and not next(c.members) and not c.consumer and c.served==0)
  storage.rebuilt=event.entity;storage.at=game.tick
end)
script.on_event(defines.events.on_tick,function(event)
  local b,t,p=storage,event.tick,game.get_player(1)
  if t<2 or b.done then return end
  if t==2 then
    p.clear_items_inside();assert(p.teleport({.5,5.5}));p.zoom=1
    p.force.technologies[s.core].researched=true
    p.force.technologies['tg-organism-growth-1'].researched=true
    s.put('electric-energy-interface',-10,6);s.put('substation',-10,2)
    local port=s.put('roboport',-7,-3)
    assert(port.get_inventory(defines.inventory.roboport_robot).insert{name='construction-robot',count=1}==1)
    b.bin=s.put('storage-chest',-9,-6);b.c=s.put(s.core,0,0);b.id=b.c.unit_number
    b.box=s.put(s.chest,4,0);s.stock(b.box,'copper-plate',27)
    b.tank=s.put('storage-tank',14,0);assert(b.tank.add_fluid(1,{name='water',amount=613})==613)
    s.balance(b.c,33.5,57)
  elseif t==155 then
    local c=s.read(b.c);assert(c.members[b.box.unit_number] and c.steps>0 and c.transfer==33.5)
    assert(b.c.order_deconstruction(p.force,p,0) and p.undo_redo_stack.get_undo_item_count()>0)
    b.stop=c.steps
  elseif t>155 and b.c.valid then
    assert(s.read(b.c).steps==b.stop and b.c.to_be_deconstructed())
  elseif b.mined and not b.ready and b.bin.get_item_count(gear)==5 then
    assert(not remote.call('tg-organism-test','read',b.id))
    assert(not remote.call('tg-organism-test','owner',b.box.unit_number))
    assert(b.bin.get_item_count()==5 and p.undo_redo_stack.get_undo_item_count()>0)
    b.ready=true;log('TG_UNDO_READY')
  elseif b.undo and t==b.undo+90 then
    assert(not b.c.valid and not b.rebuilt and p.surface.count_entities_filtered{name=s.core}==0)
    assert(p.surface.count_entities_filtered{ghost_name=s.core}==1)
    assert(b.bin.get_item_count()==5 and p.get_item_count(s.core)==0)
    b.paid=true;s.stock(b.bin,s.core,1)
  elseif b.at and t==b.at+150 then
    assert(b.bin.get_item_count()==5 and b.bin.get_item_count(gear)==5)
    assert(s.read(b.rebuilt).members[b.box.unit_number] and s.read(b.rebuilt).transfer==5000)
    assert(b.box.get_item_count('copper-plate')==27 and b.tank.get_fluid_count('water')==613)
    game.take_screenshot{player=p,path='rebuilt.png',show_gui=false,force_render=true}
    b.done=true;log('TG_DELIVERED undo paid exactly one core, five gears, fresh growth, original cargo')
  end
end)
