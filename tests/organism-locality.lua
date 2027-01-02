-- Only the awake territory may visit cargo. Alternate real machine outputs
-- with empty passes; full time windows must not duplicate accepted income.
local s=require('organism-scene')
local acid,gear='sulfuric-acid','iron-gear-wheel'
local function district(x)
  local a={core=s.put(s.core,x,0),mill=s.put(s.asm,x-4,0,gear),
    science=s.put(s.asm,x+4,0,'automation-science-pack'),
    plant=s.put('chemical-plant',x,5,acid),battery=s.put('chemical-plant',x,-5,'battery')}
  a.source=s.port(a.plant,acid);a.target=s.port(a.battery,acid)
  return a
end
local function offer(a)
  assert(a.mill.get_output_inventory()[1].set_stack{name=gear,count=1})
  assert(a.plant.add_fluid(a.source,{name=acid,amount=20,temperature=25})==20)
end
local function verify(a,n,calls)
  local v=s.read(a.core)
  assert(remote.call('tg-organism-test','passes',a.core.unit_number)==calls)
  assert(s.input(a.science).get_item_count(gear)==n)
  assert(a.battery.get_fluid_count(acid)==n*20)
  s.near(v.transfer,5000+n*4.08);s.near(v.growth,82+n*1.2)
end
script.on_event(defines.events.on_tick,function(event)
  local b,t=storage,event.tick-62
  if t==-60 then
    game.forces.player.technologies['tg-organism-growth-2'].researched=true
    b.main=district(0);b.left=district(-55);b.right=district(55)
  elseif t==600 then
    for _,a in ipairs{b.left,b.right} do s.hold(a.core,true);offer(a) end
    remote.call('tg-organism-test','watch_dispatch');offer(b.main)
  elseif t==1200 then
    verify(b.main,1,10);verify(b.left,0,0);verify(b.right,0,0)
    s.input(b.main.science).clear();b.main.battery.remove_fluid(b.main.target,20)
    offer(b.main);s.interval(5)
  elseif t==1800 then
    verify(b.left,0,0);verify(b.right,0,0)
    local a=s.read(b.main.core)
    assert(remote.call('tg-organism-test','passes',b.main.core.unit_number)==12)
    assert(s.input(b.main.science).get_item_count(gear)==1 and b.main.battery.get_fluid_count(acid)==20)
    s.near(a.transfer,5008.16);s.near(a.growth,84.4)
    s.hold(b.left.core,false)
  elseif t==2100 then
    verify(b.left,1,1);verify(b.right,0,0)
    log('TG_DELIVERED mixed territory 10 then 2 passes; asleep 0 and 0, wake 1 and 0');script.finish_test(true)
  end
end)
