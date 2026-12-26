-- Replay the README jam with real hand crafts and cursor placement, no lab or grid.
local scene=require('courier-scene')
scene.prepare(14,12)
local iron,gear='iron-plate','iron-gear-wheel'
local root='tg-clockwork-couriers'
local function place(p,name,x,y,d)
  local pos={x+.5,y+.5}
  local stack=p.get_main_inventory().find_item_stack(name)
  assert(stack and p.cursor_stack.transfer_stack(stack,1),name)
  p.build_from_cursor{position=pos,direction=d}
  assert(p.clear_cursor())
  return assert(p.surface.find_entity(name,pos),name)
end
script.on_event(defines.events.on_tick,function(event)
  if storage.done then return end
  local p=game.connected_players[1]
  if not p then return end
  local f=p.force
  assert(not f.technologies.electronics.researched and not f.recipes['tg-beetle-electric'].enabled)
  assert(event.tick<4200,'starter loop stalled')
  if not storage.start then
    storage.start=event.tick
    assert(p.teleport({0,.5}))
    p.clear_items_inside()
    assert(p.insert{name=iron,count=100}==100 and p.insert{name=gear,count=4}==4)
    game.create_force('untouched')
  end
  local t=event.tick-storage.start
  if t==30 then
    assert(not f.technologies[root].researched and not f.recipes['tg-beetle'].enabled)
    assert(p.begin_crafting{recipe=gear,count=3}==3)
  elseif t==140 then
    assert(not f.technologies[root].researched and p.get_item_count(gear)==7)
    assert(p.begin_crafting{recipe=gear,count=1}==1)
  elseif t>140 and not storage.crafting and f.technologies[root].researched then
    storage.crafting=true
    assert(p.get_item_count(gear)==8)
    assert(not game.forces.untouched.technologies[root].researched)
    for _,suffix in ipairs{'','-arrow','-arrow','-junction','-burner','-loader','-unloader'} do
      assert(p.begin_crafting{recipe='tg-beetle'..suffix,count=1}==1,suffix)
    end
    log('TG_START gear trigger unlocked all six recipes')
  elseif storage.crafting and not storage.w and p.crafting_queue_size==0 then
    storage.w=place(p,'tg-beetle-burner',-7,2,0)
    place(p,'tg-beetle-arrow',-7,-2,4)
    storage.src=place(p,'tg-beetle-loader',-4,-2,4)
    place(p,'tg-beetle-junction',-2,-2,0)
    place(p,'tg-beetle-arrow',7,-2,8)
    storage.dst=place(p,'tg-beetle-unloader',7,2,12)
    for y=-4,4 do assert(p.surface.create_entity{name='transport-belt',force=f,position={3.5,y+.5},direction=8}) end
    assert(storage.src.insert{name=iron,count=12}==12 and storage.dst.insert{name='copper-plate',count=800}==800)
    storage.b=place(p,'tg-beetle',-7,2,0)
    assert(storage.w.insert{name='coal',count=1}==1)
    storage.box=assert(p.surface.find_entities_filtered{name='tg-beetle-basket'}[1])
    log('TG_START placed handcrafted loop')
  elseif storage.w then
    local dst=storage.dst
    local count=dst.get_item_count(iron)
    local held=storage.box.get_item_count(iron)
    assert(storage.src.get_item_count(iron)+held+count==(storage.open and 24 or 12))
    local pos=storage.b.position
    if not storage.open and pos.x==7.5 and pos.y==2.5 and held==12 then
      storage.arrived=storage.arrived or t
      if t==storage.arrived+90 then
        assert(count==0 and dst.remove_item{name='copper-plate',count=100}==100)
        assert(storage.src.insert{name=iron,count=12}==12)
        storage.open=true
        log('TG_START blocked with 12; released one slot')
      end
    elseif count==12 then storage.first=true
    elseif count==24 then
      assert(storage.first and held==0 and dst.get_item_count('copper-plate')==700)
      storage.done=true
      game.take_screenshot{surface=p.surface,position={0,0},resolution={960,544},zoom=1.5,path='starter.png',show_gui=false,force_render=true}
      log('TG_DELIVERED two burner trips, 24 plates before electronics')
      script.finish_test(true)
    end
  end
end)
