-- Exercise the connected segment independently of the loop and its motor.
local profile=require('profile')
script.on_init(function()
  profile()
  log('TG_SCENE_READY')
end)
local function take(pump,selected,amount)
  local supply=pump.get_fluid_segment_fluid(1)
  if not supply or supply.name~=selected then return 0 end
  local removed=pump.remove_fluid_segment_fluid(1,math.min(amount,supply.amount))
  assert(removed.name==selected and removed.temperature==supply.temperature)
  return removed.amount
end
script.on_event(defines.events.on_tick,function(event)
  local s=game.surfaces[1]
  if event.tick==2 then
    profile()
    for i,name in ipairs{'tg-flume-pump','tg-flume-advanced-pump'} do
      for d=0,3 do
        local x,y=6*i+.5,6*d+10.5
        local function at(kind,a,b) return assert(s.create_entity{name=kind,position={x+a,y+b},direction=4*d,force='player',raise_built=true}) end
        local dx,dy=({1,0,-1,0})[d+1],({0,1,0,-1})[d+1]
        local l,r=at('pipe',-dx,-dy),at('pipe',dx,dy)
        assert(r.add_fluid_segment_fluid(1,{name='lubricant',amount=70})==70)
        local p=at(name,0,0)
        local h=assert(s.find_entity('tg-flume-inlet',p.position))
        local function id(e) return e.get_fluid_segment_id(1) end
        assert(id(l)==id(p) and id(r)==id(h) and id(l)~=id(r))
        assert(l.add_fluid_segment_fluid(1,{name='water',amount=80})==80)
        assert(take(h,'water',1)==0 and take(p,'water',1)==1 and take(h,'lubricant',1)==1)
        local function update()
          assert(p.order_deconstruction(p.force));p.cancel_deconstruction(p.force)
        end
        assert(p.rotate() and p.direction==(4*d+4)%16);update()
        assert(id(h)~=id(l) and id(h)~=id(r) and id(p)~=id(l) and id(p)~=id(r))
        assert(p.rotate{reverse=true});update()
        assert(id(p)==id(l) and id(h)==id(r))
        assert(r.get_fluid_segment_fluid(1).amount==69 and l.get_fluid_segment_fluid(1).amount==79)
        assert(take(h,'lubricant',100)==69 and r.add_fluid_segment_fluid(1,{name='water',amount=28})==28)
        assert(take(p,'water',79)==79 and take(h,'water',28)==28)
        assert(p.flip{horizontal=true});update()
        assert(id(h)~=id(p) and ((id(h)==id(l) and id(p)==id(r)) or (id(h)==id(r) and id(p)==id(l))))
        assert(p.destroy{raise_destroy=true} and not h.valid)
      end
    end
    storage.pump=assert(s.create_entity{name='tg-flume-pump',position={4.5,4.5},direction=4,force='player',raise_built=true})
    storage.pipe=assert(s.create_entity{name='pipe',position={4.5,3.5},force='player'})
    assert(storage.pump.get_fluid_segment_id(1)==storage.pipe.get_fluid_segment_id(1))
  end
  local pump,pipe=storage.pump,storage.pipe
  if not pump then return end
  local fluid=event.tick<40 and 'water' or 'lubricant'
  local phase=event.tick%40
  if phase==3 then
    assert(not pipe.get_fluid_segment_fluid(1))
    assert(pipe.add_fluid_segment_fluid(1,{name=fluid,amount=83.5})==83.5)
  elseif phase==12 then
    local before=pipe.get_fluid_segment_fluid(1)
    assert(before.name==fluid and before.amount==83.5)
    assert(take(pump,fluid=='water' and 'lubricant' or 'water',32)==0)
    local after=pipe.get_fluid_segment_fluid(1)
    assert(after.name==fluid and after.amount==before.amount and after.temperature==before.temperature)
    assert(take(pump,fluid,17.25)==17.25)
  elseif phase==22 then
    local rest=pipe.get_fluid_segment_fluid(1)
    assert(rest.name==fluid and rest.amount==66.25)
    assert(take(pump,fluid,100)==66.25 and not pipe.get_fluid_segment_fluid(1))
    log('TG_INTAKE '..fluid..' wrong=0 paid=17.25 remainder=66.25')
    if fluid=='lubricant' then log('TG_DELIVERED both fluids');script.finish_test(true) end
  end
end)
