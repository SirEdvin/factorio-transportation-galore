-- Check the actual render targets, including a blueprint built downstream first.
local check=require('profile')
local place=require('flume-scene')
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
  local expected,dir='bed',e.direction/16
  if e.name=='tg-flume-sluice' then expected='dry-fork'
  elseif e.name=='tg-flume-channel' then
    expected=angle and (angle==dir and 'dry-bend' or 'dry-return') or 'dry-bed'
  else dir=0 end
  for _,o in pairs(rendering.get_all_objects('transportation-galore')) do
    assert(o.type~='text')
    if o.type=='sprite' and o.target.entity==e then
      assert(not o.sprite:match('mark') and not o.sprite:match('arrow') and o.sprite~='tg-flume-sluice-vertical')
      if o.render_layer=='floor' then
        assert(o.sprite=='tg-flume-'..expected and o.orientation==(angle or dir),serpent.line{expected,angle,dir,o.sprite,o.orientation})
        bed=bed+1
      end
      assert(o.sprite~='tg-flume-outlet' and o.render_layer~='floor-mechanics')
      if o.sprite=='tg-flume-rim' then n=n+1 end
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
  storage.settings={service='pickup',side=3,filter={name=ore}}
  local channel=place(s,f,4,0,4,'channel',storage.settings)
  storage.original=at('steel-chest',4,-1)
  assert(storage.original.insert{name=ore,count=48}==48 and storage.original.insert{name=crate,count=1}==1)
  shape(channel,nil,2);shape(tile(5,0,8),.5,0)
  at('electric-energy-interface',-4,9);at('substation',0,9)
  local port=at('roboport',3,10)
  assert(port.get_inventory(defines.inventory.roboport_robot).insert{name='construction-robot',count=1}==1)
  storage.stock=at('passive-provider-chest',7,10)
  assert(storage.stock.insert{name='tg-flume-channel',count=1}==1)
  f.chart(s,{{0,0},{32,32}})
end
local function stamp(s)
  local f=game.forces.player
  local p=game.get_player(1)
  p.set_controller{type=defines.controllers.god,surface=s,position={5,12}}
  assert(p.clear_cursor())
  local bp=p.cursor_stack
  assert(bp.set_stack{name='blueprint',count=1})
  local mapping=bp.create_blueprint{surface=s,force=f,area={{4.1,.1},{5.9,.9}},include_entities=true}
  for i,e in pairs(mapping) do
    if e.direction==4 then bp.set_blueprint_entity_tag(i,'tg_flume',storage.settings) end
  end
  local ghosts=bp.build_blueprint{surface=s,force=f,position={5,15},raise_built=true}
  assert(#ghosts==2,'got '..#ghosts)
  -- Withhold the inlet until the robot has built the outlet.
  for _,g in pairs(ghosts) do
    if g.direction==4 then storage.inlet=g.position;assert(g.destroy()) end
  end
  assert(storage.inlet)
  bp.create_blueprint{surface=s,force=f,area={{4.1,.1},{4.9,.9}},include_entities=true}
  bp.set_blueprint_entity_tag(1,'tg_flume',storage.settings)
end
script.on_event(defines.events.on_robot_built_entity,function(event)
  local e=event.entity
  if e.name~='tg-flume-channel' then return end
  if e.position.x>12 then storage.mirror=e
  elseif e.position.x>8 then storage.rotated=e
  elseif e.direction==8 then assert(not storage.copy);storage.out=e
  else assert(storage.out);storage.copy=e end
end)
script.on_event(defines.events.on_tick,function(event)
  local t,s=event.tick,game.surfaces[1]
  if t==2 then setup(s) elseif t==160 then stamp(s) end
  if storage.out and not storage.supplied then
    shape(storage.out,nil,2)
    local p=game.get_player(1)
    p.build_from_cursor{position=storage.inlet}
    p.build_from_cursor{position={10.5,15.5},direction=4}
    p.build_from_cursor{position={14.5,15.5},flip_horizontal=true}
    assert(p.clear_cursor())
    assert(#s.find_entities_filtered{ghost_name='tg-flume-channel'}==3)
    assert(storage.stock.insert{name='tg-flume-channel',count=3}==3);storage.supplied=true
  elseif storage.copy and storage.mirror and storage.rotated then
    local function expect(e,d,side)
      local label=e.custom_status.label[2]
      assert(e.direction==d and label[4][1]=='tg-flume.pickup' and label[6][1]=='tg-flume.'..side,serpent.line(label))
    end
    expect(storage.copy,4,'north');expect(storage.rotated,8,'east');expect(storage.mirror,12,'north')
    shape(storage.copy,nil,2);shape(storage.out,.5,0)
    assert(storage.copy.get_item_count()==0 and storage.original.get_item_count(ore)==48 and storage.original.get_item_count(crate)==1)
    assert(#s.find_entities_filtered{name='tg-flume-float'}==0)
    log('TG_DELIVERED rotations, sluice ports, merge, robot rebuilt outlet first');script.finish_test(true)
  end
end)
