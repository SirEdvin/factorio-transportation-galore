-- Distances are measured between the loading and unloading tiles, not the arms.
local function api(k,...) return remote.call('tg-mimic-test',k,...) end
local iron,gear='iron-plate','iron-gear-wheel'
local function put(name,x,y,d)
  return (assert(game.surfaces[1].create_entity{name=name,position={x+.5,y+.5},direction=d,force='player',raise_built=true}))
end
require('courier-scene').prepare(112,100,function(f)
  f.technologies['automation'].researched=true;f.technologies['tg-cargo-mimics'].researched=true
end)
local function grid(x,y)
  put('medium-electric-pole',x,y+2)
  local g=put('electric-energy-interface',x,y+4)
  g.power_production=0;g.power_usage=0;g.electric_buffer_size=2000000000;g.energy=2000000000
  return g
end
local function energy(a)
  assert(a.g.energy>0 and a.h.energy>0 and a.load.electric_network_id==a.g.electric_network_id
     and a.unload.electric_network_id==a.h.electric_network_id and not a.machine.electric_network_id,a.key)
  if a.feed then assert(a.feed.electric_network_id==a.h.electric_network_id) end
  return a.g.energy+a.h.energy+a.load.energy+a.unload.energy+(a.feed and a.feed.energy or 0)
end
local function build(name,y,slow)
  local buffered=name=='buffered'
  local a={key=name..(slow and '-paced' or '-clear'),slow=slow,src=put('iron-chest',6,y),load=put('inserter',7,y,12),
    unload=put('inserter',99,y,12),g=grid(4,y),h=grid(buffered and 98 or 96,y),
    machine=put('assembling-machine-1',buffered and 103 or 101,y),drained=0,returns=0}
  if buffered then
    a.bin=put('iron-chest',100,y);a.feed=put('inserter',101,y,12);a.feed.inserter_stack_size_override=1
    a.bin.get_inventory(defines.inventory.chest).set_bar(2)
  end
  a.machine.set_recipe(gear);a.machine.disabled_by_script=slow
  a.load.inserter_stack_size_override=1;a.unload.inserter_stack_size_override=1
  if name=='mimic' or buffered then
    local function stop(x,label)
      local e=put('tg-mimic-bay',x,y);api('name',e,label..y);return e
    end
    a.home=stop(8,'Plates');a.dest=stop(98,'Gears')
    a.id=api('visitor',put('tg-cargo-mimic',8,y))
    local function rule(label,op,n)
      return {name=label..y,conditions={{left={name=iron,type='item'},op=op,right=n}}}
    end
    api('program',a.id,{rule('Gears','≥',20),rule('Plates','=',0)});api('mode',a.id,true)
  else
    for x=8,98 do put(name,x,y,4) end
  end
  return a
end
local function tick(a,t)
  local m=a.machine;m.energy=m.electric_buffer_size
  a.drained=a.drained+m.get_output_inventory().remove{name=gear,count=10}
  local n=m.products_finished
  if t==0 then assert(a.src.insert{name=iron,count=20}==20) end
  -- First lot is exactly 20. Keep the same stock available to all three lanes thereafter.
  if t==1600 then assert(a.src.get_item_count()==0);assert(a.src.insert{name=iron,count=2000}==2000) end
  if a.slow then
    if t>0 and t%480==0 then m.disabled_by_script=false end
    if n>(a.prev or 0) then m.disabled_by_script=true end
  end
  if n>(a.prev or 0) then
    if a.last and t>24000 then a.gap=math.max(a.gap or 0,t-a.last) end
    a.last=t;a.prev=n
  end
  if not a.first and (m.get_item_count(iron)>0 or m.crafting_progress>0 or n>0) then a.first=t end
  if a.id then
    local v=api('state',a.id)
    if v.bay==a.dest then a.away=true
    elseif v.bay==a.home and a.away then
      assert(v.entity.get_item_count(iron)==0);a.away=false;a.returns=a.returns+1;a.back=a.back or t
    end
  end
  if t==24000 then
    a.start=energy(a);a.before=n;a.rounds=a.returns;a.stock=a.src.get_item_count(iron)
  end
  if t==120000 then
    local useful=2*(n-a.before);local joules=a.start-energy(a)
    assert(useful>0 and joules>0 and a.drained>=n-1 and (not a.id or a.returns>a.rounds))
    log('TG_RATE '..a.key..' first='..a.first..' back='..(a.back or 0)..' gears='..(n-a.before)..' joules='..joules..' gap='..a.gap..' returns='..(a.returns-a.rounds)..' drawn='..(a.stock-a.src.get_item_count(iron)))
  end
end
script.on_event(defines.events.on_tick,function(event)
  if event.tick==1 then
    local list,ids={},{}
    for i=1,8 do
      local a=build(({'mimic','transport-belt','fast-transport-belt','buffered'})[(i-1)%4+1],i*12,i>4)
      for _,e in ipairs{a.g,a.h} do local id=e.electric_network_id;assert(id and not ids[id]);ids[id]=true end
      list[i]=a
    end
    storage.list=list
  end
  local t=event.tick-120
  if t<0 then return end
  for _,a in ipairs(storage.list) do tick(a,t) end
  if t==120000 then log('TG_DELIVERED');script.finish_test(true) end
end)
