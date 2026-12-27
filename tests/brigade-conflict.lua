local scene=require('brigade-scene')
local profile=require('profile')
local cold
local iron,copper='iron-plate','copper-plate'
local make,linked=scene.make,scene.linked
script.on_load(function() cold=storage.saved end)
local function inspect(phase, expected)
  local labels, count = 0, 0
  for _,o in pairs(rendering.get_all_objects('transportation-galore')) do
    if o.type=='text' then
      assert(o.only_in_alt_mode, phase..' floating text')
      assert(not string.find(serpent.line(o.text),'tg%-brigade%.'),phase..' obsolete caption')
    elseif o.type=='sprite' and o.sprite=='utility/warning_icon' then
      assert(o.only_in_alt_mode and o.target.entity==storage.arm,phase..' misplaced warning')
      labels=labels+1
    end
  end
  assert(labels==expected, phase..' labels='..labels)
  if storage.arm.valid then
    local state=expected==1 and 'obstruction' or 'crane'
    if expected==0 then assert(storage.arm.custom_status.label[1]~='tg-brigade.obstruction')
    else assert(storage.arm.custom_status.label[1]=='tg-brigade.'..state,serpent.line(storage.arm.custom_status)) end
  end
  if #game.players==1 then
    local player=game.players[1]
    local kind=defines.alert_type.custom
    for _,types in pairs(player.get_alerts{type=kind}) do
      for _,a in pairs(types[kind] or {}) do
        if a.icon.name=='tg-brigade-crane' then
          assert(a.target==storage.arm and a.message[1]=='tg-brigade.obstructed')
          count=count+1
        end
      end
    end
    assert(count==expected,phase..' native alerts='..count)
    if phase=='conflict' or phase=='repair' then
      for _,alt in ipairs{false,true} do
        game.take_screenshot{player=player,surface=game.surfaces[1],position={9,6},resolution={640,480},zoom=1,
          path=phase..'-'..tostring(alt)..'.png',show_gui=false,show_entity_info=alt,force_render=true,hide_clouds=true}
      end
    end
  end
  log('FAULT '..phase..' tick='..game.tick..' alt_off_text=0 obstructions='..labels..' players='..#game.players..' alerts='..count)
end
local function setup()
  profile()
  local route=scene.crane(6,4,{f=-4.5,r=.5},{f=5.5,r=.5})
  storage.arm,storage.bucket=route.e,route.bucket
  local source=make('steel-chest',1.5,4.5)
  assert(source.insert{name=iron,count=30}==30)
  storage.sink=make('steel-chest',11.5,4.5)
  -- A third aligned arm gets neither a reciprocal link nor a free load.
  storage.alone=linked(0,20,{},{{f=-4.5,r=.5}})
  storage.unlinked=make('steel-chest',-4.5,20.5)
  storage.merge=linked(6,20,{{peer=true,f=0,r=-8},{peer=true,f=0,r=8}},{{f=4.5,r=.5}})
  storage.out=make('steel-chest',10.5,20.5)
  storage.sources={}
  for i,name in ipairs{iron,copper} do
    local y=i==1 and 12 or 28
    linked(6,y,{{f=-4.5,r=.5}},{{peer=true,f=0,r=20-y}})
    local e=make('steel-chest',1.5,y+.5)
    assert(e.insert{name=name,count=90}==90)
    storage.sources[i]=e
  end
  storage.drives=game.surfaces[1].find_entities_filtered{name='tg-brigade-drive'}
  storage.receipts=0
end
script.on_event(defines.events.on_tick,function(event)
  local t=event.tick
  if t==2 then setup() end
  if not storage.arm then return end
  if t%10==1 then for _,d in pairs(storage.drives) do if d.valid then d.energy=20000 end end end
  assert(storage.alone.bucket.get_item_count()==0 and storage.unlinked.get_item_count()==0)
  local out=storage.out
  if out.get_item_count()>30*storage.receipts then
    storage.receipts=storage.receipts+1
    assert(out.get_item_count(iron)==30*math.ceil(storage.receipts/2)
      and out.get_item_count(copper)==30*math.floor(storage.receipts/2),serpent.line{t,storage.receipts})
  end
  if t==89 then
    assert(storage.bucket.get_item_count(iron)==30)
    storage.pole=make('big-electric-pole',9,4)
  elseif t==190 then
    assert(storage.bucket.get_item_count(iron)==30 and storage.sink.get_item_count()==0)
    storage.saved=true
    game.server_save('tg')
    log('TG_SAVED obstructed with 30')
  elseif cold and t==200 then
    profile()
    if #game.players==0 then inspect('cold',1) end
  elseif cold and t==491 then
    assert(storage.bucket.get_item_count(iron)==30 and storage.sink.get_item_count()==0)
    inspect('conflict',1)
    assert(storage.pole.destroy{raise_destroy=true})
  elseif cold and t==501 then
    inspect('repair',0)
  elseif cold and t==601 then
    assert(storage.sink.get_item_count(iron)==30 and storage.bucket.get_item_count()==0)
    inspect('resumed',0)
    storage.pole=make('big-electric-pole',9,4)
    inspect('recurrence',1)
    assert(storage.arm.destroy{raise_destroy=true})
    inspect('removed',0)
  elseif cold and t==790 then
    inspect('settled',0)
    assert(storage.receipts==6 and storage.sink.get_item_count(iron)==30)
    for _,src in ipairs(storage.sources) do assert(src.get_item_count()==0) end
    log('TG_DELIVERED repaired=30 removed=clear alternating=6')
    script.finish_test(true)
  end
end)
