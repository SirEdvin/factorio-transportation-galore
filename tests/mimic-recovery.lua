-- Declined mining, forced host loss, field collection and real failed item spills.
local scene=require('courier-scene')
local function api(k,...) return remote.call('tg-mimic-test',k,...) end
local bay,chest,box='tg-mimic-bay','tg-cargo-mimic','tg-mimic-salvage'
local function inv(e) return e.get_inventory(defines.inventory.chest) end
local function put(name,x,y)
  return (assert(game.surfaces[1].create_entity{name=name,position={x+.5,y+.5},force='player',raise_built=true},name))
end
local function pair(x,y,n)
  local b,e=put(bay,x,y),put(chest,x,y)
  assert(e.insert{name='iron-plate',count=n}==n)
  return b,e,api('visitor',e)
end
local function full(inv)
  for i=1,#inv do assert(inv[i].set_stack{name='stone',count=50}) end
  assert(not inv.can_insert{name=chest,count=1})
end
local function refuse(e,p)
  e.order_deconstruction(p.force,p,0);assert(not e.to_be_deconstructed(),e.name)
end
local function setup(s,p)
  local a,e,id=pair(4,4,11);p.teleport({4,6});local main=p.get_main_inventory();full(main)
  refuse(a,p);refuse(e,p);assert(not p.mine_entity(e) and e.valid and e.get_item_count()==11)
  local robot=put('construction-robot',6,5);local bag=robot.get_inventory(defines.inventory.robot_cargo)
  full(bag);assert(not e.mine{inventory=bag} and e.get_item_count()==11);robot.destroy()
  main.clear();assert(p.mine_entity(e) and p.get_item_count(chest)==1 and p.get_item_count('iron-plate')==11)
  assert(a.minable_flag and a.order_deconstruction(p.force,p,0));a.cancel_deconstruction(p.force,p)
  assert(not a.to_be_deconstructed());local replacement=put(chest,4,4)
  assert(api('visitor',replacement)~=id and p.mine_entity(replacement) and p.mine_entity(a))
  local h,park=pair(12,4,13);assert(h.destroy{raise_destroy=true});assert(not park.valid)
  local salvage=assert(s.find_entity(box,{12.5,4.5}));assert(salvage.get_item_count(chest)==1 and salvage.get_item_count('iron-plate')==13)
  p.teleport({12,7});assert(p.mine_entity(salvage));assert(p.get_item_count(chest)==3 and p.get_item_count('iron-plate')==24)
  local _,_,stuck=pair(5,15,17);storage.stuck=stuck
  local dest=put(bay,32,15);api('name',dest,'Stuck');api('send',stuck,'Stuck');refuse(dest,p)
  assert(dest.destroy{raise_destroy=true})
  local _,walker,k=pair(5,32,29);storage.k=k
  assert(inv(walker)[48].set_stack{name='tg-biter-worker'});inv(walker)[48].tags={identity='birch'}
  storage.target=put(bay,60,32);api('name',storage.target,'Crash');api('send',k,'Crash')
end
scene.prepare(72,48,function(f) f.technologies['tg-cargo-mimics'].researched=true end)
script.on_event(defines.events.on_tick,function(event)
  local t,s,p=event.tick,game.surfaces[1],game.get_player(1)
  if t==2 then setup(s,p)
  elseif t==10 then
    local q=api('state',storage.stuck);assert(q.status=='missing' and not q.booked and q.entity.minable_flag)
    local pos=q.entity.position;p.teleport({pos.x,pos.y+2})
    assert(p.mine_entity(q.entity) and not q.pack.valid)
    local salvage=assert(s.find_entity(box,pos));assert(salvage.get_item_count()==17 and p.mine_entity(salvage))
    assert(p.get_item_count(chest)==4 and p.get_item_count('iron-plate')==41)
    storage.spare=put(bay,32,15);api('name',storage.spare,'Stuck')
  elseif t==60 then
    local q=api('state',storage.k);local pos=q.entity.position
    assert(not q.entity.minable_flag and pos.x>10 and q.booked==storage.target)
    storage.walls={}
    for dx=-5,5 do for dy=-5,5 do
      table.insert(storage.walls,put('stone-wall',math.floor(pos.x)+dx,math.floor(pos.y)+dy))
    end end
    assert(q.entity.die() and not q.pack.valid and storage.target.minable_flag)
    storage.salvage=assert(s.find_entities_filtered{name=box}[1])
  elseif t==180 then
    local e=storage.salvage;assert(e.valid and e.operable and e.minable_flag and e.get_item_count()==30)
    assert(inv(e)[48].tags.identity=='birch' and s.count_entities_filtered{type='item-entity'}==0)
    for _,w in ipairs(storage.walls) do w.destroy() end
  elseif t==450 then
    assert(not storage.salvage.valid and storage.spare.minable_flag and storage.target.minable_flag)
    assert(s.count_entities_filtered{name={box,chest,'tg-mimic-walker','tg-mimic-pack'}}==0)
    local iron,tags=0,0
    for _,e in pairs(s.find_entities_filtered{type='item-entity'}) do
      if e.stack.name=='iron-plate' then iron=iron+e.stack.count
      else assert(e.stack.name=='tg-biter-worker' and e.stack.tags.identity=='birch');tags=tags+1 end
    end
    assert(iron==29 and tags==1 and p.get_item_count(chest)==4 and p.get_item_count('iron-plate')==41)
    local _,moving=api('listeners');assert(not moving);log('TG_DELIVERED mining, salvage, spill retry');script.finish_test(true)
  end
end)
