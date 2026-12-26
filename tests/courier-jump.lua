local scene=require('courier-scene')
local put=scene.put
scene.prepare(48,46)
local iron='iron-plate'
local cold
script.on_load(function() cold=storage.saved end)
local function make(name,x,y,d)
  return assert(game.surfaces[1].create_entity{name=name,position={x,y},direction=d or 4,force='player'})
end
local function launch(x,y,d)
  local f=game.forces.player
  local w=put('electric',x,y,d,f)
  local drive=assert(w.surface.find_entity('tg-beetle-drive',w.position));drive.energy=1600000
  local dx,dy=d==4 and 1 or 0,d==8 and 1 or 0
  local l=put('loader',x+dx,y+dy,d,f)
  assert(l.insert{name=iron,count=12}==12)
  local e=put('beetle',x,y,d,f)
  return {e=e,box=assert(e.surface.find_entity('tg-beetle-basket',e.position)),loader=l}
end
local function setup(s)
  local f=game.forces.player
  if game.get_player(1) then game.get_player(1).teleport({-8,-8}) end
  game.speed=3;storage.rows={}
  for i=1,5 do
    local y=i==5 and 34 or i*6;local a=launch(0,y,4);storage.rows[i]=a
    a.machine=make('assembling-machine-2',3.5,y+.5)
    if i==1 then
      make('steel-chest',5.5,y+.5);make('steel-chest',6.5,y+.5)
      a.dst=put('unloader',7,y,4,f)
    elseif i==2 or i==3 then put('junction',5,y,4,f)
    elseif i==4 then
      storage.walk=launch(5,y-2,8)
    else
      storage.second=launch(5,y-5,8)
      for j=1,3 do make('steel-chest',5.5,y-j+.5) end
    end
  end
  for x=1,45,2 do make('straight-rail',x,41) end
  storage.train=make('locomotive',6,41);storage.train.insert{name='coal',count=4}
  storage.ground=put('beetle',19,41,4,f)
end
local function locked(x,y)
  local s=game.surfaces[1];local p={x+.5,y+.5}
  assert(s.can_place_entity{name='tg-beetle',position=p,force='player',build_check_type=defines.build_check_type.manual})
  local e=s.create_entity{name='tg-beetle',position=p,force='player',raise_built=true}
  if not e or not e.valid then return true end
  assert(e.destroy{raise_destroy=true});return false
end
local function check(a)
  local p,q=a.e.position,a.box.position
  assert(p.x==q.x and p.y==q.y and a.e.health==a.e.max_health,serpent.line{p,q})
  assert(a.box.get_item_count(iron)==12)
end
script.on_event(defines.events.on_tick,function(event)
  local t,s=event.tick,game.surfaces[1]
  if t<2 or storage.done then return end
  if t==2 then setup(s) end
  if t<70 then storage.train.train.speed=.3 end
  local a,b,c,w,j=table.unpack(storage.rows)
  if t==210 then
    log('TG_GROUND_TRAIN '..t)
    assert(not storage.ground.valid,serpent.line(storage.train.position))
    check(a);check(b);check(c)
    assert(a.e.position.x>1.5 and a.e.position.x<7.5,serpent.line{a.e.position,a.e.custom_status})
    assert(locked(1,12) and locked(5,12) and locked(6,12))
    assert(locked(1,18) and locked(5,18) and locked(6,18))
    storage.saved=t;game.server_save('flight')
  end
  if t>=211 and t<=260 then
    check(a);check(w);check(j);check(storage.walk);check(storage.second)
    assert(a.machine.health==a.machine.max_health)
    log('TG_TRACE '..serpent.line{t,a.e.position,a.e.custom_status.label[3],w.e.position,j.e.position,storage.second.e.position})
  end
  if t==211 then
    if cold then log('TG_COLD '..t) end
    assert(w.e.position.x>1.5 and storage.walk.e.position.y==23.5)
    assert(j.e.position.x>1.5 and storage.second.e.position.y==30.5)
    assert(tonumber(a.e.custom_status.label[3])==307)
    assert(c.e.destroy{raise_destroy=true});assert(not c.box.valid)
    assert(not locked(1,18) and not locked(5,18) and not locked(6,18))
    storage.block=make('steel-chest',5.5,12.5)
  elseif t==270 then
    check(b);assert(b.e.position.x==1.5 and b.e.custom_status.label[2][1]=='tg-beetle.blocked')
    assert(storage.block.destroy());assert(not locked(5,12) and not locked(6,12))
    assert(b.e.destroy{raise_destroy=true});assert(not locked(1,12))
    local count=0
    for _,v in pairs(s.find_entities_filtered{type='item-entity'}) do if v.stack.name==iron then count=count+v.stack.count end end
    assert(count==24,count)
  elseif t==380 then
    assert(a.dst.get_item_count(iron)==12 and a.box.get_item_count()==0)
    assert(storage.walk.e.position.y>24.5 and storage.second.e.position.y>34.5)
    storage.done=true;log('TG_DELIVERED six-tile flight, train, contention, cancellation and salvage')
    if script.test_arg then assert(cold==210);script.finish_test(true) else game.server_save('tg');log('TG_SAVED') end
  end
end)