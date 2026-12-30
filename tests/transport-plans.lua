-- Scripted capture skips on_player_setup_blueprint. Ask the test-only bridge to
-- run each real writer, then compare the robots' settings with a fresh capture.
local scene=require('courier-scene')
scene.prepare(64,48)
local red=defines.wire_connector_id.circuit_red
local signal={type='virtual',name='signal-A',quality='normal'}
local arm,pump='tg-brigade-crane','tg-flume-pump'
local specs={
  {arm,'tg_brigade',{version=1,take={{f=-5.5,r=.5}},put={{f=5.5,r=.5}},enabled=true,
    condition={signal=signal,op='>',limit=5}}},
  {pump,'tg_flume',{target=3,wired=true,read_fleet=true}},
  {'tg-beetle-loader','tg_courier',{limit=17,full=false}},
  {'tg-biter-nest','tg_colony',{cfg={breed={enabled=true,limit=18}}}},
  {'tg-quantum-exchange-chamber','tg_quantum',{frequency=427,gate='G',mass=42,contents=true}},
  {'tg-mag-station','tg_mag',{address=4,target=5}},
  {'tg-postal-station','tg_postal',{mode='send',address='Wall',green=true}}
}
local function wire(e) return e.get_wire_connector(red,true) end
-- A second set makes a missed paste distinguishable from a successful stamp.
local alternate={
  [arm]={version=1,take={{f=-3.5,r=.5}},put={{f=3.5,r=.5}}},
  [pump]={target=6},['tg-beetle-loader']={limit=23,full=false},
  ['tg-biter-nest']={cfg={breed={enabled=true,limit=36}}},['tg-quantum-exchange-chamber']={frequency=341},
  ['tg-mag-station']={address=7,target=8}
}
local function owner(e)
  if e.name==arm then return assert(e.surface.find_entity('tg-brigade-bucket',e.position)) end
  if e.name==pump then return assert(e.surface.find_entity('tg-flume-reserve',e.position)) end
  return e
end
local function match(expected,actual,where)
  if type(expected)~='table' then assert(expected==actual,where..' '..serpent.line{expected,actual});return end
  assert(type(actual)=='table',where)
  for k,v in pairs(expected) do match(v,actual[k],where..'.'..k) end
end
local function setup(s,p)
  p.set_controller{type=defines.controllers.god,surface=s,position={24,20}}
  local f=p.force;f.chart(s,{{-10,-12},{62,46}})
  f.technologies['circuit-network'].researched=true
  f.technologies['tg-cargo-biters'].researched=true
  local function at(name,x,y)
    return (assert(s.create_entity{name=name,position={x,y},force=f,raise_built=true},name))
  end
  at('electric-energy-interface',22,37);at('substation',26,37)
  local port=at('roboport',26,33)
  assert(port.get_inventory(defines.inventory.roboport_robot).insert{name='construction-robot',count=24}==24)
  local supply=at('passive-provider-chest',22.5,33.5)
  assert(s.create_entity{name='straight-rail',position={43,-3},direction=4,force=f,raise_built=true})
  storage.sources={};storage.other={};storage.built=0;storage.pastes={}
  for i,spec in ipairs(specs) do
    local name,key,tag=table.unpack(spec)
    local x=6*i+(name=='tg-postal-station' and 1 or 0)
    local g=assert(s.create_entity{name='entity-ghost',inner_name=name,force=f,position={x,0},tags={[key]=tag}})
    local _,e=g.revive{raise_revive=true};assert(e,name);storage.sources[name]=e
    if alternate[name] then
      local other=assert(s.create_entity{name='entity-ghost',inner_name=name,force=f,position={x,-9},tags={[key]=alternate[name]}})
      local _,source=other.revive{raise_revive=true};storage.other[name]=assert(source,name)
    end
    local c=at('constant-combinator',x+.5,4.5)
    c.get_or_create_control_behavior().get_section(1).set_slot(1,{value=signal,min=137})
    assert(wire(c).connect_to(wire(e)))
    if name~=arm then
      local item=name==pump and 'tg-flume-crate' or 'iron-plate'
      assert(owner(e).insert{name=item,count=3}==3,name)
    end
    assert(supply.insert{name=name,count=2}==2,name)
  end
  assert(supply.insert{name='constant-combinator',count=#specs}==#specs)
end
local function capture(s,p,top,bottom,pasted)
  assert(p.clear_cursor());local bp=p.cursor_stack;assert(bp.set_stack{name='blueprint'})
  local map=bp.create_blueprint{surface=s,force=p.force,area={{2,top},{48,bottom}},include_entities=true}
  remote.call('tg-plan-test','export',bp,map)
  local found={}
  for i,e in pairs(map) do
    for _,spec in ipairs(specs) do
      if e.name==spec[1] then
        local tag=bp.get_blueprint_entity_tag(i,spec[2])
        match(pasted and alternate[e.name] or spec[3],tag,e.name)
        assert(not found[e.name]);found[e.name]=e
      end
    end
  end
  for _,spec in ipairs(specs) do assert(found[spec[1]],spec[1]) end
  return found
end
script.on_event(defines.events.on_robot_built_entity,function(ev)
  if storage.sources[ev.entity.name] then
    assert(owner(ev.entity).get_item_count()==0);storage.built=storage.built+1
  end
end)
script.on_event(defines.events.on_entity_settings_pasted,function(ev)
  local id=ev.destination.unit_number
  storage.pastes[id]=(storage.pastes[id] or 0)+1
end)
script.on_event(defines.events.on_tick,function(event)
  local t,s,p=event.tick,game.surfaces[1],game.get_player(1)
  if t==2 then setup(s,p)
  elseif t==10 or t==40 then
    local e=storage.sources[t==10 and 'tg-quantum-exchange-chamber' or 'tg-postal-station']
    p.opened=e
    storage.panel=assert(t==10 and p.gui.screen.tg_quantum or p.gui.relative.tg_postal)
    assert(e.order_deconstruction(p.force,p,0));storage.marked=e
  elseif t==30 or t==60 then
    local e=storage.marked
    assert(e.valid and e.to_be_deconstructed() and e.get_item_count()==3)
    assert(not storage.panel.valid,e.name..' retained its settings panel during deconstruction')
    e.cancel_deconstruction(p.force,p);p.opened=nil
    assert(not e.to_be_deconstructed());log('TG_UNMARK '..e.name)
  elseif t==92 then
    capture(s,p,-5,6);p.build_from_cursor{position={24,12}}
    capture(s,p,-5,3);p.build_from_cursor{position={24,24}};assert(p.clear_cursor())
    -- Posts require an existing rail. Leave all transport machines to the robots.
    local rails=s.find_entities_filtered{type='entity-ghost',ghost_name='straight-rail'}
    assert(#rails==2)
    for _,g in pairs(rails) do local _,e=g.revive{raise_revive=true};assert(e) end
  elseif t>92 and storage.built==2*#specs and not storage.ready then storage.ready=t end
  if not storage.ready then assert(t<4000,storage.built);return end
  local elapsed=t-storage.ready
  if elapsed~=600 and elapsed~=660 and elapsed~=720 then return end
  for _,row in ipairs{{7,17,true},{19,29,false}} do
    local copies=capture(s,p,row[1],row[2],elapsed==660);assert(p.clear_cursor())
    for name,e in pairs(copies) do
      local src=storage.sources[name]
      assert(owner(src).get_item_count()==(name==arm and 0 or 3) and owner(e).get_item_count()==0,name)
      assert(src.get_signal(signal,red)==137,name)
      assert(e.get_signal(signal,red)==(row[3] and 137 or 0),name..' wire')
      if alternate[name] then
        if elapsed==600 then e.copy_settings(storage.other[name],p)
        elseif elapsed==660 then e.copy_settings(src,p)
        else assert(storage.pastes[e.unit_number]==2,name..' paste') end
      end
    end
  end
  if elapsed==720 then log('TG_DELIVERED wired and isolated plans '..storage.built);script.finish_test(true) end
end)
