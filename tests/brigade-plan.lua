local scene=require('brigade-scene')
local make,crane=scene.make,scene.crane
local arm,fork,station='tg-brigade-arm','tg-brigade-junction','tg-brigade-station'
local iron='iron-plate'
local red=defines.wire_connector_id.circuit_red
local pick={pick={f=-4.5,r=2.5}}
local pour={drop={f=4.5,r=-2.5}}
local rules={left={{type='item',name=iron}},right={{type='fluid',name='water'}}}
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
  local a=crane(-20,-12,pick.pick)
  local j=crane(-14,-12,nil,nil,4,'split',rules)
  local gate=make('constant-combinator',-11.5,-10.5)
  assert(gate.get_wire_connector(red,true).connect_to(j.e.get_wire_connector(red,true)))
  crane(-14,-18);crane(-14,-6,nil,pour.drop,8)
  make(station,-20,-24,4)
  for _,pos in ipairs{{-14,-24},{-8,-18}} do
    local ghost=s.create_entity{name='entity-ghost',inner_name=station,force=f,position=pos,direction=4,tags={tg_brigade_mode='unload'}}
    local _,sink=ghost.revive{raise_revive=true};assert(sink)
  end
  assert(make('steel-chest',-24.5,-9.5).insert{name=iron,count=30}==30)
  storage.a=a
end
local function stamp(s,p)
  assert(storage.a.bucket.get_item_count()==30 and storage.a.drive.energy==0)
  assert(p.clear_cursor());local bp=p.cursor_stack;assert(bp.set_stack{name='blueprint'})
  local map=bp.create_blueprint{surface=s,force=p.force,area={{-21,-25},{-7,-5}},include_entities=true}
  -- Script capture skips the player setup event. Supply configuration, never runtime state.
  for i,e in pairs(map) do
    local v=e.name==fork and rules or e.name==arm and (e.position.x==-20 and pick or e.direction==8 and pour)
    if v then bp.set_blueprint_entity_tag(i,'tg_brigade',v) end
    if e.name==station or e.name==fork then bp.set_blueprint_entity_tag(i,'tg_brigade_mode',e.name==fork and 'split' or e.position.x==-20 and 'load' or 'unload') end
  end
  assert(#bp.get_blueprint_entities()==8)
  p.build_from_cursor{position={0,17},direction=4}
  p.build_from_cursor{position={29,17},flip_horizontal=true}
  assert(p.clear_cursor())
  assert(#s.find_entities_filtered{ghost_name=fork}==2)
  for name,count in pairs{[arm]=6,[station]=6,['constant-combinator']=2} do
    assert(storage.stock.insert{name=name,count=count}==count)
  end
end
script.on_event(defines.events.on_robot_built_entity,function(ev)
  local e=ev.entity
  storage.built=storage.built+1
  if e.name==fork then storage.forks[#storage.forks+1]=e end
  if e.name~='constant-combinator' then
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
  assert(get(station,-6,-12).insert{name=iron,count=11}==11)
  local dst=make('storage-tank',table.unpack(at(2.5,10.5)))
  return {src=src,out=get(station,6,-6),dst=dst,other=get(station,0,-12)}
end
script.on_event(defines.events.on_tick,function(event)
  local t,s,p=event.tick,game.surfaces[1],game.get_player(1)
  if t==2 then setup(s,p) elseif t==92 then stamp(s,p)
  elseif storage.built==14 and not storage.last then
    storage.last=t;assert(storage.stock.insert{name=fork,count=2}==2)
  elseif storage.built==16 and not storage.ready then
    storage.ready=t;storage.routes={};storage.drives=s.find_entities_filtered{name='tg-brigade-drive'}
    for i,e in ipairs(storage.forks) do storage.routes[i]=supply(s,e) end
    assert(#storage.routes==2)
  end
  if not storage.ready then return end
  if t%10==1 then for _,d in pairs(storage.drives) do d.energy=20000 end end
  if t==storage.ready+650 then
    for _,r in ipairs(storage.routes) do
      assert(r.out.get_item_count(iron)==30 and r.other.get_item_count(iron)==11,serpent.line{r.src.position,r.out.get_item_count(),r.other.get_item_count()})
      local pos=r.src.position;assert(r.src.destroy());local tank=make('storage-tank',pos.x,pos.y)
      assert(tank.add_fluid(1,{name='water',amount=50})==50)
    end
  elseif t==storage.ready+1300 then
    for _,r in ipairs(storage.routes) do assert(r.dst.get_fluid_count('water')==50) end
    log('TG_DELIVERED rotated + reflected: wired forks, item corner, liquid pour, both station modes')
    script.finish_test(true)
  end
end)
