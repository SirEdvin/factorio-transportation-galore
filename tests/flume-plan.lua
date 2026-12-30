-- Stamp a working circuit twice. Supply the pumps last.
local check=require('profile')
local cfg=require('__transportation-galore__.hydraulic-flumes.settings')
local read=cfg.read
local place=require('flume-scene')
local ore,crate='iron-ore','tg-flume-crate'
script.on_init(function()
  check()
  local s=game.surfaces[1]
  s.request_to_generate_chunks({12,20},2);s.force_generate_chunk_requests()
  local tiles={}
  for x=-16,34 do for y=-8,50 do tiles[#tiles+1]={name='stone-path',position={x,y}} end end
  s.set_tiles(tiles,true,true,true)
  for _,e in pairs(s.find_entities_filtered{area={{-16,-8},{35,51}},type={'tree','resource','simple-entity'}}) do e.destroy() end
  log('TG_SCENE_READY')
end)
local red=defines.wire_connector_id.circuit_red
local count={type='virtual',name='signal-X',quality='normal'}
local pump,channel='tg-flume-pump','tg-flume-channel'
local settings={target=1,mode='water',total=count,read_fleet=true,read_cargo=false}
local pickup={side=3,use_filters=true,filters={{name='steel-plate'},{name='stone'},
  {name='coal'},{name='copper-ore'},{name=ore,quality='normal'}},
  gates={pickup={signal=count,op='<',right={type='virtual',name='signal-E'}},delivery={signal=count,op='<',limit=0}}}
local delivery={service='delivery',side=3,deny=true,set_filters=true,enabled=false,
  condition={signal=count,op='≠',limit=0},use_filters=true,filters={[5]={name=ore}}}
local function at(s,name,x,y)
  return assert(s.create_entity{name=name,force='player',position={x,y}})
end
local function setup(s)
  local f=game.forces.player
  local channel_role={role='channel'}
  local legacy=read(channel_role,{service='pickup',side=1,filter={name=ore},condition={signal=count,op='=',limit=1}})
  assert(legacy.side==1 and legacy.gates.pickup.enabled and legacy.use_filters and not legacy.set_filters and legacy.filters[1].name==ore)
  assert(legacy.gates.pickup.op=='≠' and read(channel_role,legacy).gates.pickup.op=='≠')
  assert(read(channel_role,nil).side==3 and not read(channel_role,{}).use_filters)
  local safe=cfg.restore(channel_role,{service='delivery',side=2})
  assert(safe.use_filters and not safe.deny and not next(safe.filters))
  assert(not read(channel_role,{side=1,gates={delivery={}}}).side)
  for _,bad in ipairs{{filter={name='missing'}},{filter={name=ore,quality='missing'}},{enabled=true},
      {condition={signal=count,op='?',limit=0}},{condition={signal=count,op='=',right=count,limit=1}},
      {use_filters=true,filters={[6]={name=ore}}},{set_filters='yes'},{deny=1}} do
    bad.service,bad.side='pickup',1
    assert(not read(channel_role,bad).side and cfg.restore(channel_role,bad).use_filters)
  end
  local copy=read(channel_role,delivery)
  assert(copy.side==1 and copy.set_filters and copy.deny and not copy.gates.delivery.enabled and copy.filters[5].name==ore)
  assert(copy.gates.delivery.limit==0 and copy.gates.delivery.op=='=')
  f.technologies['tg-hydraulic-flumes'].researched=true
  f.chart(s,{{-16,-8},{32,32}})
  at(s,'electric-energy-interface',-6,7);at(s,'substation',-2,7);at(s,'substation',12,7);at(s,'substation',15,20)
  local port=at(s,'roboport',6,7)
  assert(port.get_inventory(defines.inventory.roboport_robot).insert{name='construction-robot',count=10}==10)
  storage.stock=at(s,'passive-provider-chest',9.5,7.5)
  local p,reserve=place(s,f,-7,1,0,'pump',settings)
  storage.p=p
  for x=0,6 do
    local cfg=x==1 and pickup or x==5 and delivery or nil
    local e=place(s,f,x-7,0,x==6 and 8 or 4,x==3 and 'sluice' or 'channel',cfg)
    -- Put denies ore manually. A wired fleet-only bus excludes no items.
    if x==1 or x==5 then assert(e.get_wire_connector(red,true).connect_to(p.get_wire_connector(red,true))) end
    place(s,f,x-7,2,x==0 and 0 or 12)
  end
  place(s,f,-1,1,8)
  storage.src=at(s,'steel-chest',-5.5,-.5)
  storage.dst=at(s,'steel-chest',-1.5,-.5)
  assert(storage.src.insert{name=ore,count=48}==48 and reserve.insert{name=crate,count=2}==2)
  assert(at(s,'pipe',-7.5,1.5).add_fluid_segment_fluid(1,{name='water',amount=170})==170)
  storage.built=0
end
local function stamp(s)
  local p=game.get_player(1)
  p.set_controller{type=defines.controllers.god,surface=s,position={12,12}}
  assert(p.clear_cursor());local bp=p.cursor_stack;assert(bp.set_stack{name='blueprint'})
  local mapping=bp.create_blueprint{surface=s,force='player',area={{-6.99,.01},{-.01,2.99}},include_entities=true}
  -- Script capture skips the player setup event; supply only configuration tags.
  for i,e in pairs(mapping) do
    local tag=e==storage.p and settings or e.position.y==.5 and (e.position.x==-5.5 and pickup or e.position.x==-1.5 and delivery)
    if tag then bp.set_blueprint_entity_tag(i,'tg_flume',tag) end
  end
  assert(#bp.get_blueprint_entities()==16)
  p.build_from_cursor{position={8.5,15.5},direction=4}
  p.build_from_cursor{position={18.5,15.5},flip_horizontal=true}
  assert(p.clear_cursor())
  assert(#s.find_entities_filtered{ghost_name=channel}==28 and #s.find_entities_filtered{ghost_name=pump}==2)
  assert(storage.stock.insert{name='tg-flume-sluice',count=2}==2)
  assert(storage.stock.insert{name=channel,count=28}==28)
end
script.on_event(defines.events.on_robot_built_entity,function(event)
  local e=event.entity
  if e.name==channel or e.name==pump or e.name=='tg-flume-sluice' then storage.built=storage.built+1 end
end)
local function supply(s,x,y,d,sx,sy,tx,ty,dx,dy)
  local p=assert(s.find_entity(pump,{x,y}))
  local r=assert(s.find_entity('tg-flume-reserve',{x,y}))
  local pick=assert(s.find_entity(channel,{sx-dx,sy-dy}))
  local banks=pick.custom_status.label
  assert(banks[4][1]=='tg-flume.delivery' and banks[2][4][1]=='tg-flume.pickup')
  assert(banks[6][1]==(dx==1 and 'tg-flume.west' or 'tg-flume.south'))
  assert(p.direction==d and r.get_item_count()==0 and not p.get_fluid_segment_fluid(1),serpent.line{p.position,p.direction,d})
  assert(p.get_wire_connector(red,true).is_connected_to(pick.get_wire_connector(red,true)))
  local src,dst=at(s,'steel-chest',sx,sy),at(s,'steel-chest',tx,ty)
  assert(src.insert{name='copper-plate',count=5}==5 and src.insert{name=ore,count=48}==48)
  local pipe=at(s,'pipe',x+(d==8 and 1 or 0),y-(d==4 and 1 or 0))
  assert(pipe.get_fluid_segment_id(1)==p.get_fluid_segment_id(1))
  assert(pipe.add_fluid_segment_fluid(1,{name='water',amount=100})==100 and r.insert{name=crate,count=2}==2)
  return {src=src,dst=dst,p=p,r=r}
end
script.on_event(defines.events.on_tick,function(event)
  local t,s=event.tick,game.surfaces[1]
  if t<2 then return end
  if t==2 then setup(s) elseif t==130 then
    local floats=s.find_entities_filtered{name='tg-flume-float'}
    assert(#floats==1 and floats[1].get_item_count(ore)==48,serpent.line{#floats,storage.p.custom_status,storage.src.get_item_count(),storage.dst.get_item_count()})
    stamp(s)
  elseif storage.built==30 and not storage.supplied then
    assert(#s.find_entities_filtered{name='tg-flume-reserve'}==1)
    assert(storage.stock.insert{name=pump,count=2}==2);storage.supplied=t
  elseif storage.built==32 and not storage.ready then storage.ready=t
  elseif storage.ready and t==storage.ready+120 then
    assert(#s.find_entities_filtered{name='tg-flume-float'}==1 and storage.dst.get_item_count(ore)==48,
      serpent.line{storage.dst.get_item_count(),s.find_entity(channel,{-1.5,.5}).custom_status})
    local gate=assert(s.find_entity('tg-flume-sluice',{18.5,14.5}))
    assert(gate.custom_status.label[4][1]=='tg-flume.south',serpent.line(gate.custom_status))
    storage.loops={supply(s,8.5,12.5,4,10.5,13.5,10.5,17.5,1,0),
      supply(s,21.5,15.5,8,20.5,13.5,16.5,13.5,0,-1)}
  elseif storage.ready and t==storage.ready+550 then
    for _,a in ipairs(storage.loops) do
      assert(a.dst.get_item_count(ore)==48 and a.src.get_item_count()==5,
        serpent.line{a.p.position,a.p.custom_status,a.src.get_item_count(),a.dst.get_item_count(),a.r.get_item_count()})
      assert(a.p.get_signal(count,red)==1 and a.p.get_signal({type='virtual',name='signal-C'},red)==0)
      assert(a.r.get_item_count(crate)==1)
    end
    assert(#s.find_entities_filtered{name='tg-flume-float'}==3)
    log('TG_DELIVERED rotated and reflected paid circuits');script.finish_test(true)
  end
end)
