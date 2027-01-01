local scene=require('courier-scene')
local function api(k,...) return remote.call('tg-mimic-test',k,...) end
local function state(v) return api('state',v) end
local iron={type='item',name='iron-plate',quality='normal'}
local gate={type='virtual',name='signal-G',quality='normal'}
local id={type='virtual',name='signal-T',quality='normal'}
local function put(name,x,y)
  return (assert(game.surfaces[1].create_entity{name=name,position={x,y},force='player',raise_built=true},name))
end
local red,green=defines.wire_connector_id.circuit_red,defines.wire_connector_id.circuit_green
local function link(a,b,color,off)
  local c,d=a.get_wire_connector(color,true),b.get_wire_connector(color,true)
  if off then assert(c.disconnect_from(d)) else assert(c.connect_to(d)) end
end
local function emit(e,signal,n)
  local c=e.get_or_create_control_behavior().get_section(1)
  if n==0 then c.clear_slot(1) else c.set_slot(1,{value=signal,min=n}) end
end
local function value(b,signal,n,wired)
  local k,w=api('value',b,signal);assert(k==n and w==wired,serpent.line{game.tick,k,n,w,wired})
end
scene.prepare(60,40,function(f) f.technologies['circuit-network'].researched=true;f.technologies['tg-cargo-mimics'].researched=true end)
local function setup(s)
  s.a=put('tg-mimic-bay',5.5,5.5);s.b=put('tg-mimic-bay',35.5,5.5)
  s.e=put('tg-cargo-mimic',5.5,5.5);s.v=api('visitor',s.e)
  s.r=put('constant-combinator',5.5,1.5);s.g=put('constant-combinator',8.5,1.5);s.control=put('constant-combinator',35.5,1.5)
  assert(s.e.insert{name=iron.name,count=200}==200)
  if script.feature_flags.quality then
    assert(s.e.insert{name=iron.name,count=17,quality='uncommon'}==17)
    value(s.a,{name=iron.name,type='item',quality='uncommon'},17,false)
  end
  api('name',s.a,'A');api('name',s.b,'B',{contents=true,id=id,gate={left=gate,op='>',right=0}})
  link(s.b,s.control,red)
  s.ghost=assert(s.a.surface.create_entity{name='entity-ghost',inner_name='constant-combinator',force='player',position={3.5,3.5}})
  link(s.a,s.ghost,red);value(s.a,iron,200,false)
end
script.on_event(defines.events.on_tick,function(event)
  local t,s=event.tick,storage
  if t<2 then return end
  if t==2 then setup(s)
  elseif t==5 then value(s.a,iron,200,false);link(s.a,s.r,red);link(s.a,s.g,green)
  elseif t==9 then value(s.a,iron,0,true);emit(s.r,iron,120);emit(s.g,iron,30)
  elseif t==14 then value(s.a,iron,150,true);emit(s.r,iron,0);emit(s.g,iron,0)
  elseif t==19 then value(s.a,iron,0,true);link(s.a,s.r,red,true);link(s.a,s.g,green,true)
  elseif t==20 then value(s.a,iron,200,false);link(s.a,s.r,red);emit(s.r,iron,30)
  elseif t==24 then value(s.a,iron,30,true);api('name',s.a,'A',{contents=true,id=id})
  elseif t==29 then
    value(s.a,iron,230,true);value(s.a,id,s.v,true);assert(s.r.get_signal(iron,red)==230)
    api('name',s.a,'A',{id=gate})
  elseif t==34 then value(s.a,iron,30,true);value(s.a,id,0,true);value(s.a,gate,s.v,true);link(s.a,s.r,red,true)
  elseif t==35 then value(s.a,iron,200,false);link(s.a,s.r,red)
  elseif t==40 then
    value(s.a,gate,s.v,true);api('name',s.a,'A',{contents=true,id=id})
    api('program',s.v,{{name='B',conditions={{station='A'},{left=iron,op='=',right=230}}},
      {name='A',conditions={{station='B'},{left=iron,op='=',right=0}}}});api('mode',s.v,true)
  elseif t==45 then assert(state(s.v).status=='busy');emit(s.control,gate,1)
  elseif t==46 then emit(s.control,gate,0)
  elseif t==50 then
    local v=state(s.v);assert(v.booked==s.b and v.target=='B',v.status);value(s.a,iron,30,true);value(s.a,id,0,true)
    assert(s.control.get_signal(gate,red)==0)
  elseif t==320 then
    local v=state(s.v);assert(v.bay==s.b and api('visitor',v.entity)==s.v and not v.winner)
    value(s.b,iron,200,true);value(s.b,id,s.v,true)
    local e=put('tg-cargo-mimic',5.5,5.5);s.other=api('visitor',e);assert(s.other~=s.v)
    api('send',s.other,'B');api('mode',s.v,false);api('name',s.a,'C')
    s.a2=put('tg-mimic-bay',5.5,15.5);api('name',s.a2,'A');api('send',s.v,'A')
  elseif t==330 then
    value(s.b,iron,0,true);value(s.b,id,0,true);assert(state(s.other).status=='busy');link(s.b,s.control,red,true)
  elseif t==333 then assert(state(s.other).booked==s.b);link(s.b,s.control,red)
  elseif t==650 then
    assert(state(s.other).bay==s.b and state(s.v).bay==s.a2);value(s.b,id,s.other,true)
    log('TG_DELIVERED');script.finish_test(true)
  end
end)
