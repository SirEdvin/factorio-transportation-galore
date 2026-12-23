local profile=require('profile')
local ore,shell='iron-ore','tg-mag-shell'
script.on_init(function()
  profile()
  remote.call('freeplay','set_skip_intro',true)
  remote.call('freeplay','set_disable_crashsite',true)
  local s=game.surfaces[1]
  s.always_day=true
  s.daytime=0
  s.request_to_generate_chunks({30,35},3)
  s.force_generate_chunk_requests()
  local tiles={}
  for x=-12,74 do for y=-10,45 do
    tiles[#tiles+1]={name='stone-path',position={x,y}}
  end end
  s.set_tiles(tiles,true,true,true)
  for _,e in pairs(s.find_entities_filtered{area={{-12,-10},{75,46}},type={'tree','resource','simple-entity'}}) do e.destroy() end
  log('TG_SCENE_READY')
end)
local function setup(s)
  local f=game.forces.player
  f.technologies['tg-magnetic-freight-rails'].researched=true

  local function at(role,x,y,d,cfg)
    local name='tg-mag-'..role
    assert(f.recipes[name].enabled)
    local spec={name=name,force=f,position={x,y},direction=d,raise_built=true,create_build_effect_smoke=false}
    if not cfg then return assert(s.create_entity(spec)) end
    spec.name,spec.inner_name,spec.tags='entity-ghost',name,{tg_mag=cfg}
    local ghost=assert(s.create_entity(spec))
    local _,e=ghost.revive{raise_revive=true}
    assert(e and e.valid and e.direction==d)
    return e
  end
  local function line(y,arriving,action)
    local dist=16
    local a={y=y,arriving=arriving,action=action}
    a.src=at('station',.5,y+.5,4,{address=1,target=2})
    a.dst=at('station',dist+.5,y+.5,12,{receiver=true,address=2})
    for i=2,dist-2 do
      if i==2 then a.coil=at('coil',i+.5,y-.5,4,{speed=12})
      elseif i==dist-2 then at('coil',i+.5,y-.5,4,{brake=true,speed=0})
      else at('rail',i+.5,y-.5,4) end
    end
    a.feed=assert(s.find_entity('tg-mag-feed',a.coil.position));a.feed.energy=3000000
    a.launch=assert(s.find_entity('tg-mag-launch',a.src.position));a.launch.energy=325000
    assert(a.src.insert{name=shell,count=1}==1 and a.src.insert{name=ore,count=50}==50)
    return a
  end
  storage.lines={}
  for i,action in ipairs{'hand','robot','damage','support','hand','robot','damage'} do
    storage.lines[i]=line((i-1)*5,i>4,action)
  end
  local function make(name,x,y) return assert(s.create_entity{name=name,position={x,y},force=f}) end
  make('electric-energy-interface',8,44);make('substation',8,40)
  local port=make('roboport',8,32)
  assert(port.get_inventory(defines.inventory.roboport_robot).insert{name='construction-robot',count=10}==10)
  make('storage-chest',12.5,35.5)
  storage.mined=0
end
script.on_event(defines.events.on_robot_mined_entity,function(e)
  if e.entity.name=='tg-mag-station' then storage.mined=storage.mined+1 end
end)
local function interrupt(p,a)
  local e=a.arriving and a.dst or a.src
  a.pos=a.box.position
  if a.action=='hand' then
    assert(p.teleport({e.position.x+3,e.position.y+2}))
    assert(p.mine_entity(e,true))
  elseif a.action=='robot' then assert(e.order_deconstruction(p.force,p))
  elseif a.action=='damage' then e.damage(1000,game.forces.enemy,'physical');assert(not e.valid)
  else assert(a.coil.destroy{raise_destroy=true}) end
  log('TG_BREAK '..a.action..' '..a.pos.x..':'..a.pos.y)
end
script.on_event(defines.events.on_tick,function(event)
  local t,s,p=event.tick,game.surfaces[1],game.connected_players[1]
  if t<2 then return end
  if t==2 then assert(p.teleport({-5,0}));setup(s) end
  if t<100 then return end
  for _,a in ipairs(storage.lines) do
    if not a.box then a.box=assert(s.find_entity('tg-mag-hold',a.src.position)) end
    assert(a.box.valid and a.box.get_item_count(shell)==1 and a.box.get_item_count(ore)==50)
    local x=a.box.position.x
    if a.pos then
      assert(x==a.pos.x and a.box.position.y==a.pos.y)
      if a.dst.valid then assert(a.dst.get_item_count(ore)==0) end
    elseif a.arriving and x>15.5 or not a.arriving and x>.8 then
      assert(x<(a.arriving and 16.5 or 2) and a.launch.energy==162500 and a.feed.energy==2820000)
      interrupt(p,a)
    end
  end
  if t==1800 then
    assert(storage.mined==2,'robot removals '..storage.mined)
    assert(#s.find_entities_filtered{name='tg-mag-hold'}==#storage.lines)
    for _,a in ipairs(storage.lines) do
      assert(a.pos and (a.action=='support' or not (a.arriving and a.dst or a.src).valid))
      if a.launch.valid then assert(a.launch.energy==162500) end
      if a.feed.valid then assert(a.feed.energy==2820000) end
      local bank=assert(s.find_entity('tg-mag-bank',{14.5,a.y-.5}))
      assert(bank.energy==(a.arriving and 36000 or 0))
    end
    log('TG_DELIVERED interrupted='..#storage.lines..' robot='..storage.mined)
    script.finish_test(true)
  end
end)