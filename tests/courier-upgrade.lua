local scene=require('courier-scene')
local put=scene.put
local require_check=require('profile')
scene.prepare(42,20)
local function station(y,j,tag)
  local w=put('electric',0,y,4,'player',tag)
  local d=w.surface.find_entity('tg-beetle-drive',w.position)
  assert(d.electric_buffer_size==640000 and not d.electric_network_id)
  d.energy=j
  return d,w
end
script.on_event(defines.events.on_tick,function(event)
  local t,s=event.tick,game.surfaces[1]
  if t<2 then return end
  if t==2 then
    assert(script.active_mods['transportation-galore']=='0.1.1')
    storage.away=station(2,320000)
    storage.walk=put('beetle',0,2,4,'player')
    storage.partial=station(5,234567)
    storage.burner=put('burner',0,8,4,'player')
    assert(storage.burner.insert{name='coal',count=1}==1)
    storage.visit=station(11,640000)
    storage.deploy,storage.w=station(14,640000,{mode='deploy'})
    storage.next=put('electric',2,11,4,'player')
    storage.parked=put('beetle',8,17,4,'player')
  elseif t==140 then
    storage.b=put('beetle',0,11,4,'player')
    assert(storage.w.insert{name='tg-beetle',count=2}==2)
  elseif t==200 then
    assert(storage.walk.position.x>3.5 and storage.away.energy==0)
    assert(storage.visit.energy>320000 and storage.visit.energy<640000)
    assert(storage.w.get_item_count()==2 and storage.deploy.energy==640000)
    storage.bank=storage.visit.energy;storage.x=storage.walk.position.x
    storage.heat=tonumber(storage.burner.custom_status.label[2])
    local captions,exits=0,0
    for _,o in pairs(rendering.get_all_objects('transportation-galore')) do
      if o.type=='sprite' and o.sprite=='tg-beetle-stop' then exits=exits+1 end
      if o.type=='text' and o.target.entity==storage.parked and o.text[1]=='tg-beetle.parked' then captions=captions+1 end
    end
    assert(captions==1 and exits>0,'missing legacy caption or arrow')
    log('TG_LEGACY_CAPTION '..captions..' exits='..exits)
    game.server_save('tg');log('TG_SAVED')
  end
  if not script.test_arg then return end
  if t==201 then
    require_check()
    scene.no_captions()
    assert(storage.walk.position.x>storage.x and storage.walk.position.x<storage.x+.06)
    assert(storage.partial.electric_buffer_size==3200000 and storage.partial.energy==234567)
    assert(math.abs(storage.bank-storage.visit.energy-2667)<2)
    assert(storage.heat<=tonumber(storage.burner.custom_status.label[2]))
    storage.nextdrive=s.find_entity('tg-beetle-drive',storage.next.position)
    storage.nextdrive.energy=1600000
  elseif t==260 then
    assert(storage.b.position.x==.5 and storage.visit.energy==320000)
    assert(tonumber(storage.b.custom_status.label[3])==64)
  elseif t==300 then
    assert(storage.b.position.x==2.5 and storage.w.get_item_count()==1 and storage.deploy.energy==320000)
    assert(tonumber(storage.b.custom_status.label[3])==62)
  elseif t==420 then
    scene.no_captions()
    assert(storage.nextdrive.energy==310000 and tonumber(storage.b.custom_status.label[3])==320)
    assert(storage.deploy.energy==320000 and storage.w.get_item_count()==1)
    assert(storage.partial.energy==234567 and tonumber(storage.walk.custom_status.label[3])==50)
    assert(storage.burner.get_item_count()==0 and tonumber(storage.burner.custom_status.label[2])>storage.heat)
    log('TG_DELIVERED old quotes, actual stored J, new top-up');script.finish_test(true)
  end
end)
