-- Interrupt live reservations and leave one unit behind a wall across a cold save.
local scene=require('courier-scene')
local function api(k,...) return remote.call('tg-mimic-test',k,...) end
local function state(r) return api('state',r.id) end
local cold
scene.prepare(90,100,function(f) f.technologies['tg-cargo-mimics'].researched=true end)
script.on_load(function() cold=storage.saved end)
local function put(name,x,y)
  return (assert(game.surfaces[1].create_entity{name=name,position={x+.5,y+.5},force='player',raise_built=true},name))
end
local function seal(x,y)
  local walls={}
  for dx=-2,2 do for dy=-2,2 do
    if math.abs(dx)==2 or math.abs(dy)==2 then walls[#walls+1]=put('stone-wall',x+dx,y+dy) end
  end end
  return walls
end
local function fault()
  local kind=defines.alert_type.custom
  local count=0
  for _,surface in pairs(game.get_player(1).get_alerts{type=kind}) do
    for _,a in pairs(surface[kind] or {}) do
      if a.message and a.message[1]=='tg-mimic.blocked' then count=count+1 end
    end
  end
  return count
end
local function setup()
  game.speed=8;storage.lanes={}
  storage.other=game.create_force('foreign')
  for i,key in ipairs{'sealed','rename','delete','foreign','repair','traffic','replace'} do
    local y=i*12
    local a,b=put('tg-mimic-bay',5,y),put('tg-mimic-bay',32,y)
    api('name',a,'From');api('name',b,key)
    local e=put('tg-cargo-mimic',5,y);assert(e.insert{name='iron-plate',count=13}==13)
    local r={a=a,b=b,id=api('visitor',e),y=y,key=key}
    if i<5 then r.far=put('tg-mimic-bay',56,y);api('name',r.far,key) end
    if i==1 or i==5 then r.walls=seal(32,y) end
    if i==6 then r.traffic=put('character',32,y) end
    api('send',r.id,key);assert(state(r).booked==b)
    storage.lanes[i]=r
  end
end
script.on_event(defines.events.on_tick,function(event)
  local t=event.tick
  if t<2 or storage.saved and not cold then return end
  if t==2 then setup() end
  local lanes=storage.lanes
  if t==50 then
    api('name',lanes[2].b,'Moved');assert(lanes[3].b.destroy{raise_destroy=true});lanes[4].b.force=storage.other
    local r=lanes[7];assert(r.b.destroy{raise_destroy=true});r.b=put('tg-mimic-bay',32,r.y)
    assert(r.b.minable_flag);api('name',r.b,r.key)
  elseif t==53 then
    for i=2,4 do assert(state(lanes[i]).booked==lanes[i].far) end
    assert(state(lanes[7]).booked==lanes[7].b and not lanes[7].b.minable_flag)
  elseif t==225 then
    local r=lanes[6];local a=state(r)
    assert(a.booked==r.b and a.status~='blocked',serpent.line{a.status,a.entity.position,r.traffic.position});r.traffic.destroy()
  end
  local r=lanes[5];local v=state(r)
  if not cold then
    if t>2500 and v.status=='blocked' and v.due and v.due>t+250 then
      for i,l in ipairs(lanes) do
        if i~=5 then
          local a=state(l);assert(a.bay==(l.far or l.b) and a.entity.get_item_count()==13,serpent.line{i,a.status})
          if l.far and l.b.valid then assert(l.b.minable_flag) end
        end
      end
      assert(r.b.minable_flag and v.pack.get_item_count()==13)
      storage.before=v.entity.position
      storage.saved=t;game.server_save('tg');log('TG_SAVED '..t)
    end
    assert(t<4000,serpent.line{v.status,v.due})
  elseif t<=cold+210 then
    -- The first playable tick need not be the tick immediately after server_save.
    assert(v.status=='blocked' and v.pack.get_item_count()==13)
    assert(v.entity.position.x==storage.before.x and v.entity.position.y==storage.before.y)
    if t<cold+210 then return end -- Allow a full alert refresh for the new player.
    assert(fault()==1,'expected one No path alert: '..fault())
    for _,e in ipairs(r.walls) do e.destroy() end
  elseif v.bay then
    assert(v.bay==r.b and not v.pack and not v.booked and v.entity.get_item_count()==13)
    storage.arrived=storage.arrived or t
    if t>storage.arrived+75 then
      assert(fault()==0 and game.surfaces[1].count_entities_filtered{name='tg-cargo-mimic'}==7)
      local a,b=api('listeners');assert(not a and not b)
      log('TG_DELIVERED '..t);script.finish_test(true)
    end
  end
end)
