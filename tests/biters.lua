-- A refused shipment returns once. Reopening the receiver renews demand.
local check=require('profile')
local cold
local ammo,feed='firearm-magazine','tg-biter-feed'
script.on_init(function()
  check()
  remote.call('freeplay','set_skip_intro',true)
  remote.call('freeplay','set_disable_crashsite',true)
  local s=game.surfaces[1]
  s.always_day=true
  s.request_to_generate_chunks({0,0},2); s.force_generate_chunk_requests()
  local tiles={}
  for x=-10,10 do for y=-6,6 do tiles[#tiles+1]={name='stone-path',position={x,y}} end end
  s.set_tiles(tiles,true,true,true)
  for _,e in pairs(s.find_entities_filtered{area={{-10,-6},{11,7}},type={'tree','resource','simple-entity'}}) do e.destroy() end
  log('TG_SCENE_READY '..serpent.line(script.active_mods))
end)
script.on_load(function() cold=storage.saved end)
local function setup(s)
  check()
  assert(settings.startup['tg-enable-cargo-biters'].value)
  local f=game.forces.player
  assert(not f.recipes[feed].enabled)
  f.technologies['tg-cargo-biters'].researched=true
  assert(f.recipes[feed].enabled and f.recipes['tg-biter-saddle'].enabled)
  assert((f.recipes['tg-biter-culture']~=nil)==(script.active_mods['space-age']~=nil))
  local p=game.connected_players[1]
  if p then assert(p.teleport({4,5})) end
  local ghosts={}
  local function stop(role,x,y,index,links,cfg)
    local name='tg-biter-'..role
    assert(f.recipes[name].enabled)
    ghosts[role]=assert(s.create_entity{name='entity-ghost',inner_name=name,force='player',position={x,y},
      tags={tg_colony={index=index,links=links,cfg=cfg}},raise_built=true,create_build_effect_smoke=false})
  end
  stop('nest',-5.5,-1.5,1,{2},{target=1})
  stop('trough',-2,-1,2,{1,3})
  stop('loader',1,-1,3,{2,4})
  stop('vent',4.5,-.5,4,{3,5})
  stop('unloader',7,-1,5,{4},{item={name=ammo,quality='normal'},target=4})
  for _,role in ipairs{'unloader','trough','vent','nest','loader'} do
    local _,entity=ghosts[role].revive{raise_revive=true}
    storage[role]=assert(entity)
  end
  assert(storage.nest.insert{name='tg-biter-saddle',count=1}==1)
  assert(storage.nest.insert{name=feed,count=2}==2)
  assert(storage.trough.insert{name=feed,count=12}==12)
  assert(storage.loader.insert{name=ammo,count=4}==4)
  assert(storage.unloader.insert{name='copper-plate',count=800}==800)
  log('TG_ENABLED '..serpent.line(script.active_mods))
end
local function carried()
  local n=0
  for _,bag in pairs(game.get_script_inventories('transportation-galore')['transportation-galore'] or {}) do
    n=n+bag.get_item_count(ammo)
    if n==4 then assert(bag.weight==40000) end
  end
  return n
end
script.on_event(defines.events.on_tick,function(event)
  local t,s=event.tick,game.surfaces[1]
  if t<2 or storage.done then return end
  if not storage.nest then setup(s) end
  local src,dst=storage.loader,storage.unloader
  local a,m,z=src.get_item_count(ammo),carried(),dst.get_item_count(ammo)
  local block=dst.get_item_count('copper-plate')
  assert(a+m+z==4 and (a==4 or m==4 or z==4),'cargo at '..t..' '..a..'+'..m..'+'..z)
  local units=s.find_entities_filtered{name='tg-cargo-biter'}
  assert(#units<=1)
  local u=units[1]
  local pellets=storage.trough.get_item_count(feed)
  if u and not storage.worker then
    assert(storage.nest.get_item_count()==0 and pellets==12 and u.force==game.forces.player)
    storage.worker=u; log('TG_HATCH '..t)
  end
  if storage.returned and not u then storage.rested=true end
  if u and storage.rested and u~=storage.worker then
    assert(storage.repaired and not storage.worker.valid);storage.worker=u
  end
  if u then assert(u==storage.worker) end
  if pellets<12 and not storage.fed then
    assert(u and math.abs(u.position.x+2)<1 and pellets==8 and a==4)
    storage.fed=true; log('TG_FED '..t)
  end
  if cold and not storage.resumed then
    check(); assert(t==storage.saved+1 and m==4 and u and block==800 and pellets==8)
    storage.resumed=true; log('TG_COLD '..t..' load='..m..' x='..u.position.x..' '..serpent.line(script.active_mods))
  end
  if m==4 then
    assert(storage.fed and u)
    if not storage.loaded then
      assert(math.abs(u.position.x-1)<1 and u.speed<.05)
      storage.loaded=t; log('TG_LOADED '..t..' x='..u.position.x..' speed='..u.speed)
    end
    if u.position.x>2 and u.position.x<4 and not storage.saved and game.is_multiplayer() then
      storage.saved=t; game.server_save('tg'); log('TG_SAVED '..t..' x='..u.position.x..' load='..m)
    end
    if math.abs(u.position.x-4.5)<.91 and u.disabled_by_script then storage.via=true end
    if u.position.x>6 and u.disabled_by_script and not storage.full then
      assert(storage.via and z==0 and block==800)
      storage.full=t; log('TG_ARRIVED '..t..' x='..u.position.x)
    end
  end
  if storage.full then
    for _,obj in pairs(rendering.get_all_objects('transportation-galore')) do
      if obj.type=='animation' and obj.animation=='tg-biter-unloader' then
        assert(z==4 and m==0 and obj.target.entity==dst,'grab before acceptance')
        assert(not storage.grip or storage.grip==obj.id,'second grip')
        storage.grip=obj.id
      end
    end
  end
  if storage.full and a==4 and not storage.returned then
    assert(u and math.abs(u.position.x-1)<1 and z==0 and block==800)
    storage.returned=t;log('TG_RETURN '..t)
  end
  if storage.returned and not storage.repaired then
    assert(a==4 and z==0 and block==800)
    if t==storage.returned+280 then
      assert(storage.rested and not u)
      assert(dst.remove_item{name='copper-plate',count=100}==100)
      storage.repaired=t;log('TG_REPAIR '..t)
    end
  end
  if z==4 and not storage.received then
    assert(storage.repaired and t>storage.repaired and block==700 and u and u.position.x>6)
    storage.received=t; log('TG_RECEIPT '..t..' destination='..z)
  end
  if not game.is_multiplayer() and not cold and t%5==0 then
    game.take_screenshot{surface=s,position={.5,-.8},resolution={960,448},zoom=1.81,
      path=string.format('%04d.png',t),show_gui=false,force_render=true,hide_clouds=true}
    log(string.format('TG_FRAME %d %d %d %d %d %d',t,a,m,z,block,pellets))
  end
  if storage.received and not u then
    assert(not storage.worker.valid and a==0 and m==0 and z==4 and block==700 and pellets==8)
    assert(storage.grip,'missing unloading stroke')
    assert(not storage.saved or storage.resumed)
    storage.done=true; log('TG_DELIVERED '..t..' magazines=0+0+4 copper=700+100 pellets=8 sleeping')
    if cold then script.finish_test(true) else game.print('Delivery complete. Close Factorio.') end
  end
  assert(t<3500,'trip did not finish: '..serpent.line(u and u.position)..' stock='..a..' bag='..m..' food='..pellets)
end)
