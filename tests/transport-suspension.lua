-- Isolated mid-trip settings transitions. The second route must keep serving.
local check=require('profile')
local case=require('case')
local route=require('transport-routes')
local colony=require('biter-scene')
local method=case.method
local item={postal='firearm-magazine',biters='iron-plate',magnetic='iron-ore',quantum='iron-plate'}
local amount={postal=8,biters=20,magnetic=50,quantum=40}
local cargo,count=item[method],amount[method]
local copper,shell,kit,worker='copper-plate','tg-mag-shell','tg-postal-rack-kit','tg-biter-worker'
local enabled=settings.startup['tg-enable-'..case.suspend].value
local function save(stage)
  storage.stage=stage;storage.start=game.tick
  game.server_save('tg');log('TG_SAVED '..stage)
end
local witness=require('courier-scene').witness
local function working(s,r,t)
  if method=='postal' then
    assert(route.service(r,t,true)==0)
    if r.rack.get_item_count(cargo)==count and r.car.position.x>18 then
      r.car.train.speed=0;return true
    end
  elseif method=='biters' then
    return colony.bags(cargo)==count and s.count_entities_filtered{name='tg-cargo-biter'}==1
  elseif method=='magnetic' then
    local box=s.find_entities_filtered{name='tg-mag-hold'}[1]
    if box and box.position.x>10 and box.get_item_count(cargo)==count then
      r.hold=box;return true
    end
  elseif r.src.custom_status and r.src.custom_status.label[1]=='tg-q.sync' then
    return true
  end
end
local function suspended(s,r)
  assert(r.dst.get_item_count(cargo)==0)
  if method=='postal' then
    assert(r.rack.get_item_count(cargo)==count and r.src.get_item_count()==0)
  elseif method=='biters' then
    assert(colony.bags(cargo)==0 and s.count_entities_filtered{name='tg-cargo-biter'}==0)
    local wrecks=s.find_entities_filtered{name='tg-biter-wreck'};assert(#wrecks==1)
    local box=wrecks[1];r.wreck=box
    assert(box.get_item_count(cargo)==count and box.get_item_count(worker)==1 and box.get_item_count('tg-biter-saddle')==1)
    local tags=box.get_inventory(defines.inventory.chest).find_item_stack(worker).tags
    assert(tags.hp==180 and tags.energy>=0)
    r.energy=r.energy or tags.energy;assert(tags.energy==r.energy)
  elseif method=='magnetic' then
    assert(r.hold.get_item_count(shell)==1 and r.hold.get_item_count(cargo)==count)
    assert(s.count_entities_filtered{name={'tg-mag-feed','tg-mag-bank','tg-mag-launch'}}==0)
  else
    assert(r.src.get_item_count(cargo)==count and r.dst.get_item_count(copper)==count)
    assert(s.count_entities_filtered{name={'tg-quantum-port','tg-quantum-bank'}}==0)
  end
end
local function recover(r)
  if method=='postal' then
    assert(r.car.destroy{raise_destroy=true})
  elseif method=='biters' then
    assert(r.bag.transfer_from_inventory(r.wreck.get_inventory(defines.inventory.chest))==count+2)
    assert(r.wreck.destroy{raise_destroy=true})
  elseif method=='magnetic' then
    remote.call('tg-recover-test','claim',r.hold,r.bag)
  else
    -- Keep both requests high across reactivation, after a real unload/reload.
    local inv=r.src.get_inventory(defines.inventory.chest)
    assert(r.bag[1].swap_stack(inv[1]) and inv.is_empty() and inv[1].swap_stack(r.bag[1]))
  end
end
local function recovered(s,r)
  if method=='postal' then
    local kits,mail=0,0
    for _,e in pairs(s.find_entities_filtered{type='item-entity'}) do
      local stack=e.stack
      if stack.name==kit then kits=kits+stack.count elseif stack.name==cargo then mail=mail+stack.count end
    end
    assert(not r.rack.valid and kits==2 and mail==count and r.dst.get_item_count()==0,serpent.line{kits,mail})
  elseif method=='biters' then
    assert(r.bag.get_item_count('tg-biter-saddle')==1 and r.bag.get_item_count(worker)==1 and r.bag.find_item_stack(worker).tags.energy==r.energy)
    assert(r.bag.get_item_count(cargo)==count and r.dst.get_item_count()==0 and colony.bags(cargo)==0)
    assert(s.count_entities_filtered{name={'tg-biter-cache','tg-biter-wreck','tg-cargo-biter'}}==0)
  elseif method=='magnetic' then
    assert(not r.hold.valid and r.bag.get_item_count(shell)==1 and r.bag.get_item_count(cargo)==count)
    assert(r.src.get_item_count()+r.dst.get_item_count()==0 and s.count_entities_filtered{name='tg-mag-hold'}==0)
  end
end
local loaded
script.on_load(function() loaded=storage.stage end)
script.on_event(defines.events.on_tick,function(event)
  local s,t=game.surfaces[1],event.tick-(storage.start or 0)
  if storage.stage~=loaded or t<1 then return end
  if not loaded then
    if t<2 then return end
    if not storage.route then
      check();assert(enabled)
      local r={};storage.route=r;route.setup(r);witness(s,r)
      colony.stock(r.src,cargo,count)
      if method=='quantum' then colony.stock(r.dst,copper,count) end
    end
    local r=storage.route
    assert(t<4000,method..' no flight')
    if working(s,r,t) then save('flight') end
    return
  end
  local r=storage.route
  if t==1 then check();assert(enabled==(loaded=='off')) end
  if loaded=='flight' then
    if t==1 then
      assert(r.drive.energy==0 and r.input.get_item_count()==0)
      colony.stock(r.input,copper,30);r.drive.energy=20000
      r.bag=game.create_inventory(6)
    end
    if t<=240 then suspended(s,r) end
    if t==240 then
      assert(r.output.get_item_count(copper)==30 and r.drive.energy==0 and r.bucket.get_item_count()==0)
      if script.test_arg then log('TG_DISABLED '..method);script.finish_test(true);return end
      recover(r)
    elseif t==270 then recovered(s,r);save('off') end
    return
  end
  assert(loaded=='off' and r.output.get_item_count(copper)==30 and r.drive.energy==0)
  if method=='quantum' then
    local left,right=r.src.get_inventory(defines.inventory.chest),r.dst.get_inventory(defines.inventory.chest)
    if t==600 then
      assert(left.get_item_count(cargo)==count and right.get_item_count(copper)==count)
      assert(r.bag[1].swap_stack(left[1]) and r.bag[2].swap_stack(right[1]))
    elseif t==660 then assert(left[1].swap_stack(r.bag[1]) and right[1].swap_stack(r.bag[2])) end
    if t==1300 then assert(left.get_item_count(copper)==count and right.get_item_count(cargo)==count) end
  else recovered(s,r) end
  if t==1300 then log('TG_DELIVERED '..method..' no replay');script.finish_test(true) end
end)
