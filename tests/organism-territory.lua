-- The observer is injected into the disposable smoke copy, never the player ZIP.
local check=require('profile')
local territory=require('__transportation-galore__.factory-organism.territory')
local core,chest,machine='tg-factory-organism','steel-chest','assembling-machine-2'
local function read(e) return remote.call('tg-organism-test','read',e.unit_number) end
local function owner(e) return remote.call('tg-organism-test','owner',e.unit_number) end
local function hold(e,key,v) remote.call('tg-organism-test','hold',e.unit_number,key,v) end
local function put(name,x,y,f,s)
  return assert((s or game.surfaces[1]).create_entity{name=name,force=f or 'player',position={x+.5,y+.5},raise_built=true})
end
local function prepare(s,xmin,xmax,ymin,ymax)
  s.request_to_generate_chunks({0,0},5);s.force_generate_chunk_requests()
  local tiles={}
  for x=xmin,xmax do for y=ymin,ymax do tiles[#tiles+1]={name='stone-path',position={x,y}} end end
  s.set_tiles(tiles,true,true,true)
  for _,e in pairs(s.find_entities_filtered{area={{xmin,ymin},{xmax,ymax}},type={'tree','resource','simple-entity','cliff'}}) do e.destroy() end
end
script.on_init(function()
  check();remote.call('freeplay','set_skip_intro',true);remote.call('freeplay','set_disable_crashsite',true)
  prepare(game.surfaces[1],-110,120,-44,50)
  log('TG_SCENE_READY')
end)
local function build(b)
  game.forces.player.technologies['tg-organism-growth-1'].researched=true
  local s=game.surfaces[1]
  local f=game.create_force('fast')
  b.a=put(core,-80,0);b.b=put(core,-64,0);b.prize=put(chest,-72,0)
  b.id=b.a.unit_number
  b.root=put(core,-40,0);b.close=put(machine,-37,0);b.far=put(chest,-24,0);b.last=put(machine,-8,0)
  b.private=put('tg-biter-nest',-40,5);b.enemy=put(chest,-40,-4,'enemy')
  b.ghost=assert(s.create_entity{name='entity-ghost',inner_name=chest,position={-39.5,3.5},force='player',raise_built=true})
  b.chain=put(core,0,40);b.boxes={}
  for i=1,7 do b.boxes[i]=put(chest,i*16,40) end
  b.change=put(core,-95,40,f);b.goal=put(chest,-85,40,f)
  b.bridge=put(core,30,0);b.left=put(chest,42,-5);b.right=put(chest,42,5);b.branch=put(chest,54,0)
  b.sink=put(machine,27,0);b.sink.set_recipe('iron-gear-wheel')
  assert(b.branch.insert{name='iron-plate',count=19}==19)
  b.cancel=put(core,-45,40);b.bad=put(chest,-37,40)
  b.diag=put(core,85,0);b.corner=put(chest,95,13)
  assert(territory.reaches({x=0,y=0},{x=9.6,y=12.8}) and not territory.reaches({x=0,y=0},{x=9.6001,y=12.8}))
  assert(b.corner.teleport({85.5+2458/256,.5+3277/256},nil,true,false))
  assert(not territory.reaches(b.diag.position,b.corner.position))
  local extra=game.create_surface('extra');prepare(extra,-8,12,-8,8)
  b.extra=put(core,0,0,nil,extra);b.extraId=b.extra.unit_number;b.second=put(chest,4,0,nil,extra)
  local a=read(b.a);assert(a.growth==100 and a.transfer==5000 and not a.target)
end
script.on_event(defines.events.on_tick,function(event)
  local t,b=event.tick-2,storage
  if t==0 then build(b)
  elseif t==1 then
    assert(read(b.root).target==b.far.unit_number and not owner(b.close))
    assert(read(b.a).target==b.prize.unit_number and read(b.b).target==b.prize.unit_number)
    assert(not read(b.diag).target)
  elseif t==31 then
    local c=read(b.change);assert(c.steps==31 and c.paid==1 and c.growth==99)
    hold(b.change,'expand',true);b.bad.destroy();b.replacement=put(chest,-37,40)
  elseif t==32 then
    local c=read(b.cancel);assert(c.target==b.replacement.unit_number and c.steps==2 and c.growth==97)
  elseif t==90 then
    local c=read(b.change);assert(c.steps==31 and c.growth==99)
    hold(b.change,'expand',false);game.forces.fast.technologies['tg-organism-growth-1'].researched=true
    assert(not read(b.diag).target and b.corner.teleport({85.5+2457/256,.5+3277/256},nil,true,false))
  elseif t==91 then
    assert(read(b.change).steps==33 and read(b.change).growth==99 and read(b.diag).target==b.corner.unit_number)
    game.forces.fast.technologies['tg-organism-growth-2'].researched=true
  elseif t==92 then assert(read(b.change).steps==37 and read(b.change).growth==99)
  elseif t==121 then
    assert(owner(b.second)==b.extraId);game.delete_surface('extra')
  elseif t==232 then assert(not owner(b.goal))
  elseif t==233 then assert(owner(b.goal)==b.change.unit_number and read(b.change).growth==90)
  elseif t==239 then assert(not owner(b.prize))
  elseif t==240 then
    assert(owner(b.prize)==b.id and not next(read(b.b).members))
    assert(not remote.call('tg-organism-test','read',b.extraId));b.a.destroy()
  elseif t==244 then assert(not owner(b.prize) and read(b.b).target==b.prize.unit_number)
  elseif t==480 then assert(owner(b.far)==b.root.unit_number and not owner(b.close))
  elseif t==490 then assert(owner(b.prize)==b.b.unit_number)
  elseif t==570 then
    assert(owner(b.corner)==b.diag.unit_number and read(b.diag).growth==84)
    assert(owner(b.close)==b.root.unit_number and not owner(b.last))
    assert(b.corner.teleport({109.5,.5},nil,true));assert(not owner(b.corner))
    b.clone=assert(b.corner.clone{position={89.5,.5},force='player',surface=b.diag.surface})
    assert(b.clone.valid and not owner(b.clone))
  elseif t==700 then assert(owner(b.clone)==b.diag.unit_number);b.clone.force='enemy'
  elseif t==770 then assert(not owner(b.clone));b.clone.force='player'
  elseif t==1000 then assert(owner(b.clone)==b.diag.unit_number)
  elseif t==1060 then
    assert(owner(b.last)==b.root.unit_number and not owner(b.enemy) and not owner(b.private))
    assert(b.ghost.valid and not read(b.root).target)
  elseif t==1200 then
    assert(owner(b.branch)==b.bridge.unit_number and owner(b.left) and owner(b.right))
    b.balance=read(b.bridge).growth;assert(b.left.order_deconstruction('player'))
    assert(b.sink.get_item_count('iron-plate')==6);b.sink.get_inventory(defines.inventory.crafter_input).clear()
  elseif t==1201 then
    assert(owner(b.left) and owner(b.branch));b.left.cancel_deconstruction('player');assert(not b.left.to_be_deconstructed());b.left.destroy()
  elseif t==1260 then
    assert(owner(b.branch)==b.bridge.unit_number and read(b.bridge).growth==b.balance)
    assert(b.sink.get_item_count('iron-plate')==6 and read(b.bridge).served==1)
    hold(b.bridge,'run',true);b.right.destroy()
  elseif t==1263 then
    assert(not owner(b.branch) and b.branch.get_item_count('iron-plate')==7)
    b.right=put(chest,42,5);assert(not owner(b.right));hold(b.bridge,'run',false)
  elseif t==1264 then assert(read(b.bridge).growth==b.balance-1 and not owner(b.right))
  elseif t==2050 then assert(owner(b.branch)==b.bridge.unit_number and read(b.bridge).growth==b.balance-26)
  elseif t==3000 or t==3300 then
    local c=read(b.chain)
    assert(c.growth==0 and c.target==b.boxes[7].unit_number and c.steps==240 and c.paid==4)
    for i=1,6 do assert(owner(b.boxes[i])==b.chain.unit_number) end
    assert(not owner(b.boxes[7]))
    if t==3300 then log('TG_DELIVERED race, reach, topology, research, starvation');script.finish_test(true) end
  end
end)
