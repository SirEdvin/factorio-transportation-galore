-- Replay each checkpoint against a continuous server; fork the claimed return to test suspension.
local colony=require('biter-scene')
local function api(k,...) return remote.call('tg-mimic-test',k,...) end
local bay,chest='tg-mimic-bay','tg-cargo-mimic'
local enabled=settings.startup['tg-enable-cargo-mimics'].value
local red=defines.wire_connector_id.circuit_red
local signal={type='virtual',name='signal-T',quality='normal'}
local function inv(e) return e.get_inventory(defines.inventory.chest) end
local function put(name,x,y)
  return (assert(game.surfaces[1].create_entity{name=name,position={x+.5,y+.5},force='player',raise_built=true},name))
end
local function save(label)
  if not script.test_arg then storage.checkpoint=label;game.server_save(label) end
end
local function setup(r)
  game.speed=6;game.forces.player.technologies['tg-cargo-mimics'].researched=true
  r.a,r.b=put(bay,5,14),put(bay,65,14);api('name',r.a,'From');api('name',r.b,'Not yet')
  local e=put(chest,5,14);r.id=api('visitor',e);local i=inv(e)
  assert(i[1].set_stack{name='iron-plate',count=31})
  assert(i[2].set_stack{name='tg-biter-worker'});i[2].tags={identity='birch'}
  assert(i[3].set_stack{name='firearm-magazine'});i[3].ammo=4
  assert(i[4].set_stack{name='modular-armor'});assert(i[4].grid.put{name='solar-panel-equipment'})
  if script.feature_flags.spoiling then assert(i[5].set_stack{name='nutrients',count=5});i[5].spoil_tick=750;r.expiry=i[5].spoil_tick end
  r.q=script.feature_flags.quality and 'uncommon' or 'normal'
  assert(i[48].set_stack{name='copper-plate',quality=r.q,count=17});i.set_bar(6)
  r.walls={}
  for x=63,67 do for y=12,16 do
    if x==63 or x==67 or y==12 or y==16 then table.insert(r.walls,put('stone-wall',x,y)) end
  end end
  api('program',r.id,{{name='To',conditions={{station='From'}}}});api('mode',r.id,true)
  r.dock=put(bay,6,26);r.rest=put(chest,6,26);r.restid=api('visitor',r.rest)
  assert(r.rest.insert{name='steel-plate',count=15}==15)
  local pole=put('medium-electric-pole',9,26);assert(r.dock.get_wire_connector(red,true).connect_to(pole.get_wire_connector(red,true)))
  api('name',r.dock,'Buffer',{contents=true,id=signal})
end
local function companion(r)
  -- The test player spawns at the origin on replay, unlike the empty server.
  local n=colony.stamp{{'nest',.5,-11.5},{'provider',10,-11},{'requester',16,-11,{requests={colony.request('iron-plate',20)}}}}
  colony.hatch(n[1],1);colony.stock(n[1],colony.feed,4);colony.stock(n[2],'iron-plate',20)
  r.nest,r.source,r.out=n[1],n[2],n[3]
  put(bay,5,36);r.endbay=put(bay,105,36);api('name',r.endbay,'Retire')
  local e=put(chest,5,36);assert(e.insert{name='stone',count=7}==7)
  r.collect=api('visitor',e);api('send',r.collect,'Retire')
end
local function verify(r,v,t)
  local i=inv(v.pack or v.entity)
  assert(i[2].tags.identity=='birch' and i[3].ammo==4 and i[4].grid.equipment[1].name=='solar-panel-equipment')
  assert(i[48].quality.name==r.q and i[48].count==17 and i[1].count==(r.unloaded and 20 or 31))
  if r.expiry then
    if t<=r.expiry then assert(i[5].spoil_tick==r.expiry) else assert(i[5].name=='spoilage' and i[5].count==5) end
  end
  if v.bay then assert(i.get_bar()==6 and api('visitor',v.entity)==r.id) end
  assert(v.rows[1].name=='To' and v.auto==not r.unloaded)
  if t%60==0 then
    local p=v.entity.position
    log('TG_TRACE '..serpent.line{t,r.id,v.status,v.auto,p.x,p.y,i[1].count,i[48].quality.name,
      i[5].valid_for_read and i[5].name or '-',v.target or '-',v.booked==r.b,v.booked==r.a,v.bay==r.a,v.bay==r.b})
  end
end
local function disabled(r,v,t)
  local dt=t-r.fork
  assert(not v.booked and v.status=='off' and v.entity.minable_flag and r.a.minable_flag)
  assert(v.entity.position.x==r.freeze.x and v.entity.position.y==r.freeze.y,serpent.line{r.freeze,v.entity.position})
  assert(v.pack.position.x==r.freeze.x and v.pack.position.y==r.freeze.y)
  assert(not game.forces.player.recipes[chest].enabled and not game.forces.player.recipes[bay].enabled)
  if dt>2 then assert(r.dock.get_signal(signal,red)==0) end
  if dt==10 then
    assert(r.rest.remove_item{name='steel-plate',count=6}==6)
    local q=api('state',r.collect);assert(q.entity.minable_flag and not q.booked)
    r.bin=game.create_inventory(6);assert(q.entity.mine{inventory=r.bin})
    assert(r.bin.get_item_count(chest)==1 and not q.pack.valid)
    -- LuaEntity.mine raises script_raised_destroy, not player mining: the
    -- carrier goes to the supplied inventory and its load to the ground.
    for _,drop in pairs(game.surfaces[1].find_entities_filtered{type='item-entity'}) do
      assert(drop.stack.name=='stone');r.bin.transfer_from_stack(drop.stack)
    end
    assert(r.bin.get_item_count('stone')==7)
  elseif dt==950 then
    assert(r.out.get_item_count('iron-plate')==20 and r.rest.get_item_count()==9)
    r.suspended=t;storage.checkpoint='resumed';game.server_save('tg');log('TG_SAVED disabled')
  end
end
local loaded
script.on_load(function() loaded=storage.checkpoint end)
-- Server saves include the native movement phase after the initiating on_tick.
script.on_configuration_changed(function()
  if not enabled then
    local pos=api('state',storage.id).entity.position
    assert(math.abs(pos.x-storage.pos.x)<.16 and pos.y==storage.pos.y)
    storage.freeze=pos
  end
end)
colony.prepare(125,45)
script.on_event(defines.events.on_tick,function(event)
  local r,t=storage,event.tick
  if t<2 or r.done or not enabled and r.suspended then return end
  if script.test_arg then assert(script.test_arg==loaded) end
  if t==2 then setup(r) end
  local v=api('state',r.id);verify(r,v,t)
  if not enabled then disabled(r,v,t);return end
  if t==60 then assert(v.bay==r.a and v.status=='missing');save('waiting')
  elseif t==100 then api('name',r.b,'To')
  elseif t==450 then assert(v.status=='blocked' and v.pack and r.b.minable_flag);save('blocked')
  elseif t==660 then for _,w in ipairs(r.walls) do w.destroy() end
  elseif t>660 and v.booked==r.b and v.entity.position.x>10 and not r.walk then
    r.walk=v.entity.unit_number;save('recovery')
  elseif v.bay==r.b and not r.unloaded then
    assert(r.walk);api('mode',r.id,false);assert(v.entity.remove_item{name='iron-plate',count=11}==11)
    r.unloaded=t;save('partial')
  elseif r.unloaded and t==r.unloaded+60 then
    api('send',r.id,'From');companion(r)
  elseif r.unloaded and t==r.unloaded+360 then
    assert(api('listeners') and v.booked==r.a and v.pack and r.dock.get_signal(signal,red)==r.restid)
    assert(r.out.get_item_count()==0 and api('state',r.collect).booked==r.endbay)
    r.fork=t;r.pos=v.entity.position;save('claimed')
  elseif r.fork and t==(r.suspended or r.fork)+35 then api('stale',r.walk)
  elseif r.fork and t==(r.suspended or r.fork)+1150 then
    assert(v.bay==r.a and not v.booked and not v.pack and not v.target and r.b.minable_flag)
    assert(r.out.get_item_count()==20 and r.source.get_item_count()==0 and r.nest.get_item_count('tg-biter-worker')==1)
    assert(r.dock.get_signal(signal,red)==r.restid and game.forces.player.recipes[chest].enabled)
    local s=game.surfaces[1];assert(s.count_entities_filtered{name={'tg-mimic-walker','tg-mimic-pack','tg-mimic-salvage'}}==0)
    if r.suspended then
      assert(r.endbay.minable_flag and r.bin.get_item_count(chest)==1 and r.bin.get_item_count('stone')==7)
      assert(r.rest.get_item_count()==9 and s.count_entities_filtered{name=chest}==2)
    else assert(api('state',r.collect).bay==r.endbay and s.count_entities_filtered{name=chest}==3) end
    r.done=true;log('TG_DELIVERED '..t)
    if script.test_arg then script.finish_test(true) else game.server_save('tg');log('TG_SAVED') end
  end
  assert(t<5100,serpent.line{v.status,r.unloaded,r.fork})
end)
