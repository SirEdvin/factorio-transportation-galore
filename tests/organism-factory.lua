-- Production comparisons on the unmodified ZIP. Only the supply boundaries
-- change after construction; no filling, draining or counting scripted crafts.
local s=require('organism-scene')
local d=defines.direction
local iron,copper,steel='iron-plate','copper-plate','steel-plate'
local gear,pack,acid='iron-gear-wheel','automation-science-pack','sulfuric-acid'
local asm='assembling-machine-1'
local function site(name,x,y)
  local b={name=name,devices={}}
  local function at(kind,dx,dy,recipe,dir)
    local e=s.put(kind,x+dx,y+dy,recipe)
    if dir then e.direction=dir end
    if recipe or e.type=='inserter' then b.devices[#b.devices+1]=e end
    return e
  end
  return b,at
end
local function grid(b,at,x,y)
  at('substation',x,y)
  local g=at('electric-energy-interface',x,y+(b.tank and -3 or 3))
  g.power_production=0;g.power_usage=0;g.electric_buffer_size=2000000000;g.energy=2000000000
  b.grid=g
end
local function energy(b)
  local n=b.grid.energy;assert(n>0)
  for _,e in ipairs(b.devices) do
    assert(e.electric_network_id==b.grid.electric_network_id,b.name..' '..e.name..serpent.line(e.position))
    n=n+e.energy
  end
  return n
end
local function science(name,x)
  local b,at=site(name,x,-32)
  local example=name=='example'
  b.gears=at(asm,example and 0 or 10,example and -4 or 0,gear)
  local endx=example and 4 or 14
  b.machine=at(asm,endx,0,pack)
  at('inserter',endx,2,nil,d.north);b.out=at(s.chest,endx,3)
  b.iron=at(s.chest,example and -4 or name=='compact' and 7 or 0,0)
  b.copper=example and b.iron or at(s.chest,17,0)
  s.stock(b.iron,iron,example and 10 or 500);s.stock(b.copper,copper,example and 5 or 250)
  if example then at(s.core,0,0)
  elseif name=='roots' then at(s.core,4,3)
  else
    if name=='belt' then
      at('inserter',1,0,nil,d.west)
      for i=2,7 do at('transport-belt',i,0,nil,d.east) end
    end
    at('inserter',8,0,nil,d.west);at('inserter',12,0,nil,d.west);at('inserter',16,0,nil,d.east)
  end
  grid(b,at,example and -3 or 8,4)
  return b
end
local function battery(name,x)
  local b,at=site(name,x,8)
  local example=name=='acid'
  local px,py=example and 4 or 2,example and 0 or 10
  b.tank=at('storage-tank',example and -4 or 0,0)
  assert(b.tank.add_fluid(1,{name=acid,amount=25000,temperature=25})==25000)
  b.machine=at('chemical-plant',px,py,'battery')
  if name=='pipe' then
    for y=2,8 do at('pipe',1,y) end
  else at(s.core,0,example and 0 or 5) end
  if example then b.producer=at('chemical-plant',0,5,acid) end
  for i,item in ipairs{iron,copper} do
    local y=py+i-1
    local arm=at('inserter',px+2,y,nil,d.east)
    if i==2 then b.feed=arm end
    for j=3,21 do at('transport-belt',px+j,y,nil,d.west) end
    at('inserter',px+22,y,nil,d.east);s.stock(at(s.chest,px+23,y),item,600)
  end
  at('inserter',px,py+2,nil,d.north);b.out=at(s.chest,px,py+3)
  grid(b,at,px+4,py-3);at('substation',px+20,py-3)
  return b
end
-- Six steel chest assemblers demand 48 plates/s. Compare the same crafts
-- with three dedicated fast input arms per assembler, no capacity research.
local function load(name,x)
  local b,at=site(name,x,37)
  b.stock={};b.outputs={}
  if name=='shared' then at(s.core,-2,0);b.stock[1]=at(s.chest,2,0) end
  for _,y in ipairs{-4,4} do for i=-7,7,7 do
    at(asm,i,y,s.chest)
    at('fast-inserter',i,y+2,nil,d.north);b.outputs[#b.outputs+1]=at(s.chest,i,y+3)
    if name=='dedicated' then for j=i-1,i+1 do
      at('fast-inserter',j,y-2,nil,d.north);b.stock[#b.stock+1]=at(s.chest,j,y-3)
    end end
  end end
  at('substation',-5,0);grid(b,at,4,0)
  return b
end
local function sum(list,item)
  local n=0
  for _,e in ipairs(list) do n=n+e.get_item_count(item) end
  return n
end
local function build(b)
  local f=game.forces.player
  for _,n in ipairs{pack,'battery','sulfur-processing','steel-processing',s.core} do f.technologies[n].researched=true end
  b.cells={science('roots',-85),science('belt',-40),science('compact',5),science('example',55),
    battery('vines',-85),battery('pipe',-30),battery('acid',30)}
  b.loads={load('shared',-85),load('dedicated',-35)}
  local ids={}
  for _,group in ipairs{b.cells,b.loads} do for _,a in ipairs(group) do
    local id=a.grid.electric_network_id;assert(id and not ids[id],a.name);ids[id]=true
  end end
end
local function run(a,t)
  local made=a.machine.products_finished
  local out=a.out.get_item_count(a.tank and 'battery' or pack)
  if not a.first and (a.machine.crafting_progress>0 or made>0) then a.first=t end
  if not a.arrived then
    local received=a.tank and a.machine.get_fluid_count(acid)>0 or not a.tank and s.input(a.machine).get_item_count(gear)>0
    if received or a.first then a.arrived=t end
  end
  if not a.receipt and out>0 then a.receipt=t end
  if t==6000 then
    log('TG_START '..a.name..' '..serpent.line{a.arrived,a.first,a.receipt,made,out})
    assert(out>0 and a.receipt and a.arrived and a.first,a.name)
    a.initial=energy(a);a.start=out;a.made=made
    if a.producer then
      s.stock(a.producer,iron,10);s.stock(a.producer,'sulfur',50)
      a.water=s.port(a.producer,'water')
    end
  elseif t==7200 and a.producer then
    assert(a.producer.products_finished>0);a.level=a.tank.get_fluid_count(acid);a.before=made
  elseif t==9600 then
    local amount=out-a.start
    log('TG_WINDOW '..a.name..' delivered='..amount..' crafts='..(made-a.made)..' backlog='..(made-out)..' joules='..(a.initial-energy(a)))
    if a.name=='example' then assert(out==5 and a.iron.get_item_count()==0);return end
    assert(amount==(a.tank and 15 or 6) and amount==made-a.made,a.name)
    if a.producer then
      assert(made>a.before and a.level==a.tank.get_fluid_count(acid));log('TG_ACID '..a.level..' '..(made-a.before))
    end
    a.cut=out
    if a.tank then assert(a.feed.order_deconstruction('player'))
    else
      a.stock=a.copper.get_inventory(defines.inventory.chest).remove{name=copper,count=250}
      assert(a.stock>0)
    end
  elseif a.name~='example' then
    if t==13200 then a.drained=out;assert(made==out and out>a.cut,a.name)
    elseif t==15000 then
      assert(made==a.drained and out==a.drained,a.name)
      if a.tank then a.feed.cancel_deconstruction('player') else s.stock(a.copper,copper,a.stock) end
    elseif t==17400 then
      assert(out>a.drained,a.name);log('TG_RECOVERY '..a.name..' '..serpent.line{a.cut,a.drained,out})
    end
  end
  if a.water and t<9600 and t%60==0 and a.producer.get_fluid_count('water')<100 then
    assert(a.producer.add_fluid(a.water,{name='water',amount=100,temperature=15})==100)
  end
end
script.on_event(defines.events.on_tick,function(event)
  local b,t=storage,event.tick-2
  if t<0 then return end
  if t==0 then build(b);game.speed=64 end
  if t==4200 and not script.test_arg then game.server_save('tg');log('TG_SAVED') end
  if t>4200 and not script.test_arg then return end
  for _,a in ipairs(b.cells) do run(a,t) end
  for _,a in ipairs(b.loads) do
    if t==5400 then for _,e in ipairs(a.stock) do s.stock(e,steel,4320/#a.stock) end
    elseif t==6000 then a.start=sum(a.outputs,s.chest);a.before=sum(a.stock,steel);a.initial=energy(a)
    elseif t==9600 then
      a.total=sum(a.outputs,s.chest)-a.start
      log('TG_LOAD '..a.name..' chests='..a.total..' steel='..(a.before-sum(a.stock,steel))..' joules='..(a.initial-energy(a)))
      assert(a.total>0 and sum(a.stock,steel)>0)
    end
  end
  if t==17400 then
    assert(b.loads[1].total<b.loads[2].total);log('TG_DELIVERED factory comparison');script.finish_test(true)
  end
end)
