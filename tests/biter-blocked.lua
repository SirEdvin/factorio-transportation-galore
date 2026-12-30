local scene=require('biter-scene')
local ammo,iron=scene.ammo,scene.iron
scene.prepare(150,44)
local function station(x,y,item,count)
  return {item and 'requester' or 'provider',x,y,{requests=item and {scene.request(item,count)} or {}}}
end
local function equip(n,count)
  for i=1,count do
    local slot=n.get_inventory(defines.inventory.chest)[i]
    slot.set_stack{name='tg-biter-worker',count=1};slot.tags={hp=150,energy=128000}
  end
  scene.stock(n,'tg-biter-saddle',count)
end
local function fault(node)
  local kind=defines.alert_type.custom
  for _,v in pairs(game.get_player(1).get_alerts{type=kind}) do
    for _,a in pairs(v[kind] or {}) do if a.target==node then return a.message[1] end end
  end
end
local function setup(s)
  assert(game.get_player(1).teleport({-25,-25}))
  local n=scene.stamp({{'nest',-8.5,-1.5},station(-3,-1),station(13,-1,ammo,12),
    station(10,9,iron,5),station(24,-1,iron,1),station(27,-1,iron,1),
    {'nest',71.5,-1.5},station(41,-1,'copper-plate',3)})
  storage.nodes=n
  assert(n[5].custom_status.label[1]=='tg-biter.covered' and n[6].custom_status.label[1]=='tg-biter.outside')
  local other=game.create_force('foreign')
  scene.stamp({{'nest',31.5,-12.5}},other)
  local remote=game.create_surface('isolated',{width=128,height=128})
  remote.request_to_generate_chunks({0,0},2);remote.force_generate_chunk_requests()
  local tiles={}
  for x=29,34 do for y=-4,2 do tiles[#tiles+1]={name='stone-path',position={x,y}} end end
  remote.set_tiles(tiles,true,true,true)
  scene.stamp({{'nest',31.5,-1.5}},game.forces.player,remote)
  storage.ghost=assert(s.create_entity{name='entity-ghost',inner_name='tg-biter-nest',force='player',
    position={31.5,-1.5},raise_built=true})
  local walls={}
  local function wall(x,y) return assert(s.create_entity{name='stone-wall',force='player',position={x+.5,y+.5}}) end
  for x=10,15 do for y=-4,2 do
    if x==10 or x==15 or y==-4 or y==2 then walls[#walls+1]=wall(x,y) end
  end end
  storage.walls=walls
  -- A second sealed stop is opened during the automatic retry window.
  local lane=scene.stamp({{'nest',-8.5,29.5},station(-3,30),station(13,30,ammo,12)},game.create_force('repair'))
  storage.repair=lane;storage.gate={}
  for x=10,15 do for y=27,33 do
    if x==10 or x==15 or y==27 or y==33 then local e=wall(x,y);e.force=lane[1].force;storage.gate[#storage.gate+1]=e end
  end end
  scene.stock(lane[2],ammo,12);equip(lane[1],1)
  for y=-4,14 do wall(3,y) end
  scene.stock(n[2],ammo,12);scene.stock(n[2],iron,10);scene.stock(n[2],'copper-plate',3)
  equip(n[1],3)
end
script.on_event(defines.events.on_tick,function(e)
  local t,s=e.tick,game.surfaces[1]
  if t==2 then setup(s) end
  if t<3 then return end
  local n=storage.nodes
  if t%6==0 then
    for _,u in pairs(s.find_entities_filtered{name='tg-cargo-biter'}) do
      if u.force==game.forces.player and math.abs(u.position.x-3.5)<1 and (u.position.y< -4 or u.position.y>15) then storage.detour=true end
    end
  end
  local repair=storage.repair
  if t==1400 then
    assert(repair[3].get_item_count()==0 and repair[2].get_item_count()==12)
    for _,wall in pairs(storage.gate) do wall.destroy() end
  elseif t==8500 then
    assert(repair[3].get_item_count(ammo)==12 and repair[2].get_item_count()==0)
    assert(repair[1].get_item_count('tg-biter-saddle')==1)
    log('TG_REPAIRED')
  end
  if t<=3000 then
    assert(n[8].get_item_count()==0 and n[2].get_item_count('copper-plate')==3)
    assert(n[6].get_item_count()==0 and n[6].custom_status)
  end
  if t==3000 then
    assert(storage.detour and n[4].get_item_count(iron)==5 and n[5].get_item_count(iron)==1,'missing independent detour')
    assert(fault(n[2])=='tg-biter.blocked',tostring(fault(n[2])))
    assert(n[3].get_item_count()==0)
    local _,bridge=storage.ghost.revive{raise_revive=true};storage.bridge=assert(bridge)
    assert(n[6].custom_status.label[1]=='tg-biter.covered')
  end
  if t>3000 and not storage.split and n[2].get_item_count('copper-plate')==0 then
    storage.split=t;assert(storage.bridge.destroy{raise_destroy=true})
    assert(n[6].custom_status.label[1]=='tg-biter.outside' and n[8].get_item_count()==0)
    log('TG_SPLIT '..t)
  end
  if storage.split and t==storage.split+1200 then
    assert(n[8].get_item_count()==0 and n[2].get_item_count('copper-plate')==3)
    scene.stamp({{'nest',31.5,-1.5}})
  end
  if t==11000 then
    assert(storage.split and n[8].get_item_count('copper-plate')==3 and n[6].get_item_count(iron)==1)
    assert(n[2].get_item_count(ammo)==12 and fault(n[2])=='tg-biter.latched',tostring(fault(n[2])))
    for _,wall in pairs(storage.walls) do assert(wall.destroy()) end
  end
  if t==12500 then
    assert(n[2].get_item_count(ammo)==12 and fault(n[2])=='tg-biter.latched')
    local p=game.get_player(1);assert(p.teleport({-3,2}));p.opened=n[2]
  elseif t==12530 then
    local p=game.get_player(1);assert(p.gui.relative.tg_colony)
    local marked=0
    for _,o in pairs(rendering.get_all_objects('transportation-galore')) do
      assert(o.type~='text');if o.type=='circle' then marked=marked+1 end
    end
    assert(marked>=2);p.opened=nil
    -- An alternative supplier uses a different approach without resetting the fault.
    storage.alt=scene.stamp({station(8,7)})[1]
    scene.stock(storage.alt,ammo,12)
  elseif t==16000 then
    assert(n[3].get_item_count(ammo)==12 and n[2].get_item_count(ammo)==12 and storage.alt.get_item_count(ammo)==0)
    assert(scene.bags(ammo)==0 and n[1].get_item_count('tg-biter-saddle')==3)
    log('TG_DELIVERED split, reunited, detour and latched path bypassed');script.finish_test(true)
  end
end)
