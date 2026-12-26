local scene=require('brigade-scene')
local make,crane=scene.make,scene.crane
local iron,copper,oil='iron-plate','copper-plate','light-oil'
local left={f=-4.5,r=.5}
local function rule(name) return {{type=name==oil and 'fluid' or 'item',name=name}} end
local function signal(key,num)
  local section=storage.gate.get_or_create_control_behavior().get_section(1)
  section.set_slot(1,{value={type='virtual',name='signal-'..key,quality='normal'},min=num})
end
local function fork(x,y,rules)
  local n=crane(x,y,nil,nil,4,'split',rules)
  n.a=crane(x-6,y,left)
  n.l=crane(x,y-6,nil,{f=.5,r=4.5},0)
  n.r=crane(x,y+6,nil,{f=.5,r=-4.5},8)
  n.top=make('steel-chest',x+4.5,y-6.5)
  return n
end
local function setup()
  game.get_player(1).teleport({-20,-20})
  local n=fork(0,0,{left=rule(iron),right=rule(oil)})
  storage.n=n;n.bottom=make('storage-tank',4.5,6.5)
  n.src=make('chemical-plant',-10.5,.5);n.src.disabled_by_script=true;n.src.set_recipe('tg-probe-mixed')
  for i=1,n.src.fluids_count do
    local f=n.src.get_fluid_filter(i)
    if f and f.name==oil then assert(n.src.add_fluid(i,{name=oil,amount=100})==100) end
    if f and f.name=='water' then assert(n.src.add_fluid(i,{name='water',amount=10})==10) end
  end
  local inv=n.src.get_inventory(defines.inventory.crafter_output)
  assert(inv[1].set_stack{name=iron,count=60})
  local gate=make('constant-combinator',2.5,-1.5)
  storage.gate=gate;local red=defines.wire_connector_id.circuit_red
  assert(gate.get_wire_connector(red,true).connect_to(n.e.get_wire_connector(red,true)))
  signal('L',1)
  storage.rules=crane(-18,-6,nil,nil,4,'split',{left=rule(iron),right=rule(oil)})
  storage.blank=crane(-18,10,nil,nil,4,'split')
  storage.reverse=crane(-18,16,nil,nil,4,'split',{left=rule(oil),right=rule(iron)})
  local age=script.feature_flags.quality
  local first=age and 'nutrients' or copper
  local m=fork(0,20,{left=rule(first),right=rule(first)});storage.m=m
  m.src=make('steel-chest',-10.5,20.5);m.bottom=make('steel-chest',4.5,26.5)
  assert(m.src.insert{name=first,count=5}==5)
  if age then m.src.get_inventory(defines.inventory.chest)[1].spoil_tick=130 end
  local o=fork(24,0,{left=rule(iron),right=rule(iron)});storage.o=o
  o.src=make('steel-chest',13.5,.5);o.bottom=make('steel-chest',28.5,6.5)
  assert(o.src.insert{name=iron,count=120}==120)
  local q=fork(24,20,{left=rule(copper),right=rule(oil)});storage.q=q
  q.src=make('steel-chest',13.5,20.5);q.bottom=make('steel-chest',28.5,26.5)
  assert(q.src.insert{name=iron,count=60}==60)
  local merge=crane(18,42,nil,nil,4,'merge');storage.merge=merge
  merge.a=crane(18,36,{f=-4.5,r=.5},nil,8);merge.b=crane(18,48,{f=-4.5,r=.5},nil,0)
  merge.dst=crane(24,42,nil,{f=4.5,r=.5})
  merge.out=make('steel-chest',28.5,42.5)
  assert(make('steel-chest',17.5,31.5).insert{name=iron,count=120}==120)
  assert(make('steel-chest',18.5,52.5).insert{name=copper,count=120}==120)
  storage.drives=game.surfaces[1].find_entities_filtered{name='tg-brigade-drive'}
end
script.on_event(defines.events.on_tick,function(event)
  local t=event.tick
  if t<2 then return end
  if t==2 then setup() end
  local n,m,o,q,merge=storage.n,storage.m,storage.o,storage.q,storage.merge
  if t%10==2 then
    for _,drive in pairs(storage.drives) do
      if drive~=q.drive and drive~=n.drive then drive.energy=20000 end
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
      m.e.copy_settings(storage.blank.e,game.get_player(1))
    end
    assert(n.bucket.get_item_count()==30 and n.drive.energy==10000);signal('L',0)
  elseif t==241 then
    assert(n.drive.energy==0 and n.bucket.get_item_count()==30,serpent.line(n.e.custom_status))
    signal('L',1);n.e.copy_settings(storage.reverse.e,game.get_player(1))
  elseif t==265 then
    assert(n.l.bucket.get_item_count()==30 and n.r.bucket.get_item_count()==0)
    n.e.copy_settings(storage.blank.e,game.get_player(1))
    signal('R',1)
    assert(q.drive.energy==10000 and q.bucket.get_item_count()==30)
    q.e.copy_settings(storage.blank.e,game.get_player(1))
  elseif t==300 then
    n.e.copy_settings(storage.rules.e,game.get_player(1))
  elseif t==480 then
    assert(n.top.get_item_count()==30 and n.bottom.get_fluid_count(oil)==0)
    signal('R',-1)
  elseif t==1800 then
    assert(n.top.get_item_count(iron)==60 and n.bottom.get_fluid_count(oil)==100,serpent.line{n.top.get_item_count(),n.bottom.get_fluid_count(oil),n.e.custom_status,n.src.get_fluid_count(oil)})
    assert(n.src.get_fluid_count('water')==10 and n.src.get_fluid_count(oil)==0)
    assert(o.top.get_item_count()==60 and o.bottom.get_item_count()==60)
    assert(q.top.get_item_count()==30 and q.bottom.get_item_count()==30)
    assert(m.top.get_item_count()==5 and m.bottom.get_item_count()==0)
    assert(x==120 and y==120)
    log('TG_DELIVERED dual output, strict sorting, overlap, blank, closure, paste, fair merger')
    script.finish_test(true)
  end
  if t>265 and t%10==2 then n.drive.energy=20000;q.drive.energy=20000 end
end)
