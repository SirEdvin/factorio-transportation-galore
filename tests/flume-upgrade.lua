local check=require('profile')
local pump,advanced='tg-flume-pump','tg-flume-advanced-pump'
local engineering,lubrication='tg-flume-pump-engineering','tg-flume-lubricant'
local steel,crates='tg-flume-steel-crate','tg-steel-flume-crates'
local function price(f)
  local bill={['iron-plate']=0,['copper-plate']=0,wood=0}
  local function buy(name,count)
    if bill[name] then bill[name]=bill[name]+count;return end
    local recipe=assert(f.recipes[name])
    assert(#recipe.products==1 and recipe.products[1].name==name)
    local crafts=math.ceil(count/recipe.products[1].amount)
    for _,v in pairs(recipe.ingredients) do buy(v.name,crafts*v.amount) end
  end
  for _,id in ipairs{'tg-flume-loader','tg-flume-collector'} do
    assert(not prototypes.entity[id] and not prototypes.item[id] and not prototypes.recipe[id] and not f.recipes[id])
  end
  buy(pump,1)
  local machines=bill['iron-plate']
  buy('tg-flume-channel',207);buy('tg-flume-crate',52);buy('pipe',5);buy('offshore-pump',1)
  assert(bill['iron-plate']==345 and machines>345/2 and bill['copper-plate']==18 and bill.wood==26,serpent.line(bill))
  local parts={}
  for _,v in pairs(f.recipes[advanced].ingredients) do parts[v.name]=v.amount end
  assert(parts[pump]==1 and parts['electric-engine-unit']==2 and parts['advanced-circuit']==4)
  log('TG_PRICE machines='..machines..' total='..serpent.line(bill))
end
script.on_init(function()
  check()
  local s=game.surfaces[1]
  s.request_to_generate_chunks({0,0},2);s.force_generate_chunk_requests()
  local tiles={}
  for x=-24,24 do for y=-12,12 do tiles[#tiles+1]={name='stone-path',position={x,y}} end end
  s.set_tiles(tiles,true,true,true)
  for _,e in pairs(s.find_entities_filtered{area={{-24,-12},{25,13}},type={'tree','resource','simple-entity'}}) do e.destroy() end
  log('TG_SCENE_READY')
end)
local function build(s,f,x)
  local function at(name,dx,y,d)
    return assert(s.create_entity{name=name,position={x+dx+.5,y+.5},direction=d or 0,force=f,raise_built=true})
  end
  at('electric-energy-interface',-4,5);at('substation',0,5)
  local port=at('roboport',4,6)
  assert(port.get_inventory(defines.inventory.roboport_robot).insert{name='construction-robot',count=16}==16)
  local chest=at('passive-provider-chest',7,6)
  assert(chest.insert{name=advanced,count=1}==1)
  local depot=at('storage-chest',7,7)
  if f.name=='player' then storage.depot=depot end
  local function channel(i,y,d) at('tg-flume-channel',i,y,d) end
  for i=0,4 do channel(i,-1,i==4 and 8 or 4);channel(i,1,i==0 and 0 or 12) end
  channel(4,0,8)
  local pipe=at('pipe',-1,0)
  assert(pipe.add_fluid_segment_fluid(1,{name='water',amount=80})==80)
  return pipe
end
local function research(tech)
  if tech.researched then return end
  for _,pre in pairs(tech.prerequisites) do research(pre) end
  tech.researched=true
end
script.on_event(defines.events.on_robot_built_entity,function(event)
  local e=event.entity
  if e.name==advanced then
    assert(not storage[e.force.name])
    storage[e.force.name]=e
    log('TG_PUMP '..e.force.name..' '..game.tick)
  end
end)
script.on_event(defines.events.on_tick,function(event)
  local t,s,f=event.tick,game.surfaces[1],game.forces.player
  if storage.old and storage.old.valid and storage.old.custom_status.label[1]=='tg-flume.flow' then storage.water=storage.water or t end
  if storage.fluid and storage.fluid.custom_status.label[1]=='tg-flume.flow' then storage.lube=storage.lube or t end
  if t==2 then
    check();price(f)
    local other=game.create_force('fluid')
    local tech=f.technologies[crates]
    local prereqs=0
    for name,pre in pairs(tech.prerequisites) do
      assert(name=='tg-hydraulic-flumes' or name=='steel-processing')
      research(pre);research(other.technologies[name]);prereqs=prereqs+1
    end
    assert(prereqs==2 and f.recipes['tg-flume-crate'].enabled and not f.recipes[steel].enabled)
    tech.researched=true
    assert(f.recipes[steel].enabled and not other.recipes[steel].enabled and other.recipes['tg-flume-crate'].enabled)
    assert(not f.technologies[engineering].researched and not f.technologies[lubrication].researched)
    local machine=assert(s.create_entity{name='assembling-machine-1',position={-8.5,1.5},force=f})
    machine.set_recipe(steel)
    assert(machine.get_recipe().name==steel and machine.insert{name='steel-plate',count=1}==1)
    storage.machine=machine
    research(f.technologies[engineering]);research(other.technologies[lubrication])
    assert(f.recipes[advanced].enabled and not f.technologies[lubrication].researched)
    assert(other.recipes[pump].enabled and not other.recipes[advanced].enabled and not other.technologies[engineering].researched)
    assert(f.recipes['electric-engine-unit'].enabled and other.recipes.lubricant.enabled)
    storage.a=build(s,f,-14);storage.b=build(s,other,11)
    storage.old=assert(s.create_entity{name=pump,position={-13.5,.5},force=f,raise_built=true})
    assert(storage.old.prototype.next_upgrade.name==advanced)
    local v=s.find_entity('tg-flume-reserve',storage.old.position).get_inventory(defines.inventory.chest)
    assert(v.set_filter(1,nil) and v.insert{name='iron-plate',count=8}==8)
    assert(v.insert{name=steel,count=2}==2 and v.insert{name='tg-flume-crate',count=1}==1)
  elseif t==160 then
    assert(storage.machine.get_output_inventory().get_item_count(steel)==2)
    local debit=(1+math.floor((t-storage.water)/24))*24/60
    assert(math.abs(storage.a.get_fluid_segment_fluid(1).amount-32+debit)<.00001)
    assert(storage.old.order_upgrade{force=f,target=advanced})
  elseif storage.player and not storage.stamp then
    assert(not storage.old.valid)
    local reserve=s.find_entity('tg-flume-reserve',storage.player.position)
    assert(reserve.operable and reserve.get_item_count()==0)
    local inv=game.create_inventory(1)
    local bp=inv[1];bp.set_stack{name='blueprint',count=1}
    local mapping=bp.create_blueprint{surface=s,force=f,area={{-14,0},{-13,1}},include_entities=true}
    -- Script capture skips the player event. Only the requested mode belongs in the tag.
    for i,e in pairs(mapping) do
      if e==storage.player then bp.set_blueprint_entity_tag(i,'tg_flume','lubricant') end
    end
    local ghosts=bp.build_blueprint{surface=s,force='fluid',position={11.5,.5},skip_fog_of_war=true,raise_built=true}
    assert(#ghosts==1)
    inv.destroy();storage.stamp=t
  elseif storage.fluid and not storage.locked then
    assert(storage.fluid.custom_status.label[1]=='tg-flume.locked')
    storage.locked=t
  elseif storage.locked and t==storage.locked+180 then
    assert(storage.b.get_fluid_segment_fluid(1).amount==80)
    assert(storage.player.custom_status.label[1]=='tg-flume.flow')
    research(f.technologies[lubrication]);research(game.forces.fluid.technologies[engineering])
  elseif storage.locked and t==storage.locked+300 then
    assert(storage.fluid.custom_status.label[1]=='tg-flume.wrong')
    assert(storage.b.remove_fluid_segment_fluid(1,80).amount==80)
    assert(storage.b.add_fluid_segment_fluid(1,{name='lubricant',amount=80})==80)
  elseif storage.locked and t==storage.locked+480 then
    local debit=(1+math.floor((t-storage.lube)/12))*12/60
    assert(math.abs(storage.b.get_fluid_segment_fluid(1).amount-32+debit)<.00001)
    assert(storage.fluid.custom_status.label[1]=='tg-flume.flow')
    assert(game.forces.fluid.recipes[advanced].enabled and f.technologies[lubrication].researched)
    assert(#s.find_entities_filtered{name='tg-flume-motor'}==2)
    local depot=storage.depot
    assert(depot.get_item_count('iron-plate')==8 and depot.get_item_count(steel)==2 and depot.get_item_count('tg-flume-crate')==1)
    assert(#s.find_entities_filtered{name='tg-flume-salvage'}==0)
    assert(not game.forces.fluid.technologies[crates].researched and not game.forces.fluid.recipes[steel].enabled)
    log('TG_DELIVERED both orders, robot upgrade, locked stamp, independent steel craft')
    script.finish_test(true)
  end
end)