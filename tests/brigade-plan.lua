local scene=require('brigade-scene')
local make,linked=scene.make,scene.linked
local arm='tg-brigade-crane'
local iron='iron-plate'
local red=defines.wire_connector_id.circuit_red
local function peer(f,r) return {f=f,r=r,peer=true} end
local function setup(s,p)
  local f=p.force
  f.technologies['tg-mechanical-bucket-brigade'].researched=true
  f.chart(s,{{-32,-32},{48,56}})
  p.set_controller{type=defines.controllers.god,surface=s,position={12,16}}
  make('electric-energy-interface',14,8);make('substation',14,12)
  local port=make('roboport',14,16)
  assert(port.get_inventory(defines.inventory.roboport_robot).insert{name='construction-robot',count=16}==16)
  storage.stock=make('passive-provider-chest',14.5,19.5)
  storage.built=0;storage.forks={}
  storage.tags={}
  local function at(x,y,take,put,c)
    local n=linked(x,y,take,put,4,c)
    storage.tags[n.e.unit_number]={version=1,take=take,put=put,filters=c and c.filters,
      use_filters=c and c.use_filters,enabled=c and c.enabled,condition=c and c.condition}
    return n
  end
  storage.a=at(-20,-12,{{f=-4.5,r=2.5}},{peer(6,0)})
  local j=at(-14,-12,{peer(-6,0)},{peer(0,-6),peer(0,6)},
    {enabled=true,condition={signal={type='virtual',name='signal-A'},op='=',limit=0}})
  local gate=make('constant-combinator',-11.5,-10.5)
  assert(gate.get_wire_connector(red,true).connect_to(j.e.get_wire_connector(red,true)))
  at(-14,-18,{peer(0,6)},{{f=4.5,r=.5}},
    {use_filters=true,filters={[5]={type='item',name=iron}}})
  at(-14,-6,{peer(0,-6)},{{f=2.5,r=4.5}},
    {use_filters=true,filters={{type='fluid',name='water'}}})
  assert(make('steel-chest',-24.5,-9.5).insert{name=iron,count=30}==30)
end
local function stamp(s,p)
  assert(storage.a.bucket.get_item_count()==30 and storage.a.drive.energy==0)
  assert(p.clear_cursor());local bp=p.cursor_stack;assert(bp.set_stack{name='blueprint'})
  local map=bp.create_blueprint{surface=s,force=p.force,area={{-22,-20},{-10,-4}},include_entities=true}
  -- Script capture skips the player setup event. Supply configuration, never runtime state.
  for i,e in pairs(map) do
    if e.name==arm then bp.set_blueprint_entity_tag(i,'tg_brigade',storage.tags[e.unit_number]) end
  end
  assert(#bp.get_blueprint_entities()==5)
  p.build_from_cursor{position={0,17},direction=4}
  p.build_from_cursor{position={29,17},flip_horizontal=true}
  assert(p.clear_cursor())
  local ghosts=s.find_entities_filtered{ghost_name=arm}
  assert(#ghosts==8)
  storage.centers={}
  for _,g in pairs(ghosts) do
    local cfg=g.tags.tg_brigade
    if cfg.enabled then storage.centers[g.position.x]=g.position.y end
  end
  for name,count in pairs{[arm]=8,['constant-combinator']=2} do
    assert(storage.stock.insert{name=name,count=count}==count)
  end
end
script.on_event(defines.events.on_robot_built_entity,function(ev)
  local e=ev.entity
  storage.built=storage.built+1
  if e.name==arm then
    if storage.centers[e.position.x]==e.position.y then storage.forks[#storage.forks+1]=e end
    assert(e.get_item_count()==0 and e.surface.find_entity('tg-brigade-bucket',e.position).get_item_count()==0)
    assert(e.surface.find_entity('tg-brigade-drive',e.position).energy==0)
  end
end)
local function supply(s,e)
  local p=e.position;local turn=e.direction==8
  assert(turn or e.direction==12,serpent.line{p,e.direction})
  local function at(x,y)
    if turn then return {p.x-y,p.y+x} end
    return {p.x-x,p.y+y}
  end
  local function get(name,x,y) return assert(s.find_entity(name,at(x,y)),serpent.line{name,p,x,y}) end
  local gate=get('constant-combinator',2.5,1.5)
  assert(gate.get_wire_connector(red,true).is_connected_to(e.get_wire_connector(red,true)))
  local src=make('steel-chest',table.unpack(at(-10.5,2.5)))
  assert(src.insert{name=iron,count=30}==30)
  local out=make('steel-chest',table.unpack(at(4.5,-5.5)))
  local dst=make('storage-tank',table.unpack(at(2.5,10.5)))
  return {src=src,out=out,dst=dst}
end
script.on_event(defines.events.on_tick,function(event)
  local t,s,p=event.tick,game.surfaces[1],game.get_player(1)
  if t==2 then setup(s,p) elseif t==92 then stamp(s,p)
  elseif storage.built==10 and not storage.ready then
    storage.ready=t;storage.routes={};storage.drives=s.find_entities_filtered{name='tg-brigade-drive'}
    for i,e in ipairs(storage.forks) do storage.routes[i]=supply(s,e) end
    assert(#storage.routes==2)
  end
  if not storage.ready then return end
  if t%10==1 then for _,d in pairs(storage.drives) do d.energy=20000 end end
  if t==storage.ready+650 then
    for _,r in ipairs(storage.routes) do
      assert(r.out.get_item_count(iron)==30 and r.src.get_item_count()==0,serpent.line{r.src.position,r.out.get_item_count()})
      local pos=r.src.position;assert(r.src.destroy());local tank=make('storage-tank',pos.x,pos.y)
      assert(tank.add_fluid(1,{name='water',amount=50})==50)
    end
  elseif t==storage.ready+1300 then
    for _,r in ipairs(storage.routes) do assert(r.dst.get_fluid_count('water')==50 and r.out.get_item_count()==30) end
    log('TG_DELIVERED rotated + reflected: wired explicit forks, empty builds, item corner, liquid pour')
    script.finish_test(true)
  end
end)
