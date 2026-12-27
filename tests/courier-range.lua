local scene=require('courier-scene')
local put=scene.put
scene.prepare(1304,22)
local function lane(f,level,y,receive)
  local tiles=320*2^level
  local w=put('electric',0,y,4,f)
  local source=assert(w.surface.find_entity('tg-beetle-drive',w.position))
  assert(source.electric_buffer_size==tiles*10000 and not source.electric_network_id)
  source.energy=tiles*5000
  local target
  if receive then
    target=put('electric',tiles,y,4,f,{spring=true,occupied=true})
    local loader=put('loader',1,y,4,f,{spring=true})
    scene.probe(target);scene.probe(loader)
    assert(loader.insert{name='iron-plate',count=12}==12)
  end
  return {w=w,source=source,y=y,tiles=tiles,target=target,finish=140+60*tiles/(4+2*level)+(receive and 60 or 0)}
end
script.on_event(defines.events.on_tick,function(event)
  local t,s=event.tick,game.surfaces[1]
  if t<2 then return end
  if t==2 then
    if game.get_player(1) then game.get_player(1).teleport({-8,-8}) end
    storage.lines={};storage.burners={}
    local changing=game.create_force('moving')
    scene.tech(changing,'range',0)
    storage.moving=lane(changing,0,20,false)
    for i=0,2 do
      local f=game.create_force('range'..i)
      f.technologies.electronics.researched=true
      f.technologies['circuit-network'].researched=true
      scene.tech(f,'range',i)
      local bank=put('burner',-4,i*6,4,f,{flywheel=true})
      scene.probe(bank)
      assert(bank.insert{name='coal',count=5}==5)
      storage.burners[i+1]=bank
      for j=0,1 do table.insert(storage.lines,lane(f,i,i*6+j*2,j==1)) end
    end
  end
  local m=storage.moving
  if t==20 then m.b=put('beetle',0,m.y,4,m.w.force)
  elseif t==2545 then
    assert(m.b.position.x>160.5 and m.b.position.x<161.5 and tonumber(m.b.custom_status.label[3])==160)
    scene.tech(m.w.force,'range',2)
  elseif t==2555 then
    assert(m.b.position.x==161.5 and tonumber(m.b.custom_status.label[3])==159)
  elseif t==3747 then assert(m.b.position.x<320.5)
  elseif t==3748 then
    assert(m.b.position.x==320.5 and m.b.custom_status.label[2][1]=='tg-beetle.exhausted')
  end
  for i,w in ipairs(storage.burners) do
    local kj=3200*2^(i-1)
    if t==kj*60/80+100 then
      assert(scene.signal(w,'J')==kj and tonumber(w.custom_status.label[2])==kj,
        serpent.line{kj,scene.signal(w,'J'),w.custom_status})
      assert(w.get_item_count()==5-math.ceil(kj/4000))
    end
  end
  for _,l in ipairs(storage.lines) do
    if t==20 then l.b=put('beetle',0,l.y,4,l.w.force) end
    if t==140 then assert(l.b.position.x==.5 and l.source.energy==0) end
    if t==180 and l.target then
      local loader=s.find_entity('tg-beetle-loader',{1.5,l.y+.5})
      assert(scene.signal(loader,'S')==l.tiles-1)
    end
    if t==l.finish-1 then
      local step=l.tiles==320 and 15 or l.tiles==640 and 10 or 7
      assert(math.abs(l.b.position.x-(l.tiles+.5-1/step))<.004)
    end
    if t==l.finish then assert(l.b.position.x==l.tiles+.5) end
    if t==l.finish+35 then
      assert(l.b.position.x==l.tiles+.5 and tonumber(l.b.custom_status.label[3])==0)
      if l.target then
        assert(scene.signal(l.target,'O')==1 and scene.signal(l.target,'S')==0)
        assert(s.find_entity('tg-beetle-basket',l.target.position).get_item_count('iron-plate')==12)
        local d=s.find_entity('tg-beetle-drive',l.target.position)
        d.energy=d.electric_buffer_size/2
      else assert(l.b.custom_status.label[2][1]=='tg-beetle.exhausted') end
    end
    if t==l.finish+200 then
      if l.target then
        assert(l.b.position.x>l.tiles+.5 and tonumber(l.b.custom_status.label[3])>=l.tiles-6)
        assert(s.find_entity('tg-beetle-drive',l.target.position).energy==0)
      else assert(l.b.position.x==l.tiles+.5) end
      log('TG_RANGE '..l.tiles..' loaded='..tostring(l.target~=nil))
    end
  end
  if t==10100 then log('TG_DELIVERED last step');script.finish_test(true) end
end)
