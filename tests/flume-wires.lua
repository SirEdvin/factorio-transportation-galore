local check=require('profile')
local place=require('flume-scene')
local filters=require('__transportation-galore__.hydraulic-flumes.circuit').filters
local plate,crate='iron-plate','tg-flume-crate'
script.on_init(function()
  check()
  remote.call('freeplay','set_skip_intro',true)
  remote.call('freeplay','set_disable_crashsite',true)
  local s=game.surfaces[1]
  s.always_day=true; s.daytime=0
  s.request_to_generate_chunks({0,0},2); s.force_generate_chunk_requests()
  local tiles={}
  for x=-21,25 do for y=-11,55 do tiles[#tiles+1]={name='stone-path',position={x,y}} end end
  s.set_tiles(tiles,true,true,true)
  for _,e in pairs(s.find_entities_filtered{area={{-21,-11},{26,56}},type={'tree','resource','simple-entity'}}) do e.destroy() end
  log('TG_SCENE_READY '..serpent.line(script.active_mods))
end)
local red,green=defines.wire_connector_id.circuit_red,defines.wire_connector_id.circuit_green
local function signal(key) return {type='virtual',name='signal-'..key,quality='normal'} end
local function set(c,key,v)
  local section=c.get_or_create_control_behavior().get_section(1)
  if v then section.set_slot(1,{value=signal(key),min=v}) else section.clear_slot(1) end
end
local function wire(a,b,id)
  assert(a.get_wire_connector(id,true).connect_to(b.get_wire_connector(id,true)))
end
local function tile(x,y,d,role,settings)
  return place(game.surfaces[1],'player',x,y,d,role,settings)
end
local function delivery()
  return tile(9,0,4,'channel',{service='delivery',side=3,condition={signal=signal('D'),op='>',limit=0}})
end
-- Independent loops: first refuse Take, then refuse Put, finally release the same load.
local function comparisons(s)
  local quality=script.feature_flags.quality and 'uncommon' or 'normal'
  local tests={{'<',-2,-1},{'≤',-1,0},{'=',-1,0},{'≠',0,-1},{'≥',-1,-2},{'>',0,-1}}
  storage.lines={}
  for i=1,16 do
    local x,y=(i-1)%4*12-18,18+math.floor((i-1)/4)*10
    local function at(name,a,b) return (assert(s.create_entity{name=name,position={x+a+.5,y+b+.5},force='player'})) end
    local op,yes,no=table.unpack(tests[(i-1)%6+1])
    local a={src=at('infinity-chest',1,-1),dst=at('infinity-chest',4,-1),yes=yes}
    storage.lines[i]=a
    assert(a.src.insert{name=plate,quality=quality,count=17}==17)
    assert(a.src.insert{name='battery',count=1}==1)
    local function stop(k,role)
      local gate={signal=signal('A'),op=op,limit=-1}
      if i>6 then gate.right=signal('B');gate.limit=nil end
      local c={service=role,side=3,enabled=true,condition=gate,set_filters=true,use_filters=false}
      if i>12 then
        c.enabled=false;c.set_filters=i<=14;c.deny=i==14 or i==16;c.use_filters=i>14
        c.filters={{name=plate}}
      end
      local e=tile(x+k,y,4,'channel',c)
      local r,g=at('constant-combinator',k,-2),at('constant-combinator',k,-3)
      wire(e,r,red);wire(e,g,green)
      local rs,gs=r.get_or_create_control_behavior().get_section(1),g.get_or_create_control_behavior().get_section(1)
      rs.set_slot(2,{value=signal('B'),min=-1})
      if i<=12 then
        for j,name in ipairs{'stone',plate,'iron-ore','copper-plate','copper-ore','coal','battery'} do
          rs.set_slot(j+2,{value={type='item',name=name,quality=name==plate and quality or 'normal'},min=2})
        end
        gs.set_slot(2,{value={type='item',name='battery',quality='normal'},min=-2})
        gs.set_slot(3,{value={type='item',name='copper-cable',quality='normal'},min=-1})
        gs.set_slot(4,{value={type='fluid',name='water',quality='normal'},min=1})
      end
      set(r,'A',no)
      return r,e
    end
    a.take,a.channel=stop(1,'pickup');a.put=stop(4,'delivery')
    for k=0,5 do
      if k~=1 and k~=4 then tile(x+k,y,k==5 and 8 or 4) end
      tile(x+k,y+2,k==0 and 0 or 12)
    end
    tile(x+5,y+1,8)
    local _,reserve=tile(x,y+1,0,'pump',{target=1})
    assert(reserve.insert{name=crate,count=1}==1)
    assert(at('pipe',-1,1).add_fluid_segment_fluid(1,{name='water',amount=130})==130)
    at('substation',1,5);at('electric-energy-interface',-3,5)
  end
end
local function verify(t)
  for i,a in ipairs(storage.lines) do
    local stack={name=plate,quality=script.feature_flags.quality and 'uncommon' or 'normal'}
    local src,dst=a.src.get_item_count(stack),a.dst.get_item_count(stack)
    if i<=12 then
      if t==350 then
        local slots=filters({entity=a.channel,cfg={set_filters=true}})
        assert(#slots==5 and slots[1].name=='coal' and slots[5].name==plate)
        assert(slots[5].quality==(script.feature_flags.quality and 'uncommon' or 'normal'))
        set(a.take,'A',a.yes)
      elseif t==750 then set(a.put,'A',a.yes) end
      assert(src==(t==350 and 17 or 0) and dst==(t>750 and 17 or 0),serpent.line{i,t,src,dst})
      assert(a.src.get_item_count('battery')==1)
    else
      local accept=i==14 or i==15
      assert(src==(accept and 0 or 17) and dst==(accept and 17 or 0),serpent.line{i,t,src,dst})
    end
  end
  log('TG_FILTERS '..t)
end
local function setup(s)
  local function at(name,x,y)
    return assert(s.create_entity{name=name,position={x+.5,y+.5},force='player'})
  end
  storage.power=at('electric-energy-interface',-5,5);at('substation',0,5)
  storage.src=at('steel-chest',1,-1);storage.dst=at('steel-chest',9,-1)
  local inv=storage.src.get_inventory(defines.inventory.chest)
  local age=script.feature_flags.quality
  assert(inv[1].set_stack{name=plate,count=32,quality=age and 'uncommon' or 'normal'})
  assert(inv[2].set_stack{name=age and 'nutrients' or 'copper-plate',count=12})
  if age then inv[2].spoil_tick=850 end
  tile(0,0,4)
  storage.pick=tile(1,0,4,'channel',{service='pickup',side=3,condition={signal=signal('L'),op='<',limit=2}})
  storage.inhibit=at('constant-combinator',1,-3);wire(storage.inhibit,storage.pick,green)
  tile(2,0,4,'entrance');storage.exit=tile(6,0,4,'exit');storage.seat=tile(7,0,4)
  storage.gate=tile(8,0,4,'sluice');storage.drop=delivery();tile(10,0,8);tile(10,1,8)
  for x=0,10 do
    local e=tile(x,2,x==0 and 0 or 12)
    if x==5 then storage.link=e end
  end
  storage.p,storage.reserve=tile(0,1,0,'pump',{target=1,wired=true})
  storage.manual=tile(-8,1,0,'pump',{target=1})
  storage.auto=tile(-8,4,0,'pump',{target=1,wired=true})
  at('pipe',-1,1);at('pipe',-2,1)
  assert(storage.p.add_fluid_segment_fluid(1,{name='water',amount=200})==200)
  storage.r=at('constant-combinator',-3,-1);storage.g=at('constant-combinator',-3,3)
  storage.s=at('constant-combinator',8,-3);storage.d=at('constant-combinator',10,-3)
  set(storage.s,'S',-1)
  wire(storage.p,storage.r,red);wire(storage.p,storage.g,green)
  wire(storage.pick,storage.p,red);wire(storage.s,storage.gate,red);wire(storage.d,storage.drop,green)
  assert(storage.reserve.insert{name=crate,count=3}==3)
end
local function inspect(s,count,isolate)
  local boats=s.find_entities_filtered{name='tg-flume-float',area={{-1,-1},{12,4}}}
  local expected={}
  local function add(id,amount)
    if amount>0 then expected[#expected+1]={id,amount} end
  end
  local n,l=0,0
  for _,b in pairs(boats) do
    if not isolate then
      n=n+1
      local slot=b.get_inventory(defines.inventory.chest)[2]
      if slot.valid_for_read then
        l=l+1
        add({type='item',name=slot.name,quality=slot.quality.name},slot.count)
      end
    end
  end
  assert(n==count,serpent.line{game.tick,n,count})
  add(signal('C'),n);add(signal('E'),n-l);add(signal('L'),l)
  for _,id in ipairs{red,green} do
    local pole=id==red and storage.r or storage.g
    local t=pole.get_signal(signal('T'),id)
    assert(t==(id==red and storage.red or storage.green) or (not storage.red and t==0),serpent.line{game.tick,t,id})
    local actual=pole.get_signals(id) or {}
    assert(#actual==#expected+(t~=0 and 1 or 0),serpent.line{game.tick,id,expected,actual})
    for _,pair in ipairs(expected) do
      assert(pole.get_signal(pair[1],id)==pair[2],serpent.line{game.tick,id,expected,actual})
    end
  end
  return l
end
local function request(r,g)
  storage.red,storage.green=r or 0,g or 0
  set(storage.r,'T',r);set(storage.g,'T',g)
end
script.on_event(defines.events.on_tick,function(event)
  local s,t=game.surfaces[1],event.tick
  if t==2 then check();setup(s);comparisons(s)
  elseif t==350 or t==750 or t==1250 then verify(t)
  elseif t==160 then inspect(s,0);request(-3,1)
  elseif t==240 then inspect(s,0);request(3,-1)
  elseif t==390 then
    assert(inspect(s,2)==2)
    local covered=s.find_entities_filtered{name='tg-flume-float',area={{3,0},{6,1}}}
    assert(#covered>0 and storage.reserve.get_item_count()==1)
  elseif t==700 then
    assert(inspect(s,2)==2 and storage.src.get_item_count()==0)
    assert(s.find_entity('tg-flume-float',{8.5,.5}) and s.find_entity('tg-flume-float',{7.5,.5}))
    storage.power.destroy()
  elseif t==810 then
    assert(storage.p.custom_status.label[1]=='tg-flume.power');inspect(s,2)
  elseif t==865 then
    assert(inspect(s,2)==2)
    if script.feature_flags.quality then assert(storage.g.get_signal({type='item',name='spoilage'},green)==12) end
    storage.exit.destroy{raise_destroy=true};storage.drop.destroy{raise_destroy=true}
  elseif t==885 then
    inspect(s,0,true);assert(#s.find_entities_filtered{name='tg-flume-float',area={{-1,-1},{12,4}}}==2)
    storage.exit=tile(6,0,4,'exit');storage.drop=delivery();wire(storage.d,storage.drop,green)
  elseif t==905 then
    inspect(s,2);storage.link.destroy{raise_destroy=true};storage.other=tile(5,2,12,'pump',{target=5})
  elseif t==925 then
    inspect(s,0,true);assert(storage.p.custom_status.label[1]=='tg-flume.conflict')
    assert(storage.other.get_signal(signal('C'),red,green)==0)
    storage.other.destroy{raise_destroy=true};tile(5,2,12)
  elseif t==945 then
    inspect(s,2);storage.seat.destroy{raise_destroy=true}
  elseif t==965 then
    assert(inspect(s,1)==1)
    local box=assert(s.find_entity('tg-flume-salvage',{7.5,.5}))
    assert(box.get_item_count()==13);tile(7,0,4)
    request(0,0);set(storage.s,'S',1)
    storage.power=assert(s.create_entity{name='electric-energy-interface',position={-4.5,5.5},force='player'})
  elseif t==1300 then
    assert(inspect(s,1)==1 and storage.dst.get_item_count()==0)
    set(storage.d,'D',1);set(storage.s,'S',nil)
  elseif t==1700 then
    assert(inspect(s,1)==0 and storage.dst.get_item_count()==32)
  elseif t==2000 then
    inspect(s,0);assert(storage.reserve.get_item_count()==2)
    set(storage.inhibit,'L',2);assert(storage.src.insert{name=plate,count=7}==7)
    request(nil,nil);storage.p.copy_settings(storage.manual,game.get_player(1))
  elseif t==2150 then
    assert(inspect(s,1)==0 and storage.src.get_item_count()==7)
    storage.p.copy_settings(storage.auto,game.get_player(1))
  elseif t==2800 then
    inspect(s,0);assert(storage.reserve.get_item_count()==2)
    log('TG_DELIVERED wires, coverage, gate, outage, spoilage, split, conflict, salvage and target restore')
    script.finish_test(true)
  end
end)
