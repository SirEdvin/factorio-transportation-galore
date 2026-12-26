-- Client: cancel then confirm at the mixed pump. Choose lubricant and reload the changeover autosave.
local check=require('profile')
local cold
local steel='tg-flume-steel-crate'
local ore,crate='iron-ore','tg-flume-crate'
script.on_init(function()
  check()
  remote.call('freeplay','set_skip_intro',true)
  remote.call('freeplay','set_disable_crashsite',true)
  local s=game.surfaces[1]
  s.always_day=true; s.daytime=0
  s.request_to_generate_chunks({0,0},2); s.force_generate_chunk_requests()
  local tiles={}
  for x=-21,21 do for y=-11,11 do tiles[#tiles+1]={name='stone-path',position={x,y}} end end
  s.set_tiles(tiles,true,true,true)
  for _,e in pairs(s.find_entities_filtered{area={{-21,-11},{22,12}},type={'tree','resource','simple-entity'}}) do e.destroy() end
  log('TG_SCENE_READY '..serpent.line(script.active_mods))
end)
script.on_load(function() cold=storage.saved end)
local function make(name,x,y,d)
  return assert(game.surfaces[1].create_entity{name=name,position={x+.5,y+.5},direction=d or 0,force='player',raise_built=true})
end
local place=require('flume-scene')
local function tile(x,y,d,role,settings) return place(game.surfaces[1],'player',x,y,d,role,settings) end
local function loop(x)
  local line={}
  for i=0,8 do
    local service=i==2 and 'pickup' or i==7 and 'delivery' or nil
    local n=tile(x+i,-2,i==8 and 8 or 4,i==4 and 'sluice' or nil,service and {service=service,side=3})
    if i==4 then line.gate=n end
    if service then line[i==2 and 'src' or 'dst']=make('steel-chest',x+i,-3) end
    if i==6 then line.cut=n end
    if i~=4 and i~=5 then tile(x+i,2,i==0 and 0 or 12,i==6 and 'entrance' or i==3 and 'exit' or nil) end
  end
  for y=-1,1 do
    local n=tile(x,y,0,y==0 and 'pump' or nil)
    if y==0 then line.pump=n end
    tile(x+8,y,8)
  end
  line.pipe=make('pipe',x-1,0)
  make('pipe',x-2,0)
  assert(line.pipe.add_fluid_segment_fluid(1,{name='water',amount=240})==240)
  return line
end
local function setup(s)
  check()
  local p=game.connected_players[1]
  if p then assert(p.teleport({3.5,.5}));p.zoom=1 end
  local tech=game.forces.player.technologies
  for _,name in ipairs{'tg-hydraulic-flumes','tg-flume-pump-engineering','tg-flume-lubricant'} do tech[name].researched=true end
  make('electric-energy-interface',-5,5);make('substation',-2,4);make('substation',11,4);make('substation',-2,-7)
  storage.a,storage.other=loop(0),loop(11)
  for i=0,8 do
    tile(i,-9,i==0 and 8 or 12)
    tile(i,-5,i==8 and 0 or 4,i==5 and 'sluice' or nil)
  end
  for y=-8,-6 do
    if y~=-7 then tile(0,y,8) end
    tile(8,y,0)
  end
  local ghost=assert(s.create_entity{name='entity-ghost',inner_name='tg-flume-pump',position={.5,-6.5},direction=8,
    force='player',tags={tg_flume='lubricant'}})
  local _,pump=ghost.revive{raise_revive=true};storage.b=assert(pump)
  local pipe=make('pipe',1,-7)
  assert(pipe.add_fluid_segment_fluid(1,{name='lubricant',amount=91.25})==91.25)
  local red=defines.wire_connector_id.circuit_red
  local ctrl=make('constant-combinator',4,-1)
  assert(ctrl.get_wire_connector(red,true).connect_to(storage.a.gate.get_wire_connector(red,true)))
  storage.signal=ctrl.get_or_create_control_behavior().get_section(1)
  storage.signal.set_slot(1,{value={type='virtual',name='signal-S',quality='normal'},min=-1})
end
local function status(e,name) assert(e.custom_status.label[1]=='tg-flume.'..name,serpent.line(e.custom_status)) end
local function meter(line,period,initial)
  if line.pump.custom_status.label[1]~='tg-flume.flow' then return end
  line.start=line.start or game.tick
  local paid=(1+math.floor((game.tick-line.start)/period))*period/60
  local amount=line.pipe.get_fluid_segment_fluid(1).amount
  assert(math.abs(initial-amount-paid)<.00001,serpent.line{game.tick,line.start,initial,amount,paid})
end
local function warning(e,expected)
  local count=0
  for _,o in pairs(rendering.get_all_objects('transportation-galore')) do
    if o.type=='text' then assert(not serpent.line(o.text):find('tg%-flume%.'),'obsolete flume caption') end
    if o.type=='sprite' and o.sprite=='utility/warning_icon' and o.target.entity==e then count=count+1 end
  end
  assert(count==expected,serpent.line{e.name,e.custom_status,count})
end
script.on_event(defines.events.on_tick,function(event)
  local t,s=event.tick,game.surfaces[1]
  if t<2 or storage.done then return end
  if t==2 then setup(s) end
  local a,other=storage.a,storage.other
  meter(other,24,240-96)
  if t<=150 then meter(a,24,240-96)
  elseif not storage.boat then meter(a,16,storage.remaining-8)
  elseif storage.refilled then meter(a,12,140-96) end
  if t==150 then
    status(a.pump,'flow');status(other.pump,'flow');status(storage.b,'dry-lubricant')
    local reach=s.find_entity('tg-flume-entrance',{6.5,2.5}).custom_status.label
    assert(reach[1]=='tg-flume.reach' and tonumber(reach[3])==3,serpent.line(reach))
    storage.remaining=a.pipe.get_fluid_segment_fluid(1).amount;a.start=nil
    assert(a.cut.destroy{raise_destroy=true});status(a.pump,'open')
    tile(6,-2,4)
    assert(a.pump.destroy{raise_destroy=true})
    a.pump,a.reserve=tile(0,0,0,'advanced-pump',{target=2})
  elseif t==270 then
    status(a.pump,'flow')
    assert(a.start)
    assert(a.src.insert{name=ore,count=30}==30 and a.reserve.insert{name=crate,count=1}==1)
  end
  if t<=270 then return end
  local b,second
  for _,boat in pairs(s.find_entities_filtered{name='tg-flume-float'}) do
    if boat.get_item_count(crate)==1 then b=boat else second=boat end
  end
  if not b then assert(t<340);return end
  assert(b.get_item_count(crate)==1 and a.src.get_item_count(ore)+b.get_item_count(ore)+a.dst.get_item_count(ore)==30)
  status(other.pump,'flow')
  if not storage.boat and b.position.x>2.65 and b.position.x<3.4 then
    storage.boat,storage.x=b,b.position.x
    storage.remaining=a.pipe.get_fluid_segment_fluid(1).amount;a.start=nil
    assert(a.gate.get_signal({type='virtual',name='signal-S'},defines.wire_connector_id.circuit_red)==-1)
    tile(5,-4,8);tile(5,-3,8);status(a.pump,'conflict')
    assert(storage.b.destroy{raise_destroy=true});status(a.pump,'mixed')
    if game.is_multiplayer() then remote.call('tg-flume-test','change',a.pump)
    else log('TG_MIXED x='..storage.x) end
    storage.when=t
  elseif storage.boat then
    assert(storage.boat==b)
    if not storage.refilled then
      assert(b.position.x==storage.x and b.get_item_count(ore)==30)
      local supply=a.pipe.get_fluid_segment_fluid(1)
      assert(supply.name=='water' and supply.amount==storage.remaining)
      if not storage.saved and t>storage.when+60 and a.pump.custom_status.label[1]=='tg-flume.wrong' then
        storage.saved=t
        if game.is_multiplayer() then game.server_save('tg') else game.auto_save('changeover') end
        log('TG_SAVED '..t)
      elseif cold then
        check();assert(t==storage.saved+1);status(a.pump,'wrong')
        warning(a.pump,1)
        assert(a.pipe.remove_fluid_segment_fluid(1,storage.remaining).amount==storage.remaining)
        assert(a.pipe.add_fluid_segment_fluid(1,{name='lubricant',amount=140})==140)
        storage.refilled=t;log('TG_COLD '..t..' x='..storage.x)
      elseif storage.saved then
        -- Client autosaves are queued. Record the last simulated tick, not the request.
        storage.saved=t
      end
    elseif not storage.release and a.gate.custom_status.label[2][2][1]=='tg-flume.gate' then
      assert(b.position.x==4.5 and b.get_item_count(ore)==30)
      warning(a.gate,1);warning(a.pump,0)
      storage.signal.set_slot(1,{value={type='virtual',name='signal-S',quality='normal'},min=1})
      storage.release=t;log('TG_GATE '..t)
    elseif a.dst.get_item_count(ore)==30 then
      if not storage.sent then
        assert(a.reserve.insert{name=steel,count=1}==1 and a.src.insert{name='iron-plate',count=96}==96)
        storage.sent=t;return
      end
      assert(a.reserve.get_item_count(steel)+(second and second.get_item_count(steel) or 0)==1)
      assert(a.src.get_item_count('iron-plate')+(second and second.get_item_count('iron-plate') or 0)+a.dst.get_item_count('iron-plate')==96)
      if b.position.y==2.5 and b.position.x>4 and b.position.x<6 then storage.covered=true end
      if not second or second.position.y~=2.5 or second.position.x<=4 or second.position.x>=6 then return end
      assert(storage.covered and a.dst.get_item_count('iron-plate')==96 and second.get_item_count()==1)
      assert(storage.release and t>storage.release)
      warning(a.gate,0)
      assert(a.start);status(a.pump,'flow')
      assert(other.src.get_item_count(crate)==0 and other.src.get_item_count(ore)==0)
      storage.done=true;log('TG_DELIVERED loaded changeover');script.finish_test(true)
    end
  end
end)
