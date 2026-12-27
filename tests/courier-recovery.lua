local scene=require('courier-scene')
local put=scene.put
scene.prepare(40,24)
local enabled=settings.startup['tg-enable-clockwork-couriers'].value
local phase
script.on_load(function() phase=storage.stage end)
local function save(stage)
  storage.stage=stage;game.server_save('tg');log('TG_SAVED '..stage)
end
local function lane(y)
  local w=put('electric',0,y,4,'player')
  local bank=w.surface.find_entity('tg-beetle-drive',w.position)
  bank.energy=1600000
  local src=put('loader',1,y,4,'player')
  assert(src.insert{name='iron-plate',count=12}==12)
  assert(w.surface.create_entity{name='assembling-machine-1',position={3.5,y+.5},force='player'})
  local e=put('beetle',0,y,4,'player')
  return {e=e,box=e.surface.find_entity('tg-beetle-basket',e.position),dst=put('unloader',5,y,4,'player')}
end
-- Observe the settled position after the mod's movement callback.
script.on_nth_tick(1,function(event)
  local t=event.tick
  if storage.stage~=phase or t<2 then return end
  if not phase then
    if t==2 then game.speed=3;storage.a=lane(4);storage.b=lane(10);scene.witness(game.surfaces[1],storage) end
    if t==220 then
      local a=storage.a
      assert(a.e.position.x>2 and a.e.position.x<5 and tonumber(a.e.custom_status.label[3])==311)
      storage.x=a.e.position.x;save('flight')
    end
    return
  end
  local a,b=storage.a,storage.b
  if phase=='flight' then
    assert(not enabled and a.e.position.x==storage.x and a.box.position.x==storage.x,serpent.line{enabled,storage.x,a.e.position,a.box.position})
    assert(a.box.get_item_count()==12 and a.dst.get_item_count()==0)
    if t==221 then
      assert(storage.input.insert{name='copper-plate',count=30}==30);storage.drive.energy=20000
    end
    if t==240 then assert(b.e.destroy{raise_destroy=true} and not b.box.valid) end
    if t==460 then
      assert(storage.output.get_item_count('copper-plate')==30 and storage.drive.energy==0 and storage.bucket.get_item_count()==0)
      storage.last=t;save('frozen')
    end
    return
  end
  assert(enabled==(script.test_arg=='resumed') and not b.e.valid and b.dst.get_item_count()==0)
  if t==storage.last+100 then
    scene.no_captions()
    if enabled then
      assert(a.dst.get_item_count('iron-plate')==12 and a.box.get_item_count()==0)
      assert(tonumber(a.e.custom_status.label[3])==311 and a.e.position.x>5.5 and a.e.position.x<6.5,serpent.line{a.e.position,a.e.custom_status})
    else
      assert(a.e.position.x==storage.x and a.box.get_item_count('iron-plate')==12 and a.dst.get_item_count()==0)
    end
    local spilled=0
    for _,v in pairs(game.surfaces[1].find_entities_filtered{type='item-entity'}) do
      if v.stack.name=='iron-plate' then spilled=spilled+v.stack.count end
    end
    assert(spilled==12,spilled)
    log('TG_DELIVERED '..script.test_arg..' paid flight and salvage');script.finish_test(true)
  end
end)
