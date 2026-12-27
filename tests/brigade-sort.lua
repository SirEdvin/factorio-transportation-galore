local scene=require('brigade-scene')
local make=scene.make
local iron,copper,oil='iron-plate','copper-plate','light-oil'
local left={f=-4.5,r=.5}
local function peer(f,r) return {f=f,r=r,peer=true} end
local function rule(name)
  return {use_filters=true,filters={{type=name==oil and 'fluid' or 'item',name=name}}}
end
local function wire(n,x,y)
  local red=defines.wire_connector_id.circuit_red
  local bus=make('constant-combinator',x,y)
  n.bus=bus.get_wire_connector(red,true);n.input=n.e.get_wire_connector(red,true)
  assert(n.input.connect_to(n.bus))
  return bus.get_or_create_control_behavior().get_section(1)
end
local function fork(x,y,top,bottom)
  local n=scene.linked(x,y,{peer(-6,0)},{peer(0,-6),peer(0,6)})
  n.a=scene.linked(x-6,y,{left},{peer(6,0)})
  n.l=scene.linked(x,y-6,{peer(0,6)},{{f=4.5,r=-.5}},4,top)
  n.r=scene.linked(x,y+6,{peer(0,-6)},{{f=4.5,r=.5}},4,bottom)
  n.top=make('steel-chest',x+4.5,y-6.5)
  return n
end
local function setup()
  game.get_player(1).teleport({-20,-20})
  local feed=scene.linked(-18,40,{left},{{f=4.5,r=.5},{f=.5,r=4.5}})
  storage.feed=feed
  feed.src=make('steel-chest',-22.5,40.5)
  local source=feed.src.get_inventory(defines.inventory.chest)
  assert(source[1].set_stack{name=iron,count=30} and source[2].set_stack{name=copper,count=60})
  local function input(x,y,recipe,item,count)
    local e=make('assembling-machine-2',x,y);e.disabled_by_script=true;e.set_recipe(recipe)
    local v=e.get_inventory(defines.inventory.crafter_input)
    assert(v.insert{name=item,count=count}==count);return v
  end
  feed.gears=input(-13.5,40.5,'iron-gear-wheel',iron,6)
  feed.cable=input(-17.5,44.5,'copper-cable',copper,3)
  local gate=rule(iron)
  gate.enabled=true;gate.condition={signal={type='virtual',name='signal-A'},op='>',limit=0}
  local n=fork(0,0,gate,rule(oil))
  wire(n.l,2.5,-8.5)
  storage.n=n;n.bottom=make('storage-tank',4.5,6.5)
  n.src=make('chemical-plant',-10.5,.5);n.src.disabled_by_script=true;n.src.set_recipe('tg-probe-mixed')
  for i=1,n.src.fluids_count do
    local f=n.src.get_fluid_filter(i)
    if f and f.name==oil then assert(n.src.add_fluid(i,{name=oil,amount=100})==100) end
    if f and f.name=='water' then assert(n.src.add_fluid(i,{name='water',amount=10})==10) end
  end
  local inv=n.src.get_inventory(defines.inventory.crafter_output)
  assert(inv[1].set_stack{name=iron,count=60})
  local age=script.feature_flags.quality
  local first=age and 'nutrients' or copper
  local spoiled=rule(first);spoiled.set_filters=true
  local m=fork(0,20,spoiled,rule(first));storage.m=m
  storage.filter=wire(m.l,2.5,11.5)
  storage.filter.set_slot(1,{value={type='item',name=first,quality='normal'},min=1})
  m.src=make('steel-chest',-10.5,20.5);m.bottom=make('steel-chest',4.5,26.5)
  assert(m.src.insert{name=first,count=5}==5)
  if age then m.src.get_inventory(defines.inventory.chest)[1].spoil_tick=130 end
  local o=fork(24,0,rule(iron),rule(iron));storage.o=o
  o.src=make('steel-chest',13.5,.5);o.bottom=make('steel-chest',28.5,6.5)
  assert(o.src.insert{name=iron,count=120}==120)
  local live=rule(iron);live.set_filters=true
  local q=fork(24,20,live,live);storage.q=q
  storage.select=wire(q.l,26.5,11.5);wire(q.r,26.5,29.5)
  q.src=make('steel-chest',13.5,20.5);q.bottom=make('steel-chest',28.5,26.5)
  assert(q.src.insert{name=iron,count=60}==60)
  local merge=scene.linked(18,42,{peer(0,-6),peer(0,6)},{peer(6,0)});storage.merge=merge
  merge.a=scene.linked(18,36,{{f=-.5,r=-4.5}},{peer(0,6)})
  merge.b=scene.linked(18,48,{{f=.5,r=4.5}},{peer(0,-6)})
  merge.dst=scene.linked(24,42,{peer(-6,0)},{{f=4.5,r=.5}})
  merge.out=make('steel-chest',28.5,42.5)
  assert(make('steel-chest',17.5,31.5).insert{name=iron,count=120}==120)
  assert(make('steel-chest',18.5,52.5).insert{name=copper,count=120}==120)
  storage.drives=game.surfaces[1].find_entities_filtered{name='tg-brigade-drive'}
end
local batches={{60,100},{30,100},{30,25},{0,25},{0,0}}
script.on_event(defines.events.on_tick,function(event)
  local t=event.tick
  if t<2 then return end
  if t==2 then setup() end
  local n,m,o,q,merge=storage.n,storage.m,storage.o,storage.q,storage.merge
  -- Check each pickup, not just the final totals: the common line must alternate.
  local stock=n.src.get_inventory(defines.inventory.crafter_output).get_item_count(iron)
  local liquid=n.src.get_fluid_count(oil)
  local i=storage.batch or 1
  if stock~=batches[i][1] or liquid~=batches[i][2] then
    local next_batch=batches[i+1]
    assert(next_batch and stock==next_batch[1] and liquid==next_batch[2],serpent.line{t,i,stock,liquid})
    storage.batch=i+1
  end
  local feed=storage.feed
  if t==121 then
    assert(feed.drive.energy==20000 and feed.src.get_item_count()==90 and feed.bucket.get_item_count()==0)
    assert(feed.cable.remove{name=copper,count=1}==1)
  elseif t==480 then
    assert(feed.cable.get_item_count()==32 and feed.gears.get_item_count()==6)
    assert(feed.src.get_item_count(copper)==30 and feed.src.get_item_count(iron)==30 and feed.bucket.get_item_count()==0)
  end
  if t%10==2 then
    for _,drive in pairs(storage.drives) do
      if drive~=q.drive and drive~=n.drive and drive~=feed.drive then drive.energy=20000 end
    end
  end
  local x,y=merge.out.get_item_count(iron),merge.out.get_item_count(copper)
  assert(math.abs(x-y)<=30,serpent.line{t,x,y})
  assert(math.abs(o.top.get_item_count()-o.bottom.get_item_count())<=30)
  if t==121 then
    assert(n.bucket.get_item_count()==30 and n.drive.energy==10000)
    assert(q.bucket.get_item_count()==30 and q.drive.energy==10000)
    assert(m.bucket.get_item_count()==5)
  elseif t==171 then
    if script.feature_flags.quality then
      assert(m.bucket.get_item_count('spoilage')==5 and m.top.get_item_count()+m.bottom.get_item_count()==0)
      storage.filter.set_slot(1,{value={type='item',name='spoilage',quality='normal'},min=1})
    end
    assert(n.bucket.get_item_count()==30 and n.drive.energy==10000)
    assert(n.l.input.disconnect_from(n.l.bus))
    assert(q.bucket.get_item_count()==30 and q.drive.energy==10000)
    storage.select.set_slot(1,{value={type='virtual',name='signal-L',quality='normal'},min=1})
  elseif t==207 then
    assert(n.drive.energy==0 and n.bucket.get_item_count()==30)
    assert(n.l.input.connect_to(n.l.bus))
    assert(q.bucket.get_item_count()==30 and q.drive.energy==10000)
    assert(q.l.input.disconnect_from(q.l.bus))
  elseif t==241 then
    assert(n.l.bucket.get_item_count(iron)==30 and n.r.bucket.get_item_count()==0)
    assert(q.drive.energy==0 and q.bucket.get_item_count()==30)
    assert(q.l.input.connect_to(q.l.bus))
  elseif t==265 then
    assert(q.l.bucket.get_item_count(iron)==30 and q.r.bucket.get_item_count()==0)
    assert(q.r.input.disconnect_from(q.r.bus))
  elseif t==321 then
    assert(n.l.bucket.get_item_count(iron)==30 and n.top.get_item_count()==0)
    assert(n.l.input.disconnect_from(n.l.bus))
    log('TG_GATE disconnected admission, silent reconnect, paid coupling, manual restore')
  elseif t==1800 then
    assert(storage.batch==5)
    assert(n.top.get_item_count(iron)==60 and n.bottom.get_fluid_count(oil)==100,serpent.line{n.top.get_item_count(),n.bottom.get_fluid_count(oil),n.e.custom_status,n.src.get_fluid_count(oil)})
    assert(n.src.get_fluid_count('water')==10 and n.src.get_fluid_count(oil)==0)
    assert(o.top.get_item_count()==60 and o.bottom.get_item_count()==60)
    assert(q.top.get_item_count()==30 and q.bottom.get_item_count()==30)
    assert(m.top.get_item_count()==5 and m.bottom.get_item_count()==0)
    assert(x==120 and y==120)
    log('TG_DELIVERED dual output, strict sorting, overlap, wire fallback, fair merger')
    script.finish_test(true)
  end
  if t>265 and t%10==2 then n.drive.energy=20000;q.drive.energy=20000 end
end)
