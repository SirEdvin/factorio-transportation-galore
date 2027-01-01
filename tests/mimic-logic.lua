-- Production routing with two native inserters feeding a real assembler.
local scene=require('courier-scene')
local function api(k,...) return remote.call('tg-mimic-test',k,...) end
local function state(id) return api('state',id) end
local function put(name,x,y,d,f,s)
  return (assert((s or game.surfaces[1]).create_entity{name=name,force=f or 'player',position={x,y},direction=d,raise_built=true},name))
end
local function stop(name,x,y,visitor,f,s)
  local b=put('tg-mimic-bay',x+.5,y+.5,0,f,s);api('name',b,name)
  if visitor then return b,api('visitor',put('tg-cargo-mimic',x+.5,y+.5,0,f,s)) end
  return b
end
local iron={name='iron-plate',type='item'};local copper={name='copper-plate',type='item'}
local function count(name,left,op,right) return {name=name,conditions={{left=left,op=op,right=right}}} end
local function at(name,station) return {name=name,conditions={{station=station}}} end
local function stock(e,name,n) if n>0 then assert(e.insert{name=name,count=n}==n) end end
local function supply(v,i,c)
  local e=state(v).entity;e.get_inventory(defines.inventory.chest).clear();stock(e,iron.name,i);stock(e,copper.name,c)
end
scene.prepare(120,72,function(f)
  f.technologies['tg-cargo-mimics'].researched=true;f.technologies['automation'].researched=true
end)
local function setup()
  local h,v=stop('Mill',4,4,true);storage.v=v
  local rows={count('A',iron,'<',200),count('B',iron,'>',copper),count('C',iron,'>',400)}
  api('program',v,rows);assert(state(v).bay==h and not state(v).auto)
  api('mode',v,true)
  local s=storage
  s.plates,s.id=stop('Plates',10,16,true);s.gears=stop('Gears',36,16)
  s.src=put('steel-chest',8.5,16.5);stock(s.src,iron.name,40)
  s.load=put('inserter',9.5,16.5,12);s.unload=put('inserter',37.5,16.5,12)
  s.gear=put('assembling-machine-1',39.5,16.5);s.gear.set_recipe('iron-gear-wheel')
  s.drain=put('inserter',41.5,16.5,12);s.sink=put('steel-chest',42.5,16.5)
  s.cycles=0;s.home=true
  api('program',s.id,{count('Gears',iron,'≥',20),count('Plates',iron,'=',0)})
  api('mode',s.id,true)
  local a,x=stop('A1',48,10,true);local b,y=stop('B1',48,14,true)
  s.x,s.y=x,y
  local foreign=game.create_force('foreign');stop('Tie',49,10,false,foreign)
  local alt=game.create_surface('other');alt.request_to_generate_chunks({48,10},1);alt.force_generate_chunk_requests()
  stop('Tie',48,10,false,nil,alt)
  local first=stop('Tie',58,10);local second=stop('Tie',48,20)
  api('send',x,'Tie');api('send',y,'Tie')
  assert(state(x).booked==first and state(y).booked==second)
  api('program',x,{at('A1','Tie')});api('mode',x,true);api('mode',x,false)
  assert(state(x).target=='Tie' and state(x).booked==first)
  local left,l=stop('Left',5,42,true);local right,r=stop('Right',17,42,true)
  s.l,s.r,s.left=l,r,left
  api('program',l,{at('Right','Left'),at('Tie','Left')});api('mode',l,true)
  api('send',r,'Left');assert(state(l).status=='busy' and state(r).status=='busy')
  s.third=stop('Right',30,42)
  local home,w=stop('Wait',6,58,true);s.w=w
  stop('Full',10,58,true);s.spare=stop('Spare',26,58)
  supply(w,1,0);api('program',w,{count('Full',iron,'>',0),count('Spare',copper,'>',0)})
  api('mode',w,true);assert(state(w).bay==home and state(w).status=='busy')
end
local cases={{199,0,1},{200,0,2},{450,100,2},{450,450,3},{400,450,false}}
script.on_event(defines.events.on_tick,function(event)
  local t,s=event.tick,storage
  if t<2 then return end
  if t==2 then setup() end
  if t>=3 and t<=7 then
    local c=cases[t-2];local v=state(s.v)
    assert((v.winner or false)==c[3],serpent.line{t,v.winner})
    if c[3] then assert(v.status=='missing') else assert(v.status=='rest') end
  end
  if t<=6 then
    local c=cases[t-1];supply(s.v,c[1],c[2])
    if t==3 then assert(state(s.w).status=='busy');supply(s.w,0,1) end
    if t==4 then assert(state(s.w).booked==s.spare and state(s.l).booked==s.third and state(s.r).booked==s.left) end
  elseif t==7 then
    local v=state(s.v);s.mill=v.bay;api('name',s.mill,'A');supply(s.v,199,0);stop('A',14,4)
  elseif t==8 then
    assert(state(s.v).bay==s.mill and state(s.v).winner==1)
    api('name',s.mill,'Mill');supply(s.v,0,1)
    api('program',s.v,{{name='Unknown',conditions={{left=iron,op='>',right=0},{join='or',left=copper,op='>',right=0},{station='Mill',negate=true}}}})
    assert(not state(s.v).winner);supply(s.v,1,0)
  elseif t==9 then assert(state(s.v).winner==1);api('name',s.mill,'Depot');supply(s.v,0,1)
  elseif t==10 then assert(state(s.v).winner==1);stop('Unknown',32,4)
  elseif t==11 then assert(state(s.v).target=='Unknown')
  elseif t==320 then assert(state(s.x).bay and not state(s.x).auto and state(s.x).rows[1].name=='A1') end
  s.load.energy,s.unload.energy,s.gear.energy,s.drain.energy=15000,15000,50000,15000
  local v=state(s.id)
  if v.bay==s.gears and s.home then assert(v.entity.get_item_count(iron.name)==20);s.home=false
  elseif v.bay==s.plates and not s.home then
    assert(v.entity.get_item_count()==0);s.cycles=s.cycles+1;s.home=true;log('TG_ROUND '..s.cycles..' '..t)
  end
  if s.cycles==2 and s.sink.get_item_count('iron-gear-wheel')==20 then
    assert(s.src.get_item_count()==0 and not s.load.held_stack.valid_for_read and not s.unload.held_stack.valid_for_read)
    assert(s.gear.products_finished==20 and s.gear.get_output_inventory().is_empty())
    assert(state(s.l).bay==s.third and state(s.r).bay==s.left and state(s.w).bay==s.spare and state(s.v).bay)
    log('TG_DELIVERED');script.finish_test(true)
  end
  assert(t<14000,serpent.line{s.cycles,s.src.get_item_count(),s.gear.products_finished,v.status,v.entity.position})
end)
