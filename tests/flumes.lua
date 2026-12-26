-- The README loop. The graphical client records it without the server restart.
local check=require('profile')
local cold
local ore,crate,copper='iron-ore','tg-flume-crate','copper-plate'
script.on_init(function()
  check()
  remote.call('freeplay','set_skip_intro',true)
  remote.call('freeplay','set_disable_crashsite',true)
  local s=game.surfaces[1]
  s.always_day=true
  s.request_to_generate_chunks({0,0},2); s.force_generate_chunk_requests()
  local tiles={}
  for x=-11,11 do for y=-6,6 do tiles[#tiles+1]={name='stone-path',position={x,y}} end end
  s.set_tiles(tiles,true,true,true)
  for _,e in pairs(s.find_entities_filtered{area={{-11,-6},{12,7}},type={'tree','resource','simple-entity'}}) do e.destroy() end
  log('TG_SCENE_READY '..serpent.line(script.active_mods))
end)
script.on_load(function() cold=storage.saved end)
local function setup(s)
  check()
  assert(settings.startup['tg-enable-hydraulic-flumes'].value)
  local f=game.forces.player
  assert(not f.recipes[crate].enabled)
  f.technologies['tg-hydraulic-flumes'].researched=true
  local p=game.connected_players[1]
  if p then assert(p.teleport({7,5})) end
  local function at(name,x,y,d)
    local e=assert(s.create_entity{name=name,force=f,position={x,y},direction=d or 0,
      raise_built=true,create_build_effect_smoke=false})
    if d then assert(e.direction==d,name..' facing '..e.direction) end
    return e
  end
  local function tile(x,y,d,role)
    local name='tg-flume-'..(role or 'channel')
    assert(f.recipes[name].enabled)
    local e=at(name,x-4.5,y-1.5,d)
    if role then storage[role]=e end
  end
  at('electric-energy-interface',-9,1)
  at('substation',-7,1)
  tile(0,0,4); tile(1,0,4,'pump'); tile(2,0,4); tile(3,0,4,'loader')
  tile(4,0,4); tile(5,0,4,'sluice'); tile(6,0,4); tile(7,0,4)
  tile(8,0,4,'collector'); tile(9,0,4); tile(10,0,8)
  for y=1,3 do tile(10,y,8); tile(5,y,8); tile(0,y,0) end
  for x=10,1,-1 do tile(x,4,12) end
  tile(0,4,0)
  local pipe=at('pipe',-3.5,-2.5)
  assert(pipe.get_fluid_segment_id(1)==storage.pump.get_fluid_segment_id(1))
  assert(pipe.add_fluid_segment_fluid(1,{name='water',amount=124})==124)
  storage.pipe=pipe
  storage.motor=assert(s.find_entity('tg-flume-motor',storage.pump.position))
  assert(storage.loader.insert{name=ore,count=30}==30)
  assert(storage.collector.insert{name=copper,count=800}==800)
  log('TG_PRIME 31 seats, 124 water '..serpent.line(script.active_mods))
end
script.on_event(defines.events.on_tick,function(event)
  local t,s=event.tick,game.surfaces[1]
  if t<2 or storage.done then return end
  if not storage.pump then setup(s) end
  local src,dst=storage.loader,storage.collector
  if t==130 then
    assert(not storage.pipe.get_fluid_segment_fluid(1) and src.get_item_count(ore)==30)
    storage.pipe.destroy()
    assert(src.insert{name=crate,count=1}==1)
    log('TG_PRIMED detached; motor='..storage.motor.energy)
  end
  local boats=s.find_entities_filtered{name='tg-flume-float'}
  local b,second
  for _,boat in pairs(boats) do
    if boat.get_item_count(crate)==1 then b=boat else second=boat end
  end
  if storage.received then
    local steel,plate='tg-flume-steel-crate','iron-plate'
    assert(src.get_item_count(steel)+(second and second.get_item_count(steel) or 0)==1)
    assert(src.get_item_count(plate)+(second and second.get_item_count(plate) or 0)+dst.get_item_count(plate)==96)
    if second then storage.second=second end
  end
  local a,m,z=src.get_item_count(ore),b and b.get_item_count(ore) or 0,dst.get_item_count(ore)
  local block=dst.get_item_count(copper)
  assert(#boats<=(storage.received and 2 or 1) and a+m+z==30 and (a==30 or m==30 or z==30),'cargo '..t..' '..a..'+'..m..'+'..z)
  assert(src.get_item_count(crate)+(b and b.get_item_count(crate) or 0)==(t>=130 and 1 or 0))
  if cold and not storage.resumed then
    check(); assert(t==storage.saved+1 and m==30 and block==800 and b==storage.boat)
    assert(b.position.x==storage.saved_x)
    storage.resumed=true; log('TG_COLD '..t..' x='..b.position.x..' ore='..m..' '..serpent.line(script.active_mods))
  end
  if b then
    local x,y=b.position.x,b.position.y
    if not storage.boat then
      assert(m==30 and x==-1.5 and not b.operable and not b.prototype.selectable_in_game)
      storage.boat=b; log('TG_LOADED '..t..' ore='..m)
    end
    assert(storage.boat==b)
    if m==30 and x>.6 and x<1.5 then
      assert(y==-1.5)
      if not storage.straight then storage.straight=t; log('TG_STRAIGHT '..t) end
      if game.is_multiplayer() and not storage.saved then
        storage.saved,storage.saved_x=t,x; game.server_save('tg'); log('TG_SAVED '..t..' x='..x)
      end
    end
    if m==30 and x==3.5 and not storage.full then
      assert(storage.straight and block==800 and z==0)
      storage.full=t; log('TG_FULL '..t..' copper='..block)
    end
    if storage.full and t==storage.full+150 then
      assert(m==30 and z==0 and x==3.5 and block==800)
      log('TG_WAIT '..t..' held='..m..' copper='..block)
      assert(dst.remove_item{name=copper,count=100}==100)
    end
    if z==30 and not storage.received then
      assert(storage.full and t>storage.full+150 and block==700 and x==3.5)
      storage.received=t; log('TG_RECEIPT '..t..' ore='..z)
      assert(src.insert{name='tg-flume-steel-crate',count=1}==1 and src.insert{name='iron-plate',count=96}==96)
    end
    if storage.received and x==-4.375 and y==-1.375 then
      assert(m==0 and b.get_item_count(crate)==1)
      storage.returned=t
    end
    if storage.returned and not storage.passed and y==-1.5 and x==-3.5 then
      assert(t>storage.returned and m==0)
      storage.passed=t; log('TG_PUMP '..t)
    end
    if storage.passed and t>storage.passed and x==-1.5 and y==-1.5 then
      assert(storage.second and storage.second==second)
      assert(a==0 and m==0 and z==30 and block==700 and (not storage.saved or storage.resumed))
      storage.done=true; log('TG_DELIVERED '..t..' ore=0+0+30 copper=700+100 wooden empty at loader, steel circulating')
      if cold then script.finish_test(true) else game.print('Delivery complete. Close Factorio.') end
    end
  end
  if not game.is_multiplayer() and not cold and t%5==0 then
    game.take_screenshot{surface=s,position={.5,.1},resolution={960,512},zoom=2.1,
      path=string.format('%04d.png',t),show_gui=false,force_render=true,hide_clouds=true}
    log(string.format('TG_FRAME %d %d %d %d %d',t,a,m,z,block))
  end
  assert(t<1150,'trip stalled: '..serpent.line(b and b.position)..' motor='..storage.motor.energy..' '..serpent.line(src.custom_status))
end)
