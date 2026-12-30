local scene=require('biter-scene')
scene.prepare(36,40)
local ammo=scene.ammo
local function shot(p,name)
  game.take_screenshot{player=p,show_gui=true,path=name..'.png',force_render=true}
end
local function route(p,name)
  game.take_screenshot{surface=p.surface,position={0,0},resolution={992,432},zoom=1,path=name..'.png',
    show_gui=false,show_entity_info=false,force_render=true,hide_clouds=true}
end
local function setup(p)
  p.teleport({4.5,3.5});p.zoom=1
  if script.feature_flags.quality then p.force.technologies['quality-module'].researched=true end
  local n=scene.stamp({{'nest',-9.5,-1.5},{'provider',-4,-1},{'requester',7,-1,{group='Wall supply',requests={scene.request(ammo,1)}}}})
  storage.n=n;scene.stock(n[2],ammo,4)
  local function at(name,x,y,d)
    return assert(p.surface.create_entity{name=name,position={x,y},force=p.force,direction=d or 0})
  end
  for x=-12,11 do at('transport-belt',x+.5,-5.5,4) end
  at('assembling-machine-2',1.5,-1.5);at('gun-turret',10,-1);at('inserter',8.5,-1.5,12)
  at('substation',12,-3);at('electric-energy-interface',15,-3)
  storage.turret=p.surface.find_entity('gun-turret',{10,-1})
  storage.peer=scene.stamp({{'requester',3,35,{group='Wall supply'}}})[1]
  local red=defines.wire_connector_id.circuit_red
  local bus=at('constant-combinator',6.5,-4.5)
  bus.get_or_create_control_behavior().get_section(1).set_slot(1,{value={type='item',name='iron-plate',quality='normal'},min=12})
  assert(n[3].get_wire_connector(red,true).connect_to(bus.get_wire_connector(red,true)))
  for _,name in ipairs{'tg-biter-nest','tg-biter-provider','tg-biter-requester','tg-biter-egg','tg-biter-feed','tg-biter-saddle'} do
    assert(p.insert{name=name,count=1}==1)
  end
  storage.start=game.tick
end
script.on_event(defines.events.on_tick,function(e)
  local p=game.connected_players[1]
  if not p or storage.done then return end
  if not storage.n then setup(p);return end
  local n,t=storage.n,e.tick-storage.start
  if t==60 then route(p,'idle') end
  if t==100 then assert(p.clear_cursor());p.cursor_stack.set_stack{name='tg-biter-requester',count=1} end
  if t==135 then shot(p,'placement') end
  if t==160 then p.clear_cursor();p.opened=n[2] end
  if t==190 then assert(p.opened==n[2]);shot(p,'provider') end
  if t==215 then p.opened=n[3];log('TG_EDIT') end
  if t==240 then assert(p.opened==n[3]);shot(p,'requester') end
  if t<240 then return end
  if not storage.go then
    local point=scene.point(n[3]);assert(not point.enabled and not p.gui.relative.tg_colony)
    local f=(scene.point(storage.peer).filters or {})[1]
    if not f and not storage.clear then storage.clear=true;log('TG_CLEAR') end
    if f and f.name==ammo and f.quality=='uncommon' and not storage.quality then
      storage.quality=true;shot(p,'uncommon');log('TG_QUALITY')
    end
    local wired=false
    for _,r in ipairs(point.filters or {}) do if r.name=='iron-plate' and r.count==12 then wired=true end end
    if wired and not storage.wired then storage.wired=true;shot(p,'wired');log('TG_WIRED') end
    if wired and f and f.name==ammo and f.count==4 and f.quality=='normal' then
      assert(#point.filters==2 and point.get_section(2).group=='Wall supply')
      storage.go=t;shot(p,'request');log('TG_REQUEST')
    end
    return
  end
  if t==storage.go+30 then
    p.opened=nil;scene.stock(n[1],'tg-biter-saddle',1);scene.stock(n[1],scene.feed,6)
  end
  local u=p.surface.find_entities_filtered{name='tg-cargo-biter'}[1]
  if u and not storage.loaded and u.position.x>0 and n[2].get_item_count()==0 then
    storage.loaded=true;route(p,'working');log('TG_WORKING')
  end
  if storage.loaded and not u and storage.turret.get_item_count(ammo)==4 then
    assert(n[1].get_item_count('tg-biter-worker')==1 and n[1].get_item_count('tg-biter-saddle')==1)
    assert(n[3].get_item_count()==0 and scene.bags(ammo)==0)
    storage.done=true;log('TG_DELIVERED four magazines in turret, worker and saddle at home')
  end
end)