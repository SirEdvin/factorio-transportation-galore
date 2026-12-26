-- The README loop. The graphical client records it without the server restart.
local check=require('profile')
local place=require('flume-scene')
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
  local function tile(x,y,d,role,settings)
    return place(s,f,x-5,y-2,d,role,settings)
  end
  at('electric-energy-interface',-9,1)
  at('substation',-7,1)
  tile(0,0,4);storage.pump,storage.reserve=tile(1,0,4,'pump',{target=1});tile(2,0,4)
  tile(3,0,4,'channel',{service='pickup',side=3,filter={name=ore}})
  tile(4,0,4);tile(5,0,4,'sluice');tile(6,0,4);tile(7,0,4)
  tile(8,0,4,'channel',{service='delivery',side=3});tile(9,0,4);tile(10,0,8)
  for y=1,3 do tile(10,y,8);tile(5,y,8);tile(0,y,0) end
  for x=10,1,-1 do tile(x,4,12) end
  tile(0,4,0)
  storage.src=at('steel-chest',-1.5,-2.5)
  storage.dst=at('wooden-chest',3.5,-2.5)
  local pipe=at('pipe',-3.5,-2.5)
  assert(pipe.get_fluid_segment_id(1)==storage.pump.get_fluid_segment_id(1))
  assert(pipe.add_fluid_segment_fluid(1,{name='water',amount=124})==124)
  storage.pipe=pipe
  storage.motor=assert(s.find_entity('tg-flume-motor',storage.pump.position))
  assert(storage.src.insert{name=copper,count=5}==5 and storage.src.insert{name=ore,count=78}==78)
  assert(storage.dst.insert{name=copper,count=1600}==1600)
  log('TG_PRIME 31 seats, 124 water')
end
script.on_event(defines.events.on_tick,function(event)
  local t,s=event.tick,game.surfaces[1]
  if t<2 or storage.done then return end
  if not storage.pump then setup(s) end
  local src,dst=storage.src,storage.dst
  if t==150 then
    assert(not storage.pipe.get_fluid_segment_fluid(1) and src.get_item_count(ore)==78)
    storage.pipe.destroy()
    assert(storage.reserve.insert{name=crate,count=1}==1)
  elseif t==200 then
    assert(storage.pump.custom_status.label[1]=='tg-flume.starved' and storage.reserve.get_item_count(crate)==1)
    local right=assert(s.create_entity{name='pipe',position={-3.5,-.5},force='player'})
    storage.right=right
    assert(right.get_fluid_segment_id(1)==s.find_entity('tg-flume-inlet',storage.pump.position).get_fluid_segment_id(1))
    assert(right.add_fluid_segment_fluid(1,{name='water',amount=.125})==.125)
  elseif t==229 or t==259 or t==289 then
    assert(storage.pump.custom_status.label[1]=='tg-flume.starved' and storage.reserve.get_item_count(crate)==1)
    assert(not storage.right.get_fluid_segment_fluid(1))
    if game.is_multiplayer() then game.server_save('partial'..t) end
    local amount=t==289 and 50 or .125
    assert(storage.right.add_fluid_segment_fluid(1,{name='water',amount=amount})==amount)
  end
  local boats=s.find_entities_filtered{name='tg-flume-float'}
  local b=boats[1]
  local a,m,z=src.get_item_count(ore),b and b.get_item_count(ore) or 0,dst.get_item_count(ore)
  assert(#boats<=1 and a+m+z==78 and src.get_item_count(copper)==5)
  assert(storage.reserve.get_item_count(crate)+#boats==(t>=150 and 1 or 0))
  if cold and not storage.resumed then
    check();assert(t==storage.saved+1 and m==48 and b==storage.boat and b.position.x==storage.saved_x)
    storage.resumed=true;log('TG_COLD '..t)
  end
  if b then
    local x,y=b.position.x,b.position.y
    if not storage.boat then
      assert(m==0 and x==-3.5 and not b.operable and not b.prototype.selectable_in_game)
      assert(t>289 and t<=314 and math.abs(storage.right.get_fluid_segment_fluid(1).amount-49.975)<.00001)
      storage.launch=t
      storage.boat=b
    end
    local debits=1+math.floor((t-storage.launch)/24)
    assert(math.abs(50.375-storage.right.get_fluid_segment_fluid(1).amount-debits*.4)<.00001)
    assert(b==storage.boat and b.get_item_count(crate)==1)
    if m==48 and y==-1.5 and x>.6 and x<1.5 and game.is_multiplayer() and not storage.saved then
      storage.saved,storage.saved_x=t,x;game.server_save('tg');log('TG_SAVED '..t)
    end
    if m==48 and x>4 and not storage.refused then
      assert(z==0 and a==30 and dst.get_item_count(copper)==1600)
      storage.refused=true;assert(dst.remove_item{name=copper,count=200}==200)
    end
    if m==48 and x==-4.375 then storage.returned=true end
    if z==48 and not storage.received then
      assert(storage.returned and storage.refused and x==3.5 and m==0 and a==30)
      storage.received=t
    end
    if m==30 then assert(storage.received and a==0);storage.reused=true end
    if z==78 then
      assert(storage.reused and (not storage.saved or storage.resumed) and m==0 and dst.get_item_count(copper)==1400)
      storage.done=true;log('TG_DELIVERED one crate, refused then 48+30')
      if cold or script.test_arg then script.finish_test(true) else game.print('Delivery complete. Close Factorio.') end
    end
  end
  if not game.is_multiplayer() and not script.test_arg and t%5==0 then
    game.take_screenshot{surface=s,position={.5,.1},resolution={960,512},zoom=2.1,
      path=string.format('%04d.png',t),show_gui=false,force_render=true,hide_clouds=true}
  end
  assert(t<2700,'repeat stalled '..t..' '..a..'+'..m..'+'..z)
end)
