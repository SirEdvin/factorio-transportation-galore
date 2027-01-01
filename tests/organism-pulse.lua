-- Only the companion can seed balances. Transfers, funding checks, sprite
-- selection, animation, removal and cold restoration run in the actual mod.
local s=require('organism-scene')
local iron,gear='iron-plate','iron-gear-wheel'
local cold=false
script.on_load(function() cold=storage.saved or false end)
local function branch(e,mode)
  local a=remote.call('tg-organism-test','branch',e.unit_number)
  assert(a and a.mode==mode,serpent.line{game.tick,mode,a})
  return a
end
local function liquid(e,name,amount,temp)
  s.near(e.add_fluid(1,{name=name,amount=amount,temperature=temp}),amount)
end
local function setup(b)
  game.forces.player.technologies['tg-organism-growth-2'].researched=true
  b.c=s.put(s.core,-40,0);b.box=s.put(s.chest,-40,6)
  b.gears=s.put(s.asm,-46,0,gear);b.idle=s.put(s.asm,-34,0,'copper-cable')
  b.f=s.put(s.core,0,0);b.tank=s.put('storage-tank',-6,0)
  b.plant=s.put('chemical-plant',6,0,'tg-probe-steam-input');b.port=s.port(b.plant,'steam')
  b.d=s.put(s.core,40,0);b.source=s.put(s.chest,34,0);b.target=s.put(s.asm,46,0,gear)
end
local function stock(b)
  for _,c in ipairs{b.c,b.f,b.d} do s.balance(c,0,0) end
  s.stock(b.box,iron,18);s.stock(b.source,iron,12);s.stock(b.target,iron,6)
  -- The steam probe also consumes water. Acid matches neither inlet.
  liquid(b.tank,'sulfuric-acid',100,15)
  b.shape=branch(b.gears,'idle').sprite
end
local function decay(b,t)
  assert(s.read(b.c).heart=='tg-organism-heart-0')
  local a=branch(b.gears,'starve')
  local u=math.min(1,(t-240)/240)
  s.near(a.rot,u*u*(3-2*u))
  assert(a.frame==0 and a.sprite==b.shape and a.changing==(t<480))
  assert(branch(b.box,'starve').rot==a.rot and branch(b.idle,'idle').red==1)
  assert(b.box.get_item_count()==18 and s.input(b.gears).is_empty() and s.read(b.c).transfer==0)
  assert(not branch(b.target,'idle').changing and b.source.get_item_count()==12)
end
local function accepted(b)
  assert(b.box.get_item_count()==12 and s.input(b.gears).get_item_count()==6)
  assert(s.read(b.c).transfer==14 and s.read(b.c).served==1)
  local a,r=b.tank.get_fluid(1),b.plant.get_fluid(b.port)
  s.near(a.amount,60);s.near(r.amount,40);s.near(a.temperature,300);s.near(r.temperature,300)
  s.near(s.read(b.f).transfer,.6)
  assert(s.read(b.f).served==1 and s.read(b.f).growth==0)
end
script.on_event(defines.events.on_tick,function(event)
  -- Grow all three six-tile spans before starting the service timeline.
  local t,b=event.tick-122,storage
  if b.saved and not cold then return end -- server may run on after saving
  if t==-120 then setup(b)
  elseif t==181 then stock(b) end
  if t>=240 and t<540 then decay(b,t) end
  if t==240 then
    branch(b.tank,'idle');branch(b.plant,'idle')
    assert(b.tank.remove_fluid(1,100).amount==100);liquid(b.tank,'steam',50,165)
  elseif t==300 then
    branch(b.tank,'idle');branch(b.plant,'idle');assert(not b.plant.get_fluid(b.port))
    liquid(b.tank,'steam',50,435)
  elseif t==360 then
    branch(b.tank,'starve');branch(b.plant,'starve')
    if not script.test_arg then b.saved=true;game.server_save('tg');log('TG_SAVED') end
  elseif t==361 then
    assert(cold or not b.saved);assert(branch(b.gears,'starve').red<.6)
  elseif t==480 then
    assert(branch(b.box,'starve').red<.18)
  elseif t==539 then
    -- Reserve four growth points to buy the replacement branch, not its cargo.
    s.balance(b.c,20,0);s.balance(b.f,1,0);s.balance(b.d,12,4)
    s.input(b.target).clear()
  elseif t==540 then
    accepted(b);assert(branch(b.box,'work').rot==1 and branch(b.gears,'work').frame==0)
    assert(s.read(b.d).transfer==6 and s.input(b.target).get_item_count()==6)
  elseif t==570 then
    accepted(b)
    for _,c in ipairs{b.c,b.d,b.f} do assert(s.read(c).heart=='tg-organism-heart-3') end
    for _,e in ipairs{b.box,b.gears,b.tank,b.plant,b.source,b.target} do assert(branch(e,'work').frame==12) end
    -- Withdraw the accepted load before destroying the
    -- receiver. No parcel lives in the pulse to return to the chest.
    b.removed=b.target.unit_number
    assert(s.input(b.target).remove{name=iron,count=6}==6);b.target.destroy()
    local removed=b.gears.set_recipe('copper-cable')
    assert(#removed==1 and removed[1].name==iron and removed[1].count==6,serpent.line(removed))
    assert(b.plant.remove_fluid(b.port,40).amount==40)
    assert(b.tank.remove_fluid(1,60).amount==60);liquid(b.tank,'steam',100,165)
  elseif t==573 then
    assert(not remote.call('tg-organism-test','branch',b.removed))
    assert(branch(b.gears,'work').rot==0 and branch(b.plant,'work').rot==0)
  elseif t==600 then
    for _,e in ipairs{b.box,b.gears,b.tank,b.plant,b.source} do assert(not branch(e,'idle').changing) end
    assert(b.source.get_item_count()==6 and s.read(b.d).transfer==6 and s.read(b.d).growth==4)
    assert(b.box.get_item_count()==12 and s.read(b.c).transfer==14)
    assert(not b.plant.get_fluid(b.port) and b.tank.get_fluid(1).amount==100);s.near(s.read(b.f).transfer,.6)
    b.gears.set_recipe(gear);b.target=s.put(s.asm,44,0,gear)
    liquid(b.tank,'steam',100,435)
  elseif t==660 then
    assert(s.input(b.gears).get_item_count()==6 and b.box.get_item_count()==6 and s.read(b.c).transfer==8)
    assert(s.input(b.target).get_item_count()==6 and b.source.get_item_count()==0 and s.read(b.d).transfer==0)
    assert(s.read(b.d).growth==0 and branch(b.target,'work').parent==b.d.unit_number)
    assert(b.plant.get_fluid(b.port).amount==40 and b.tank.get_fluid(1).amount==160);s.near(s.read(b.f).transfer,.2)
    s.interval(5)
  elseif t==690 or t==750 or t==810 or t==870 or t==930 then
    assert(s.read(b.c).heart=='tg-organism-heart-3' and s.read(b.f).heart=='tg-organism-heart-3')
    assert(branch(b.gears,'work').frame==12 and branch(b.plant,'work').frame==12)
    if t==690 then s.hold(b.d,true) end
    if t>690 then assert(s.read(b.d).heart=='tg-organism-heart-0') end
    assert(s.read(b.c).transfer==8);s.near(s.read(b.f).transfer,.2)
  elseif t==720 or t==780 or t==840 or t==900 then
    assert(s.read(b.c).heart=='tg-organism-heart-0' and s.read(b.f).heart=='tg-organism-heart-0')
    assert(branch(b.gears,'work').frame==0 and branch(b.plant,'work').frame==0)
  elseif t==960 then
    assert(s.read(b.c).heart=='tg-organism-heart-0' and s.read(b.f).heart=='tg-organism-heart-0')
    assert(branch(b.gears,'idle').sprite==b.shape and not branch(b.plant,'idle').changing)
    assert(s.read(b.c).transfer==8);s.near(s.read(b.f).transfer,.2)
    if script.test_arg then log('TG_DELIVERED pulse, starvation, refusal, removal, recovery');script.finish_test(true) end
  end
end)
