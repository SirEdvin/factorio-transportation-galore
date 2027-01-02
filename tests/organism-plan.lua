-- Scripted capture bypasses the player event; use its actual writers, then
-- round-trip the item string before building with a real construction fleet.
local s=require('organism-scene')
local ids=defines.wire_connector_id
local function signal(l) return {type='virtual',name='signal-'..l,quality='normal'} end
local bus,pole='constant-combinator','small-electric-pole'
local function wire(e,id) return e.get_wire_connector(id,true) end
local function check(x)
  assert(x.run.enabled and x.run.right==7 and x.expand.right==-11 and x.report)
  local last=x.signals[5] or x.signals['5']
  assert(not x.input_green and not x.output_red and not x.signals[2] and not x.signals['2'] and last and last.name=='signal-Z',serpent.line(x))
  log('TG_PLAN '..serpent.line(x.signals))
  for k in pairs(x) do
    assert(({run=true,expand=true,input_green=true,input_red=true,output_red=true,output_green=true,signals=true,report=true})[k],k)
  end
end
local function setup(b,p)
  local f=p.force;f.chart(p.surface,{{-96,-44},{48,44}})
  p.set_controller{type=defines.controllers.god,surface=p.surface,position={0,0}}
  f.technologies['circuit-network'].researched=true;f.technologies[s.core].researched=true
  f.technologies['tg-organism-growth-1'].researched=true
  s.put('electric-energy-interface',-6,19);s.put('substation',-5,15)
  local port=s.put('roboport',0,17)
  assert(port.get_inventory(defines.inventory.roboport_robot).insert{name='construction-robot',count=6}==6)
  b.stock=s.put('passive-provider-chest',0,20)
  b.old=s.put(s.core,-65,-25);b.box=s.put(s.chest,-65,-20);s.stock(b.box,'copper-plate',31)
  b.tank=s.put('storage-tank',-65,-10);assert(b.tank.add_fluid(1,{name='water',amount=800})==800)
  b.input=s.put(bus,-69,-25);b.output=s.put(pole,-61,-25)
  b.input.get_or_create_control_behavior().get_section(1).filters={{value=signal('A'),min=8}}
  assert(wire(b.old,ids.combinator_input_red).connect_to(wire(b.input,ids.circuit_red)))
  assert(wire(b.old,ids.combinator_output_green).connect_to(wire(b.output,ids.circuit_green)))
  s.set(b.old,'input_green',false);s.set(b.old,'output_red',false);s.set(b.old,'report',true)
  s.set(b.old,'run',{enabled=true,left=signal('A'),right=7,op=6})
  s.set(b.old,'expand',{enabled=true,left=signal('B'),right=-11,op=6})
  s.set(b.old,'signals',{[1]=signal('G'),[5]=signal('Z')});s.balance(b.old,84.25,74)
  b.copies={{},{}};b.index=1
end
local function capture(p,area)
  assert(p.clear_cursor());local bp=p.cursor_stack;assert(bp.set_stack{name='blueprint'})
  local map=bp.create_blueprint{surface=p.surface,force=p.force,area=area,include_entities=true}
  remote.call('tg-plan-test','export',bp,map)
  local found=0
  for i,e in pairs(map) do
    if e.name==s.core then found=found+1;check(bp.get_blueprint_entity_tag(i,'tg_organism')) end
    assert(e.name~='tg-organism-meter')
  end
  assert(found==1);return bp
end
local function stamp(b,p)
  local bp=p.cursor_stack;assert(bp.import_stack(b.plan)==0)
  assert(#bp.get_blueprint_entities()==3)
  local first=b.index==1
  p.build_from_cursor{position={first and -17 or 17,0},direction=first and defines.direction.east or defines.direction.north,
    flip_horizontal=not first}
  assert(p.clear_cursor())
  local ghosts=p.surface.find_entities_filtered{ghost_name=s.core};assert(#ghosts==1)
  local g=ghosts[1];b.copies[b.index].pos=g.position
  local tags=g.tags.tg_organism;assert(tags.run.right==7 and tags.expand.right==-11)
  if first then s.stock(b.stock,s.core,1) else s.stock(b.stock,bus,1);s.stock(b.stock,pole,1) end
  b.stage='first'
end
script.on_event(defines.events.on_robot_built_entity,function(ev)
  local b,e=storage,ev.entity;local copy=b.copies[b.index]
  assert(not copy[e.name] and (e.name==bus or e.name==pole or e.name==s.core));copy[e.name]=e
  if e.name==s.core then
    local c=s.read(e);assert(c.growth==100 and c.transfer==5000 and not c.consumer and not c.target and not next(c.members))
    local a,g=remote.call('tg-organism-test','choices',e.unit_number);assert(a==7 and g==-11)
    assert((b.index==1)==(not copy[bus] and not copy[pole]))
  end
  log('TG_BUILT '..b.index..' '..e.name)
end)
local function verify(b,p,r)
  local e=r[s.core];local pos=e.position
  assert(pos.x==r.pos.x and pos.y==r.pos.y)
  if b.index==1 then assert(r[bus].position.y<pos.y and r[pole].position.y>pos.y)
  else assert(r[bus].position.x>pos.x and r[pole].position.x<pos.x) end
  assert(wire(e,ids.combinator_input_red).is_connected_to(wire(r[bus],ids.circuit_red)))
  assert(wire(e,ids.combinator_output_green).is_connected_to(wire(r[pole],ids.circuit_green)))
  assert(e.get_signal(signal('A'),ids.combinator_input_red)==8)
  assert(r[pole].get_signal(signal('G'),ids.circuit_green)==100 and b.stock.get_item_count()==0)
  capture(p,{{pos.x-6,pos.y-6},{pos.x+6,pos.y+6}});assert(p.clear_cursor())
  r.box=s.put(s.chest,math.floor(pos.x)+3,math.floor(pos.y)+3);s.stock(r.box,'copper-plate',13)
  r[bus].get_or_create_control_behavior().get_section(1).filters={}
end
script.on_event(defines.events.on_tick,function(event)
  local b,t,p=storage,event.tick,game.get_player(1)
  if t==2 then setup(b,p)
  elseif t==175 then
    b.marked=s.read(b.old);assert(b.marked.steps>0 and b.old.order_deconstruction(p.force))
  elseif t==190 then
    local c=s.read(b.old)
    assert(c.elapsed==b.marked.elapsed and c.steps==b.marked.steps and c.members[b.box.unit_number])
    b.old.cancel_deconstruction(p.force);assert(not b.old.to_be_deconstructed())
  elseif t==209 then
    local c=s.read(b.old);assert(c.steps>b.marked.steps and c.members[b.box.unit_number] and c.transfer==84.25)
    assert(b.output.get_signal(signal('G'),ids.circuit_green)>0)
    b.plan=capture(p,{{-71,-27},{-59,-22}}).export_stack();assert(p.clear_cursor());stamp(b,p)
  end
  if not b.stage then return end
  local r=b.copies[b.index];local e=r[s.core]
  assert(t<5000,b.stage)
  if b.stage=='first' then
    if b.index==1 and e then s.stock(b.stock,bus,1);s.stock(b.stock,pole,1);b.stage='second'
    elseif b.index==2 and r[bus] and r[pole] then s.stock(b.stock,s.core,1);b.stage='second' end
  elseif b.stage=='second' and e and r[bus] and r[pole] then b.at=t;b.stage='wired'
  elseif b.stage=='wired' and t==b.at+15 then verify(b,p,r);b.stage='held'
  elseif b.stage=='held' and t==b.at+30 then
    b.limit=s.read(e);assert(e.custom_status.label[1]=='tg-organism.disabled')
  elseif b.stage=='held' and t==b.at+75 then
    assert(s.read(e).elapsed==b.limit.elapsed and s.read(e).steps==b.limit.steps)
    r[bus].get_or_create_control_behavior().get_section(1).filters={{value=signal('A'),min=8}}
    b.stage='awake'
  elseif b.stage=='awake' and t==b.at+230 then
    assert(s.read(e).members[r.box.unit_number]);assert(r.box.get_item_count()==13)
    if b.index==1 then b.index=2;stamp(b,p);return end
    local first=b.copies[1];local old=first[s.core];local id=old.unit_number
    local c=s.read(e);s.set(b.old,'run',{enabled=true,left=signal('A'),right=9,op=6})
    e.copy_settings(b.old,p);assert(s.read(e).transfer==c.transfer and s.read(e).growth==c.growth)
    assert(remote.call('tg-organism-test','choices',e.unit_number)==9)
    assert(old.die());b.dead=id;b.stage='dead'
  elseif b.stage=='dead' and t==b.at+236 then
    assert(e.custom_status.label[1]=='tg-organism.disabled' and s.read(e).members[r.box.unit_number])
    assert(not remote.call('tg-organism-test','read',b.dead))
    assert(not remote.call('tg-organism-test','owner',b.copies[1].box.unit_number) and b.copies[1].box.get_item_count()==13)
    assert(p.teleport({-65.5,-21.5}));p.clear_items_inside();b.original=b.old.unit_number
    assert(p.mine_entity(b.old,true) and not b.old.valid)
    assert(p.get_item_count('iron-gear-wheel')==5 and p.get_item_count(s.core)==0)
  elseif b.stage=='dead' and t==b.at+245 then
    assert(not remote.call('tg-organism-test','read',b.original))
    for _,a in ipairs{b.box,b.tank} do assert(not remote.call('tg-organism-test','owner',a.unit_number)) end
    assert(b.box.get_item_count('copper-plate')==31 and b.tank.get_fluid_count('water')==800)
    assert(p.surface.count_entities_filtered{name='tg-organism-meter'}==1)
    log('TG_DELIVERED rotated core first, reflected wires first, two paid builds, destruction and player salvage')
    script.finish_test(true)
  end
end)
