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
local E=require('__transportation-galore__.magnetic-freight-rails.energy')
local function setup(s,p)
  profile()
  local f=p.force
  f.technologies['tg-magnetic-freight-rails'].researched=true
  assert(p.teleport({-3,3}))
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
  storage.src=at('station',.5,.5,4,{address=1,target=2})
  storage.dst=at('station',60.5,.5,12,{receiver=true,address=2})
  storage.open=at('branch',3.5,-4.5,4,{1,2})
  storage.closed=at('branch',4.5,-4.5,4,{1,1})
  for i=1,57 do
    local x=i+1.5
    if i==1 or i==28 or i==57 then
      at('coil',x,-.5,4,{brake=i~=1,speed=i==57 and 0 or 30})
    elseif i==29 then storage.switch=at('branch',x,-.5,4,{1,2})
    else at('rail',x,-.5,4) end
    if i==1 or i==57 then at('coil',x,1.5,12,{brake=i==1,speed=i==1 and 0 or 18})
    else at('rail',x,1.5,12) end
  end
  storage.unsafe=at('station',.5,10.5,4,{address=1,target=2})
  storage.turn=at('branch',30.5,9.5,4,{1,3})
  storage.other=at('station',29.5,39.5,0,{receiver=true,address=2})
  at('coil',2.5,9.5,4,{speed=60})
  for i=3,29 do at('rail',i+.5,9.5,4) end
  for i=10,36 do at('rail',30.5,i+.5,8) end
  at('coil',30.5,37.5,8,{brake=true,speed=0})
  for _,e in ipairs{storage.src,storage.unsafe} do
    assert(e.insert{name=shell,count=1}==1 and e.insert{name=ore,count=50}==50)
  end
  assert(storage.dst.insert{name='copper-plate',count=800}==800)
  for _,e in pairs(s.find_entities_filtered{name='tg-mag-feed'}) do
    assert(not e.electric_network_id)
    if e.position.x==29.5 then storage.restart=e
    elseif e.position.x==58.5 and e.position.y==-.5 then storage.catch=e
    else e.energy=3000000 end
  end
  storage.bank=assert(s.find_entity('tg-mag-bank',{29.5,-.5}))
  storage.throat=assert(s.find_entity('tg-mag-bank',{58.5,-.5}))
  storage.launch=assert(s.find_entity('tg-mag-launch',storage.src.position))
  storage.returning=assert(s.find_entity('tg-mag-launch',storage.dst.position))
  storage.price=E.fee==162500 and 1 or 2
end
local function inspect(p)
  local gui=p.gui.relative.tg_mag
  if not gui then return end
  for _,child in pairs(gui.children) do
    local c=child.caption
    if type(c)=='table' and c[1]=='tg-mag.prediction' then
      local key=c[4][1]..':'..c[2]
      if not storage[key] then
        log('TG_PREVIEW '..serpent.line(c))
        storage[key]=true
      end
    end
  end
end
script.on_event(defines.events.on_tick,function(event)
  local t,s,p=event.tick,game.surfaces[1],game.connected_players[1]
  if t<2 or storage.done then return end
  if t==2 then setup(s,p) end
  local a=storage
  if not a.begin then
    if t<180 then return end
    if not script.test_arg then
      if t==180 then p.opened=a.src;log('TG_PANEL') end
      inspect(p)
      if not (a['tg-mag.caught:50'] and a['tg-mag.caught:150'] and a['tg-mag.safe:150']) then return end
      a.delay=a.delay or t+90
      if t<a.delay then return end
      if not a.inspecting then
        p.opened=nil;assert(p.teleport({-3,10}));p.opened=a.unsafe;a.inspecting=true
      end
      if not a['tg-mag.overspeed:150'] then return end
      a.delay2=a.delay2 or t+90
      if t<a.delay2 then return end
      p.opened=nil
    end
    a.begin=t
    a.b=assert(s.find_entity('tg-mag-hold',a.src.position))
    a.fast=assert(s.find_entity('tg-mag-hold',a.unsafe.position))
    a.launch.energy=325000
    s.find_entity('tg-mag-launch',a.unsafe.position).energy=325000
  end
  if a.full and not a.second then a.second=s.find_entity('tg-mag-hold',a.src.position) end
  local b=a.b
  local x,y=b.position.x,b.position.y
  local cargo=a.src.get_item_count(ore)+b.get_item_count(ore)+a.dst.get_item_count(ore)
  if a.second then cargo=cargo+a.second.get_item_count(ore) end
  assert(b.get_item_count(shell)==1 and cargo==(a.full and 100 or 50))
  if x>4 and not a.denied then
    a.switch.copy_settings(a.closed,p)
    a.denied=t;log('TG_LAUNCH '..(t-a.begin))
  end
  if x==30 and not a.stop and a.bank.energy>0 then
    assert(y==-.5 and a.bank.energy==225000*a.price)
    a.stop=t;log('TG_STOP '..(t-a.begin)..' x='..x..' bank='..a.bank.energy)
  end
  if a.stop and t==a.stop+30 then a.switch.copy_settings(a.open,p) end
  if a.stop and t==a.stop+60 then
    assert(x==30 and a.restart.energy==0 and a.bank.energy==225000*a.price)
    assert(a.fast.valid and a.fast.get_item_count(ore)==50 and a.other.get_item_count(ore)==0)
    log('TG_RUNOUT '..a.fast.position.x..':'..a.fast.position.y)
    assert(a.fast.position.x>=30 and a.fast.position.y==9.5)
    a.restart.energy=3000000
  end
  if x==60.5 and not a.full then
    assert(a.restart.energy==3000000-45000*a.price and a.throat.energy==9000*a.price)
    assert(a.dst.get_item_count(ore)==0 and b.get_item_count(ore)==50)
    a.full=t;log('TG_FULL '..(t-a.begin))
    assert(a.src.insert{name=shell,count=1}==1 and a.src.insert{name=ore,count=50}==50)
    a.launch.energy=325000
    s.find_entity('tg-mag-feed',{2.5,-.5}).energy=3000000
  end
  if a.full and a.throat.energy>9000*a.price and not a.queue then
    assert(x==60.5 and a.second.position.x==59 and a.second.get_item_count(ore)==50)
    a.queue=t;log('TG_QUEUE '..(t-a.begin)..' x=59')
    assert(a.dst.remove_item{name='copper-plate',count=200}==200)
  end
  if a.queue and t==a.queue+60 then
    assert(a.dst.get_item_count(ore)==50 and x==60.5 and a.second.position.x==59)
    a.returning.energy=E.fee
  end
  if a.queue and x==.5 and not a.back then
    assert(b.get_item_count(ore)==0 and a.second.position.x==59 and a.catch.energy==0)
    a.back=t;a.catch.energy=3000000
    log('TG_RETURN '..(t-a.begin))
  end
  if a.back and a.dst.get_item_count(ore)==100 then
    assert(a.returning.energy==0 and a.catch.energy==3000000-20000*a.price and a.second.position.x==60.5,
      'remaining '..a.catch.energy..' x='..a.second.position.x)
    assert(a.second.get_item_count(shell)==1 and b.position.x==.5)
    a.done=true;log('TG_DELIVERED '..(t-a.begin)..' restart='..(3000000-a.catch.energy))
    script.finish_test(true)
  end
  assert(t-a.begin<2200,'stalled '..x..':'..y..' bank='..a.bank.energy..' throat='..a.throat.energy)
end)
