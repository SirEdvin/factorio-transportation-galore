local check=require('profile')
local scenario=require('case')
local case=scenario.name
local courier=require('courier-scene')
local iron,wood='iron-plate','tg-flume-crate'
local old=script.active_mods['transportation-galore']=='0.1.1'
local built=case=='idle' or case=='active' or case=='circulating'
local active=case=='active'
local names={'mechanical-bucket-brigade','railway-postal-service','clockwork-couriers','cargo-biters','hydraulic-flumes','magnetic-freight-rails','quantum-exchange-chambers'}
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
local function factory()
  put('electric-energy-interface',-5,5);put('substation',1,5);put('substation',14,5)
  put('straight-rail',1,21,4);put('pipe',-.5,10.5)
  if not built then return end
  storage.a=put('tg-brigade-station',0,0,4);put('tg-brigade-arm',6,0,4)
  storage.b=put('tg-brigade-station',12,0,4,{tg_brigade_mode='unload'})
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
  put('tg-biter-loader',10,21);put('tg-mag-station',22.5,21.5,4);put('tg-quantum-exchange-chamber',30.5,21.5)
  local f=game.forces.player
  local w=courier.put('burner',12,34,12,f)
  storage.src=courier.put('loader',0,32,4,f)
  storage.dst=courier.put('unloader',24,32,8,f)
  courier.put('arrow',24,34,12,f);courier.put('arrow',0,34,0,f)
  put('substation',2,-5);put('substation',13,-5)
  storage.block=put('tg-brigade-station',0,-8,4);put('tg-brigade-arm',6,-8,4)
  storage.full=put('tg-brigade-station',12,-8,4,{tg_brigade_mode='unload'})
  if scenario.direct then
    put('substation',21,-5)
    storage.chest=put('steel-chest',18.5,.5)
    storage.machine=put('assembling-machine-2',29.5,.5)
    storage.machine.disabled_by_script=true
    storage.machine.set_recipe('iron-gear-wheel')
    put('tg-brigade-arm',24,0,4,{tg_brigade={pick={f=-5.5,r=.5},drop={f=5.5,r=.5}}})
    if active then add(storage.chest,iron,120) end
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
script.on_nth_tick(120,function(e)
  local t=e.tick
  if t==120 then
    check()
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
    local b=recycle(storage.a,storage.b)
    local f=recycle(storage.c,storage.d)
    local c=recycle(storage.src,storage.dst)
    local direct=scenario.direct and recycle(storage.chest,storage.machine)
    if t>3000 then
      if scenario.direct then assert(direct==30,t..' direct '..direct) end
      assert(b==30 and c%12==0 and f%48==0,t..' '..b..' '..c..' '..f)
      storage.bq=storage.bq+b;storage.fq=storage.fq+f;storage.cq=storage.cq+c
    end
  end
  if t==9000 then
    local b,f,c=storage.bq,storage.fq,storage.cq
    log('TG_RESULT '..case..' '..b..' '..f..' '..c)
    if active then
      if scenario.direct then log('TG_DIRECT 30 plates per 120 ticks') end
      assert(b==1500 and f==(old and 3024 or 2976) and c==60 and storage.full.get_item_count()==storage.copper and storage.full.get_item_count(iron)==0)
      local boats=game.surfaces[1].find_entities_filtered{name='tg-flume-float'}
      assert(#boats==5)
    elseif built then
      assert(storage.b.get_item_count()==0 and storage.d.get_item_count()==0 and storage.dst.get_item_count()==0)
      assert(#game.surfaces[1].find_entities_filtered{name='tg-flume-float'}==0)
      if case=='circulating' then
        assert(storage.pump.custom_status.label[1]=='tg-flume.flow')
        log('TG_ZERO remaining='..storage.pump.get_fluid_segment_fluid(1).amount)
      end
    end
    log('TG_BENCH_OK '..case)
  end
end)