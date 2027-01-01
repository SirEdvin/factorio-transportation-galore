local s=require('organism-scene')
local function count(b)
  local n=0
  for _,e in ipairs(b.machines) do n=n+s.input(e).get_item_count() end
  return n
end
local function empty(b) for _,e in ipairs(b.machines) do s.input(e).clear() end end
local function expect(b,n)
  local c=s.read(b.core)
  assert(count(b)==n,serpent.line{game.tick,count(b),n,c})
  log('TG_RATE '..serpent.line{game.tick,n,c.elapsed,c.budget,c.transfer})
end
script.on_event(defines.events.on_tick,function(event)
  -- Allow one more second for the last assembler to join at four tiles/s.
  local b,t=storage,event.tick-62
  local f=game.forces.player
  if t==-60 then
    assert(settings.global['tg-organism-interval'].value==1)
    f.technologies['tg-organism-growth-2'].researched=true
    b.core=s.put(s.core,0,0);b.stock=s.put(s.chest,3,0);b.machines={}
    for i=1,6 do b.machines[i]=s.put(s.asm,4*i,4,'tg-organism-bulk') end
  elseif t==360 then
    expect(b,0);s.stock(b.stock,'iron-plate',2600)
  elseif t==419 then expect(b,0)
  elseif t>=420 and t<=660 and t%60==0 then
    expect(b,(t-360)/2)
    local i=(t-360)/60
    assert(s.input(b.machines[i]).get_item_count()==30)
    if t==660 then empty(b);s.interval(5) end
  elseif t==959 then expect(b,0)
  elseif t==960 then
    expect(b,150);assert(s.input(b.machines[6]).get_item_count()==100 and s.input(b.machines[1]).get_item_count()==50)
    assert(s.read(b.core).transfer==4700);empty(b);s.interval(1)
  elseif t==990 then f.technologies['tg-organism-metabolism-3'].researched=true
  elseif t==1020 then expect(b,135);empty(b)
  elseif t==1080 then expect(b,240);empty(b);s.interval(5)
  elseif t==1200 then expect(b,0);s.hold(b.core,true)
  elseif t==1560 then expect(b,0);assert(s.read(b.core).elapsed==120);s.hold(b.core,false)
  elseif t==1739 then expect(b,0)
  elseif t==1740 then expect(b,1200);empty(b)
  elseif t==1760 then s.interval(1);expect(b,0)
  elseif t==1799 then expect(b,0)
  elseif t==1800 then expect(b,240);empty(b);s.interval(5)
  elseif t==1890 then s.interval(1);expect(b,0)
  elseif t==1891 then expect(b,364);empty(b)
  elseif t==1950 then expect(b,0)
  elseif t==1951 then
    expect(b,121);assert(b.stock.get_item_count()==0 and s.read(b.core).transfer==2400)
    empty(b);s.stock(b.stock,'iron-plate',150)
  elseif t==1981 then
    f.technologies['tg-organism-metabolism-3'].researched=false
  elseif t==2011 then
    expect(b,135);assert(b.stock.get_item_count()==15)
  elseif t==2071 then
    expect(b,150);assert(b.stock.get_item_count()==0)
    log('TG_DELIVERED enabled-time bandwidth and fair turns');script.finish_test(true)
  end
end)
