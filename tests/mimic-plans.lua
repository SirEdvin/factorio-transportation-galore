-- Scripted capture uses the real shared blueprint writer. Construction is native.
local scene=require('courier-scene')
local function api(k,...) return remote.call('tg-mimic-test',k,...) end
local bay,chest='tg-mimic-bay','tg-cargo-mimic'
local red=defines.wire_connector_id.circuit_red
local signal={type='virtual',name='signal-T',quality='normal'}
local cold
script.on_load(function() cold=storage.saved end)
scene.prepare(128,48,function(f)
  f.technologies['tg-cargo-mimics'].researched=true;f.technologies['circuit-network'].researched=true
end)
local function put(name,x,y)
  return (assert(game.surfaces[1].create_entity{name=name,position={x,y},force='player',raise_built=true},name))
end
local function give(e,name,n) assert(e.insert{name=name,count=n}==n) end
local function setup()
  game.speed=8
  local a,b=put(bay,5.5,6.5),put(bay,10.5,6.5)
  local e=put(chest,5.5,6.5);local id=api('visitor',e)
  storage.id=id;storage.e=e;give(e,'iron-plate',19)
  e.get_inventory(defines.inventory.chest).set_bar(11)
  api('name',a,'Supply',{contents=true,id=signal,gate={left=signal,op='<',right=50}})
  api('name',b,'Return');assert(a.get_wire_connector(red,true).connect_to(b.get_wire_connector(red,true)))
  api('program',id,{{name='Return',conditions={{station='Elsewhere'}}}});api('mode',id,true)
  local w=put(chest,10.5,6.5);give(w,'copper-plate',11);storage.run=api('visitor',w)
  api('name',put(bay,100.5,6.5),'Far');api('send',storage.run,'Far')
  storage.built={[chest]=0,[bay]=0};storage.rows={}
  for i,x in ipairs{25,95} do
    put('electric-energy-interface',x,37);put('substation',x+3,37)
    local port=put('roboport',x,33)
    assert(port.get_inventory(defines.inventory.roboport_robot).insert{name='construction-robot',count=6}==6)
    local supply=put('passive-provider-chest',x+3.5,33.5)
    storage.rows[i]={port=port,supply=supply,x=x}
    give(supply,i==1 and bay or chest,i==1 and 4 or 2)
  end
end
local function stamp(s)
  local inv=game.create_inventory(1);local bp=inv[1];assert(bp.set_stack{name='blueprint'})
  local w=api('state',storage.run).entity
  assert(w.name=='tg-mimic-walker' and w.position.x<15 and api('state',storage.id).auto)
  local map=bp.create_blueprint{surface=s,force='player',area={{4,5},{15,8}},include_entities=true}
  api('export',bp,map)
  local hosts,visitors=0,0
  for i,e in pairs(map) do
    local tag=bp.get_blueprint_entity_tag(i,'tg_mimic')
    assert(tag and not tag.id and not tag.claim and not tag.auto and not tag.inv,e.name)
    if e.name==bay then
      hosts=hosts+1;assert((tag.visitor~=nil)==(tag.name=='Supply'))
    else assert(e.name==chest and tag.rows[1].name=='Return');visitors=visitors+1 end
  end
  assert(hosts==2 and visitors==1)
  for _,r in ipairs(storage.rows) do
    for _,y in ipairs{18,25} do
      bp.build_blueprint{surface=s,force='player',position={r.x,y},raise_built=true,skip_fog_of_war=false}
    end
  end
  inv.destroy()
  assert(s.count_entities_filtered{ghost_name=bay}==8 and s.count_entities_filtered{ghost_name=chest}==0)
  for _,g in pairs(s.find_entities_filtered{ghost_name=bay,area={{80,22},{110,28}}}) do assert(g.destroy()) end
end
script.on_event(defines.events.on_robot_built_entity,function(ev)
  local e=ev.entity
  if e.name==chest then assert(e.surface.find_entity(bay,e.position) and e.get_item_count()==0) end
  storage.built[e.name]=storage.built[e.name]+1
end)
local function partial(s)
  local a,b=table.unpack(storage.rows)
  assert(storage.built[bay]==4 and storage.built[chest]==0 and a.supply.get_item_count()==0 and b.supply.get_item_count()==2)
  assert(s.count_entities_filtered{ghost_name=bay}==2 and s.count_entities_filtered{ghost_name=chest}==1)
end
local function verify(s)
  local seen={[storage.id]=true,[storage.run]=true}
  for _,r in ipairs(storage.rows) do
    local area={{r.x-9,15},{r.x+9,21}}
    local list=s.find_entities_filtered{name=chest,area=area};assert(#list==1)
    local e=list[1];local id=api('visitor',e);local v=api('state',id)
    assert(not seen[id] and not v.auto and not v.booked and not v.target and v.rows[1].name=='Return')
    seen[id]=true;assert(e.get_item_count()==0 and v.bay.valid)
    local name,cfg=api('settings',v.bay)
    assert(name=='Supply' and cfg.contents and cfg.id.name==signal.name and cfg.gate.right==50)
    local other
    for _,h in pairs(s.find_entities_filtered{name=bay,area=area}) do if h~=v.bay then other=h end end
    assert(other and api('settings',other)=='Return' and other.minable_flag and other.get_signal(signal,red)==id)
    local inv=e.get_inventory(defines.inventory.chest);inv.set_bar(24)
    api('program',id,{});give(e,'stone',7);e.copy_settings(storage.e,game.get_player(1))
    assert(inv.get_bar()==24,'paste replaced the local bar')
    local copy=api('state',id);assert(not copy.auto and copy.rows[1].name=='Return' and e.get_item_count('stone')==7)
    api('program',id,{{name='Other',conditions={{station='Elsewhere'}}}})
    assert(api('state',storage.id).rows[1].name=='Return')
    local ghost=s.create_entity{name='entity-ghost',inner_name=chest,force='player',position=e.position,raise_built=true}
    assert(not (ghost and ghost.valid) and e.valid and api('visitor',e)==id)
  end
  local old=api('state',storage.id)
  assert(old.auto and old.entity.get_item_count()==19 and api('state',storage.run).entity.get_item_count()==11)
  assert(storage.rows[1].supply.get_item_count()==0 and storage.rows[2].supply.get_item_count(chest)==1)
  assert(s.count_entities_filtered{type={'item-entity','entity-ghost'}}==0)
  assert(s.count_entities_filtered{name=bay}==9 and s.count_entities_filtered{name=chest}==4)
end
script.on_event(defines.events.on_tick,function(event)
  local t,s=event.tick,game.surfaces[1]
  if t==2 then setup() elseif t==10 then stamp(s)
  elseif not cold and not storage.saved and t>1000 and storage.built[bay]==4 then
    local ghosts=s.find_entities_filtered{ghost_name=chest,area={{10,22},{40,28}}}
    assert(#ghosts==1 and ghosts[1].destroy());partial(s)
    storage.saved=t;game.server_save('tg');log('TG_SAVED '..t)
  elseif cold and t==cold+1 then
    partial(s);give(storage.rows[1].supply,chest,1);give(storage.rows[2].supply,bay,2)
  elseif cold and storage.built[bay]==6 and storage.built[chest]==2 then
    storage.ready=storage.ready or t
    if t==storage.ready+180 then verify(s);log('TG_DELIVERED 6 bays 2 visitors '..t);script.finish_test(true) end
  end
  if not cold then assert(t<4000,serpent.line(storage.built)) end
end)
