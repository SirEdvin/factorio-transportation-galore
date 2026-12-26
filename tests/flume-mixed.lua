-- Compare restart with removal of a partially unloaded crate on a robot-built copy.
local check=require('profile')
local wood,steel,plate='tg-flume-crate','tg-flume-steel-crate','iron-plate'
local cold
script.on_load(function() cold=storage.saved end)
script.on_init(function()
  check()
  local s=game.surfaces[1]
  s.request_to_generate_chunks({0,0},2);s.force_generate_chunk_requests()
  local tiles={}
  for x=-18,18 do for y=-12,12 do tiles[#tiles+1]={name='stone-path',position={x,y}} end end
  s.set_tiles(tiles,true,true,true)
  for _,e in pairs(s.find_entities_filtered{area={{-18,-12},{19,13}},type={'tree','resource','simple-entity'}}) do e.destroy() end
  log('TG_SCENE_READY')
end)
local function put(name,x,y,d)
  return assert(game.surfaces[1].create_entity{name=name,position={x,y},force='player',direction=d or 0,raise_built=true})
end
local function setup(s)
  local f=game.forces.player
  f.technologies['tg-hydraulic-flumes'].researched=true
  storage.grid=put('electric-energy-interface',-4,5)
  put('substation',0,5);put('substation',-10,5);put('substation',10,5)
  local port=put('roboport',4,6)
  assert(port.get_inventory(defines.inventory.roboport_robot).insert{name='construction-robot',count=24}==24)
  local supply=put('passive-provider-chest',7.5,6.5)
  local function tile(x,y,d,role)
    local name='tg-flume-'..(role or 'channel')
    assert(supply.insert{name=name,count=1}==1)
    put(name,x+.5,y+.5,d)
  end
  for x=-11,-3 do
    tile(x,-2,x==-3 and 8 or 4,x==-10 and 'loader' or x==-4 and 'collector' or nil)
    tile(x,0,x==-11 and 0 or 12)
  end
  tile(-3,-1,8);tile(-11,-1,0,'pump')
  local inv=game.create_inventory(1)
  local plan=inv[1];plan.set_stack{name='blueprint',count=1}
  plan.create_blueprint{surface=s,force=f,area={{-11,-2},{-2,1}},include_entities=true}
  storage.built=0
  assert(#plan.build_blueprint{surface=s,force=f,position={6.5,-.5},skip_fog_of_war=true,raise_built=true}==20)
  inv.destroy()
end
script.on_event(defines.events.on_robot_built_entity,function(e)
  assert(e.entity.position.x>0);storage.built=storage.built+1
end)
local function start(s,pump)
  local x,y=pump.position.x,pump.position.y
  local src=assert(s.find_entity('tg-flume-loader',{x+1,y-1}))
  local dst=assert(s.find_entity('tg-flume-collector',{x+7,y-1}))
  assert(src.get_item_count()==0 and dst.get_item_count()==0)
  assert(put('pipe',x-1,y).add_fluid_segment_fluid(1,{name='water',amount=80})==80)
  dst.get_inventory(defines.inventory.chest).set_bar(2)
  assert(dst.insert{name=plate,count=52}==52)
  local inv=src.get_inventory(defines.inventory.chest)
  assert(inv[1].set_stack(storage.hull) and inv[2].set_stack{name=wood,count=1})
  assert(src.insert{name=plate,count=144}==144)
  return {src=src,dst=dst,pump=pump,area={{x-.5,y-1.5},{x+8.5,y+1.5}}}
end
local function stopped(s,a)
  local boats=s.find_entities_filtered{name='tg-flume-float',area=a.area}
  assert(#boats==2 and a.src.get_item_count()==0 and a.dst.get_item_count(plate)==100)
  for _,b in pairs(boats) do
    assert(b.get_item_count(plate)==48)
    if b.get_item_count(storage.hull)==1 then
      assert(b.position.x==a.dst.position.x and (not a.metal or a.metal==b));a.metal=b
    else
      assert(b.get_item_count(wood)==1 and b.position.x==a.dst.position.x-1 and (not a.wood or a.wood==b));a.wood=b
    end
  end
  assert(a.wood and a.metal)
end
script.on_event(defines.events.on_tick,function(event)
  local t,s=event.tick,game.surfaces[1]
  if t==2 then setup(s) end
  if storage.built~=20 then assert(t<1600);return end
  if not storage.run then
    assert(not game.forces.player.technologies['tg-steel-flume-crates'].researched)
    storage.hull={name=steel,count=1,quality=script.feature_flags.quality and 'uncommon' or 'normal'}
    for _,p in pairs(s.find_entities_filtered{name='tg-flume-pump'}) do
      storage[p.position.x<0 and 'run' or 'cut']=start(s,p)
    end
    storage.start=t
  end
  local a,b=storage.run,storage.cut
  if not cold then
    if t==storage.start+440 then
      stopped(s,a);stopped(s,b);assert(storage.grid.destroy())
    elseif t==storage.start+530 then
      stopped(s,a);stopped(s,b)
      assert(a.pump.custom_status.label[1]=='tg-flume.power' and b.pump.custom_status.label[1]=='tg-flume.power')
      storage.saved=t;game.server_save('tg');log('TG_SAVED half steel, wood queued '..t)
    end
    return
  end
  local dt=t-storage.saved
  if dt==1 then
    check();stopped(s,a);stopped(s,b)
    a.dst.get_inventory(defines.inventory.chest).set_bar()
    assert(b.dst.destroy{raise_destroy=true})
    local boxes=s.find_entities_filtered{name='tg-flume-salvage'}
    assert(#boxes==1);storage.box=boxes[1]
    local p=b.pump.position
    b.dst=put('tg-flume-collector',p.x+7,p.y-1,4)
    assert(put('pipe',p.x-2,p.y).add_fluid_segment_fluid(1,{name='water',amount=4})==4)
  elseif dt==60 then
    stopped(s,a);assert(b.dst.get_item_count()==0 and b.wood.get_item_count(plate)==48)
    put('electric-energy-interface',-4,5)
  elseif dt>60 then
    if a.metal.position.x==a.src.position.x and a.metal.position.y==a.src.position.y then a.returned=true end
    if a.wood.position.x==a.src.position.x and a.wood.position.y==a.src.position.y then a.followed=true end
    if dt==760 then
      assert(a.returned and a.followed and a.dst.get_item_count(plate)==196 and b.dst.get_item_count(plate)==48)
      assert(a.metal.get_item_count(storage.hull)==1 and a.metal.get_item_count()==1 and not b.metal.valid)
      for _,line in pairs{a,b} do assert(line.wood.get_item_count(wood)==1 and line.wood.get_item_count()==1) end
      assert(#s.find_entities_filtered{name='tg-flume-float'}==3)
      assert(storage.box.get_item_count(storage.hull)==1 and storage.box.get_item_count(plate)==148)
      log('TG_DELIVERED preserved both hulls, removed steel recovered once');script.finish_test(true)
    end
  end
end)
