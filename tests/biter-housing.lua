-- Exercise real inventory handling without running the colony scheduler.
local scene=require('biter-scene')
local housing=require('__transportation-galore__.domesticated-cargo-biters.housing')
local cargo=require('__transportation-galore__.domesticated-cargo-biters.custody')
local worker,feed,saddle='tg-biter-worker',scene.feed,'tg-biter-saddle'
local cold
scene.prepare()
script.on_load(function() cold=storage.saved end)
local function prepare()
  local s,f=game.surfaces[1],game.forces.player
  local function at(name,x,y,d)
    return assert(s.create_entity{name=name,position={x,y},force=f,direction=d})
  end
  local nest=at('tg-biter-nest',.5,-.5)
  storage.n={entity=nest,surface=s,force=f,inv=nest.get_inventory(defines.inventory.chest)}
  at('electric-energy-interface',-6,5);at('substation',-3,4)
  storage.port=at('roboport',-7,-3)
  storage.req=at('requester-chest',-3.5,-3.5)
  local point=storage.req.get_logistic_point(defines.logistic_member_index.logistic_container)
  local section=point.get_section(1) or point.add_section()
  section.set_slot(1,{value={type='item',name=scene.ammo,quality='normal'},min=8})
  storage.q=script.feature_flags.quality and 'uncommon' or 'normal'
  for i,name in ipairs{feed,saddle,worker} do
    local chest=at('steel-chest',-2.5,i-2.5)
    local arm=at('fast-inserter',-1.5,i-2.5,defines.direction.west)
    assert(arm.drop_position.x>arm.pickup_position.x)
    if name==worker then cargo.worker(chest.get_inventory(defines.inventory.chest),100,1)
    else scene.stock(chest,name,1,name==saddle and storage.q or 'normal') end
  end
end
local function inspect(n)
  local seen,total={},0
  local inv=n.inv
  for i=1,#inv do
    local s=inv[i]
    if s.valid_for_read and s.name==worker then
      local id=s.tags.energy
      assert(not seen[id] and id>=1 and id<=62 and s.tags.hp==100)
      seen[id]=true;total=total+1
    end
  end
  assert(total==62 and inv.get_item_count(feed)==1,total)
  assert(inv.get_item_count(scene.item(saddle,storage.q))==2)
  assert(n.surface.count_entities_filtered{name='tg-biter-cache'}==0)
  log('TG_HOUSING workers='..total..' saddle='..storage.q)
end
local function dock(n)
  local inv=n.inv
  local staged=game.create_inventory(2)
  assert(inv.get_item_count(feed)==1 and inv.get_item_count(worker)==1)
  cargo.worker(staged,100,62)
  local item=scene.item(saddle,storage.q)
  assert(staged[2].transfer_stack(inv.find_item_stack(item)))
  inv.set_bar(1)
  assert(not housing.dock(n,staged) and inv.get_item_count(item)==0)
  inv.set_bar()
  for id=2,61 do cargo.worker(inv,100,id) end
  assert(inv.insert{name='iron-plate',count=1}==1)
  assert(not housing.dock(n,staged) and staged.get_item_count()==2)
  assert(inv.get_item_count(worker)==61 and inv.get_item_count(item)==0)
  assert(inv.remove{name='iron-plate',count=1}==1)
  if storage.q~='normal' then
    scene.stock(n.entity,saddle,1)
    assert(not housing.dock(n,staged) and staged[1].tags.energy==62)
    assert(inv.remove{name=saddle,count=1}==1)
  end
  scene.stock(n.entity,saddle,1,storage.q)
  assert(housing.dock(n,staged));inspect(n)
end
local function recover(n)
  local all=game.create_inventory(#n.inv)
  assert(cargo.empty(n.inv,all))
  assert(all.get_item_count(worker)==62 and all.get_item_count(scene.item(saddle,storage.q))==2)
  assert(all.get_item_count(feed)==1)
  storage.loot=all;storage.done=true
  log('TG_DELIVERED 62 tagged workers, two saddles and feed recovered')
  if cold then script.finish_test(true) end
end
local function frame(p,name)
  game.take_screenshot{player=p,show_gui=true,path=name..'.png',force_render=true}
end
script.on_event(defines.events.on_tick,function(event)
  local t,p=event.tick,game.connected_players[1]
  if storage.done then return end
  if not storage.n then prepare();return end
  local n=storage.n
  if cold then inspect(n);recover(n);return end
  if storage.saved then return end
  if t==180 then
    dock(n)
    if game.is_multiplayer() then storage.saved=true;game.server_save('tg');log('TG_SAVED');return end
    p.teleport({.5,4.5});p.zoom=1
    p.force.technologies['logistic-system'].researched=true
    p.opened=storage.port
  elseif t==215 then frame(p,'port')
  elseif t==245 then p.opened=storage.req
  elseif t==280 then frame(p,'requests')
  elseif t==315 then
    p.opened=nil;assert(p.clear_cursor());p.cursor_stack.set_stack{name='roboport',count=1}
  elseif t==350 then frame(p,'reach')
  elseif t==380 then
    assert(p.clear_cursor());p.opened=n.entity
    log('TG_PICKUP')
  elseif t==410 then frame(p,'nest')
  elseif t>410 then
    local s=p.cursor_stack
    if s.valid_for_read and s.name==worker and not storage.picked then
      storage.picked=s.tags.energy;log('TG_TAG '..storage.picked)
      assert(s.tags.hp==100 and n.inv.get_item_count(worker)==61)
    elseif storage.picked and not s.valid_for_read and n.inv.get_item_count(worker)==62 then
      inspect(n);p.opened=nil;recover(n)
    end
  end
end)
