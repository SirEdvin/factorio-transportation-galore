-- Compare equal source and turret handling. Separate the circulation witness
-- from the live guns: their inserters would immediately drain our four targets.
local scene=require('courier-scene')
local put=scene.put
scene.prepare(96,88)
local ammo='firearm-magazine'
local function make(name,x,y,d,force)
  return assert(game.surfaces[1].create_entity{name=name,position={x,y},direction=d or 0,force=force or 'player'})
end
local function stock(e,n) assert(e.insert{name=ammo,count=n}==n) end
local function lane(y,kind)
  local l={y=y,kind=kind,guns={},stops={},first={},targets={}}
  if kind=='belt' then
    for x=0,80 do make('transport-belt',x+.5,y+.5,4) end
  else
    l.src=put('loader',0,y,4,'player')
    for i,x in ipairs{24,48,80} do
      l.stops[i]=put('unloader',x,y,i==3 and 8 or 4,'player',{pass=true,limit=4})
    end
    put('arrow',80,y+2,12,'player');put('arrow',0,y+2,0,'player')
    l.w=put('burner',40,y+2,12,'player')
    assert(l.w.insert{name='coal',count=10}==10)
  end
  if kind=='control' then
    for _,e in ipairs(l.stops) do stock(e,4) end
    stock(l.src,20)
    l.gate=put('junction',4,y,4,'player',{sort=true,exits={{rule='loaded',gate='A',positive=true}}})
  else
    l.feed=make('steel-chest',-1.5,y+.5)
    make('inserter',-.5,y+.5,12)
    for i,x in ipairs{24,48,80} do
      make('inserter',x+.5,y-.5,8)
      l.guns[i]=make('gun-turret',x,y-2)
    end
    for _,x in ipairs{0,24,48,80} do
      make('substation',x+4,y-4);make('electric-energy-interface',x+7,y-4)
    end
  end
  return l
end
local function start(l)
  if l.w then
    l.b=put('beetle',40,l.y+2,12,'player')
    l.box=l.b.surface.find_entity('tg-beetle-basket',l.b.position)
  end
  if l.feed then stock(l.feed,800) end
end
local function control(t,l)
  local b=l.b
  local function at(x,y,count,charge)
    assert(b.position.x==x+.5 and b.position.y==l.y+y+.5 and l.box.get_item_count(ammo)==count
      and tonumber(b.custom_status.label[3])==charge,serpent.line{t,b.position,b.custom_status})
  end
  if t==3310 then at(0,0,12,278)
  elseif t==5140 or t==7720 then
    at(40,2,12,156)
    assert(l.src.get_item_count(ammo)==8 and tonumber(l.w.custom_status.label[2])==3200)
    for _,e in ipairs(l.stops) do assert(e.get_item_count(ammo)==4) end
    if t==7720 then
      for i=2,3 do assert(l.stops[i].remove_item{name=ammo,count=4}==4) end
    end
  elseif t==10420 then
    at(40,2,4,156)
    for _,e in ipairs(l.stops) do assert(e.get_item_count(ammo)==4) end
    assert(l.w.get_item_count('coal')==8)
    l.bus=scene.probe(l.gate)
  elseif t==11230 then
    at(0,0,12,278);assert(l.src.get_item_count(ammo)==0)
  elseif t==11350 or t==11950 then
    at(3,0,12,275);assert(b.custom_status.label[2][1]=='tg-beetle.gate')
    if t==11950 then
      l.bus.get_or_create_control_behavior().get_section(1).set_slot(1,{value={type='virtual',name='signal-A',quality='normal'},min=1})
    end
  elseif t==12020 then
    assert(b.position.x>5.5);l.bus.destroy()
  elseif t==14800 then
    assert(b.position.x>5.5 and b.position.y==l.y+.5 and l.box.get_item_count(ammo)==12)
    log('TG_ROUND satisfied, 4+4, top-up, held, released and disconnected')
  end
end
local function fire(t,l)
  for i,g in ipairs(l.guns) do
    if not l.first[i] and g.get_item_count(ammo)>0 then l.first[i]=t-2500 end
    local live=t>=20000 or t>=10000 and (t-10000)%3000<120
    local e=l.targets[i]
    if live then
      if not e then
        e=make('small-biter',g.position.x,l.y-12,0,'enemy');e.disabled_by_script=true;l.targets[i]=e
      end
      e.health=e.max_health
    elseif e then e.destroy();l.targets[i]=nil end
  end
  if t==20000 or t==38000 then
    local damage={}
    for i,g in ipairs(l.guns) do
      damage[i]=g.damage_dealt-(l.previous and l.previous[i] or 0)
      assert(l.first[i] and damage[i]>0,serpent.line{l.kind,i,l.first,damage})
    end
    log('TG_FIRE '..l.kind..' '..t..' first='..serpent.line(l.first)..' damage='..serpent.line(damage)..' source='..l.feed.get_item_count(ammo))
    if t==20000 then l.previous=damage else l.total=damage[1]+damage[2]+damage[3] end
  end
end
script.on_event(defines.events.on_tick,function(event)
  local t=event.tick
  if t==2 then
    game.get_player(1).teleport({-8,-8})
    game.forces.player.technologies['circuit-network'].researched=true
    storage.control=lane(4,'control');storage.loop=lane(40,'courier');storage.belt=lane(80,'belt')
  elseif t==2500 then start(storage.control);start(storage.loop);start(storage.belt) end
  if t<2500 then return end
  control(t,storage.control);fire(t,storage.loop);fire(t,storage.belt)
  if t==38000 then
    assert(storage.belt.total>storage.loop.total)
    log('TG_DELIVERED three turret comparison');script.finish_test(true)
  end
end)
