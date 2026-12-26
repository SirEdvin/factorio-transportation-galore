-- Interrupt an already funded long stroke with an incompatible middle pedestal.
local profile = require('profile')
local cold
script.on_init(function()
  profile()
  remote.call('freeplay','set_skip_intro',true)
  remote.call('freeplay','set_disable_crashsite',true)
  local s = game.surfaces[1]
  s.request_to_generate_chunks({12,4},1)
  s.force_generate_chunk_requests()
  local tiles={}
  for x=0,28 do for y=0,25 do tiles[#tiles+1]={name='concrete',position={x,y}} end end
  s.set_tiles(tiles,true,true,true)
  log('TG_SCENE_READY')
end)
script.on_load(function() cold=storage.saved end)
local function links(expected)
  local result={}
  for _,o in pairs(rendering.get_all_objects('transportation-galore')) do
    if o.type=='line' then
      assert(o.only_in_alt_mode)
      local a,b=o.from.position,o.to.position
      if a.y==4 then
        assert(b.y==4)
        result[#result+1]=a.x..'-'..b.x
      end
    end
  end
  table.sort(result)
  assert(table.concat(result,',')==expected,serpent.line(result)..' expected '..expected)
end
script.on_event(defines.events.on_tick,function(event)
  local t,s=event.tick,game.surfaces[1]
  if t<2 then return end
  local function make(name,x,y,d)
    return assert(s.create_entity{name=name,position={x,y},force='player',direction=d or 0,raise_built=true})
  end
  local function fast_arm()
    storage.arm=assert(s.create_entity{name='tg-brigade-arm',position={10,24},direction=4,
      force='fast',raise_built=true})
    storage.drive=s.find_entity('tg-brigade-drive',{10,24})
  end
  if t==2 then
    profile()
    local fast=game.create_force('fast')
    fast.technologies['tg-mechanical-bucket-brigade'].researched=true
    fast.technologies['tg-brigade-speed'].researched=true
    local station=assert(s.create_entity{name='tg-brigade-station',position={4,24},direction=4,
      force=fast,raise_built=true})
    assert(station.insert{name='copper-plate',count=30}==30)
    storage.sender=s.find_entity('tg-brigade-drive',{4,24})
    storage.sender.energy=20000
    fast_arm()
    make('electric-energy-interface',6,9)
    make('substation',9,9)
    make('substation',20,9)
    local ghost=assert(s.create_entity{name='entity-ghost',inner_name='tg-brigade-station',position={22,4},direction=4,force='player',tags={tg_brigade_mode='unload'}})
    local _,sink=ghost.revive{raise_revive=true}
    storage.sink=assert(sink)
    make('tg-brigade-arm',16,4,4)
    storage.source=make('tg-brigade-station',4,4,4)
    assert(storage.source.insert{name='iron-plate',count=60}==60)
    links('17-21,5-15')
  elseif t==90 then
    assert(not storage.drive.electric_network_id)
    assert(storage.sender.energy==20000 and storage.drive.energy==0,storage.sender.energy.."/"..storage.drive.energy)
    assert(s.find_entity('tg-brigade-bucket',{4,24}).get_item_count()==30)
    storage.drive.energy=10000
    local active=0
    for _,o in pairs(rendering.get_all_objects('transportation-galore')) do
      if o.type=='sprite' and o.sprite=='tg-brigade-reach-ladle0' then
        local p=o.target.position
        if p.x>6 and p.x<14 and p.y<4 then active=active+1 end
      end
    end
    assert(active==2,'expected a paid long stroke')
    storage.mid=make('tg-brigade-arm',10,4,12)
    links('17-21')
  elseif t==106 then
    assert(storage.sender.energy==10000 and storage.drive.energy==0)
    assert(storage.arm.destroy{raise_destroy=true})
    fast_arm()
    storage.drive.energy=10000
  elseif t==131 then
    assert(storage.sender.energy==0 and storage.drive.energy==0)
    assert(s.find_entity('tg-brigade-bucket',{10,24}).get_item_count('copper-plate')==30)
  elseif t==150 then
    storage.saved=true
    game.server_save('tg')
    log('TG_SAVED interrupted sender=30')
  elseif cold and t==161 then
    profile()
    links('17-21')
    assert(storage.mid.destroy{raise_destroy=true})
    links('17-21,5-15')
    log('TG_REJOIN 12+6')
  elseif t==300 then
    assert(storage.sink.get_item_count()==30)
    make('tg-brigade-arm',10,4,4)
    links('11-15,17-21,5-9')
  elseif t==341 then
    assert(s.find_entity('tg-brigade-bucket',{10,4}).get_item_count()==30)
    log('TG_NEAR sender=0 middle=30')
  end
  local total=storage.sink.get_item_count()+storage.source.get_item_count()
  local copper=0
  for _,b in pairs(s.find_entities_filtered{name='tg-brigade-bucket'}) do
    total=total+b.get_item_count('iron-plate')
    copper=copper+b.get_item_count('copper-plate')
  end
  if t>=21 then assert(copper==30) end
  assert(total==60,'conservation at '..t)
  if t>90 and t<=161 then
    assert(storage.sink.get_item_count()==0 and storage.source.get_item_count()==30)
    assert(s.find_entity('tg-brigade-bucket',{4,4}).get_item_count()==30)
  end
  if t==600 then
    assert(not game.forces.player.technologies['tg-brigade-speed'].researched)
    assert(s.find_entity('tg-brigade-bucket',{10,24}).get_item_count('copper-plate')==30)
    assert(cold and storage.sink.get_item_count('iron-plate')==60)
    log('TG_DELIVERED iron=60 in_transit=0')
    script.finish_test(true)
  end
end)
