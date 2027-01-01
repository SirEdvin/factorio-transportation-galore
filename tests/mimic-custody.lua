-- Engine feasibility only: no production dispatcher, blueprint writer or repair UI.
local scene=require('courier-scene')
scene.prepare(112,32)
local host,face='tg-test-bay','tg-test-visitor'
local enabled=settings.startup['tg-enable-mimic-probe'].value
local phase
script.on_load(function() phase=storage.stage end)
local function save(stage)
  storage.stage=stage;game.server_save('tg');log('TG_SAVED '..stage)
end
local function put(name,p,inner,tags)
  return (assert(game.surfaces[1].create_entity{name=name,position=p,force='player',inner_name=inner,tags=tags},name))
end
local function inv(e) return assert(e.get_inventory(defines.inventory.chest)) end
local function supply(r,name,count) assert(r.supply.insert{name=name,count=count}==count) end
local function plan(x,first)
  put('electric-energy-interface',{x,16});put('substation',{x+3,16})
  local port=put('roboport',{x,12})
  assert(port.get_inventory(defines.inventory.roboport_robot).insert{name='construction-robot',count=4}==4)
  local r={supply=put('passive-provider-chest',{x+3.5,12.5}),sites={},port=port}
  for n=1,2 do
    local p={x+n*3+.5,5.5}
    -- Hold the visitor order on the host ghost. Never issue an off-bay robot job.
    r.sites[n]={p=p,ghost=put('entity-ghost',p,host,{order=n})}
  end
  supply(r,first,2)
  return r
end
script.on_event(defines.events.on_robot_built_entity,function(ev)
  local e=ev.entity
  if e.name~=host and e.name~=face then return end
  local r=storage.rows[e.position.x<50 and 1 or 2]
  local a=r.sites[ev.tags.order]
  assert(e.position.x==a.p[1] and e.position.y==a.p[2])
  if e.name==host then
    assert(not a.bay and #inv(e)==0)
    a.bay=e;a.order=put('entity-ghost',a.p,face,{order=ev.tags.order})
    assert(a.order.valid and a.bay.valid)
  else
    assert(a.bay.valid and not a.visitor and inv(e).is_empty() and #inv(e)==48)
    a.visitor=e
  end
  storage.built=storage.built+1
  log('TG_ROBOT '..e.name..' '..e.position.x)
end)
local function partial()
  local a,b=table.unpack(storage.rows)
  assert(storage.built==2 and a.supply.get_item_count()==0 and b.supply.get_item_count(face)==2)
  assert(a.sites[1].order.valid and b.sites[1].ghost.valid and b.sites[1].ghost.tags.order==1)
  assert(not a.sites[2].order.valid and not b.sites[2].ghost.valid)
  assert(not b.sites[1].bay and not a.sites[1].visitor)
end
local function reconcile()
  local a,b=table.unpack(storage.rows)
  assert(storage.built==5 and a.supply.get_item_count()==0 and b.supply.get_item_count()==1)
  assert(b.supply.get_item_count(face)==1 and a.sites[2].bay.valid and not a.sites[2].visitor)
  assert(not b.sites[2].bay and not b.sites[2].visitor)
  for _,r in ipairs(storage.rows) do
    assert(r.sites[1].bay.valid and r.sites[1].visitor.valid)
    assert(r.port.logistic_network.available_construction_robots==4)
  end
  local s=game.surfaces[1]
  assert(s.count_entities_filtered{name=host}==3 and s.count_entities_filtered{name=face}==2)
  assert(s.count_entities_filtered{type={'item-entity','entity-ghost'}}==0)
end
-- Refuse at a genuinely occupied destination slot, undo the successful prefix.
local function move(from,to)
  local a,b=inv(from),inv(to)
  local moved={}
  for i=1,48 do
    if a[i].valid_for_read then
      if b[i].valid_for_read or not b[i].swap_stack(a[i]) then
        for _,k in ipairs(moved) do assert(a[k].swap_stack(b[k])) end
        return false,#moved
      end
      moved[#moved+1]=i
    end
  end
  return true
end
local function refuse(from,to)
  local a,b=inv(from),inv(to)
  assert(b[48].set_stack{name='stone',count=1})
  local ok,n=move(from,to)
  assert(not ok and n==1 and a[1].count==11 and a[48].count==7 and a.get_item_count()==18)
  assert(b[48].name=='stone' and b.get_item_count()==1)
  assert(b.remove{name='stone',count=1}==1)
end
local function depart(r)
  local e=r.sites[1].visitor
  local i=inv(e);assert(i[1].set_stack{name='iron-plate',count=11})
  assert(i[48].set_stack{name='copper-plate',count=7});i.set_bar(6)
  local pack=put('tg-test-pack',e.position);pack.operable=false;pack.destructible=false
  refuse(e,pack);assert(i.get_bar()==6 and move(e,pack) and i.is_empty() and e.destroy())
  local w=put('tg-test-walker',pack.position)
  w.commandable.set_command{type=defines.command.go_to_location,destination={w.position.x+20,w.position.y},
    radius=.1,distraction=defines.distraction.none,pathfind_flags={cache=false,allow_paths_through_own_entities=false,
    allow_destroy_friendly_entities=false}}
  r.walker,r.pack=w,pack
end
script.on_event(defines.events.on_entity_died,function(ev)
  local a=storage.rows[1]
  if ev.entity~=a.walker then return end
  assert(not storage.recovery)
  -- A local accessible salvage inventory stands in for collection, not a second visitor.
  local e=put('steel-chest',ev.entity.position)
  assert(move(a.pack,e) and inv(a.pack).is_empty() and a.pack.destroy())
  storage.recovery=e
end)
local function recovered()
  local a,b=table.unpack(storage.rows)
  assert(not a.walker.valid and not a.pack.valid and storage.recovery.valid)
  assert(storage.recovery.get_item_count('iron-plate')==11 and storage.recovery.get_item_count('copper-plate')==7)
  assert(b.pack.valid and b.walker.valid and b.pack.get_item_count('copper-plate')==7)
  assert(b.pack.position.x==storage.x and b.walker.position.x==storage.x)
end
script.on_configuration_changed(function()
  if not enabled then
    local b=storage.rows[2]
    assert(b.walker.commandable.has_command and not b.walker.disabled_by_script)
    b.walker.disabled_by_script=true
    storage.x=b.walker.position.x
    assert(b.pack.teleport(b.walker.position))
  end
end)
script.on_event(defines.events.on_tick,function(event)
  local t=event.tick
  if t<2 or storage.stage~=phase then return end
  if not phase then
    assert(enabled and t<3000,'first delivery timeout')
    if t==2 then
      game.speed=5;storage.built=0;storage.rows={plan(8,host),plan(90,face)}
    elseif t>=600 and storage.built==2 then
      local a,b=table.unpack(storage.rows)
      assert(a.sites[2].order.destroy() and b.sites[2].ghost.destroy())
      partial();save('partial')
    end
  elseif phase=='partial' then
    assert(enabled and t<6000,'second delivery timeout')
    local a,b=table.unpack(storage.rows)
    if not storage.supplied then
      partial();supply(a,face,1);supply(b,host,1);storage.supplied=t
    elseif storage.built==5 and not storage.left then
      if a.port.logistic_network.available_construction_robots<4 or b.port.logistic_network.available_construction_robots<4 then return end
      reconcile();depart(a);depart(b);storage.left=t
    elseif storage.left then
      for _,r in ipairs(storage.rows) do assert(r.pack.teleport(r.walker.position)) end
      if t-storage.left==30 then
        assert(b.walker.position.x>b.sites[1].p[1]+1 and a.walker.position.x>a.sites[1].p[1]+1)
        assert(a.walker.die());storage.x=b.walker.position.x
        recovered();save('walking')
      end
    end
  elseif phase=='walking' then
    assert(not enabled);recovered()
    local b=storage.rows[2]
    if not storage.drained then
      local landing=put(face,b.sites[1].bay.position)
      refuse(b.pack,landing);assert(inv(landing).is_empty() and landing.destroy())
      storage.drain=put('steel-chest',{99.5,9.5})
      assert(inv(storage.drain)[1].swap_stack(inv(b.pack)[1]));storage.drained=t
    end
    assert(storage.drain.get_item_count('iron-plate')==11 and b.pack.get_item_count()==7)
    if t-storage.drained==100 then save('disabled') end
  elseif phase=='disabled' then
    assert(enabled)
    local b=storage.rows[2]
    local target=b.sites[1].bay.position
    if not storage.resuming then
      recovered();storage.resuming=t
      b.walker.disabled_by_script=false
      b.walker.commandable.set_command{type=defines.command.go_to_location,destination=target,
        radius=.1,distraction=defines.distraction.none,pathfind_flags={cache=false,
        allow_paths_through_own_entities=false,allow_destroy_friendly_entities=false}}
    end
    local p=b.walker.position
    assert(b.pack.teleport(p) and b.pack.get_item_count()==7 and storage.drain.get_item_count()==11)
    if math.abs(p.x-target.x)>=.5 or math.abs(p.y-target.y)>=.5 then return end
    assert(b.walker.destroy())
    local e=put(face,b.sites[1].bay.position)
    assert(move(b.pack,e) and inv(b.pack).is_empty() and b.pack.destroy())
    assert(e.get_item_count()==7 and inv(e)[48].name=='copper-plate' and storage.drain.get_item_count()==11)
    local s=e.surface
    assert(s.count_entities_filtered{name={'tg-test-pack','tg-test-walker'},force='player'}==0)
    assert(s.count_entities_filtered{name=face}==1 and s.count_entities_filtered{type='item-entity'}==0)
    log('TG_DELIVERED 3 bays, 2 visitors paid, 1 cancelled visitor unspent, 18 recovered, 11 drained, 7 retained')
    script.finish_test(true)
  end
end)
