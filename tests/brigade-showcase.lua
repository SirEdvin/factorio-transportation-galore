local scene=require('brigade-scene')
local make=scene.make
-- Two independent lines. The probe supplies stock and drains the sulfur input only.
local function setup(s,p)
  if p then p.teleport({-15.5,10.5});p.set_controller{type=defines.controllers.god,surface=s,position={0,0}};assert(p.teleport({0,11}));p.zoom=1 end
  game.forces.player.recipes['iron-stick'].enabled=true
  game.forces.player.recipes.sulfur.enabled=true
  game.forces.player.chart(s,{{-32,-32},{32,32}})
  local at=make
  at('electric-energy-interface',-15,0)
  at('substation',-13,0);at('substation',0,0);at('substation',13,0)
  storage.a=scene.linked(-4,-3,{{f=-3.5,r=1.5}},{{f=8,r=0,peer=true}})
  storage.b=scene.linked(4,-3,{{f=-8,r=0,peer=true}},{{f=3.5,r=1.5}})
  storage.c=scene.linked(0,4,{{f=-5.5,r=.5}},{{f=4.5,r=-1.5}})
  for i,key in ipairs{'circuit_red','circuit_green'} do
    local pole=at('medium-electric-pole',i==1 and -3.5 or 3.5,5.5)
    local id=defines.wire_connector_id[key]
    assert(storage.c.e.get_wire_connector(id,true).connect_to(pole.get_wire_connector(id,true)))
  end
  for i=0,3 do at('tg-brigade-crane',-9+6*i,25,4*i) end
  storage.use=0
  storage.left=at('steel-chest',-7.5,-1.5)
  storage.right=at('steel-chest',7.5,-1.5)
  for _,x in ipairs{-7.5,7.5} do
    local m=at('assembling-machine-2',x,-4.5)
    m.set_recipe(x<0 and 'iron-stick' or 'iron-gear-wheel')
    at('fast-inserter',x,-2.5,x<0 and 0 or 8).disabled_by_script=true
  end
  storage.tank=at('storage-tank',-5.5,4.5)
  storage.plant=at('chemical-plant',5.5,3.5)
  storage.plant.set_recipe('sulfur')
  for i=1,storage.plant.fluids_count do
    local filter=storage.plant.get_fluid_filter(i)
    if filter and filter.name=='water' then storage.port=i end
  end
  assert(storage.port)
  for x=-15,15 do
    local belt=at('transport-belt',x+.5,1.5,4)
    for i=1,2 do belt.get_transport_line(i).insert_at_back{name=i==1 and 'coal' or 'iron-ore',count=1} end
  end
  for x=-11,-9 do at('pipe',x+.5,3.5) end
  for x=8,11 do at('pipe',x+.5,4.5) end
end
local function shot(name,x,y,w,h,alt)
  game.take_screenshot{player=game.get_player(1),surface=game.surfaces[1],position={x,y},zoom=1,
    resolution={w,h},path=name..'.png',show_gui=false,show_entity_info=alt or false,
    hide_clouds=true,force_render=true}
end
script.on_event(defines.events.on_tick,function(event)
  local t=event.tick
  if t==2 then setup(game.surfaces[1],game.get_player(1)) end
  if not script.test_arg then
    if t==40 then shot('idle',0,0,800,512) end
    if t==57 then shot('routing',0,0,800,512,true) end
    if t==66 then shot('directions',0,24,800,256) end
    local p=game.get_player(1)
    if t==74 then assert(p.teleport({0,4}))
    elseif t==102 then
      assert(p.selected==storage.c.e,'hover the crane')
      shot('guides',0,4,864,864)
    elseif t==105 then assert(p.teleport({0,11})) end
    if t==40 or t==130 then assert(not p.selected or p.selected.name~='tg-brigade-crane') end
  end
  if t==130 then
    assert(storage.left.insert{name='iron-plate',count=90}==90)
    assert(storage.tank.add_fluid(1,{name='water',amount=150})==150)
  end
  if t<130 or storage.done then return end
  local f=storage.plant.get_fluid(storage.port)
  if f then
    assert(f.name=='water' and f.amount==75,serpent.line(f))
    storage.use=storage.use+storage.plant.remove_fluid(storage.port,75).amount
    log('TG_WATER '..t..' '..storage.use)
  end
  local items=storage.right.get_item_count('iron-plate')
  assert(items+storage.left.get_item_count()+storage.a.bucket.get_item_count()+storage.b.bucket.get_item_count()==90)
  if t>=130 and t<550 and t%2==0 and not script.test_arg then
    game.take_screenshot{surface=game.surfaces[1],player=game.get_player(1),position={0,0},zoom=1,resolution={800,512},show_entity_info=false,
      path=string.format('%03d.png',(t-130)/2),show_gui=false,hide_clouds=true,force_render=true}
  end
  if t==555 then
    assert(items==90 and storage.use==150 and not storage.tank.get_fluid(1),serpent.line{items,storage.use})
    storage.done=true;log('TG_DELIVERED 90 plates and 150 water');script.finish_test(true)
  end
end)
