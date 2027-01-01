local s=require('organism-scene')
local put,read,input,stock,near=s.put,s.read,s.input,s.stock,s.near
local core,chest,asm=s.core,s.chest,s.asm
local iron,gear,science,acid='iron-plate','iron-gear-wheel','automation-science-pack','sulfuric-acid'
local function output(e,n)
  local port=e.get_output_inventory()
  assert(port[1].set_stack{name=gear,count=n})
end
local function liquid(e,i,name,amount,temp)
  near(e.add_fluid(i,{name=name,amount=amount,temperature=temp}),amount)
end
local function amount(e,i) local f=e.get_fluid(i);return f and f.amount or 0 end
local function build(b)
  game.forces.player.technologies['tg-organism-growth-2'].researched=true
  game.forces.player.technologies[science].researched=true
  b.c=put(core,-80,0);b.iron=put(chest,-83,0);b.copper=put(chest,-77,0)
  b.gears=put(asm,-80,-4,gear);b.lab=put(asm,-80,4,science)
  b.a=put(core,-40,0);b.tank=put('storage-tank',-44,0);b.acid=put('chemical-plant',-40,5,acid)
  b.battery=put('chemical-plant',-36,0,'battery');b.plate=put(chest,-36,3)
  b.i=s.port(b.acid,acid);b.j=s.port(b.battery,acid)
  b.r=put(core,0,0);b.g1=put(asm,-6,0,gear);b.g2=put(asm,6,0,gear)
  b.stock1=put(chest,-2,4);b.stock2=put(chest,2,4);b.sink=put(asm,0,4,science)
  b.h=put(core,40,0);b.locked=put('probe-locked',37,0);b.bar=put(chest,40,-3)
  b.l1=put('linked-chest',43,0);b.l2=put('linked-chest',46,0);b.l1.link_id=5;b.l2.link_id=5
  b.steel=put('assembling-machine-3',40,4,gear)
  b.heat=put(core,80,0);b.hot=put('chemical-plant',76,0,'tg-probe-steam-output')
  b.cold=put('chemical-plant',84,0,'tg-probe-steam-input');b.o=s.port(b.hot,'steam');b.k=s.port(b.cold,'steam')
  b.f=put(core,-80,35);b.furnace=put('stone-furnace',-76,35);b.ore=put(chest,-84,35)
  b.p=put(core,-40,35);b.perish=put(chest,-44,35);b.food=put(asm,-36,35,'tg-probe-feed')
  b.prod=put(core,0,35);b.bonus=put(asm,-4,35,gear);b.new=put(asm,4,35)
  b.active=put(core,40,35);b.source=put(chest,36,35);b.craft=put(asm,40,31,gear);b.pack=put(asm,44,35,science)
  b.arm=put('inserter',44,37);b.dest=put(chest,44,38)
  b.arm.direction=defines.direction.north
  b.mixed=put(core,80,35);b.metal=put(chest,78,35);b.reservoir=put('storage-tank',84,35)
  b.big=put(asm,80,31,'tg-organism-bulk');b.small=put('chemical-plant',80,39,'battery')
  b.inlet=s.port(b.small,acid)
  b.split=put(core,-80,-35);b.partial=put(asm,-84,-35,'tg-probe-partial-gears');b.use=put(asm,-76,-35,science)
  b.flow=put(core,-40,-35);b.from=put('chemical-plant',-44,-35,'tg-probe-partial-steam')
  b.to=put('chemical-plant',-36,-35,'tg-probe-partial-consumer')
  b.outlet=s.port(b.from,'steam');b.intake=s.port(b.to,'steam')
end
local function fill(b)
  s.balance(b.c,0,0);stock(b.iron,iron,2);stock(b.copper,'copper-plate',1);output(b.gears,1)
  s.balance(b.a,0,0);liquid(b.acid,b.i,acid,50);liquid(b.tank,1,acid,100)
  output(b.g1,3);output(b.g2,3);stock(b.stock1,gear,3);stock(b.stock2,gear,3)
  stock(b.locked,iron,18);stock(b.bar,iron,9);b.bar.get_inventory(defines.inventory.chest).set_bar(1)
  stock(b.l1,iron,3);assert(b.l2.get_item_count(iron)==3)
  liquid(b.hot,b.o,'steam',50,165);stock(b.ore,'iron-ore',15)
  b.slot=b.perish.get_inventory(defines.inventory.chest)[1]
  if script.feature_flags.quality then
    game.forces.player.unlock_quality('rare');assert(b.slot.set_stack{name='nutrients',quality='rare',count=8});b.slot.spoil_tick=4000
  else stock(b.perish,iron,8) end
  assert(b.bonus.get_module_inventory().insert{name='productivity-module',count=1}==1)
  b.bonus.bonus_progress=.99;stock(b.bonus,iron,2);b.old=read(b.prod)
  stock(b.source,iron,10);stock(b.source,'copper-plate',5)
  stock(b.metal,iron,160);liquid(b.reservoir,1,acid,100)
  s.balance(b.split,0,0);output(b.partial,1)
  s.balance(b.flow,0,0);liquid(b.from,b.outlet,'steam',60,400)
end
local function first(b)
  assert(input(b.use).get_item_count(gear)==1);near(read(b.split).growth,.5);near(read(b.split).transfer,1.2)
  output(b.partial,1)
  near(amount(b.to,b.intake),40);near(amount(b.from,b.outlet),20)
  near(read(b.flow).growth,.2);near(read(b.flow).transfer,.48)
  b.to.remove_fluid(b.intake,40);b.to.set_recipe('tg-probe-steam-input');b.intake=s.port(b.to,'steam')
  local c=read(b.c);near(c.transfer,.4);near(c.growth,1);assert(c.served==2)
  assert(input(b.gears).get_item_count()==2 and input(b.lab).get_item_count()==2 and b.gears.get_output_inventory().is_empty())
  local a=read(b.a);near(a.transfer,.68);near(a.growth,.2);near(amount(b.battery,b.j),20)
  near(amount(b.acid,b.i),30);near(amount(b.tank,1),100)
  assert(b.g1.get_item_count()==2 and b.g2.get_item_count()==2 and b.stock1.get_item_count()==3)
  assert(input(b.sink).get_item_count()==2);input(b.sink).clear()
  assert(input(b.steel).get_item_count()==3 and b.l1.get_item_count()==0 and b.l2.get_item_count()==0)
  assert(b.bar.get_item_count()==9 and b.locked.get_item_count()==18)
  assert(b.bar.order_deconstruction('player'));b.bar.get_inventory(defines.inventory.chest).set_bar()
  near(amount(b.hot,b.o),50);near(amount(b.cold,b.k),0);liquid(b.hot,b.o,'steam',50,435)
  assert(not b.furnace.get_recipe() and input(b.furnace).is_empty());stock(b.furnace,'iron-ore',1);stock(b.furnace,'coal',1)
  if script.feature_flags.quality then
    assert(b.slot.count==8 and input(b.food).is_empty());b.food.set_recipe('tg-probe-feed','rare')
  end
  b.acid.remove_fluid(b.i,30);b.battery.remove_fluid(b.j,20)
  s.balance(b.a,1.2,0);stock(b.plate,iron,1)
  output(b.gears,1);assert(b.gears.get_output_inventory().remove{name=gear,count=1}==1)
  assert(input(b.big).get_item_count()==30 and amount(b.small,b.inlet)==0)
end
script.on_event(defines.events.on_tick,function(event)
  local t,b=event.tick-2,storage
  if t==0 then build(b)
  elseif t==360 then fill(b)
  elseif t==420 then first(b)
  elseif t==480 then
    assert(input(b.use).get_item_count(gear)==2);near(read(b.split).growth,1);near(read(b.split).transfer,2.4)
    near(amount(b.to,b.intake),20);near(read(b.flow).growth,.35);near(read(b.flow).transfer,.94)
    assert(input(b.big).get_item_count()==58 and input(b.small).get_item_count(iron)==1)
    near(amount(b.small,b.inlet),20);near(read(b.mixed).transfer,5000-59.2)
    assert(b.big.order_deconstruction('player'));b.small.remove_fluid(b.inlet,20)
    local c=read(b.c);near(c.transfer,.4);near(c.growth,1);assert(c.served==0)
    near(read(b.a).transfer,0);near(read(b.a).growth,0);near(amount(b.tank,1),80)
    assert(input(b.battery).get_item_count(iron)==1);near(amount(b.battery,b.j),20)
    assert(input(b.steel).get_item_count()==3);b.bar.cancel_deconstruction('player')
    near(amount(b.cold,b.k),40);near(b.cold.get_fluid(b.k).temperature,300);near(amount(b.hot,b.o),60)
    assert(b.furnace.get_recipe() and b.ore.get_item_count()<15)
    if script.feature_flags.quality then
      local dst=input(b.food)[1];assert(dst.quality.name=='rare' and dst.spoil_tick==4000 and b.slot.spoil_tick==4000)
      assert(dst.count+b.slot.count==8)
    end
    assert(b.g1.get_item_count()==1 and b.g2.get_item_count()==1);input(b.sink).clear()
    local bonus=b.bonus
    assert(bonus.get_output_inventory().get_item_count(gear)==2 and bonus.products_finished==2 and bonus.bonus_progress<.04,
      serpent.line{bonus.get_output_inventory().get_item_count(),bonus.products_finished,bonus.bonus_progress,bonus.productivity_bonus,bonus.crafting_progress})
    near(read(b.prod).transfer,b.old.transfer);near(read(b.prod).growth,b.old.growth)
    b.new.set_recipe(science);s.balance(b.prod,9999,199.5)
    b.lab.set_recipe('copper-cable');output(b.gears,1)
  elseif t==540 then
    assert(input(b.big).get_item_count()==58 and input(b.small).get_item_count(iron)==2)
    near(amount(b.small,b.inlet),20);b.big.cancel_deconstruction('player')
    assert(input(b.steel).get_item_count()==8 and b.bar.get_item_count()==4)
    assert(b.steel.get_module_inventory().insert{name='speed-module-3',count=4}==4)
    assert(input(b.new).get_item_count(gear)==2);near(read(b.prod).transfer,10000);near(read(b.prod).growth,200)
    assert(b.gears.get_output_inventory().get_item_count()==1 and read(b.c).served==0)
    b.lab.set_recipe(science);assert(b.lab.order_deconstruction('player'))
    assert(b.g1.get_item_count()==0 and b.g2.get_item_count()==0);input(b.sink).clear()
    b.cold.remove_fluid(b.k,40);b.cold.set_recipe('heavy-oil-cracking')
  elseif t==600 then
    assert(input(b.big).get_item_count()==88);near(read(b.mixed).transfer,5000-90.4)
    assert(input(b.steel).get_item_count()==12 and b.locked.get_item_count()==18)
    stock(b.bar,iron,25);assert(b.steel.get_output_inventory()[1].set_stack{name=gear,count=100})
    assert(b.stock1.get_item_count()==2 and b.stock2.get_item_count()==2)
    assert(b.gears.get_output_inventory().get_item_count()==1);b.lab.cancel_deconstruction('player')
    near(amount(b.hot,b.o),60);b.cold.set_recipe('tg-probe-steam-input');b.k=s.port(b.cold,'steam')
  elseif t==660 then
    assert(input(b.steel).get_item_count()==12);b.steel.get_output_inventory().clear()
    assert(input(b.lab).get_item_count(gear)==1);near(read(b.c).transfer,3.8)
    near(amount(b.hot,b.o),20);near(amount(b.cold,b.k),40)
    b.cold.destroy();assert(amount(b.hot,b.o)==20)
  elseif t==720 then
    assert(input(b.steel).get_item_count()==20)
    b.steel.get_inventory(defines.inventory.crafter_input).clear()
    b.bar.get_inventory(defines.inventory.chest).clear();stock(b.bar,'copper-plate',6)
    assert(b.pack.get_item_count(gear)>0 or b.pack.is_crafting())
    b.ore.get_inventory(defines.inventory.chest).clear()
  elseif t==780 then
    assert(input(b.steel).is_empty() and b.bar.get_item_count()==6)
    assert(b.bar.get_inventory(defines.inventory.chest)[1].set_stack{name=iron,count=6})
    b.blocked=read(b.h);assert(b.blocked.served==0)
  elseif t==840 then
    assert(input(b.steel).get_item_count()==6 and b.bar.get_item_count()==0)
    near(read(b.h).transfer,b.blocked.transfer-6)
    b.turn=read(b.h)
  elseif t==900 then
    local c=read(b.h);assert(c.served==0 and c.consumer==b.turn.consumer and c.transfer==b.turn.transfer)
  elseif t==1800 then
    assert(b.dest.get_item_count(science)>0 and b.source.get_item_count(science)==0,
      serpent.line{b.dest.get_item_count(),b.pack.products_finished,b.pack.get_item_count(),b.arm.pickup_target==b.pack,b.arm.drop_target==b.dest,b.pack.status,b.pack.crafting_progress,b.source.get_item_count(),read(b.active)})
    assert(not b.furnace.get_recipe());stock(b.ore,'iron-ore',5)
  elseif t==1860 then
    assert(b.ore.get_item_count()==5 and input(b.furnace).is_empty())
    log('TG_DELIVERED output only, bonus, heat, caps, zero, thresholds, furnace, science '..b.dest.get_item_count(science));script.finish_test(true)
  end
  if t>=360 then b.bonus.energy=100000;b.arm.energy=100000;b.craft.energy=100000;b.pack.energy=100000 end
end)
