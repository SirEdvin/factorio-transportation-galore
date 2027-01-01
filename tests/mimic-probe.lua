-- Prove the engine boundary before using it as a route primitive.
local scene=require('courier-scene')
scene.prepare(36,24,function(f) f.technologies['circuit-network'].researched=true end)
local red,green=defines.wire_connector_id.circuit_red,defines.wire_connector_id.circuit_green
local function put(name,p,d)
  return (assert(game.surfaces[1].create_entity{name=name,position=p,direction=d,force='player'},name))
end
local function inv(e) return assert(e.get_inventory(defines.inventory.chest)) end
local function dock(b)
  assert(b.surface.can_place_entity{name='tg-test-visitor',position=b.position,force=b.force})
  local e=put('tg-test-visitor',b.position)
  assert(e.position.x==b.position.x and e.position.y==b.position.y)
  local i=inv(e)
  assert(#i==48 and i.supports_bar() and not i.supports_filters() and i.is_empty())
  return e
end
local function wire(e,c) return e.get_wire_connector(c,true) end
local function site(p)
  local b=put('tg-test-bay',p)
  local pole=put('medium-electric-pole',{p[1]+3,p[2]+2})
  for _,c in ipairs{red,green} do assert(wire(b,c).connect_to(wire(pole,c))) end
  return {bay=b,pole=pole}
end
local function swap(a,b)
  local src,dst=inv(a),inv(b)
  assert(dst.is_empty())
  for i=1,48 do if src[i].valid_for_read then assert(dst[i].swap_stack(src[i])) end end
  assert(src.is_empty())
end
local function travel(q,to)
  local e=q.chest
  q.bar=inv(e).get_bar()
  q.pack=put('tg-test-pack',e.position);q.pack.operable=false;q.pack.destructible=false
  swap(e,q.pack);assert(e.destroy());q.chest=nil
  q.walker=put('tg-test-walker',q.pack.position)
  q.dest=to;q.start=game.tick
  q.walker.commandable.set_command{type=defines.command.go_to_location,destination=to.bay.position,
    radius=.1,distraction=defines.distraction.none,pathfind_flags={cache=false,
    allow_paths_through_own_entities=false,allow_destroy_friendly_entities=false}}
end
local function step(q)
  local w=q.walker
  local p,d=w.position,q.dest.bay.position
  assert(q.pack.teleport(p))
  assert(game.tick-q.start<350,'did not approach '..serpent.line{p,d})
  if math.abs(p.x-d.x)>=.5 or math.abs(p.y-d.y)>=.5 then return end
  assert(w.destroy());q.walker=nil
  q.chest=dock(q.dest.bay);swap(q.pack,q.chest);assert(q.pack.destroy());q.pack=nil
  inv(q.chest).set_bar(q.bar)
  assert(inv(q.chest)[48].count==7 and inv(q.chest).get_bar()==6)
end
local function setup()
  storage.lanes={}
  for n,v in ipairs{{0,-1},{1,0},{0,1},{-1,0}} do
    local x,y=5.5,5*n+.5
    local q={a=site{x,y},b=site{x+12,y},side=n,round=1}
    q.arm=put('inserter',{x+v[1],y+v[2]},(n-1)*4)
    q.source=put('iron-chest',{x+2*v[1],y+2*v[2]})
    assert(q.source.insert{name='iron-plate',count=2}==2)
    storage.lanes[n]=q
  end
end
local function check(q,t)
  local arm=q.arm;arm.energy=15000
  local hand=arm.held_stack
  for _,s in ipairs{q.a,q.b} do
    for _,c in ipairs{red,green} do assert(wire(s.bay,c).is_connected_to(wire(s.pole,c))) end
    assert(#inv(s.bay)==0)
  end
  if t<=180 then
    assert(q.source.get_item_count()+(hand.valid_for_read and hand.count or 0)==2,'deposit on empty bay')
    if t<180 then return end
    q.chest=dock(q.a.bay)
    local i=inv(q.chest);assert(i[48].set_stack{name='copper-plate',count=7});i.set_bar(6)
  end
  local count=q.source.get_item_count()+(hand.valid_for_read and hand.count or 0)
    +inv(q.chest or q.pack).get_item_count('iron-plate')
  assert(count==2,'lost cargo side '..q.side..' tick '..t..' ground '..#arm.surface.find_entities_filtered{type='item-entity'})
  if q.done then
    assert(inv(q.chest)[48].count==7)
    if q.source.get_item_count()==2 then
      assert(arm.pickup_target==q.chest and q.source.get_item_count('iron-plate')==2)
      arm.disabled_by_script=true
      return true
    end
    return
  end
  if not q.dest then
    if hand.valid_for_read and inv(q.chest).get_item_count('iron-plate')==q.round-1 then
      if q.round==2 and not q.picked then q.picked=t end
      if q.picked and t-q.picked<25 then return end
      if not arm.drop_target then return end
      assert(arm.drop_target==q.chest, 'initial drop target '..arm.drop_target.name)
      travel(q,q.b);q.left=t
    end
  elseif q.returned then
    if inv(q.chest).get_item_count('iron-plate')==q.round then
      assert(arm.drop_target==q.chest)
      log('TG_SWING side='..q.side..' round='..q.round..' held='..(q.returned-q.left))
      if q.round==2 then
        q.done=true;arm.direction=(arm.direction+8)%16
        arm.set_filter(1,'iron-plate');arm.use_filters=true
      else q.round=2;q.dest=nil;q.returned=nil end
    end
  else
    assert(hand.valid_for_read and hand.name=='iron-plate' and hand.count==1,'lost hand')
    if q.walker then step(q)
    elseif q.dest==q.b and t-q.left>170 then travel(q,q.a) end
    if not q.walker and q.dest==q.a then q.returned=t end
  end
end
-- --demo: real clicks, not player.opened or scripted wire selection.
local function client(t)
  local p=game.get_player(1)
  if not p or storage.done then return end
  if not storage.host then
    assert(p.teleport({10.5,10.5}))
    p.zoom=1
    storage.host=put('tg-test-bay',{8.5,10.5})
    storage.face=dock(storage.host)
    storage.empty=put('tg-test-bay',{12.5,10.5})
    storage.pole=put('medium-electric-pole',{10.5,7.5})
    assert(inv(storage.face)[1].set_stack{name='copper-plate',count=9})
    inv(storage.face).set_bar(6)
    storage.stage=1
    log('TG_CLICK occupied')
  end
  if storage.stage==1 and p.opened==storage.face then
    assert(p.selected==storage.face or not p.selected)
    game.take_screenshot{player=p,show_gui=true,path='occupied.png',force_render=true}
    log('TG_CLICK transfer');storage.stage=2
  elseif storage.stage==2 and not p.opened then
    assert(inv(storage.face).is_empty() and p.get_item_count('copper-plate')==9)
    assert(inv(storage.face).get_bar()~=6)
    log('TG_CLICK vacant');storage.stage=3
  elseif storage.stage==3 and p.opened==storage.empty then
    game.take_screenshot{player=p,show_gui=true,path='empty.png',force_render=true}
    log('TG_CLICK close');storage.stage=4
  elseif storage.stage==4 and not p.opened then
    assert(p.clear_cursor() and p.cursor_stack.set_stack{name='red-wire',count=1})
    log('TG_CLICK wire');storage.stage=5
  elseif storage.stage==5 and wire(storage.host,red).is_connected_to(wire(storage.pole,red)) then
    assert(storage.face.valid and not storage.face.get_wire_connector(red,false))
    p.cursor_stack.clear();assert(p.is_cursor_empty())
    log('TG_CLICK wired');storage.stage=6
  elseif storage.stage==6 and p.opened==storage.face then
    assert(wire(storage.host,red).real_connection_count==1)
    storage.done=true;log('TG_DELIVERED')
  end
end
script.on_event(defines.events.on_tick,function(event)
  local t=event.tick
  if t<2 then return end
  if not script.test_arg or script.test_arg=='' then return client(t) end
  if t==2 then setup() end
  local ready=true
  for _,q in ipairs(storage.lanes) do if not check(q,t) then ready=false end end
  assert(t<1500,'swing timeout')
  if ready then
    assert(#game.surfaces[1].find_entities_filtered{type='item-entity'}==0)
    log('TG_DELIVERED');script.finish_test(true)
  end
end)
