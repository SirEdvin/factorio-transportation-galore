local profile = require('profile')
local cold
script.on_init(function()
  profile()
  remote.call('freeplay','set_skip_intro',true)
  remote.call('freeplay','set_disable_crashsite',true)
  local s = game.surfaces[1]
  s.always_day = true
  s.request_to_generate_chunks({9,6},1)
  s.force_generate_chunk_requests()
  local tiles = {}
  for x=-4,22 do for y=-6,15 do tiles[#tiles+1]={name='concrete',position={x,y}} end end
  s.set_tiles(tiles,true,true,true)
  log('TG_SCENE_READY')
end)
script.on_load(function() cold=storage.saved end)
local function make(name,x,y,d)
  return assert(game.surfaces[1].create_entity{name=name,position={x,y},force='player',direction=d or 0,raise_built=true})
end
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
    local state=expected==1 and 'conflict' or phase=='resumed' and 'blocked' or 'arm'
    assert(storage.arm.custom_status.label[1]=='tg-brigade.'..state,serpent.line(storage.arm.custom_status))
  end
  if #game.players==1 then
    local player=game.players[1]
    local kind=defines.alert_type.custom
    for _,types in pairs(player.get_alerts{type=kind}) do
      for _,a in pairs(types[kind] or {}) do
        if a.icon.name=='tg-brigade-arm' then
          assert(a.target==storage.arm and a.message[1]=='tg-brigade.conflict')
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
  log('FAULT '..phase..' tick='..game.tick..' alt_off_text=0 conflicts='..labels..' players='..#game.players..' alerts='..count)
end
script.on_event(defines.events.on_tick,function(event)
  local t=event.tick
  if t==2 then
    profile()
    make('electric-energy-interface',3,10)
    make('substation',6,8)
    storage.source=make('tg-brigade-station',4,4,4)
    storage.arm=make('tg-brigade-arm',10,4,4)
    storage.bucket=game.surfaces[1].find_entity('tg-brigade-bucket',{10,4})
    storage.extra=make('tg-brigade-station',10,10)
    for _,station in ipairs{storage.source,storage.extra} do assert(station.insert{name='iron-plate',count=30}==30) end
  elseif t==190 then
    assert(storage.bucket.get_item_count()==0)
    for _,pos in ipairs{{4,4},{10,10}} do assert(game.surfaces[1].find_entity('tg-brigade-bucket',pos).get_item_count()==30) end
    if script.active_mods['transportation-galore']=='0.1.1' then
      local old=0
      for _,o in pairs(rendering.get_all_objects('transportation-galore')) do
        if o.type=='text' and o.text[1]=='tg-brigade.conflict' then old=old+1 end
      end
      assert(old==1);log('TG_LEGACY_CAPTION '..old)
    end
    storage.saved=true
    game.server_save('tg')
    log('TG_SAVED conflict both=30')
  elseif cold and t==200 then
    profile()
    assert(storage.bucket.get_item_count()==0)
    if #game.players==0 then inspect('cold',1) end
  elseif cold and t==491 then
    assert(storage.bucket.get_item_count()==0)
    inspect('conflict',1)
    game.forces.player.technologies['tg-mechanical-bucket-brigade'].researched=true
    game.forces.player.technologies['tg-brigade-speed'].researched=true
  elseif cold and t==501 then
    assert(storage.extra.destroy{raise_destroy=true})
    inspect('repair',0)
  elseif cold and t==529 then
    assert(storage.bucket.get_item_count()==0)
  elseif cold and t==531 then
    assert(storage.bucket.get_item_count('iron-plate')==30)
  elseif cold and t==601 then
    assert(storage.bucket.get_item_count('iron-plate')==30)
    inspect('resumed',0)
    storage.extra=make('tg-brigade-station',10,10)
    inspect('recurrence',1)
    assert(storage.arm.destroy{raise_destroy=true})
    inspect('removed',0)
  elseif cold and t==750 then
    inspect('settled',0)
    log('TG_DELIVERED repaired=30 removed=clear')
    script.finish_test(true)
  end
end)
