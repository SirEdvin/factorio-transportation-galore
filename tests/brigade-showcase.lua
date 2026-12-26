local scene=require('brigade-scene')
local make,crane=scene.make,scene.crane
-- Two independent lines. The probe supplies stock and drains the sulfur input only.
local function setup(s,p)
  if p then p.teleport({-15.5,10.5});p.set_controller{type=defines.controllers.god,surface=s,position={0,0}};assert(p.teleport({0,2}));p.zoom=1 end
  game.forces.player.recipes['iron-stick'].enabled=true
  game.forces.player.recipes.sulfur.enabled=true
  game.forces.player.chart(s,{{-32,-32},{32,32}})
  local at=make
  at('electric-energy-interface',-15,0)
  at('substation',-13,0);at('substation',0,0);at('substation',13,0)
  storage.a=crane(-3,-3,{f=-4.5,r=1.5})
  storage.b=crane(3,-3,nil,{f=4.5,r=1.5})
  storage.c=crane(0,4,{f=-5.5,r=.5},{f=4.5,r=-1.5})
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
script.on_event(defines.events.on_tick,function(event)
  local t=event.tick
  if t==2 then setup(game.surfaces[1],game.get_player(1)) end
  if t==130 then
    assert(storage.left.insert{name='iron-plate',count=90}==90)
    assert(storage.tank.add_fluid(1,{name='water',amount=150})==150)
  end
  if t<130 or storage.done then return end
  local f=storage.plant.get_fluid(storage.port)
  if f then
    assert(f.name=='water' and f.amount==50,serpent.line(f))
    storage.use=storage.use+storage.plant.remove_fluid(storage.port,50).amount
    log('TG_WATER '..t..' '..storage.use)
  end
  local items=storage.right.get_item_count('iron-plate')
  assert(items+storage.left.get_item_count()+storage.a.bucket.get_item_count()+storage.b.bucket.get_item_count()==90)
  if t>=150 and t<550 and t%2==0 and not script.test_arg then
    game.take_screenshot{surface=game.surfaces[1],position={0,2},zoom=1,resolution={704,480},
      path=string.format('%03d.png',(t-150)/2),show_gui=false,hide_clouds=true,force_render=true}
  end
  if t==555 then
    assert(items==90 and storage.use==150 and not storage.tank.get_fluid(1),serpent.line{items,storage.use})
    storage.done=true;log('TG_DELIVERED 90 plates and 150 water');script.finish_test(true)
  end
end)
