-- Three README loops. Over 200 laps the travel energy is exactly 13 whole coal.
local scene=require('courier-scene')
local put=scene.put
scene.prepare(32,26)
local iron='iron-plate'
local function loop(f,y,level)
  for _,kind in ipairs{'range','winding','basket'} do scene.tech(f,kind,level) end
  local w=put('burner',12,y+2,12,f)
  local src=put('loader',0,y,4,f)
  local dst=put('unloader',24,y,8,f)
  put('arrow',24,y+2,12,f);put('arrow',0,y+2,0,f)
  assert(w.insert{name='coal',count=25}==25)
  return {w=w,src=src,dst=dst,y=y,batch=12*2^level,tiles=320*2^level,lap=({1020,700,540})[level+1],back=({210,140,105})[level+1],count=0}
end
local function visit(t,l)
  if t==2500 then
    l.b=put('beetle',12,l.y+2,12,l.w.force)
    l.box=assert(l.w.surface.find_entity('tg-beetle-basket',l.w.position))
    assert(l.src.insert{name=iron,count=l.batch}==l.batch)
  end
  if not l.b or l.done then return end
  local amount=l.dst.get_item_count(iron)
  if amount>0 then
    assert(amount==l.batch and l.src.get_item_count()==0 and l.box.get_item_count()==0)
    if l.last then assert(t-l.last==l.lap,t-l.last) else log('TG_FIRST '..l.batch..' '..t) end
    l.last=t
    assert(l.dst.remove_item{name=iron,count=amount}==amount)
    assert(l.src.insert{name=iron,count=amount}==amount)
    l.count=l.count+amount
  end
  if l.last and t==l.last+l.back then
    -- Arrived empty from the east; no part of this wind has been spent yet.
    assert(l.b.position.x==12.5 and l.b.position.y==l.y+2.5 and l.box.get_item_count()==0)
    assert(tonumber(l.b.custom_status.label[3])==l.tiles-52)
    -- Refilling the first full spring takes 1,200 ticks, longer than the fastest lap.
    if not l.start and t-2500<1200+l.lap/2 then return end
    assert(tonumber(l.w.custom_status.label[2])==10*l.tiles)
    local coal=l.w.get_item_count('coal')
    if not l.start then l.start,l.fuel,l.initial=t,coal,l.count end
    if t-l.start==200*l.lap then
      local items=l.count-l.initial
      local fuel=l.fuel-coal
      assert(items==l.batch*200 and fuel==13 and coal>0,serpent.line{items,fuel,coal})
      log('TG_WINDOW batch='..l.batch..' ticks='..l.start..':'..t..' items='..items..' rate='..(60*items/(t-l.start))..' coal='..fuel..' kJ/lap='..(fuel*4000/200)..' kJ/item='..fuel*4000/items)
      l.done=true
    end
  end
end
script.on_event(defines.events.on_tick,function(event)
  local t=event.tick
  if t<2 then return end
  if t==2 then storage.lines={loop(game.forces.player,0,0),loop(game.create_force('middle'),9,1),loop(game.create_force('upgraded'),18,2)} end
  for _,l in ipairs(storage.lines) do visit(t,l) end
  if storage.lines[1].done and storage.lines[2].done and storage.lines[3].done then log('TG_DELIVERED all tiers');script.finish_test(true) end
end)
