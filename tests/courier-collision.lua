-- Compare placement with the swept body query before classifying a failed step.
local scene=require('courier-scene')
scene.prepare(44,40)
script.on_event(defines.events.on_tick,function(event)
  if event.tick<2 then return end
  local s=game.surfaces[1]
  game.get_player(1).teleport({-8,-8})
  local function make(name,x,y)
    return assert(s.create_entity{name=name,position={x,y},force='player',direction=4,
      cliff_orientation='west-to-east'},name)
  end
  local function occupied(e,x,y)
    local open=s.can_place_entity{name='tg-beetle',position={x,y},force='player',build_check_type=defines.build_check_type.manual}
    local function hit(left,right)
      for _,v in pairs(s.find_entities_filtered{area={{left,y-.29},{right,y+.29}},collision_mask={'player','train','car'}}) do
        if v==e then return true end
      end
      return false
    end
    assert(not open,e.name)
    assert(hit(x-.29,x+.29) and hit(x-.35,x+.29),e.name)
    assert(not hit(x+4-.29,x+4+.29),e.name)
    log('TG_CONTACT '..e.name..' manual='..tostring(open)..' swept=true')
  end
  if event.tick>2 then
    local train=storage.train
    if train.position.x>14 then
      assert(train.train.speed>0)
      occupied(train,15.5,37.5)
      log('TG_DELIVERED native placement and footprint contacts')
      script.finish_test(true)
    end
    assert(event.tick<50)
    return
  end
  for i,name in ipairs{'character','car','stone-wall','cliff','tg-beetle'} do
    local e=make(name,10.5,i*6+.5)
    occupied(e,e.position.x,e.position.y)
  end
  for x=1,41,2 do make('straight-rail',x,37) end
  local train=make('locomotive',10,37)
  occupied(train,10.5,37.5)
  storage.train=train;train.insert{name='coal',count=1};train.train.speed=.3
  scene.put('electric',24,4,4,'player')
  scene.put('junction',28,4,4,'player')
  for _,x in ipairs{25.5,28.5,29.5} do
    local e=make('character',x,4.5)
    occupied(e,x,4.5)
    assert(s.can_place_entity{name='tg-beetle',position={x,5.5},force='player',build_check_type=defines.build_check_type.manual})
    e.destroy()
  end
end)
