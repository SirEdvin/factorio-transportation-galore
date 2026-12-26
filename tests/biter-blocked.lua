local scene=require('biter-scene')
local ammo,feed,row=scene.ammo,scene.feed,scene.row
scene.prepare()
local function lane(s,y,ordered,shipment)
  local name=shipment and feed or ammo
  local route=ordered and {row(3,'loader',name,12),row(4,'unloader',name,12)} or nil
  local n=scene.stamp({{'nest',-12.5,y-1.5,{2}},{'trough',-9,y-1,{1,3}},
    {'loader',0,y-1,{2,4}},{'unloader',10,y-1,{3},{item=scene.item(name),target=12}}},route,ordered)
  scene.hatch(n[1],1);scene.stock(n[3],name,12)
  local walls={}
  if not shipment then
    scene.stock(n[2],feed,8)
    for x=-15,-7 do for dy=-4,2 do
      if x==-15 or x==-7 or dy==-4 or dy==2 then
        walls[#walls+1]=assert(s.create_entity{name='stone-wall',force='player',position={x+.5,y+dy+.5}})
      end
    end end
  end
  return {n=n,walls=walls,name=name}
end
local function blocked(n)
  local kind=defines.alert_type.custom
  for _,v in pairs(game.get_player(1).get_alerts{type=kind}) do
    for _,a in pairs(v[kind] or {}) do
      if a.target==n[2] or a.target==n[3] then
        assert(a.message[1]=='tg-biter.blocked',serpent.line(a.message));return true
      end
    end
  end
end
script.on_event(defines.events.on_tick,function(e)
  local t,s=e.tick,game.surfaces[1]
  if t<2 then return end
  if t==2 then
    game.get_player(1).teleport({-25,-25})
    storage.lanes={lane(s,-24,false,false),lane(s,-8,true,false),lane(s,8,false,true),lane(s,24,true,true)}
  end
  if t%30~=0 then return end
  if t==870 then
    local p=game.get_player(1)
    local n=storage.lanes[1].n
    assert(blocked(n))
    assert(p.teleport({0,-21}))
    p.opened=n[3]
  elseif t==900 then
    local p=game.get_player(1)
    assert(p.opened==storage.lanes[1].n[3],'loader closed')
    assert(p.gui.relative.tg_colony,'no colony panel')
    for _,o in pairs(rendering.get_all_objects('transportation-galore')) do
      if o.type=='text' then
        assert(o.text=='×' and #o.players==1 and o.players[1]==p and not storage.cross)
        storage.cross=o
      end
    end
    assert(storage.cross,'missing suspended link')
    p.opened=nil
  elseif t==930 then
    assert(not storage.cross.valid and not game.get_player(1).gui.relative.tg_colony)
    assert(game.get_player(1).teleport({-25,-25}))
  end
  for _,l in ipairs(storage.lanes) do
    local n=l.n
    if t<=900 or l.name==feed then
      assert(n[3].get_item_count(l.name)==12 and n[4].get_item_count()==0)
      if l.name==feed then assert(n[2].get_item_count()==0) end
    end
    if t==900 and l.name==ammo then
      assert(n[2].get_item_count()==4)
      assert(blocked(n),'missing path alert')
      for _,wall in pairs(l.walls) do assert(wall.destroy()) end
    elseif t==7500 and l.name==ammo then
      assert(not blocked(n),'stale path alert')
      assert(n[3].get_item_count()==0 and n[4].get_item_count(ammo)==12 and n[2].get_item_count()==4)
    end
  end
  if t==7500 then
    assert(scene.bags(ammo)==0 and scene.bags(feed)==0)
    log('TG_DELIVERED both path repairs, no self-funded pellet shipments');script.finish_test(true)
  end
end)
