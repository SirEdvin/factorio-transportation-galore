local scene=require('biter-scene')
local plans=require('__transportation-galore__.domesticated-cargo-biters.plans')
local iron=scene.iron
scene.prepare()
local function setup(s)
  local n=scene.stamp({{'nest',-28.5,-1.5,{2}},{'trough',-25,-1,{1,3}},
    {'loader',-21,-1,{2,4,5}},{'unloader',-17,-1,{3},{item=scene.item(iron),target=6}},
    {'unloader',-13,-1,{3},{item=scene.item(iron),target=7}}})
  scene.stock(n[3],iron,21);storage.original=n
  local function make(name,x,y) return assert(s.create_entity{name=name,force='player',position={x,y}}) end
  make('electric-energy-interface',16,0);make('substation',12,0)
  local port=make('roboport',8,0)
  assert(port.get_inventory(defines.inventory.roboport_robot).insert{name='construction-robot',count=10}==10)
  local supply=make('passive-provider-chest',12.5,2.5)
  for _,e in ipairs(n) do scene.stock(supply,e.name,2) end
  storage.full={};storage.partial={};storage.built=0
  -- Script capture skips the player event. Run the real tag writer with the source settings only.
  local nodes={};storage.colony={nodes=nodes}
  for i,e in ipairs(n) do
    local cfg=i>=4 and {item=scene.item(iron),target=i==4 and 6 or 7} or {}
    nodes[e.unit_number]={cfg=cfg,edges={}}
  end
  for _,pair in ipairs{{1,2},{2,3},{3,4},{3,5}} do
    local a,b=n[pair[1]].unit_number,n[pair[2]].unit_number
    nodes[a].edges[b],nodes[b].edges[a]=true,true
  end
  local home=nodes[n[1].unit_number]
  home.route_enabled=true
  home.route={{id=n[3].unit_number,role='loader',item=scene.item(iron),amount=5},
    {id=n[5].unit_number,role='unloader',item=scene.item(iron),amount=5}}
end
local function stamp(s,partial)
  local inv=game.create_inventory(1);local bp=inv[1];bp.set_stack{name='blueprint',count=1}
  local map=bp.create_blueprint{surface=s,force='player',area={{-31,-4},{partial and -15 or -11,1}},include_entities=true}
  local indices={}
  for i,e in pairs(map) do indices[e.unit_number]=i end
  for i,e in pairs(map) do
    plans.blueprint(e,bp,i,indices)
    if e==storage.original[1] then
      local tag=bp.get_blueprint_entity_tag(i,'tg_colony')
      assert(tag.route[2].index==(partial and 0 or indices[storage.original[5].unit_number]))
      assert(not tag.route[2].id and not tag.workers and not tag.jobs)
    end
  end
  local ghosts=bp.build_blueprint{surface=s,force='player',position={partial and 22 or 3,10},
    direction=defines.direction.east,skip_fog_of_war=true,raise_built=true}
  assert(#ghosts==(partial and 4 or 5),#ghosts);inv.destroy()
end
script.on_event(defines.events.on_robot_built_entity,function(e)
  local unit=e.entity;assert(unit.get_item_count()==0)
  local group=unit.position.x>14 and storage.partial or storage.full
  local tag=e.tags.tg_colony
  local role=unit.name:sub(10)
  if role=='unloader' then role=tag.cfg.target end
  group[role]=unit;storage.built=storage.built+1
  log('TG_BUILT '..storage.built..' '..role..' '..serpent.line(unit.position))
end)
script.on_event(defines.events.on_tick,function(e)
  local t,s=e.tick,game.surfaces[1]
  if t==2 then setup(s) elseif t==160 then stamp(s,false) elseif t==180 then stamp(s,true) end
  if storage.built==9 and not storage.start then
    for _,g in ipairs{storage.full,storage.partial} do
      assert(math.abs(g.nest.position.y-g.loader.position.y)>5)
      scene.stock(g.trough,scene.feed,12);scene.stock(g.loader,iron,5);scene.hatch(g.nest,1)
    end
    storage.start=t
  end
  if storage.start and t==storage.start+2900 then
    local a,b=storage.full,storage.partial
    assert(a[7].get_item_count(iron)==5 and a[6].get_item_count()==0 and a.loader.get_item_count()==0)
    assert(b.loader.get_item_count()==5 and b[6].get_item_count()==0 and b.trough.get_item_count()==12)
    assert(next(game.get_player(1).get_alerts{entity=b.nest,type=defines.alert_type.custom}))
    assert(storage.original[3].get_item_count()==21 and storage.original[5].get_item_count()==0)
    log('TG_DELIVERED rotated 5, partial 4 inactive, original untouched');script.finish_test(true)
  end
end)