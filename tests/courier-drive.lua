-- Graphical replay: walk south on TG_CROSS. In remote view point at the
-- folded beetle in the centre and use Ctrl+Shift+R, then Ctrl+Shift+W.
local scene=require('courier-scene')
local put=scene.put
scene.prepare(24,18)
local function photo(p,name,alt)
  game.take_screenshot{player=p,position={1,2.5},resolution={960,544},zoom=1,show_gui=false,
    hide_clouds=true,show_entity_info=alt or false,force_render=true,path=name..'.png'}
end
local function setup(p)
  local s,f=p.surface,p.force
  f.technologies['tg-clockwork-couriers'].researched=true
  f.technologies.electronics.researched=true
  f.technologies.automation.researched=true
  f.chart(s,{{-24,-24},{24,24}})
  assert(p.teleport({4.5,.5}));p.zoom=1
  local function make(name,x,y,d)
    return assert(s.create_entity{name=name,position={x,y},force=f,direction=d or 0})
  end
  local w=put('electric',0,5,12,f)
  s.find_entity('tg-beetle-drive',w.position).energy=3200000
  put('arrow',-7,5,0,f);put('arrow',7,5,12,f)
  local src=put('loader',-7,0,4,f)
  assert(src.insert{name='iron-plate',count=12}==12)
  storage.dst=put('unloader',7,0,8,f)
  put('junction',-4,0,4,f)
  make('assembling-machine-1',.5,.5).set_recipe('copper-cable')
  storage.arm=make('inserter',8.5,.5,12)
  storage.gears=make('assembling-machine-1',10.5,.5);storage.gears.set_recipe('iron-gear-wheel')
  make('substation',6,-3);make('electric-energy-interface',10,-3)
  for y=-4,7 do make('transport-belt',-2.5,y+.5,8) end
  storage.b=put('beetle',0,5,12,f)
  storage.box=s.find_entity('tg-beetle-basket',w.position)
end
script.on_event(defines.events.on_tick,function(event)
  local p,t=game.connected_players[1],event.tick
  if not p or t<2 or storage.done then return end
  if t==2 then setup(p) end
  local b=storage.b
  if t==382 then photo(p,'working') end
  if t==420 then photo(p,'route',true) end
  if t==452 then photo(p,'flight') end
  if t>1800 and not storage.back then error(serpent.line{b.position,b.custom_status,p.position,storage.drop}) end
  if t%5==0 and t>=120 and not storage.back then photo(p,string.format('lap-%04d',t)) end
  if not storage.wait and b.custom_status.label[2][1]=='tg-beetle.yield' then
    assert(b.position.x==3.5 and storage.box.get_item_count()==12 and storage.gears.products_finished==0)
    storage.wait=t;photo(p,'waiting');log('TG_CROSS')
  end
  if storage.wait and not storage.release and b.position.x>3.5 then
    assert(p.position.y>1 and t>storage.wait);storage.release=t;log('TG_CLEAR')
  end
  if storage.release and not storage.crossed and p.position.y>7 then
    storage.crossed=true;log('TG_SOUTH')
  end
  if storage.release and not storage.drop and storage.box.get_item_count()==0 then
    local held=storage.arm.held_stack
    local plates=held.valid_for_read and held.name=='iron-plate' and held.count or 0
    assert(storage.dst.get_item_count('iron-plate')+plates==12)
    storage.drop=t;log('TG_DROP '..plates..' in hand')
  end
  if storage.drop and not storage.back and b.position.x==.5 and b.position.y==5.5 then
    storage.back=t;photo(p,'return');log('TG_RETURN')
    local w=put('electric',-8,-8,4,p.force)
    w.surface.find_entity('tg-beetle-drive',w.position).energy=1600000
    storage.start=w
    storage.bad=put('beetle',-8,-8,4,p.force)
    storage.truck=p.surface.create_entity{name='car',force=p.force,position={-6.5,-7.5}}
  end
  if not storage.back then return end
  local u=t-storage.back
  local e=storage.bad
  if u==340 then
    assert(b.custom_status.label[2][1]=='tg-beetle.stock' and storage.box.get_item_count()==0)
    photo(p,'idle')
  end
  if u==145 then
    assert(e.custom_status.label[2][1]=='tg-beetle.yield');storage.truck.destroy()
    storage.wall=p.surface.create_entity{name='gate',force=p.force,position={-6.5,-7.5}}
  elseif u==200 then
    assert(e.custom_status.label[2][1]=='tg-beetle.blocked');storage.wall.destroy();storage.start.destroy{raise_destroy=true}
    p.set_controller{type=defines.controllers.remote,position=e.position,surface=e.surface};p.zoom=1
  elseif u==275 then
    assert(e.position.x==-7.5 and e.custom_status.label[2][1]=='tg-beetle.blocked')
    assert(p.controller_type==defines.controllers.remote);log('TG_REMOTE')
  elseif u>275 and not storage.turned and e.orientation==.5 then
    storage.turned=true;log('TG_TURNED')
  elseif storage.turned and e.position.y>-7 then
    assert(storage.gears.products_finished>0 and p.controller_type==defines.controllers.remote)
    scene.no_captions();storage.done=true
    log('TG_DELIVERED full loop, gears, traffic and remote hand winding')
  end
end)
