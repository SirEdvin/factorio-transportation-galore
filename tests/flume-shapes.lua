-- Check the actual render targets, including a blueprint built downstream first.
local check=require('profile')
local ore,crate='iron-ore','tg-flume-crate'
script.on_init(function()
  check()
  local s=game.surfaces[1]
  s.request_to_generate_chunks({12,20},2);s.force_generate_chunk_requests()
  local tiles={}
  for x=-9,34 do for y=-4,50 do tiles[#tiles+1]={name='stone-path',position={x,y}} end end
  s.set_tiles(tiles,true,true,true)
  for _,e in pairs(s.find_entities_filtered{area={{-9,-4},{35,51}},type={'tree','resource','simple-entity'}}) do e.destroy() end
  log('TG_SCENE_READY')
end)
local function shape(e,angle,rims)
  local n,bed,trim=0,0,0
  for _,o in pairs(rendering.get_all_objects('transportation-galore')) do
    if o.type=='sprite' and o.target.entity==e then
      if o.sprite=='tg-flume-rim' then n=n+1 end
      if o.sprite=='tg-flume-bed' then assert(not angle);bed=bed+1 end
      if o.sprite=='tg-flume-elbow-bed' then assert(o.orientation==angle);bed=bed+1 end
      if o.sprite=='tg-flume-elbow' then assert(o.orientation==angle);trim=trim+1 end
    end
  end
  assert(bed==1 and trim==(angle and 1 or 0) and n==rims,serpent.line{e.name,e.position,bed,trim,n})
end
local function setup(s)
  local f=game.forces.player
  f.technologies['tg-hydraulic-flumes'].researched=true
  local function at(name,x,y,d)
    return assert(s.create_entity{name=name,position={x+.5,y+.5},direction=d or 0,force=f,raise_built=true})
  end
  local function tile(x,y,d,name) return at('tg-flume-'..(name or 'channel'),x,y,d) end
  local gate=tile(0,0,4,'sluice')
  local front,side=tile(1,0,8),tile(0,1,4)
  shape(gate,nil,1);shape(front,.5,0);shape(side,0,0)
  local extra=tile(1,-1,8)
  shape(front,nil,1)
  assert(extra.destroy{raise_destroy=true});shape(front,.5,0)
  local inlet=tile(4,4,4)
  local out=tile(5,4,8)
  shape(out,.5,0)
  for i=1,4 do
    -- Playerless rotate raises no player event. Trigger the same change handler on this inlet.
    assert(inlet.rotate())
    assert(inlet.order_deconstruction(f))
    inlet.cancel_deconstruction(f)
    shape(out,i==4 and .5 or nil,i==4 and 0 or 2)
  end
  shape(tile(6,7,4,'entrance'),nil,2);shape(tile(9,7,4,'exit'),nil,2)
  local loader=tile(4,0,4,'loader')
  assert(loader.insert{name=ore,count=48}==48 and loader.insert{name=crate,count=1}==1)
  shape(loader,nil,2);shape(tile(5,0,8),.5,0)
  at('electric-energy-interface',-4,9);at('substation',0,9)
  local port=at('roboport',3,10)
  assert(port.get_inventory(defines.inventory.roboport_robot).insert{name='construction-robot',count=1}==1)
  storage.stock=at('passive-provider-chest',7,10)
  assert(storage.stock.insert{name='tg-flume-channel',count=1}==1)
  storage.original=loader
end
local function stamp(s)
  local f=game.forces.player
  local inv=game.create_inventory(1)
  local bp=inv[1];bp.set_stack{name='blueprint',count=1}
  bp.create_blueprint{surface=s,force=f,area={{4,0},{6,1}},include_entities=true}
  local ghosts=bp.build_blueprint{surface=s,force=f,position={5,15},skip_fog_of_war=true,raise_built=true}
  assert(#ghosts==2,'got '..#ghosts);inv.destroy()
end
script.on_event(defines.events.on_robot_built_entity,function(event)
  local e=event.entity
  if e.name=='tg-flume-channel' then
    assert(not storage.copy);storage.out=e
  elseif e.name=='tg-flume-loader' then
    assert(storage.out);storage.copy=e
  end
end)
script.on_event(defines.events.on_tick,function(event)
  local t,s=event.tick,game.surfaces[1]
  if t==2 then setup(s) elseif t==160 then stamp(s) end
  if storage.out and not storage.supplied then
    shape(storage.out,nil,2)
    assert(storage.stock.insert{name='tg-flume-loader',count=1}==1);storage.supplied=true
  elseif storage.copy then
    shape(storage.copy,nil,2);shape(storage.out,.5,0)
    assert(storage.copy.get_item_count()==0 and storage.original.get_item_count(ore)==48 and storage.original.get_item_count(crate)==1)
    assert(#s.find_entities_filtered{name='tg-flume-float'}==0)
    log('TG_DELIVERED rotations, sluice ports, merge, robot rebuilt outlet first');script.finish_test(true)
  end
end)
