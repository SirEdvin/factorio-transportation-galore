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
  for x=-12,74 do for y=-10,88 do
    tiles[#tiles+1]={name='stone-path',position={x,y}}
  end end
  s.set_tiles(tiles,true,true,true)
  for _,e in pairs(s.find_entities_filtered{area={{-12,-10},{75,89}},type={'tree','resource','simple-entity'}}) do e.destroy() end
  log('TG_SCENE_READY')
end)
local function setup(s,y,id)
  local f=game.create_force(id)
  local function at(name,x,dy,d,cfg)
    local spec={name=name,force=f,position={x,y+dy},direction=d or 0,raise_built=true}
    if not cfg then return assert(s.create_entity(spec)) end
    spec.name,spec.inner_name,spec.tags='entity-ghost',name,{tg_mag=cfg}
    local _,e=assert(s.create_entity(spec)).revive{raise_revive=true}
    return assert(e)
  end
  local a={id=id,fed=0,received=0}
  local grid=at('electric-energy-interface',-5,6)
  grid.power_production=0;grid.power_usage=0;grid.electric_buffer_size=2000000000;grid.energy=2000000000
  a.grid=grid
  for x=0,64,16 do at('substation',x,5) end
  if id=='robots' then
    f.worker_robots_storage_bonus=3
    assert(f.worker_robots_speed_modifier==0)
    a.buffers={at('roboport',6,0),at('roboport',54,0)}
    a.src=at('passive-provider-chest',.5,.5)
    a.dst=at('requester-chest',60.5,.5)
    local inv=a.buffers[1].get_inventory(defines.inventory.roboport_robot)
    assert(inv.insert{name='logistic-robot',count=44}==44)
    local p=a.dst.get_logistic_point(defines.logistic_member_index.logistic_container)
    local section=p.get_section(1) or p.add_section()
    section.set_slot(1,{value={type='item',name=ore,quality='normal'},min=400})
    assert(section.get_slot(1).min==400)
    return a
  end
  f.technologies['tg-magnetic-freight-rails'].researched=true
  a.src=at('tg-mag-station',.5,.5,4,{address=1,target=2})
  a.dst=at('tg-mag-station',60.5,.5,12,{receiver=true,address=2})
  local n=id=='economy' and 1 or 3
  local speed=id=='economy' and 12 or 60
  for i=1,57 do
    local x=i+1.5
    if i<=n or i>57-n then
      at('tg-mag-coil',x,-.5,4,{brake=i>n,speed=i>n and 0 or speed})
    else at('tg-mag-rail',x,-.5,4) end
    if i==1 or i==57 then
      at('tg-mag-coil',x,1.5,12,{brake=i==1,speed=i==1 and 0 or speed})
    else at('tg-mag-rail',x,1.5,12) end
  end
  a.buffers=s.find_entities_filtered{force=f,name={'tg-mag-feed','tg-mag-launch','tg-mag-bank'}}
  assert(#a.buffers==2+4*(n+1))
  assert(a.src.insert{name=shell,count=1}==1)
  return a
end
local function joules(a)
  local sum=a.grid.energy
  assert(sum>0)
  for _,e in ipairs(a.buffers) do
    assert(e.electric_network_id==a.grid.electric_network_id)
    sum=sum+e.energy
  end
  return sum
end
local function sample(a,t)
  if not a.start then
    a.start,a.initial,a.j=t,a.received,joules(a)
    return
  end
  if t-a.start<36000 then return end
  local elapsed=(t-a.start)/60
  local items=a.received-a.initial
  local kj=(a.j-joules(a))/1000
  log('TG_WINDOW '..a.id..' ticks='..a.start..':'..t..' items='..items..' rate='..items/elapsed..' kW='..kj/elapsed..' kJ/item='..kj/items)
  assert(items>0 and kj>0)
  if a.id=='paced' or a.id=='robots' then assert(items==2400 and elapsed==600) end
  if a.id=='paced' then assert(math.abs(kj/items-102.5)<.001) end
  a.done=true;storage.done=storage.done+1
end
local function measure(a,t,s)
  if a.done or t<1200 then return end
  local robots=a.id=='robots'
  if robots then
    if t==1200 then
      local net=a.dst.logistic_network
      assert(net and net==a.src.logistic_network and net.all_logistic_robots==44)
      assert(a.src.insert{name=ore,count=800}==800)
    end
    if (t-1200)%60~=0 then return end
    if a.src.get_item_count(ore)<400 then assert(a.src.insert{name=ore,count=400}==400) end
    if a.dst.get_item_count(ore)>=4 then
      assert(a.dst.remove_item{name=ore,count=4}==4);a.received=a.received+4
      if not a.first then a.first=t;log('TG_FIRST robots '..t) end
    else assert(t<12450,'robot shortfall at '..t) end
    if t>=12450 then sample(a,t) end
    return
  end
  -- Queue the next batch during the empty return, not during loading.
  if a.fed==a.received and (a.id~='paced' or (t-1200)%750==0) then
    assert(a.src.insert{name=ore,count=50}==50);a.fed=a.fed+50
  end
  if not a.box then a.box=s.find_entities_filtered{name='tg-mag-hold',force=a.src.force}[1] end
  local count=a.dst.get_item_count(ore)
  if count>0 then
    assert(count==50 and a.dst.remove_item{name=ore,count=50}==50,a.id..' batch='..count)
    if a.received==0 then log('TG_FIRST '..a.id..' '..t) end
    a.received=a.received+count
    if t>=12000 and a.id~='paced' then sample(a,t) end
  end
  if a.box then
    assert(a.box.get_item_count(shell)==1 and a.box.get_item_count(ore)+a.src.get_item_count(ore)+a.received==a.fed)
    if a.id=='paced' and t>=12450 and (t-12450)%750==0 then
      assert(a.box.position.x==.5 and a.fed==a.received+a.src.get_item_count(ore))
      sample(a,t)
    end
  end
end
script.on_event(defines.events.on_tick,function(event)
  local t,s=event.tick,game.surfaces[1]
  if t<2 then return end
  if t==2 then
    profile();storage.done=0
    for _,p in pairs(game.connected_players) do assert(p.teleport({-7,1})) end
    storage.routes={setup(s,0,'paced'),setup(s,25,'continuous'),setup(s,50,'economy'),setup(s,75,'robots')}
  end
  for _,a in ipairs(storage.routes) do measure(a,t,s) end
  if storage.done==4 then log('TG_DELIVERED rail rates');script.finish_test(true) end
end)
