-- Three unwired bays, native single-hand loading and filtered unloaders.
-- Save while both ingredients are in transit. No scripted production or cargo transfer.
local function api(k,...) return remote.call('tg-mimic-test',k,...) end
local iron,cable,chip='iron-plate','copper-cable','electronic-circuit'
local function put(name,x,y,d)
  return (assert(game.surfaces[1].create_entity{name=name,position={x+.5,y+.5},direction=d,force='player',raise_built=true},name))
end
local function arm(x,y,d,filter,slow)
  local e=put(slow and 'inserter' or 'fast-inserter',x,y,d or 12)
  e.inserter_stack_size_override=1
  if filter then e.use_filters=true;e.set_filter(1,filter);assert(e.use_filters and e.get_filter(1)) end
  return e
end
local function source(x,y,item,n)
  local e=put('steel-chest',x,y);assert(e.insert{name=item,count=n}==n);return e
end
local function bay(x,y,label)
  local e=put('tg-mimic-bay',x,y);api('name',e,label);return e
end
local function test(item,op,n) return {left={name=item,type='item'},op=op,right=n} end
local function run(x,y,rows)
  local id=api('visitor',put('tg-cargo-mimic',x,y));api('program',id,rows);api('mode',id,true);return id
end
local function grid(x,y)
  put('substation',x,y);put('electric-energy-interface',x+3,y)
end
local function gears(y,belt)
  source(6,y,iron,4000);arm(7,y,12,nil,true);arm(33,y,12,nil,true)
  local m=put('assembling-machine-1',35,y);m.set_recipe('iron-gear-wheel')
  arm(37,y);put('steel-chest',38,y)
  if belt then for x=8,32 do put('transport-belt',x,y,4) end
  else
    bay(8,y,'Plates');bay(32,y,'Gears')
    run(8,y,{{name='Gears',conditions={test(iron,'≥',20)}},{name='Plates',conditions={test(iron,'=',0)}}})
  end
  return m
end
require('courier-scene').prepare(58,44,function(f)
  for _,n in ipairs{'automation','electronics','tg-cargo-mimics'} do f.technologies[n].researched=true end
  assert(f.recipes[cable].enabled and f.recipes[chip].enabled)
  f.set_spawn_position({29.5,19.5},game.surfaces[1])
end)
local cold
script.on_load(function() cold=storage.saved end)
local function build(r)
  for _,x in ipairs{6,14,36} do grid(x,10) end
  grid(6,27);grid(36,27)
  r.home=bay(8,16,'Iron');r.winding=bay(20,16,'Cable');r.dest=bay(32,16,'Circuits')
  source(6,16,iron,3000);arm(7,16)
  r.copper=source(20,8,'copper-plate',4000);r.infeed=arm(20,9,0)
  r.winder=put('assembling-machine-2',20,11);r.winder.set_recipe(cable)
  arm(20,13,0);put('steel-chest',20,14);r.loader=arm(20,15,0)
  r.plates=arm(33,16,12,iron);put('iron-chest',34,16);arm(35,16)
  r.wires=arm(32,15,8,cable);put('iron-chest',32,14);arm(33,14);put('iron-chest',34,14);arm(35,14)
  r.m=put('assembling-machine-1',37,15);r.m.set_recipe(chip)
  arm(39,15);r.out=put('steel-chest',40,15)
  r.wires.disabled_by_script=true
  r.id=run(8,16,{{name='Cable',conditions={{station='Iron'},test(iron,'≥',100)}},
    {name='Circuits',conditions={{station='Cable'},test(cable,'≥',300)}},
    {name='Iron',conditions={test(iron,'=',0),test(cable,'=',0)}}})
  r.batch=gears(24,false);r.belt=gears(30,true);r.arrivals=0
end
-- Consecutive pairs of ticks give 30 fps. Cut only the long loading waits.
local shots={
  {2280,2580,15,14,1.8},{9660,9960,30,15,1.65},{12300,12540,36,15,2.4},
  {29940,30360,30,15,1.65},{37500,37800,36,15,2.4},
  {49620,49980,30,15,1.65},{54000,54360,23,27,1.05}
}
local function film(t,r,v,i,c,n)
  if t==1 then log('TG_FILM');game.get_player(1).teleport({29.5,20.5}) end
  if t==49600 then game.speed=1;game.auto_save('mimic-factory') end
  if t==49700 then game.speed=64 end
  if t%2~=0 then return end
  for j,shot in ipairs(shots) do
    if t>=shot[1] and t<shot[2] then
      local index=r.frames or 0
      local x,y=shot[3],shot[4]
      game.take_screenshot{surface=game.surfaces[1],position={x,y},resolution={1280,720},zoom=shot[5],
        path=string.format('%04d.png',index),show_gui=false,show_entity_info=true,force_render=true,hide_clouds=true}
      log('TG_FRAME '..serpent.line{index,t,j,x,y,shot[5],v.entity.position.x,v.entity.position.y,i,c,n,r.batch.products_finished,r.belt.products_finished})
      r.frames=index+1;return
    end
  end
end
script.on_event(defines.events.on_tick,function(event)
  local t,r=event.tick,storage
  if t<1 or r.done or r.saved and not cold then return end
  if t==1 then build(r);game.speed=64;r.filming=not game.is_multiplayer() and not script.test_arg end
  if t%6000==0 then log('TG_FACTORY '..serpent.line{t,r.arrivals,r.winder.products_finished,r.m.products_finished,api('state',r.id).status}) end
  assert(t<155000,'factory stalled')
  local v=api('state',r.id)
  local stock=v.pack or v.entity
  local i,c=stock.get_item_count(iron),stock.get_item_count(cable)
  local n=r.m.products_finished
  if r.filming then film(t,r,v,i,c,n) end
  if t==600 then
    assert(r.winder.products_finished>0 and i>0,serpent.line{i,c,r.infeed.status,r.infeed.energy,r.winder.status,r.winder.energy,r.copper.get_item_count(),r.winder.get_item_count()})
  end
  if v.pack and v.booked==r.dest then
    assert(i==100 and c==300,serpent.line{i,c})
    if not r.filming and not r.saved and v.entity.position.x>=23 then
      assert(n==0);r.saved=t;game.speed=1;game.server_save('tg');log('TG_SAVED mixed '..t);return
    end
  end
  if v.bay==r.dest then
    if not r.here then
      assert(i==100 and c==300);r.here=true;r.arrivals=r.arrivals+1
      log('TG_MIX arrival '..serpent.line{t,r.arrivals,i,c,n})
    end
    if r.arrivals==1 and i==0 and r.wires.disabled_by_script then
      assert(c==300 and n==0);r.wires.disabled_by_script=false;log('TG_IRON_FIRST '..t)
    elseif r.arrivals==2 and c==0 and r.plates.disabled_by_script then
      assert(i==100 and n==100);r.plates.disabled_by_script=false;log('TG_CABLE_FIRST '..t)
    end
  elseif r.here then
    assert(i==0 and c==0 and v.booked==r.home);r.here=false
    if r.arrivals==1 then
      r.plates.disabled_by_script=true;api('name',r.dest,'Offline');log('TG_BREAK '..t)
    end
  end
  if r.arrivals==1 and v.bay==r.winding and c>=300 and not r.fixed then
    assert(i==100 and not v.booked)
    if not r.stall then
      assert(n==100 and r.out.get_item_count(chip)==100);r.stall=t;r.before=r.belt.products_finished
      r.loader.disabled_by_script=true
      log('TG_STALL '..t)
    elseif t==r.stall+900 then
      assert(n==100 and r.belt.products_finished>r.before and c==300)
      r.fixed=t;api('name',r.dest,'Circuits');log('TG_REPAIR '..t)
    end
  end
  if r.fixed and v.bay==r.dest then r.loader.disabled_by_script=false end
  if r.arrivals==3 and r.out.get_item_count(chip)==300 then
    assert((cold or r.filming) and r.fixed and n==300 and r.belt.products_finished>r.batch.products_finished and r.batch.products_finished>0)
    assert(game.surfaces[1].count_entities_filtered{type='item-entity'}==0)
    log('TG_DELIVERED '..serpent.line{t,n,r.batch.products_finished,r.belt.products_finished});r.done=true
    if r.filming then game.speed=1 else script.finish_test(true) end
  end
end)
