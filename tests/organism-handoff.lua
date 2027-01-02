-- Isolated synchronous handoffs. No temporary inventory or cargo in storage.
local profile=require('profile')
local ledger=require('__transportation-galore__.factory-organism.ledger')
local input=defines.inventory.crafter_input
local iron='iron-plate'
local function make(name,x,y,recipe)
  local e=assert(game.surfaces[1].create_entity{name=name,position={x,y},force='player'})
  if recipe then e.disabled_by_script=true;e.set_recipe(recipe);assert(e.get_recipe().name==recipe) end
  return e
end
local function count(slot) return slot.valid_for_read and slot.count or 0 end
local function move(from,to,n)
  local before,old=from.count,count(to)
  local name,quality=from.name,from.quality.name
  local full=to.transfer_stack(from,n)
  local accepted=before-count(from)
  assert(accepted>=0 and accepted<=n and count(to)==old+accepted)
  assert(full==(accepted==n))
  if accepted>0 then assert(to.name==name and to.quality.name==quality) end
  if accepted<before then assert(from.name==name and from.quality.name==quality) end
  return accepted
end
local function items()
  local stock=make('steel-chest',-9.5,8.5).get_inventory(defines.inventory.chest)
  local asm=make('assembling-machine-2',-5.5,8.5,'copper-cable')
  local src=stock[1]
  assert(src.set_stack{name=iron,count=12})
  assert(move(src,asm.get_inventory(input)[1],4)==0)
  asm.set_recipe('iron-gear-wheel')
  local inv=asm.get_inventory(input)
  local cap=inv.insert{name=iron,count=500}
  assert(cap>4 and inv.remove{name=iron,count=2}==2)
  log('TG_LIMIT '..serpent.line{cap,inv[1].count,src.count})
  assert(move(src,inv[1],5)==2 and move(src,inv[1],3)==0)
  assert(inv.get_item_count()==cap and stock.get_item_count()==10)
  storage.stock,storage.inv,storage.cap=stock,inv,cap
  local food=make('assembling-machine-2',.5,8.5,'tg-probe-feed')
  local age=script.feature_flags.quality
  local q=age and 'rare' or 'normal'
  local slot=stock[2]
  assert(slot.set_stack{name=age and 'nutrients' or iron,count=9,quality=q})
  if age then
    food.force.unlock_quality(q)
    slot.spoil_tick=600
    assert(move(slot,food.get_inventory(input)[1],3)==0)
    food.set_recipe('tg-probe-feed',q)
    local recipe,quality=food.get_recipe()
    assert(quality.name==q,quality.name)
    assert(recipe.ingredients[1].name==slot.name and recipe.prototype.get_ingredient_quality(1,quality).name==q)
  end
  local dst=food.get_inventory(input)[1]
  assert(move(slot,dst,3)==3 and slot.count==6 and dst.count==3)
  storage.food=dst
end
local function check_food()
  local src,dst=storage.stock[2],storage.food
  local age=script.feature_flags.quality
  for _,s in ipairs{src,dst} do
    assert(s.name==(age and 'nutrients' or iron) and s.quality.name==(age and 'rare' or 'normal'))
    assert(s.spoil_tick==(age and 600 or 0))
  end
  assert(src.count==6 and dst.count==3)
end
local function steam(n,t) return {name='steam',amount=n,temperature=t} end
local function near(a,b) assert(math.abs(a-b)<0.0001,serpent.line{a,b}) end
local function accounting()
  local core={growth=0,transfer=0}
  local pass=ledger.begin(4)
  local gears=make('assembling-machine-2',6.5,8.5,'iron-gear-wheel')
  local science=make('assembling-machine-2',11.5,8.5,'automation-science-pack')
  local out=gears.get_output_inventory()
  assert(out[1].set_stack{name='iron-gear-wheel',count=2})
  local stock=storage.stock
  assert(stock[3].set_stack{name='copper-plate',count=4})
  local function deliver(src,slot,target,amount)
    local owner=src.entity_owner
    local direct=owner.get_inventory_name(src.index)=='crafter_output' and src==owner.get_output_inventory()
    if not direct then assert(owner.get_inventory_name(src.index)=='chest') end
    for i,ing in ipairs(target.get_recipe().ingredients) do
      if ing.name==src[slot].name then
        local share=direct and ledger.share(owner.get_recipe(),ing) or 0
        local n=math.min(amount,math.floor(ledger.available(core,pass,share)))
        if n==0 then return 0 end
        local accepted=move(src[slot],target.get_inventory(input)[i],n)
        ledger.accept(core,pass,share,target.unit_number,accepted)
        return accepted
      end
    end
    error('no ingredient')
  end
  assert(deliver(stock,1,gears,2)==0 and pass.count==0)
  assert(deliver(out,1,science,1)==1 and out[1].count==1 and pass.count==1)
  near(core.transfer,3.4);near(core.growth,1)
  assert(deliver(stock,1,gears,2)==2 and deliver(stock,3,science,1)==1)
  assert(pass.remaining==0 and pass.count==2 and deliver(out,1,science,1)==0)
  assert(science.get_inventory(input).get_item_count()==2 and gears.get_inventory(input).get_item_count()==2)
  near(core.transfer,0.4);near(core.growth,1)
  log('TG_SCIENCE '..serpent.line{core.transfer,core.growth,pass.remaining,pass.count})
  local capped={transfer=9999.99,growth=199.99}
  local nextpass=ledger.begin(1)
  ledger.accept(capped,nextpass,1,science.unit_number,.2)
  assert(capped.transfer==10000 and capped.growth==200)
  ledger.accept(capped,nextpass,0,science.unit_number,.2)
  near(capped.transfer,9999.8);near(nextpass.remaining,.6);assert(nextpass.count==1)
  -- Five gears earn 22 gross; moving them and 15 plates costs 20.
  local meter={transfer=5000,growth=0}
  local batch=ledger.begin(20)
  for _=1,5 do
    ledger.accept(meter,batch,1,science.unit_number,1)
    ledger.accept(meter,batch,0,gears.unit_number,3)
  end
  assert(math.floor(meter.transfer)==5002,serpent.line(meter))
  local pours={transfer=0,growth=0}
  local fluid=ledger.begin(1)
  for _=1,100 do ledger.accept(pours,fluid,1,science.unit_number,.01) end
  assert(pours.growth==1 and fluid.remaining==0,serpent.line{pours,fluid})
  ledger.accept(meter,ledger.begin(1),0,gears.unit_number,1e-8)
  assert(math.floor(meter.transfer)==5001)
  storage.core=core;core.served=pass.count
end
local function port(e,name,kind)
  for i=1,e.fluids_count do
    local f=e.get_fluid_filter(i)
    if f and f.name==name then
      local boxes=e.get_fluid_box_prototype(i)
      if boxes.production_type then boxes={boxes} end
      assert(#boxes>0)
      for _,box in ipairs(boxes) do assert(box.production_type==kind) end
      return i
    end
  end
  error('missing port '..name)
end
local function shared(a,i,b,j)
  return a.has_fluid_segment(i) and b.has_fluid_segment(j) and a.get_fluid_segment_id(i)==b.get_fluid_segment_id(j)
end
local function total(e,i)
  return e.has_fluid_segment(i) and e.get_fluid_segment_fluid(i) or e.get_fluid(i)
end
local function pour(a,i,b,j,n,pass)
  if shared(a,i,b,j) then return 0,'shared' end
  local f=a.get_fluid(i)
  local filter=b.get_fluid_filter(j)
  if not filter or filter.name~=f.name then return 0,'filter' end
  local allowed=false
  for _,v in pairs(b.get_recipe().ingredients) do
    if v.type=='fluid' and v.name==f.name then
      if v.minimum_temperature and f.temperature<v.minimum_temperature or
          v.maximum_temperature and f.temperature>v.maximum_temperature then return 0,'heat' end
      allowed=v
    end
  end
  assert(allowed)
  local output=a.get_recipe and a.name=='chemical-plant'
  if output then assert(port(a,f.name,'output')==i) else assert(a.name=='storage-tank') end
  assert(port(b,f.name,'input')==j)
  local share=output and ledger.share(a.get_recipe(),allowed) or 0
  assert(n/100<=ledger.available(storage.core,pass,share))
  local src,dst=total(a,i),total(b,j)
  local packet=assert(a.remove_fluid(i,n))
  local accepted=b.add_fluid(j,packet)
  local back=packet.amount-accepted
  assert(accepted>=0 and back>=0)
  if back>0 then
    packet.amount=back
    assert(a.add_fluid(i,packet)==back,'short return')
  end
  local left,now=total(a,i),total(b,j)
  assert(left.name=='steam' and now.name=='steam')
  assert(src.amount-left.amount==accepted and now.amount-dst.amount==accepted,'volume mismatch')
  near(left.temperature,src.temperature)
  near(now.temperature,(dst.temperature*dst.amount+accepted*src.temperature)/now.amount)
  ledger.accept(storage.core,pass,share,b.unit_number,accepted/100)
  log('TG_POUR '..serpent.line{n,accepted,back,left.amount,now.amount,left.temperature,now.temperature})
  return accepted,back
end
local function fluids()
  local b=make('chemical-plant',-5.5,-8.5,'tg-probe-steam-input')
  local j=port(b,'steam','input')
  local tank=make('storage-tank',-15.5,-8.5)
  local p=tank.get_fluid_box_pipe_connections(1)[1].target_position
  local pipe=make('pipe',p.x,p.y)
  assert(shared(tank,1,pipe,1))
  local capacity=b.get_fluid_capacity(j)
  assert(b.add_fluid(j,steam(capacity-2.5,250))==capacity-2.5)
  assert(tank.add_fluid(1,steam(500,165))==500)
  local function refuse(a,i,d,k,why)
    local before=total(a,i)
    local n,reason=pour(a,i,d,k,10)
    assert(n==0 and reason==why and total(a,i).amount==before.amount and total(a,i).temperature==before.temperature)
  end
  refuse(tank,1,pipe,1,'shared');refuse(tank,1,b,j,'heat')
  assert(tank.add_fluid(1,steam(500,435))==500)
  near(total(tank,1).temperature,300)
  local other=make('chemical-plant',5.5,-8.5,'tg-probe-steam-input')
  local k=port(other,'steam','input')
  other.set_recipe('heavy-oil-cracking');refuse(tank,1,other,k,'filter')
  assert(not other.get_fluid(k))
  local pass=ledger.begin(1)
  local n,back=pour(tank,1,b,j,10,pass)
  assert(n==2.5 and back==7.5 and total(tank,1).amount==997.5)
  near(storage.core.transfer,.375);near(storage.core.growth,1);near(pass.remaining,.975)
  assert(pass.count==1);storage.core.served=pass.count
  local source=make('chemical-plant',12.5,-8.5,'tg-probe-steam-output')
  local i=port(source,'steam','output')
  assert(source.add_fluid(i,steam(30,400))==30)
  pass=ledger.begin(1)
  n,back=pour(source,i,b,j,9,pass)
  assert(n==0 and back==9)
  assert(pass.count==0 and pass.remaining==1);storage.core.served=pass.count
  near(storage.core.transfer,.375);near(storage.core.growth,1)
  storage.fluid={a=source,i=i,b=b,j=j,cap=capacity,temp=b.get_fluid(j).temperature,tank=tank,pipe=pipe}
end
local function retry()
  check_food()
  local stock,inv,cap=storage.stock,storage.inv,storage.cap
  assert(stock[1].count==8 and inv.get_item_count()==cap and move(stock[1],inv[1],5)==0)
  assert(inv.remove{name=iron,count=3}==3 and move(stock[1],inv[1],5)==3)
  assert(stock[1].count==5 and inv.get_item_count()==cap)
  local f=storage.fluid
  assert(shared(f.tank,1,f.pipe,1) and total(f.tank,1).amount==997.5)
  near(total(f.tank,1).temperature,300)
  assert(f.a.get_fluid(f.i).amount==30 and f.b.get_fluid(f.j).amount==f.cap)
  near(f.b.get_fluid(f.j).temperature,f.temp)
  assert(f.b.remove_fluid(f.j,3.75).amount==3.75)
  local core,pass=storage.core,ledger.begin(1)
  assert(core.served==0);near(core.transfer,.375);near(core.growth,1)
  local n,back=pour(f.a,f.i,f.b,f.j,9,pass)
  assert(n==3.75 and back==5.25 and f.a.get_fluid(f.i).amount==26.25)
  assert(pour(f.a,f.i,f.b,f.j,9,pass)==0)
  near(core.transfer,.5025);near(core.growth,1.0375);near(pass.remaining,.9625)
  assert(pass.count==1)
  log('TG_BALANCES '..serpent.line{core.transfer,core.growth,pass.remaining,pass.count})
  log('TG_RETRY '..serpent.line{stock[1].count,inv.get_item_count(),storage.food.quality.name,storage.food.spoil_tick})
end
local cold=false
script.on_init(function()
  profile();remote.call('freeplay','set_disable_crashsite',true)
  game.surfaces[1].request_to_generate_chunks({0,0},2);game.surfaces[1].force_generate_chunk_requests()
  log('TG_SCENE_READY')
end)
script.on_load(function() cold=storage.saved or false end)
script.on_event(defines.events.on_tick,function(event)
  if event.tick==10 then
    items();check_food();accounting();fluids()
    if not script.test_arg then storage.saved=true;game.server_save('tg');log('TG_SAVED') end
  elseif event.tick==11 and (cold or script.test_arg) then
    assert(cold or not storage.saved)
    retry();log('TG_DELIVERED handoff');script.finish_test(true)
  end
end)
