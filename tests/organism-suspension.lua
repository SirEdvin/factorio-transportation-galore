-- Disable a populated territory with a paid tip and a partly earned service
-- window. Cut its bridge and run both vanilla production and a sibling route.
local s=require('organism-scene')
local witness=require('courier-scene').witness
local enabled=settings.startup['tg-enable-factory-organism'].value
local ids=defines.wire_connector_id
local gear,iron='iron-gear-wheel','iron-plate'
local function save(stage)
  storage.stage=stage;storage.start=game.tick;game.server_save('tg');log('TG_SAVED '..stage)
end
local function signal(b,l)
  return b.reader.get_signal({type='virtual',name='signal-'..l},ids.circuit_red)
end
local function setup(b)
  game.forces.player.technologies['tg-organism-growth-2'].researched=true
  b.c=s.put(s.core,-60,0);b.box=s.put(s.chest,-64,0);b.gears=s.put(s.asm,-60,5,gear)
  b.bridge=s.put(s.chest,-45,0);b.island=s.put('storage-tank',-30,0)
  assert(b.island.add_fluid(1,{name='water',amount=713})==713)
  b.reader=s.put('small-electric-pole',-60,-4)
  assert(b.c.get_wire_connector(ids.combinator_output_red,true).connect_to(b.reader.get_wire_connector(ids.circuit_red,true)))
  s.set(b.c,'report',true);witness(game.surfaces[1],b)
end
local function same(c,b,offset)
  local x=b.before
  assert(c.transfer==x.transfer and c.consumer==x.consumer and c.elapsed==x.elapsed+offset and c.budget==x.budget+30*offset,serpent.line{c,x,offset})
  assert(c.target==x.target and c.steps==x.steps+4*offset and c.paid==math.ceil(c.steps/60))
  assert(c.growth==x.growth-(c.paid-x.paid))
end
local loaded
script.on_load(function() loaded=storage.stage end)
script.on_event(defines.events.on_tick,function(event)
  local b=storage;local t=event.tick-(b.start or 0)
  if b.stage~=loaded or t<1 then return end
  if not loaded then
    if t<2 then return end
    if not enabled then
      assert(script.test_arg=='disabled' and not prototypes.item[s.core].place_result)
      log('TG_DELIVERED unavailable');script.finish_test(true);return
    end
    if t==2 then setup(b)
    elseif t==630 then
      local c=s.read(b.c);assert(c.members[b.island.unit_number] and c.members[b.gears.unit_number],serpent.line(c))
      b.next=s.put(s.chest,-74,0);s.stock(b.box,iron,14);s.balance(b.c,51.25,43.5)
    elseif t==681 then
      local c=s.read(b.c);assert(c.steps>0 and c.served==1 and c.transfer==45.25 and signal(b,'R')==1)
      assert(s.input(b.gears).get_item_count()==6 and b.box.get_item_count()==8)
      b.before=c;save('live')
    end
  elseif loaded=='live' then
    assert(not enabled and not b.c.operable and b.box.get_item_count()==8)
    local c=s.read(b.c);same(c,b,0);assert(c.served==0)
    if t==1 then
      assert(b.bridge.destroy());s.stock(b.input,'copper-plate',30);b.drive.energy=20000
      s.put('electric-energy-interface',-65,8);b.power=s.put('substation',-62,9)
    elseif t==240 then
      assert(signal(b,'G')==0 and signal(b,'R')==0 and signal(b,'T')==0)
      assert(b.output.get_item_count('copper-plate')==30 and b.drive.energy==0 and b.bucket.get_item_count()==0)
      assert(not c.members[b.island.unit_number] and b.island.get_fluid_count('water')==713)
      assert(b.gears.get_output_inventory().get_item_count(gear)==3 and s.input(b.gears).is_empty())
      b.power.destroy();save('off')
    end
  else
    assert(loaded=='off' and enabled and b.c.operable and script.test_arg=='restored')
    local c=s.read(b.c);local due=60-b.before.elapsed
    assert(not c.members[b.island.unit_number] and c.members[b.box.unit_number] and c.members[b.gears.unit_number])
    assert(b.output.get_item_count('copper-plate')==30 and b.island.get_fluid_count('water')==713)
    if t<due then same(c,b,t);assert(b.box.get_item_count()==8 and c.served==0)
    elseif t==due then
      -- Three gears in the output close the inserter demand gate. Drain them
      -- after the first due pass, then check the next one rather than forcing it.
      assert(c.transfer==45.25 and c.served==0 and c.elapsed==0 and b.box.get_item_count()==8,serpent.line(c))
      b.drain=s.put(s.chest,-95,-30)
      assert(b.drain.get_inventory(defines.inventory.chest)[1].swap_stack(b.gears.get_output_inventory()[1]))
    elseif t==due+60 then
      assert(c.transfer==39.25 and c.served==1 and c.elapsed==0 and b.box.get_item_count()==2,serpent.line(c))
      assert(s.input(b.gears).get_item_count()==6)
    elseif t==due+66 then
      -- The paid tip reaches the second chest during the retry window.
      assert(c.members[b.next.unit_number] and not c.target)
      assert(signal(b,'T')==39 and signal(b,'R')==1 and signal(b,'S')==2)
      assert(b.drain.get_item_count(gear)==3 and c.transfer==39.25 and b.box.get_item_count()==2)
      log('TG_DELIVERED suspended, cut, crafted 3, brigade delivered 30, blocked at +'..due..', delivered at +'..(due+60));script.finish_test(true)
    end
  end
end)
