-- Only the method switch, one core, available inputs and interval vary.
-- No observers in the timed ZIP. The same seed and vanilla buildings in all runs.
local check=require('profile')
local case=require('case')
local scene=require('organism-scene')
local iron='iron-plate'
local enabled=case.name~='disabled'
local built=case.name=='settled' or case.name=='blocked' or case.name=='active'
assert(not enabled or case.name=='idle' or built,case.name)
local active=case.name=='active'
local function plant(b)
  check()
  assert(settings.startup['tg-enable-factory-organism'].value==enabled)
  game.forces.player.technologies['tg-organism-growth-2'].researched=true
  assert(settings.global['tg-organism-interval'].value==case.interval)
  b.cells={};b.received=0
  for x=-2,3 do for y=-2,3 do
    -- Keep a bay for the core, its stock chest and the diagnostic bus.
    -- Two tiles to storage plus 32 three-tile machine spans cost 98 points.
    if not (x==0 and (y==0 or y==-1) or x==-1 and y==0 or x==3 and y==3) then
      local e=scene.put(scene.asm,x*3,y*3,'iron-gear-wheel')
      b.cells[#b.cells+1]=e
      if case.name=='blocked' or active and #b.cells>4 then scene.stock(e,iron,6) end
    end
  end end
  assert(#b.cells==32)
  b.stock=scene.put(scene.chest,-2,0)
  if built then b.core=scene.put(scene.core,0,0) end
end
local function recycle(b)
  for i=1,4 do
    local input=scene.input(b.cells[i])
    assert(input.get_item_count(iron)==6)
    assert(input.remove{name=iron,count=6}==6)
    scene.stock(b.stock,iron,6);b.received=b.received+6
  end
end
script.on_nth_tick(60,function(event)
  local t,b=event.tick,storage
  if t==60 then plant(b) end
  if t==6000 then
    assert((b.core~=nil)==built)
    if active or case.name=='blocked' then scene.stock(b.stock,iron,24) end
    assert(settings.global['tg-organism-interval'].value==case.interval)
    if case.inspect then
      remote.call('tg-organism-bench','settled',b.core and b.core.unit_number)
      if not b.core then log('TG_DRAINED never built');script.finish_test(true);return end
      scene.hold(b.core,true)
    end
  end
  if case.inspect then
    if t==6600 then
      remote.call('tg-organism-bench','sleeping');scene.hold(b.core,false)
    elseif t==7200 then
      assert(scene.input(b.cells[1]).get_item_count()==6)
      b.core.destroy()
    elseif t==7260 then
      remote.call('tg-organism-bench','settled');log('TG_DRAINED woke, then removed');script.finish_test(true)
    end
    return
  end
  if t>6000 and active and (t-6000)%(60*case.interval)==0 then recycle(b) end
  if t==12000 then
    assert(b.received==(active and 2400/case.interval or 0))
    assert(b.stock.get_item_count()==((active or case.name=='blocked') and 24 or 0))
    log('TG_BENCH_OK '..case.name..' '..case.interval..' received='..b.received)
  end
end)
