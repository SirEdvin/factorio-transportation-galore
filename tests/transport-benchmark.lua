local check=require('profile')
local scenario=require('case')
local case=scenario.name
local courier=require('courier-scene')
local iron,wood='iron-plate','tg-flume-crate'
local old=script.active_mods['transportation-galore']=='0.1.1'
local built=case=='idle' or case=='active' or case=='circulating'
local active=case=='active'
local names={'mechanical-bucket-brigade','railway-postal-service','clockwork-couriers','cargo-biters','hydraulic-flumes','magnetic-freight-rails','quantum-exchange-chambers'}
if settings.startup['tg-enable-factory-organism'] then names[#names+1]='factory-organism' end
courier.prepare(44,40)
local function put(name,x,y,d,tag)
  local s=game.surfaces[1];local spec={name=name,force='player',position={x,y},direction=d or 0,raise_built=true,create_build_effect_smoke=false}
  if tag then
    spec.name,spec.inner_name,spec.tags='entity-ghost',name,tag
    local _,e=assert(s.create_entity(spec)).revive{raise_revive=true};return assert(e,name)
  end
  return (assert(s.create_entity(spec),name))
end
local function add(e,item,n) assert(e.insert{name=item,count=n}==n,e.name..' '..item) end
local function row(y)
  if scenario.legacy then
    local source=put('tg-brigade-station',0,y,4)
    put('tg-brigade-arm',6,y,4)
    return source,put('tg-brigade-station',12,y,4,{tg_brigade_mode='unload'})
  end
  local source=put('steel-chest',.5,y+2.5)
  local sink=put('steel-chest',12.5,y+2.5)
  for x=0,12,6 do
    local cfg={version=1,take={x==0 and {f=.5,r=2.5} or {f=-6,r=0,peer=true}},
      put={x==12 and {f=.5,r=2.5} or {f=6,r=0,peer=true}}}
    put('tg-brigade-crane',x,y,4,{tg_brigade=cfg})
  end
  return source,sink
end
local function colony()
  local n=put('tg-biter-nest',8.5,16.5)
  local inv=n.get_inventory(defines.inventory.chest)
  for i=1,50 do
    inv[i].set_stack{name='tg-biter-worker',count=1};inv[i].tags={hp=180,energy=128000}
  end
  add(n,'tg-biter-saddle',2);add(n,'tg-biter-feed',100)
  local function order(x,item)
    local e=put('tg-biter-requester',x,17)
    local p=e.get_logistic_point(defines.logistic_member_index.logistic_container)
    assert(not p.enabled)
    p.get_section(1).set_slot(1,{value={type='item',name=item,quality='normal'},min=12})
    return e
  end
  local a={nest=n,src=put('tg-biter-provider',13,17),blocked=order(36,'copper-plate'),dst=order(24,iron),count=0}
  for x=33,38 do for y=14,20 do
    if x==33 or x==38 or y==14 or y==20 then put('stone-wall',x+.5,y+.5) end
  end end
  if active then add(a.src,'copper-plate',12);add(a.src,iron,120) end
  storage.colony=a
end
local function factory()
  put('electric-energy-interface',-5,5);put('substation',1,5);put('substation',14,5)
  put('straight-rail',1,21,4);put('pipe',-.5,10.5)
  if not built then return end
  storage.a,storage.b=row(0)
  for x=0,8 do
    -- The same pickup and drop coordinates, with the original inventory owners on 0.1.1.
    if old then
      local e=put('tg-flume-'..(x==1 and 'loader' or x==7 and 'collector' or 'channel'),x+.5,9.5,x==8 and 8 or 4)
      if x==1 then storage.c=e elseif x==7 then storage.d=e end
    else
      local service=x==1 and 'pickup' or x==7 and 'delivery' or nil
      put('tg-flume-channel',x+.5,9.5,x==8 and 8 or 4,service and {tg_flume={service=service,side=3,filter={name=iron}}})
      if service then storage[x==1 and 'c' or 'd']=put('steel-chest',x+.5,8.5) end
    end
    put('tg-flume-channel',x+.5,11.5,x==0 and 0 or 12)
  end
  put('tg-flume-channel',8.5,10.5,8)
  storage.pump=put('tg-flume-pump',.5,10.5,0,not old and {tg_flume={target=5}})
  if not old then storage.reserve=assert(game.surfaces[1].find_entity('tg-flume-reserve',{.5,10.5})) end
  if not scenario.direct or case~='idle' then
    local water=old and 80 or 240
    if not old then put('pipe',-1.5,10.5) end
    assert(game.surfaces[1].find_entity('pipe',{-.5,10.5}).add_fluid_segment_fluid(1,{name='water',amount=water})==water)
  end
  put('tg-postal-station',1,24,0,{tg_postal={mode='send',address='Wall',high=false}})
  if scenario.legacy then put('tg-biter-loader',10,21)
  elseif scenario.matched then put('tg-biter-provider',10,21)
  else colony() end
  put('tg-mag-station',22.5,21.5,4);put('tg-quantum-exchange-chamber',30.5,21.5)
  local f=game.forces.player
  local w=courier.put('burner',12,34,12,f)
  storage.src=courier.put('loader',0,32,4,f)
  storage.dst=courier.put('unloader',24,32,8,f)
  courier.put('arrow',24,34,12,f);courier.put('arrow',0,34,0,f)
  put('substation',2,-5);put('substation',13,-5)
  storage.block,storage.full=row(-8)
  if scenario.direct then
    put('substation',21,-5)
    storage.chest=put('steel-chest',18.5,.5)
    storage.machine=put('assembling-machine-2',29.5,.5)
    storage.machine.disabled_by_script=true
    storage.machine.set_recipe('iron-gear-wheel')
    local left,right={f=-5.5,r=.5},{f=5.5,r=.5}
    if scenario.legacy then put('tg-brigade-arm',24,0,4,{tg_brigade={pick=left,drop=right}})
    else put('tg-brigade-crane',24,0,4,{tg_brigade={version=1,take={left},put={right}}}) end
    if active then add(storage.chest,iron,120) end
  end
  if not scenario.legacy then
    assert(not prototypes.entity['tg-brigade-arm'] and not prototypes.entity['tg-brigade-station'])
    storage.buckets=game.surfaces[1].find_entities_filtered{name='tg-brigade-bucket'}
    assert(#storage.buckets==(scenario.direct and 7 or 6))
  end
  if not active then return end
  add(storage.block,iron,120);storage.copper=storage.full.insert{name='copper-plate',count=10000};assert(storage.copper>0)
  add(w,'coal',25);add(storage.a,iron,600)
  add(storage.reserve or storage.c,wood,5);add(storage.c,iron,500);add(storage.src,iron,120)
  courier.put('beetle',12,34,12,f)
end
local function recycle(a,b)
  local n=b.get_item_count(iron)
  if n>0 then assert(b.remove_item{name=iron,count=n}==n);add(a,iron,n) end
  return n
end
if scenario.drain then
  script.on_event(defines.events.on_tick,function(event)
    local t=event.tick
    if t>3000 and t<=9000 then
      local stock=storage.dst.get_item_count(iron)
      if stock>0 and not storage.waiting then
        assert(stock==12)
        log('TG_COURIER_RECEIPT '..t)
      end
      storage.waiting=stock>0
    end
    if t>3000 and t<9000 and not storage.live and remote.call('tg-drain','listening','brigade')
      and remote.call('clockwork-couriers-probe','live') and remote.call('hydraulic-flumes-probe','live') then
      storage.live=true
    elseif t==9001 then
      -- A live pump and a returning courier still have work even with no payload.
      assert(storage.live)
      for _,e in pairs(game.surfaces[1].find_entities_filtered{name={'tg-beetle','tg-beetle-loader',
        'tg-beetle-unloader','tg-beetle-burner','tg-beetle-arrow','tg-flume-pump','tg-flume-channel','tg-brigade-crane'}}) do
        assert(e.destroy{raise_destroy=true})
      end
    elseif t==10200 then
      assert(not remote.call('tg-drain','listening','brigade'))
      assert(not remote.call('clockwork-couriers-probe','live'))
      assert(not remote.call('hydraulic-flumes-probe','live'))
      if not scenario.probe then log('TG_DRAINED factory');script.finish_test(true) end
    elseif scenario.probe and t==15000 then
      -- The third path trial may still be queued at the end of timing.
      local a=storage.colony
      remote.call('tg-drain','colony',true,a.src.unit_number,a.blocked.unit_number)
      assert(a.src.get_item_count('copper-plate')==12 and a.blocked.get_item_count()==0)
      log('TG_DRAINED factory');script.finish_test(true)
    end
  end)
end
-- --benchmark has no editor. Compare only like-for-like --test-save runs
-- with the same character, factory and sampling interval, not GPU frame time.
local timer,window
script.on_nth_tick(120,function(e)
  local t=e.tick
  if t>9000 then return end
  if t==120 then
    check()
    -- Unlike --benchmark, --test-save can put a character on the first crane.
    if scenario.drain or scenario.probe or scenario.window then
      for _,p in pairs(game.connected_players) do assert(p.teleport({-6,-6})) end
    end
    for _,name in ipairs(names) do
      assert(settings.startup['tg-enable-'..name].value==(case~='disabled' and case~='off-'..name),name)
    end
    if built then
      for _,name in ipairs{'tg-clockwork-couriers','tg-hydraulic-flumes','tg-mechanical-bucket-brigade'} do
        local tech=game.forces.player.technologies[name];if tech then tech.researched=true end
      end
    end
    factory();storage.bq,storage.fq,storage.cq=0,0,0
  elseif t>120 and active then
    local a=storage.colony
    if a then
      local count=recycle(a.src,a.dst)
      if t>3000 then a.count=a.count+count end
    end
    local b=recycle(storage.a,storage.b)
    local f=recycle(storage.c,storage.d)
    local c=recycle(storage.src,storage.dst)
    local direct=scenario.direct and recycle(storage.chest,storage.machine)
    if t>3000 then
      if scenario.direct then assert(direct==30,t..' direct '..direct) end
      assert(b==30 and c%12==0 and f%48==0,t..' '..b..' '..c..' '..f)
      if scenario.drain and c>0 then log('TG_COURIER_SAMPLE '..t..' '..c) end
      storage.bq=storage.bq+b;storage.fq=storage.fq+f;storage.cq=storage.cq+c
    end
  end
  if scenario.window and t==240 then
    local p=assert(game.get_player(1))
    assert(p.teleport({1.5,6.5}))
    if scenario.window=='open' then
      p.opened=assert(p.surface.find_entity('tg-flume-channel',{1.5,9.5}))
      window=assert(p.gui.screen.tg_flume)
      local slot=window.panels.main.body.filters.slots.children[1]
      if script.feature_flags.quality then assert(slot.sprite=='item/iron-plate')
      else assert(slot.elem_value==iron) end
    end
  elseif scenario.window and t==3000 then timer=helpers.create_profiler() end
  if t==9000 then
    if timer then
      timer.stop();timer.divide(6000)
      local p=game.get_player(1)
      assert(p.opened==window and (not window or window.valid) and not p.gui.screen.tg_value_picker)
      log{'','TG_WINDOW_TIME '..scenario.window..' ',timer}
    end
    local a=storage.colony
    if a then
      assert(a.blocked.get_item_count()==0 and a.nest.get_item_count('tg-biter-feed')==100)
      if active then assert(a.count>0 and a.count%12==0)
      else assert(a.nest.get_item_count('tg-biter-worker')==50 and a.nest.get_item_count('tg-biter-saddle')==2) end
      log('TG_COLONY '..case..' receipts='..a.count..' home='..a.nest.get_item_count('tg-biter-worker'))
      if scenario.probe and not active then
        remote.call('tg-drain','colony',false)
        log('TG_DORMANT');script.finish_test(true)
      end
    end
    local b,f,c=storage.bq,storage.fq,storage.cq
    log('TG_RESULT '..case..' '..b..' '..f..' '..c)
    if active then
      if scenario.direct then log('TG_DIRECT 30 plates per 120 ticks') end
      assert(b==1500 and f==(old and 3024 or 2976) and c==(scenario.legacy and 60 or 72) and storage.full.get_item_count()==storage.copper and storage.full.get_item_count(iron)==0)
      local boats=game.surfaces[1].find_entities_filtered{name='tg-flume-float'}
      assert(#boats==5)
      if not scenario.legacy then
        local total=storage.a.get_item_count(iron)+storage.block.get_item_count(iron)
        if scenario.direct then total=total+storage.chest.get_item_count(iron) end
        for _,bucket in pairs(storage.buckets) do total=total+bucket.get_item_count(iron) end
        assert(total==600+120+(scenario.direct and 120 or 0),total)
        local plates=storage.c.get_item_count(iron)
        for _,boat in pairs(boats) do
          assert(boat.get_item_count(wood)==1)
          plates=plates+boat.get_item_count(iron)
        end
        assert(plates==500 and storage.reserve.get_item_count(wood)==0)
        assert(storage.pump.get_fluid_segment_fluid(1).amount>0)
      end
    elseif built then
      assert(storage.b.get_item_count()==0 and storage.d.get_item_count()==0 and storage.dst.get_item_count()==0)
      assert(#game.surfaces[1].find_entities_filtered{name='tg-flume-float'}==0)
      if case=='circulating' then
        assert(storage.pump.custom_status.label[1]=='tg-flume.flow')
        log('TG_ZERO remaining='..storage.pump.get_fluid_segment_fluid(1).amount)
      end
    end
    log('TG_BENCH_OK '..case)
    if scenario.window then assert(timer);script.finish_test(true) end
  end
end)