-- A blocked stroke has already cost both drives. Its cargo stays at the source.
local scene=require('brigade-scene')
local profile=require('profile')
local cfg=require('__transportation-galore__.mechanical-bucket-brigade.settings')
local clearance=require('__transportation-galore__.mechanical-bucket-brigade.clearance')
local make,linked=scene.make,scene.linked
local iron,copper='iron-plate','copper-plate'
local cold
script.on_load(function() cold=storage.saved end)
local function geometry(s,a,b)
  local e=a.e
  a={entity=e}
  local function free(x,y,d)
    return s.can_place_entity{name=cfg.crane,position={x,y},direction=d,force='player'}
  end
  assert(e.tile_width==4 and e.tile_height==4)
  assert(e.selection_box.left_top.x==2 and e.selection_box.right_bottom.y==6)
  for d=0,12,4 do
    assert(not free(7,4,d) and free(8,4,d))
    assert(not free(4,7,d) and free(4,8,d))
    for x=-1.5,1.5 do for y=-1.5,1.5 do assert(not cfg.offset(a,x,y)) end end
    assert(cfg.offset(a,2.5,.5) and cfg.offset(a,-5.5,1.5))
    assert(not cfg.offset(a,5.5,2.5) and not cfg.offset(a,6.5,.5))
    assert(cfg.offset(a,12,0,true) and cfg.offset(a,8,8,true))
    assert(not cfg.offset(a,12,1,true) and not cfg.offset(a,3,3,true))
    local before=e.direction
    assert(e.rotate{} and e.direction==(before+4)%16)
  end
  assert(e.direction==4)
  local lip=make(cfg.crane,10,6,0)
  assert(not clearance.blocker(e,b.e.position))
  assert(clearance.blocker(e,{x=13,y=5})==lip)
  assert(lip.destroy{raise_destroy=true})
  log('TG_GEOMETRY four turns, overlap, edges, tangency and both reach limits')
end
local function fast(x,tag,energy)
  local s=game.surfaces[1]
  local ghost=assert(s.create_entity{name='entity-ghost',inner_name=cfg.crane,position={x,24},
    force='fast',direction=4,tags={tg_brigade=tag}})
  local _,e=ghost.revive{raise_revive=true};assert(e)
  local drive=s.find_entity('tg-brigade-drive',{x,24});drive.energy=energy
  return {e=e,drive=drive,bucket=s.find_entity('tg-brigade-bucket',{x,24})}
end
local target={version=1,take={{f=-6,r=0,peer=true}},put={}}
local function setup(s)
  local f=game.create_force('fast')
  f.technologies['tg-mechanical-bucket-brigade'].researched=true
  f.technologies['tg-brigade-speed'].researched=true
  storage.feed=s.create_entity{name='steel-chest',position={1.5,24.5},force=f}
  assert(storage.feed.insert{name=copper,count=30}==30)
  storage.fast=fast(4,{version=1,take={{f=-2.5,r=.5}},put={{f=6,r=0,peer=true}}},20000)
  storage.peer=fast(10,target,10000)
  storage.source=make('steel-chest',-1.5,5.5)
  storage.sink=make('steel-chest',18.5,4.5)
  storage.a=linked(4,4,{{f=-5.5,r=1.5}},{{f=12,r=0,peer=true}})
  storage.b=linked(16,4,{{f=-12,r=0,peer=true}},{{f=2.5,r=.5}})
  geometry(s,storage.a,storage.b)
  assert(storage.source.insert{name=iron,count=60}==60)
  game.forces.player.chart(s,{{-32,-32},{48,56}})
end
local function plans(s,p)
  p.set_controller{type=defines.controllers.god,surface=s,position={22,30}}
  assert(p.clear_cursor());local bp=p.cursor_stack;assert(bp.set_stack{name='blueprint'})
  local map=bp.create_blueprint{surface=s,force=p.force,area={{2,2},{6,6}},include_entities=true}
  local tag={version=1,take={{f=-5.5,r=1.5}},put={{f=8,r=-8,peer=true}}}
  for i,e in pairs(map) do assert(e==storage.a.e);bp.set_blueprint_entity_tag(i,'tg_brigade',tag) end
  assert(#bp.get_blueprint_entities()==1)
  p.build_from_cursor{position={22,30},flip_horizontal=true}
  p.build_from_cursor{position={32,30},direction=4}
  assert(p.clear_cursor())
  local count=0
  for _,g in pairs(s.find_entities_filtered{ghost_name=cfg.crane}) do
    local c=g.tags.tg_brigade;local flip=g.position.x<27
    assert(g.direction==(flip and 12 or 8),serpent.line{g.position,g.direction})
    assert(c.take[1].r==(flip and -1.5 or 1.5) and c.put[1].r==(flip and 8 or -8))
    local _,placed=g.revive{raise_revive=true};assert(placed and placed.tile_width==4)
    count=count+1
  end
  assert(count==2);log('TG_PLAN mirrored and rotated ghosts revived')
end
script.on_event(defines.events.on_tick,function(event)
  local t,s=event.tick,game.surfaces[1]
  if t<2 then return end
  if t==2 then setup(s) end
  local a,b=storage.a,storage.b
  if t==42 then
    assert(storage.fast.drive.energy==0 and storage.peer.drive.energy==0)
    assert(storage.peer.e.destroy{raise_destroy=true})
    storage.peer=fast(10,target,10000)
  elseif t==53 then
    assert(storage.fast.bucket.get_item_count(copper)==30 and storage.peer.bucket.get_item_count()==0)
    storage.fast.drive.energy=10000
  elseif t==73 then
    assert(storage.fast.drive.energy==0 and storage.peer.drive.energy==0)
    assert(storage.peer.bucket.get_item_count(copper)==30)
  elseif t==90 then
    assert(a.drive.energy==0 and b.drive.energy==10000)
    assert(a.bucket.get_item_count(iron)==30 and b.bucket.get_item_count()==0)
    storage.mid=linked(10,4,{},{})
    assert(clearance.blocker(a.e,b.e.position)==storage.mid.e)
    assert(a.e.custom_status.label[1]=='tg-brigade.obstruction')
  elseif t==150 then
    assert(not cold);storage.saved=true;game.server_save('tg');log('TG_SAVED interrupted sender=30')
  elseif cold and t==161 then
    profile();plans(s,game.get_player(1))
    assert(storage.mid.e.destroy{raise_destroy=true});assert(not clearance.blocker(a.e,b.e.position))
    log('TG_REJOIN 12 tiles')
  elseif t==221 then
    assert(a.bucket.get_item_count()==30 and b.bucket.get_item_count()==0 and a.drive.energy==0)
    assert(b.drive.energy==10000)
    a.drive.energy=20000;b.drive.energy=20000
  elseif t==310 then
    assert(storage.sink.get_item_count()==30)
    a.drive.energy=20000;b.drive.energy=20000
  elseif t==600 then
    assert(not game.forces.player.technologies['tg-brigade-speed'].researched)
    assert(storage.peer.bucket.get_item_count(copper)==30)
    assert(cold and storage.sink.get_item_count(iron)==60)
    log('TG_DELIVERED iron=60 in_transit=0');script.finish_test(true)
  end
  local total=storage.sink.get_item_count()+storage.source.get_item_count()
  local carried=storage.feed.get_item_count(copper)
  for _,e in pairs(s.find_entities_filtered{name='tg-brigade-bucket'}) do
    total=total+e.get_item_count(iron);carried=carried+e.get_item_count(copper)
  end
  assert(total==60 and carried==30,'conservation at '..t)
  if t>90 and t<=161 then
    assert(storage.sink.get_item_count()==0 and storage.source.get_item_count()==30)
    assert(a.bucket.get_item_count()==30 and b.bucket.get_item_count()==0)
  end
end)
