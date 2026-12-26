-- Exercise native ports before connecting them to either scheduler.
local check=require('profile')
local inv=defines.inventory
local kinds={'container','logistic-container','assembling-machine','furnace'}
local function resolve(owner,pos,pick)
  local target
  for _,e in pairs(owner.surface.find_entities_filtered{position=pos,type=kinds,force=owner.force}) do
    if e.operable and not e.to_be_deconstructed() and not e.name:match('^tg%-') and
      not e.has_flag(pick and 'no-automated-item-removal' or 'no-automated-item-insertion') then
      if target then return end
      target=e
    end
  end
  if not target then return end
  if target.type=='container' or target.type=='logistic-container' then
    return target,target.get_inventory(inv.chest)
  end
  local recipe,quality=target.get_recipe()
  if target.type=='assembling-machine' and not recipe then return end
  return target,target.get_inventory(pick and inv.crafter_output or inv.crafter_input),recipe,quality
end
local function book(owner,pos,pick)
  local e,port,recipe,quality=resolve(owner,pos,pick)
  if port then return {e=e,pos=pos,pick=pick,recipe=recipe,quality=quality} end
end
local function contact(owner,job,slot,limit)
  if not job or not job.e.valid then return 0 end
  local e,port,recipe,quality=resolve(owner,job.pos,job.pick)
  if e~=job.e or not port or job.recipe~=recipe or job.quality~=quality then return 0 end
  if not job.pick then return slot.valid_for_read and port.transfer_from_stack(slot) or 0 end
  if slot.valid_for_read then return 0 end
  local last=port.supports_bar() and port.get_bar()-1 or #port
  for i=1,last do
    local src=port[i]
    if src.valid_for_read and src.name~='tg-flume-crate' then
      slot.transfer_stack(src,math.min(src.count,limit,src.prototype.stack_size))
      if slot.valid_for_read then return slot.count end
    end
  end
  return 0
end

script.on_init(function()
  check()
  remote.call('freeplay','set_skip_intro',true)
  remote.call('freeplay','set_disable_crashsite',true)
  local s=game.surfaces[1]
  s.request_to_generate_chunks({0,0},2);s.force_generate_chunk_requests()
  local tiles={}
  for x=-10,16 do for y=-6,6 do tiles[#tiles+1]={name='concrete',position={x,y}} end end
  s.set_tiles(tiles,true,true,true)
  log('TG_SCENE_READY')
end)
local function exercise(s,float)
  local y=float and .5 or -3.5
  local entities={}
  local function at(name,x,force)
    local e=assert(s.create_entity{name=name,position={x,y},force=force or 'player'})
    entities[#entities+1]=e
    return e
  end
  local limit=float and 48 or 30
  local owner=at(float and 'tg-flume-float' or 'tg-brigade-bucket',.5)
  local hold=owner.get_inventory(inv.chest)
  if float then assert(hold[1].set_stack{name='tg-flume-crate'}) end
  local slot=hold[float and 2 or 1]
  local function move(e,pick,n)
    local amount=contact(owner,book(owner,e.position,pick),slot,limit)
    assert(amount==n,e.name..' moved '..amount..' expected '..n)
  end
  local chest=at('steel-chest',1.5)
  local stock=chest.get_inventory(inv.chest)
  local plate='iron-plate'
  stock.set_bar(2);stock[2].set_stack{name=plate,count=65}
  move(chest,true,0);assert(stock[2].count==65)
  stock[1].set_stack{name='tg-biter-worker'};stock[1].tags={hp=134,energy=5111}
  move(chest,true,1);assert(slot.tags.hp==134 and not stock[1].valid_for_read)
  move(chest,false,1);assert(stock[1].tags.energy==5111 and not slot.valid_for_read)
  stock[1].clear();stock.set_bar(3)
  move(chest,true,limit);assert(stock[2].count==65-limit)
  stock.set_bar(2);stock[1].set_stack{name=plate,count=98}
  move(chest,false,2);move(chest,false,0)
  assert(stock[1].count==100 and stock[2].count==65-limit and slot.count==limit-2)
  local left=slot.count
  local foreign=at('steel-chest',-1.5,'enemy')
  move(foreign,false,0);assert(foreign.get_item_count()==0)
  assert(foreign.insert{name=plate,count=1}==1 and not book(owner,foreign.position,true))
  local overlap=at('iron-chest',1.5)
  assert(not book(owner,chest.position,false));overlap.destroy()
  local a=at('assembling-machine-2',4.5)
  a.set_recipe('iron-gear-wheel')
  local old=book(owner,a.position,false);assert(old)
  a.set_recipe('iron-stick') -- same ingredient, different recipe
  assert(contact(owner,old,slot,limit)==0 and slot.count==left and a.get_item_count()==0)
  a.set_recipe('iron-gear-wheel')
  local input=a.get_inventory(inv.crafter_input)
  -- Recipe inputs can exceed a normal stack. Measure capacity instead of assuming 100.
  local full=input.insert{name=plate,count=1000}
  assert(full>2 and input.remove{name=plate,count=2}==2)
  move(a,false,2);move(a,false,0)
  assert(input.get_item_count(plate)==full and slot.count==left-2)
  assert(input.remove{name=plate,count=full-2}==full-2);move(a,false,left-2)
  assert(not slot.valid_for_read and input.get_item_count(plate)==left)
  assert(a.get_module_inventory().insert{name='speed-module'}==1)
  move(a,true,0)
  local out=a.get_output_inventory();assert(out[1].set_stack{name='iron-gear-wheel',count=7})
  move(a,true,7);assert(out.is_empty() and a.get_item_count(plate)==left and a.get_module_inventory().get_item_count()==1)
  local drop=at('iron-chest',-2.5)
  old=assert(book(owner,drop.position,false));drop.destroy();drop=at('iron-chest',-2.5)
  assert(contact(owner,old,slot,limit)==0 and slot.count==7 and drop.get_item_count()==0)
  assert(drop.order_deconstruction('player'));move(drop,false,0);drop.cancel_deconstruction('player')
  move(drop,false,7);assert(drop.get_item_count('iron-gear-wheel')==7)
  local f=at('stone-furnace',8)
  assert(f.get_fuel_inventory().insert{name='coal',count=3}==3)
  stock[1].set_stack{name='iron-ore',count=9};move(chest,true,9);move(f,false,9)
  assert(f.get_inventory(inv.crafter_input).get_item_count('iron-ore')==9)
  move(f,true,0);assert(f.get_fuel_inventory().get_item_count()==3 and f.get_item_count('iron-ore')==9)
  assert(f.get_output_inventory()[1].set_stack{name=plate,count=4});move(f,true,4)
  assert(f.get_output_inventory().is_empty() and slot.count==4);move(drop,false,4)
  assert(drop.get_item_count(plate)==4 and not slot.valid_for_read)
  if script.feature_flags.quality then
    stock[1].set_stack{name=plate,count=7,quality='uncommon'};move(chest,true,7)
    assert(slot.quality.name=='uncommon');move(a,false,0);move(drop,false,7)
    assert(drop.get_item_count{name=plate,quality='uncommon'}==7 and drop.get_item_count(plate)==4)
    stock[1].set_stack{name='nutrients',count=12};stock[1].spoil_tick=game.tick+1000
    local due=stock[1].spoil_tick
    move(chest,true,12);assert(not stock[1].valid_for_read and slot.spoil_tick==due)
    stock[1].set_stack{name='nutrients',count=slot.prototype.stack_size-3};stock[1].spoil_tick=due
    move(chest,false,3);assert(slot.count==9 and slot.spoil_tick==due and stock[1].spoil_tick==due)
    assert(stock[1].count==slot.prototype.stack_size)
  end
  if float then assert(hold[1].name=='tg-flume-crate' and hold[1].count==1) end
  log('TG_CONTACT '..owner.name..' limit='..limit..' quality/age='..tostring(script.feature_flags.quality))
  for _,e in ipairs(entities) do if e.valid then e.destroy() end end
end
script.on_event(defines.events.on_tick,function(event)
  if event.tick~=2 then return end
  check();exercise(game.surfaces[1],true);exercise(game.surfaces[1],false)
  log('TG_DELIVERED item contacts');script.finish_test(true)
end)
