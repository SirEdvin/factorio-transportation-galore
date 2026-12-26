local check=require('profile')
local place=require('flume-scene')
local copper,crate='copper-plate','tg-flume-crate'
script.on_init(function()
  check();remote.call('freeplay','set_skip_intro',true);remote.call('freeplay','set_disable_crashsite',true)
  local s=game.surfaces[1];s.always_day=true;s.daytime=0
  s.request_to_generate_chunks({0,0},2);s.force_generate_chunk_requests()
  local tiles={}
  for x=-18,18 do for y=-11,12 do tiles[#tiles+1]={name='refined-concrete',position={x,y}} end end
  s.set_tiles(tiles,true,true,true)
  for _,e in pairs(s.find_entities_filtered{area={{-20,-13},{20,13}},type={'tree','resource','simple-entity'}}) do e.destroy() end
  log('TG_SCENE_READY')
end)
local function setup(s,p)
  local f=p.force
  local function at(name,x,y,d) return (assert(s.create_entity{name=name,position={x+.5,y+.5},direction=d or 0,force=f,raise_built=true,create_build_effect_smoke=false},name)) end
  local function tile(x,y,d,k,c) return place(s,f,x,y,d,k,c) end
  assert(p.teleport({.5,.5}));p.zoom=1
  local sig={type='virtual',name='signal-A',quality='normal'}
  for x=-6,7 do
    if x==-4 then storage.pump,storage.reserve=tile(x,-1,4,'pump',{target=6})
    elseif x==1 then storage.gate=tile(x,-1,4,'sluice')
    elseif x==5 then storage.put=tile(x,-1,4,'channel',{service='delivery',side=3,filter={name=copper}})
    else tile(x,-1,x==7 and 8 or 4) end
    if x<3 or x>5 then tile(x,5,x==-6 and 0 or 12,x==6 and 'entrance' or x==2 and 'exit' or nil) end
  end
  for y=0,4 do
    if y==1 then storage.take=tile(-6,y,0,'channel',{service='pickup',side=3,use_filters=true,filters={{name=copper}},set_filters=true,
      enabled=true,condition={signal=sig,op='>',limit=0}})
    else tile(-6,y,0) end
    tile(7,y,8);tile(1,y,8)
  end
  storage.left=at('pipe',-4,-2);at('pipe',-4,-3);at('pipe',-4,-4);at('storage-tank',-3,-6,4)
  storage.src=at('infinity-chest',-7,1);storage.dst=at('steel-chest',5,-2)
  assert(storage.src.insert{name=copper,count=2400}==2400);assert(storage.src.insert{name='coal',count=1}==1)
  local ctrl=at('constant-combinator',-8,3);storage.ctrl=ctrl
  local red=defines.wire_connector_id.circuit_red
  assert(ctrl.get_wire_connector(red,true).connect_to(storage.take.get_wire_connector(red,true)))
  local section=ctrl.get_or_create_control_behavior().get_section(1)
  section.set_slot(1,{value={type='item',name=copper,quality='normal'},min=1});section.set_slot(2,{value=sig,min=1})
  at('substation',-10,-3);at('substation',6,-6);at('electric-energy-interface',-19,-4)
  for x=-13,-10,3 do at('assembling-machine-2',x,1);at('inserter',x,3,8) end
  for x=-15,-9 do at('transport-belt',x,4,4).get_transport_line(1).insert_at_back{name=copper,count=1} end
  for x=-3,3 do at('transport-belt',x,-2,4) end
  for y=-1,5 do at('transport-belt',8,y,8) end
  for x=4,12,4 do at('assembling-machine-2',x,-5);at('fast-inserter',x,-3,8) end
  for x=3,5 do at('transport-belt',x,4,8);at('transport-belt',x,5,8);at('transport-belt',x,6,8) end
  for x=-8,8,4 do at('electric-furnace',x,9);at('inserter',x,7,0) end
  at('substation',-4,10);at('substation',9,9)
  assert(storage.reserve.insert{name=crate,count=6}==6)
  assert(p.insert{name=crate,count=4}==4)
  log('TG_READY '..p.display_scale)
end
script.on_event(defines.events.on_tick,function(event)
  local t,p=event.tick,game.connected_players[1];if not p or t<2 then return end
  local s=p.surface
  if not storage.pump then setup(s,p) end
  local function shot(name)
    game.take_screenshot{player=p,position=p.position,resolution={960,544},zoom=1,show_gui=false,show_entity_info=false,path=name..'.png',force_render=true}
    log('TG_SHOT '..name..' '..serpent.line(storage.pump.custom_status))
  end
  if t==90 then shot('idle')
  elseif t==100 then game.take_screenshot{player=p,position={.5,2.5},resolution={768,384},zoom=1,show_gui=false,show_entity_info=false,path='dry.png',force_render=true}
  end
  local add=({[120]=14,[190]=16,[260]=24,[330]=92,[500]=26,[600]=132})[t]
  if add then assert(storage.left.add_fluid_segment_fluid(1,{name='water',amount=add})==add) end
  local spec=({[175]={'straight',-3,-1,'dry-bed',.25},[240]={'fork',1,-1,'dry-fork',.25},
    [310]={'bend',7,-1,'dry-bend',.5},[475]={'merge',1,5,'dry-bed',.75},[560]={'stopped'},[660]={'running'}})[t]
  if spec then
    local name,x,y,art,dir=table.unpack(spec)
    local partial,marked,wet=0,0,0
    for _,o in pairs(rendering.get_all_objects('transportation-galore')) do
      assert(o.type~='text')
      if o.type=='sprite' then
        assert(not o.sprite:match('arrow') and not o.sprite:match('mark') and o.sprite~='tg-flume-outlet')
        if o.sprite:match('^tg%-flume%-dry%-') then
          assert(o.render_layer=='floor');marked=marked+1
          local pos=o.target.entity.position
          if x and pos.x==x+.5 and pos.y==y+.5 then
            assert(o.sprite=='tg-flume-'..art and o.orientation==dir,serpent.line{o.sprite,o.orientation});partial=partial+1
          end
        end
      elseif o.type=='animation' and o.render_layer=='transport-belt' then
        local pos=o.target.entity.position
        if x and pos.x==x+.5 and pos.y==y+.5 then
          assert(o.color.a>0 and o.color.a<1);wet=wet+1
        end
      end
    end
    log('TG_DEPTH '..serpent.line{name,marked,partial,wet})
    if x then assert(partial==1 and wet==1) else assert(marked==0) end
    shot(name)
  end
  if t==700 then
    local tiles={}
    for x=-17,17 do for y=13,27 do tiles[#tiles+1]={name='refined-concrete',position={x,y}} end end
    s.set_tiles(tiles,true,true,true)
    for _,e in pairs(s.find_entities_filtered{area={{-16,14},{16,27}},type={'tree','resource','simple-entity'}}) do e.destroy() end
    for row=0,1 do for i=0,3 do
      local x,y=6*i-9,17+row*6
      local g=assert(s.create_entity{name='entity-ghost',inner_name='tg-flume-sluice',position={x+.5,y+.5},direction=4*i,force=p.force,tags={tg_flume_reflected=row==1}})
      local _,e=g.revive{raise_revive=true};assert(e and e.direction==i*4)
      local function line(d,dir)
        local dx,dy=({0,1,0,-1})[d+1],({-1,0,1,0})[d+1]
        for k=1,2 do place(s,p.force,x+dx*k,y+dy*k,4*dir) end
      end
      line(i,i);line((i+2)%4,i)
      local branch=(i+(row==1 and 3 or 1))%4
      line(branch,branch)
      local count=0
      for _,o in pairs(rendering.get_all_objects('transportation-galore')) do
        if o.type=='sprite' and o.target.entity==e and o.sprite=='tg-flume-dry-fork' then
          assert(o.orientation==(row==1 and branch or i)/4);count=count+1
        end
      end
      assert(count==1)
    end end
    for x=-11,11 do assert(s.create_entity{name='transport-belt',force=p.force,direction=4,position={x+.5,20.5}}) end
  elseif t==810 then
    game.take_screenshot{player=p,position={.5,20.5},resolution={800,416},zoom=1,show_gui=false,show_entity_info=false,path='forks.png',force_render=true}
    log('TG_DELIVERED visual fill states, four sluice orientations and reflections')
  end
  if t%10==0 then
    local total=storage.src.get_item_count(copper)+storage.dst.get_item_count(copper)
    for _,e in pairs(s.find_entities_filtered{name='tg-flume-float'}) do total=total+e.get_item_count(copper) end
    assert(total==2400 and storage.src.get_item_count('coal')==1,total)
  end
end)
script.on_event(defines.events.on_player_rotated_entity,function(e) log('TG_TURN '..e.entity.name..' '..e.previous_direction..' '..e.entity.direction) end)
