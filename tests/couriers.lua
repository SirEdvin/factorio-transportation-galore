-- The same short trip in both editions. The graphical replay omits only the restart.
local check=require('profile')
local cold
script.on_init(function()
  check()
  remote.call('freeplay','set_skip_intro',true)
  remote.call('freeplay','set_disable_crashsite',true)
  local s=game.surfaces[1]
  s.always_day=true
  s.request_to_generate_chunks({0,0},2)
  s.force_generate_chunk_requests()
  local tiles={}
  for x=-9,8 do for y=-6,6 do tiles[#tiles+1]={name='stone-path',position={x,y}} end end
  s.set_tiles(tiles,true,true,true)
  for _,e in pairs(s.find_entities_filtered{area={{-9,-6},{9,7}},type={'tree','resource','simple-entity'}}) do e.destroy() end
  log('TG_SCENE_READY '..serpent.line(script.active_mods))
end)
script.on_load(function() cold=storage.saved end)
local iron,copper='iron-plate','copper-plate'
local function put(name,x,y,d)
  return assert(game.surfaces[1].create_entity{name=name,force='player',position={x+.5,y+.5},
    direction=d,orientation=d/16,raise_built=true,create_build_effect_smoke=false},name)
end
local function setup()
  check()
  assert(settings.startup['tg-enable-clockwork-couriers'].value)
  local f=game.forces.player
  local root=f.technologies['tg-clockwork-couriers']
  local function starters(expected)
    for _,suffix in ipairs{'','-arrow','-junction','-loader','-unloader','-burner'} do
      assert(f.recipes['tg-beetle'..suffix].enabled==expected,suffix)
    end
    assert(not f.recipes['tg-beetle-electric'].enabled)
  end
  assert(root.enabled and not root.researched)
  starters(false)
  root.researched=true
  starters(true)
  for _,kind in ipairs{'basket','winding','range'} do
    local first=f.technologies['tg-beetle-'..kind..'-1']
    assert(not first.researched and first.prerequisites[root.name] and first.prerequisites['automation-science-pack'])
    assert(f.technologies['tg-beetle-'..kind..'-2'].prerequisites[first.name])
  end
  local p=game.connected_players[1]
  if p then assert(p.teleport({0,5})) end
  storage.winder=put('tg-beetle-burner',-5,2,0)
  assert(storage.winder.insert{name='coal',count=1}==1)
  put('tg-beetle-arrow',-5,-1,4)
  storage.src=put('tg-beetle-loader',-2,-1,4)
  put('tg-beetle-junction',0,-1,4)
  storage.belts={}
  for y=-4,4 do storage.belts[y]=put('transport-belt',2,y,8) end
  put('tg-beetle-arrow',4,-1,8)
  -- The receiver's optional output is also our observer for spring and occupancy.
  local ghost=assert(game.surfaces[1].create_entity{name='entity-ghost',inner_name='tg-beetle-unloader',
    force='player',position={4.5,2.5},direction=12,tags={tg_courier={contents=true,occupied=true,cargo=true,spring=true,fleet=true}}})
  local _,dst=ghost.revive{raise_revive=true}
  storage.dst=assert(dst)
  local probe=put('constant-combinator',6,2,0)
  local red=defines.wire_connector_id.circuit_red
  assert(probe.get_wire_connector(red,true).connect_to(dst.get_wire_connector(red,true)))
  storage.probe=probe
  assert(storage.src.insert{name=iron,count=12}==12)
  storage.block=storage.dst.insert{name=copper,count=1000}
  assert(storage.block==800)
  -- A single wall is jumpable. Six leave no landing in range.
  local test=put('tg-beetle-electric',-5,-5,4)
  test.surface.find_entity('tg-beetle-drive',test.position).energy=1600000
  storage.stuck=put('tg-beetle',-5,-5,4)
  for x=-4,1 do put('stone-wall',x,-5,4) end
  log('TG_ENABLED '..serpent.line(script.active_mods))
end
script.on_event(defines.events.on_tick,function(event)
  local t,s=event.tick,game.surfaces[1]
  if t<2 or storage.done then return end
  if not storage.winder then
    if game.is_multiplayer() then game.speed=3 end
    setup()
  end
  -- Precharge at the original 80 kW before timing the same trip.
  t=t-1050
  if t==265 then
    assert(storage.stuck.custom_status.label[2][1]=='tg-beetle.blocked' and storage.stuck.position.x==-4.5)
    storage.stuck.destroy{raise_destroy=true}
    assert(storage.winder.get_item_count('coal')==0)
    local b=put('tg-beetle',-5,2,0)
    assert(b.valid and not b.operable and not b.prototype.allow_passengers)
    storage.b=b
    storage.box=assert(s.find_entity('tg-beetle-basket',b.position))
    assert(not storage.box.operable)
  end
  if not storage.b then return end
  local b,src,dst=storage.b,storage.src,storage.dst
  local a,m,z=src.get_item_count(iron),storage.box.get_item_count(iron),dst.get_item_count(iron)
  local block=dst.get_item_count(copper)
  assert(a+m+z==12 and (a==12 or m==12 or z==12),'lost or duplicated cargo at '..t)
  local x,y=b.position.x,b.position.y
  assert(x==storage.box.position.x and y==storage.box.position.y and b.speed==0)
  if t==385 then assert(x==-4.5 and y==2.5,'winding'); log('TG_WOUND '..t) end
  if t==430 then assert(x==-4.5 and y==-.5,'first arrow '..x..','..y) end
  if t==475 then assert(x==-1.5 and y==-.5 and a==12) end
  if t==495 or t==535 or t==780 then
    local plate
    for _,obj in pairs(rendering.get_all_objects('transportation-galore')) do
      if obj.type=='sprite' and obj.sprite=='item/iron-plate' then
        assert(not plate,'duplicate cargo icon')
        plate=obj
      elseif obj.type=='text' then
        assert(not serpent.line(obj.text):find('tg%-beetle%.'),'obsolete courier caption')
        assert(obj.only_in_alt_mode,'visible overlay')
      elseif obj.type=='sprite' and obj.sprite:match('^tg%-beetle%-') then
        assert(obj.only_in_alt_mode and obj.sprite=='tg-beetle-turn','unexpected route overlay')
      end
    end
    assert(plate and plate.target.entity==(t==495 and src or b),'missing or misplaced plate')
    if t==495 then assert(a==12 and plate.render_layer=='air-entity-info-icon' and plate.target.offset[2]<-.54) end
  end
  if t==535 then assert(x==-1.5 and y==-.5 and m==12); log('TG_LOADED '..t) end
  if t==546 then
    assert(storage.belts[-2].get_transport_line(1).insert_at_back{name='coal',count=1})
  elseif t==572 or t==573 or t==595 or t==670 then
    local count=0
    for y,belt in pairs(storage.belts) do
      count=count+belt.get_transport_line(1).get_item_count('coal')
      assert(belt.get_transport_line(2).get_item_count()==0)
    end
    assert(count==1)
    if t==670 then assert(storage.belts[1].get_transport_line(1).get_item_count('coal')==1) end
  end
  if t==565 then assert(x==.5 and y==-.5 and m==12); log('TG_CROSSING '..t) end
  if t==572 and game.is_multiplayer() then
    assert(math.abs(x-(.5+7/15))<.004 and y==-.5 and m==12)
    storage.saved=true; game.server_save('tg'); log('TG_SAVED '..t..' x='..x..' basket='..m)
  end
  if cold and not storage.resumed then
    check(); assert(t==573 and math.abs(x-(.5+8/15))<.004 and y==-.5 and m==12 and block==800)
    storage.resumed=true; log('TG_COLD '..t..' x='..x..' basket='..m..' '..serpent.line(script.active_mods))
  end
  if t==670 then assert(x==4.5 and y==2.5 and m==12 and block==800); log('TG_FULL '..t) end
  if t==750 then
    local f=game.forces.player
    assert(not s.find_entity('tg-beetle-output',dst.position))
    f.technologies.electronics.researched=true
    assert(f.recipes['tg-beetle-electric'].enabled)
    f.technologies['circuit-network'].researched=true
  end
  if t==780 then
    local function signal(letter)
      return storage.probe.get_signal({type='virtual',name='signal-'..letter},defines.wire_connector_id.circuit_red)
    end
    assert(signal('O')==1 and signal('S')==305 and signal('Q')==1 and signal('T')==1,'full dock readout')
    local red=defines.wire_connector_id.circuit_red
    assert(storage.probe.get_signal({type='item',name=copper},red)==800)
    assert(storage.probe.get_signal({type='item',name=iron},red)==12)
    dst.get_or_create_control_behavior().read_contents=false
    log('TG_WAIT '..t..' spring='..signal('S')..' waiting='..signal('Q'))
    if not cold and not game.is_multiplayer() then game.connected_players[1].opened=dst end
  end
  if t==790 and not cold and not game.is_multiplayer() then
    local player=game.connected_players[1]
    assert(player.gui.relative.tg_beetle)
    game.take_screenshot{player=player,path='panel.png',show_gui=true,force_render=true}
  end
  if t==800 and not cold and not game.is_multiplayer() then game.connected_players[1].opened=nil end
  if t==805 then
    local red=defines.wire_connector_id.circuit_red
    assert(storage.probe.get_signal({type='item',name=copper},red)==0)
    assert(storage.probe.get_signal({type='item',name=iron},red)==12)
    storage.probe.destroy()
  end
  if t==835 then
    assert(not s.find_entity('tg-beetle-output',dst.position))
    assert(x==4.5 and y==2.5 and m==12 and block==800 and z==0)
    assert(dst.remove_item{name=copper,count=100}==100)
    log('TG_OPEN '..t)
  end
  if z>0 and not storage.received then
    assert(t>=895 and t<=914 and x==4.5 and y==2.5 and block==700 and z==12)
    storage.received=true; log('TG_RECEIPT '..t..' destination='..z)
  end
  if not game.is_multiplayer() and not cold and t%5==0 then
    game.take_screenshot{surface=s,position={0,1},resolution={960,544},zoom=2.05,
      path=string.format('%03d.png',t),show_gui=false,force_render=true,hide_clouds=true}
    log(string.format('TG_FRAME %d %d %d %d %d',t,a,m,z,block))
  end
  if t==1100 then
    assert(storage.received and a==0 and m==0 and z==12 and block==700)
    assert(x==-4.5 and y==2.5,'return to the winder')
    assert(not storage.saved or storage.resumed)
    storage.done=true
    log('TG_DELIVERED iron=0+0+12 copper=700+100')
    if cold then script.finish_test(true) else game.print('Delivery complete. Close Factorio.') end
  end
end)
