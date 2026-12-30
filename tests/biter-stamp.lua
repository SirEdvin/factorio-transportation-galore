local scene=require('biter-scene')
local plans=require('__transportation-galore__.domesticated-cargo-biters.plans')
local iron=scene.iron
scene.prepare(156,44)
local function setup(s,p)
  p.set_controller{type=defines.controllers.god,surface=s,position={112,4}}
  p.force.chart(s,{{-40,-20},{155,30}})
  local q=script.feature_flags.quality and 'uncommon' or 'normal'
  local request={group='Resupply',requests={[5]=scene.request(iron,6,q)}}
  local n=scene.stamp({{'nest',-28.5,-1.5},{'provider',-21,-1},{'requester',-16,-1,request}})
  scene.stock(n[2],iron,21,q);storage.original=n;storage.q=q
  local function make(name,x,y) return assert(s.create_entity{name=name,force='player',position={x,y}}) end
  make('electric-energy-interface',119,0);make('substation',115,0)
  local port=make('roboport',111,0)
  assert(port.get_inventory(defines.inventory.roboport_robot).insert{name='construction-robot',count=10}==10)
  local supply=make('passive-provider-chest',115.5,2.5)
  for _,e in ipairs(n) do scene.stock(supply,e.name,2) end
  storage.full={};storage.partial={};storage.built=0
  -- Script capture skips the player event; exercise the real writer on known settings.
  local nodes={};storage.colony={nodes=nodes}
  for i,e in ipairs(n) do
    nodes[e.unit_number]={role=i==1 and 'nest' or i==2 and 'provider' or 'requester',cfg=plans.settings('nest'),away={1},incoming={2}}
  end
end
local function stamp(s,p,partial)
  assert(p.clear_cursor());local bp=p.cursor_stack;assert(bp.set_stack{name='blueprint'})
  local map=bp.create_blueprint{surface=s,force='player',area={{partial and -23 or -31,-4},{-14,1}},include_entities=true}
  for i,e in pairs(map) do
    plans.blueprint(e,bp,i)
    local tag=bp.get_blueprint_entity_tag(i,'tg_colony')
    if e.name=='tg-biter-nest' then assert(tag.cfg.breed) else assert(not tag) end
  end
  p.build_from_cursor{position={partial and 136 or 90,10},direction=defines.direction.east,
    flip_horizontal=partial,skip_fog_of_war=true}
  assert(p.clear_cursor())
end
script.on_event(defines.events.on_robot_built_entity,function(e)
  local unit=e.entity;assert(unit.get_item_count()==0)
  local group=unit.position.x>110 and storage.partial or storage.full
  local role='nest'
  if unit.name=='tg-biter-requester' then
    role='receiver'
    local point=scene.point(unit);assert(not point.enabled)
    local sec=point.get_section(1)
    assert(sec.group=='Resupply' and sec.get_slot(5).min==6 and point.filters[1].quality==storage.q)
  elseif unit.name=='tg-biter-provider' then
    role='source';assert(unit.type=='container')
  end
  group[role]=unit;storage.built=storage.built+1
  log('TG_BUILT '..storage.built..' '..role..' '..serpent.line(unit.position))
end)
script.on_event(defines.events.on_tick,function(e)
  local t,s,p=e.tick,game.surfaces[1],game.get_player(1)
  if t==2 then setup(s,p) elseif t==160 then stamp(s,p,false) elseif t==180 then stamp(s,p,true) end
  local a,b=storage.full,storage.partial
  if storage.built==5 and not storage.start then
    assert(math.abs(a.nest.position.y-a.source.position.y)>5)
    assert(not b.nest and b.source.custom_status and b.receiver.custom_status)
    for _,g in ipairs{a,b} do scene.stock(g.source,iron,9,storage.q) end
    scene.hatch(a.nest,1);scene.stock(a.nest,scene.feed,4)
    storage.start=t
  end
  if storage.start and t==storage.start+2000 then
    local units={}
    for _,u in pairs(s.find_entities_filtered{name='tg-cargo-biter'}) do units[#units+1]={u.position,u.custom_status} end
    assert(a.receiver.get_item_count(scene.item(iron,storage.q))==6 and a.source.get_item_count()==3,
      serpent.line{storage.q,a.receiver.get_item_count(),a.source.get_item_count(),a.nest.get_inventory(defines.inventory.chest).get_contents(),units,p.get_alerts{type=defines.alert_type.custom}})
    assert(b.receiver.get_item_count()==0 and b.source.get_item_count()==9)
    assert(storage.original[2].get_item_count()==21 and storage.original[3].get_item_count()==0)
    log('TG_DELIVERED five robot builds, rotated and mirrored, sparse request and isolated partial');script.finish_test(true)
  end
end)