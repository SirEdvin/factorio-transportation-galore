local scene=require('courier-scene')
local put=scene.put
scene.prepare(264,22)
local function lane(f,level,y,receive)
  local tiles=64*2^level
  local w=put('electric',0,y,4,f)
  local source=assert(w.surface.find_entity('tg-beetle-drive',w.position))
  assert(source.electric_buffer_size==tiles*10000 and not source.electric_network_id)
  source.energy=tiles*5000
  local target
  if receive then
    target=put('electric',tiles,y,4,f,{spring=true,occupied=true})
    local loader=put('loader',1,y,4,f,{spring=true})
    assert(loader.insert{name='iron-plate',count=12}==12)
  end
  return {w=w,source=source,y=y,tiles=tiles,target=target,finish=140+20*tiles+(receive and 60 or 0)}
end
script.on_event(defines.events.on_tick,function(event)
  local t,s=event.tick,game.surfaces[1]
  if t<2 then return end
  if t==2 then
    storage.lines={}
    for i=0,2 do
      local f=game.create_force('range'..i)
      f.technologies.electronics.researched=true
      f.technologies['circuit-network'].researched=true
      scene.tech(f,'range',i)
      for j=0,1 do table.insert(storage.lines,lane(f,i,i*6+j*2,j==1)) end
    end
  end
  for _,l in ipairs(storage.lines) do
    if t==20 then l.b=put('beetle',0,l.y,4,l.w.force) end
    if t==140 then assert(l.b.position.x==.5 and l.source.energy==0) end
    if t==180 and l.target then
      local loader=s.find_entity('tg-beetle-loader',{1.5,l.y+.5})
      assert(scene.signal(loader,'S')==l.tiles-1)
    end
    if t==300 and l.tiles==64 and not l.target then scene.tech(l.w.force,'range',2) end
    if t==l.finish-1 then assert(l.b.position.x<l.tiles+.5 and l.b.position.x>l.tiles+.4) end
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
      if l.target then assert(l.b.position.x>l.tiles+.5)
      else assert(l.b.position.x==l.tiles+.5) end
      log('TG_RANGE '..l.tiles..' loaded='..tostring(l.target~=nil))
    end
  end
  if t==5600 then log('TG_DELIVERED last step');script.finish_test(true) end
end)
