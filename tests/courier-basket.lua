local scene=require('courier-scene')
local put=scene.put
scene.prepare(36,45)
local iron='iron-plate'
local function lane(f,y,tag,stock,expected,item)
  local w=put('burner',0,y,4,f)
  local src=put('loader',1,y,4,f,tag)
  local dst=put('unloader',4,y,4,f)
  put('burner',5,y,4,f,{mode='collect'})
  item=item or iron
  assert(w.insert{name='coal',count=1}==1 and src.insert{name=item,count=stock}==stock)
  local l={w=w,src=src,dst=dst,item=item,expected=expected,stock=stock}
  storage.lanes[#storage.lanes+1]=l
  return l
end
local function setup(s)
  local f=game.forces.player
  f.technologies['tg-clockwork-couriers'].researched=true
  storage.lanes={}
  storage.full=lane(f,0,{limit=12},47,48)
  lane(f,2,{limit=12,full=false},12,12)
  lane(f,4,{limit=3},5,5)
  lane(f,6,nil,11,10,'nuclear-reactor')
  lane(f,8,{limit=48,full=false,pass=true},5,5)
  local level1=game.create_force('first')
  scene.tech(level1,'basket',1)
  lane(level1,10,nil,25,24)
  if script.feature_flags.quality then
    local l=lane(f,12,{filter={name=iron,quality='normal',comparator='>'}},50,48)
    assert(l.src.insert{name=iron,count=48,quality='uncommon'}==48)
    l.quality='uncommon';l.stock=98
    local mixed=lane(f,14,{pass=true},9,48)
    local src=put('loader',2,14,4,f,{filter={name=iron,quality='normal',comparator='>='}})
    assert(src.insert{name=iron,count=48,quality='uncommon'}==48 and src.insert{name=iron,count=39}==39)
    put('unloader',3,14,4,f,{filter={name=iron,quality='uncommon',comparator='='}})
    mixed.extra,mixed.stock=src,96
  end
  scene.tech(f,'basket',2)
  assert(not f.technologies['tg-beetle-winding-1'].researched and not f.technologies['tg-beetle-range-1'].researched)
  local copy=game.create_force('copy')
  local function make(name,x,y) return assert(s.create_entity{name=name,position={x,y},force=copy}) end
  make('electric-energy-interface',4,37);make('substation',8,37)
  local port=make('roboport',14,37)
  assert(port.get_inventory(defines.inventory.roboport_robot).insert{name='construction-robot',count=8}==8)
  local supply=make('passive-provider-chest',10.5,35.5)
  for _,role in ipairs{'burner','loader','unloader'} do assert(supply.insert{name='tg-beetle-'..role,count=2}==2) end
  storage.built=0
end
local function stamp(s)
  local inv=game.create_inventory(1)
  local bp=inv[1]
  bp.set_stack{name='blueprint',count=1}
  local map=bp.create_blueprint{surface=s,force='player',area={{0,0},{4.75,.75}},include_entities=true}
  -- Script capture skips the player blueprint event. Supply only the loading policy.
  for i,e in pairs(map) do
    if e.name=='tg-beetle-loader' then bp.set_blueprint_entity_tag(i,'tg_courier',{limit=12,full=true}) end
  end
  local ghosts=bp.build_blueprint{surface=s,force='copy',position={13,30},skip_fog_of_war=true,raise_built=true}
  assert(#ghosts==3,#ghosts)
  inv.destroy()
end
script.on_event(defines.events.on_robot_built_entity,function(event)
  local e=event.entity
  assert(e.force==game.forces.copy and e.get_item_count()==0)
  storage.built=storage.built+1
  if e.name=='tg-beetle-burner' then storage.w=e
  elseif e.name=='tg-beetle-loader' then storage.src=e;assert(event.tags.tg_courier.full)
  else storage.dst=e end
end)
script.on_event(defines.events.on_tick,function(event)
  local t,s=event.tick,game.surfaces[1]
  if t<2 then return end
  if t==2 then setup(s) end
  if t==1350 then
    for _,l in ipairs(storage.lanes) do put('beetle',0,l.w.position.y-.5,4,l.w.force) end
  elseif t==1600 then
    local l=storage.full
    assert(l.src.get_item_count()==47 and l.dst.get_item_count()==0)
    assert(l.src.insert{name=iron,count=1}==1);l.stock=48
    stamp(s)
  elseif t==1950 then
    for i,l in ipairs(storage.lanes) do
      local count=l.dst.get_item_count{name=l.item,quality=l.quality or 'normal'}
      assert(count==l.expected,i..' got '..count)
      assert(l.src.get_item_count()+(l.extra and l.extra.get_item_count() or 0)+count==l.stock)
      assert(l.dst.get_inventory(defines.inventory.chest)[1].quality.name==(l.quality or 'normal'))
    end
    log('TG_BASKETS legacy full=48 explicit=12 legacy small=5 native=10 pass=5 first=24 quality='..tostring(script.feature_flags.quality))
  end
  if storage.built==3 and not storage.copy then
    assert(not game.forces.copy.technologies['tg-clockwork-couriers'].researched)
    assert(not game.forces.copy.recipes['tg-beetle'].enabled)
    assert(not game.forces.copy.technologies['tg-beetle-basket-1'].researched)
    storage.copy=t
    assert(storage.w.insert{name='coal',count=1}==1 and storage.src.insert{name=iron,count=48}==48)
  end
  if storage.copy and t==storage.copy+1320 then
    local p=storage.w.position
    put('beetle',p.x-.5,p.y-.5,4,'copy')
  end
  if storage.copy and t==storage.copy+1750 then
    assert(t>1950 and storage.dst.get_item_count(iron)==12 and storage.src.get_item_count(iron)==36)
    log('TG_DELIVERED robot copy 12, 36 remain');script.finish_test(true)
  end
end)
