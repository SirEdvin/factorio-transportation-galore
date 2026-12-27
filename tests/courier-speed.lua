local scene=require('courier-scene')
local put=scene.put
scene.prepare(48,86)
local function launch(f,y)
  local w=put('electric',0,y,4,f,{pass=true})
  w.surface.find_entity('tg-beetle-drive',w.position).energy=1600000
  return put('beetle',0,y,4,f)
end
local function at(e,x,y,remaining)
  local p=e.position
  assert(p.x==x+.5 and p.y==y+.5 and tonumber(e.custom_status.label[3])==remaining,
    serpent.line{game.tick,p,e.custom_status,x,y,remaining})
end
script.on_event(defines.events.on_tick,function(event)
  local t,s=event.tick,game.surfaces[1]
  if t<2 then return end
  if t==2 then
    game.get_player(1).teleport({-8,-8})
    storage.lines={}
    for i,duration in ipairs{360,240,180} do
      local f=game.create_force('speed'..i)
      scene.tech(f,'range',i-1)
      for j=0,1 do
        local y=#storage.lines*11
        put('arrow',7,y,8,f);put('arrow',7,y+7,4,f)
        if j==1 then assert(put('loader',1,y,4,f).insert{name='iron-plate',count=12}==12) end
        local b=launch(f,y)
        table.insert(storage.lines,{b=b,box=s.find_entity('tg-beetle-basket',b.position),y=y,
          finish=122+duration+j*60,count=j*12})
      end
    end
    local f=game.create_force('changing')
    scene.tech(f,'range',0)
    storage.arrow=put('arrow',1,68,8,f)
    storage.walk=launch(f,68)
    assert(s.create_entity{name='assembling-machine-1',position={2.5,74.5},force=f})
    storage.jump=launch(f,74)
  elseif t==130 then
    assert(storage.arrow.destroy{raise_destroy=true})
    scene.tech(storage.walk.force,'range',1)
  elseif t==137 then at(storage.walk,1,68,319)
  elseif t==147 then at(storage.walk,2,68,318)
  elseif t==152 then at(storage.jump,4,74,312)
  elseif t==162 then at(storage.jump,5,74,311) end
  for _,l in ipairs(storage.lines) do
    if t==l.finish-1 then assert(l.b.position.x<17.5) end
    if t==l.finish then
      at(l.b,17,l.y+7,296)
      assert(l.box.get_item_count('iron-plate')==l.count)
      l.ok=true
    end
  end
  if t==543 then
    for _,l in ipairs(storage.lines) do assert(l.ok) end
    log('TG_DELIVERED 24 tiles, two turns, six runs, in-motion research and removed arrow')
    script.finish_test(true)
  end
end)
