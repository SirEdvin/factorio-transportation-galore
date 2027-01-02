-- Production entities and native paid placements; the diagnostic driver supplies names and Manual clicks.
local scene=require('courier-scene')
local bay,chest='tg-mimic-bay','tg-cargo-mimic'
local iron,copper='iron-plate','copper-plate'
local wire=defines.wire_connector_id
local function api(k,...) return remote.call('tg-mimic-test',k,...) end
local function inv(e) return e.get_inventory(defines.inventory.chest) end
local function put(name,x,y,d)
  return (assert(game.surfaces[1].create_entity{name=name,force='player',position={x,y},direction=d,raise_built=true},name))
end
scene.prepare(112,60,function(f)
  f.technologies['circuit-network'].researched=true;f.technologies['tg-cargo-mimics'].researched=true
end)
local function pay(p,name,x,y,success)
  assert(p.teleport({x,y+3}));local count=p.get_item_count(name)
  assert(p.cursor_stack.transfer_stack(assert(p.get_main_inventory().find_item_stack(name)),1))
  p.build_from_cursor{position={x,y}}
  assert(p.clear_cursor());assert(p.get_item_count(name)==count-(success and 1 or 0),name..' at '..x..' count '..p.get_item_count(name))
  return p.surface.find_entity(name,{x,y})
end
local function setup()
  local p=game.get_player(1)
  assert(p.insert{name=bay,count=2}==2 and p.insert{name=chest,count=2}==2)
  assert(not pay(p,chest,2.5,35.5,false))
  local a=assert(pay(p,bay,5.5,35.5,true));local b=assert(pay(p,bay,95.5,35.5,true))
  api('name',a,'From');api('name',b,'To')
  local e=assert(pay(p,chest,5.5,35.5,true));assert(pay(p,chest,5.5,35.5,false)==e)
  local id=api('visitor',e);local v=api('state',id)
  assert(not v.auto and v.bay==a and inv(e).is_empty() and not inv(e).supports_filters() and inv(e).supports_bar() and #inv(e)==48)
  api('send',id,'To');assert(not e.valid and a.minable_flag and not b.minable_flag)
  assert(not pay(p,chest,95.5,35.5,false));assert(p.get_item_count(chest)==1 and p.get_item_count(bay)==0)
  p.teleport({0,0});storage.run={a=a,b=b,id=id,leg=1,start=game.tick}
  storage.lanes={}
  for n,d in ipairs{{0,-1},{1,0},{0,1},{-1,0}} do
    local x,y=5.5,n*6+.5
    local q={arm=put('inserter',x+d[1],y+d[2],(n-1)*4),src=put('iron-chest',x+2*d[1],y+2*d[2]),round=1,n=n}
    for i=1,2 do
      local u=x+18*(i-1)
      local site=put(bay,u,y);local pole=put('medium-electric-pole',u+3,y+2)
      api('name',site,n..':'..i);q[i]={site=site,pole=pole}
      for _,c in ipairs{wire.circuit_red,wire.circuit_green} do assert(site.get_wire_connector(c,true).connect_to(pole.get_wire_connector(c,true))) end
    end
    assert(q.src.insert{name=iron,count=2}==2);storage.lanes[n]=q
  end
end
local function swings(q,t)
  local arm=q.arm;arm.energy=15000
  local hand=arm.held_stack
  for i=1,2 do
    local h=q[i]
    assert(#inv(h.site)==0)
    for _,c in ipairs{wire.circuit_red,wire.circuit_green} do assert(h.site.get_wire_connector(c,false).is_connected_to(h.pole.get_wire_connector(c,false))) end
  end
  local loose=q.src.get_item_count(iron)+(hand.valid_for_read and hand.count or 0)
  if t<180 then assert(loose==2);return end
  if t==180 then
    local e=put(chest,5.5,q.n*6+.5);q.id=api('visitor',e)
    assert(inv(e)[48].set_stack{name=copper,count=7});inv(e).set_bar(6)
  end
  local v=api('state',q.id);local i=inv(v.pack or v.entity)
  assert(loose+i.get_item_count(iron)==2 and i[48].count==7)
  if v.bay then assert(i.get_bar()==6 and api('visitor',v.entity)==q.id) end
  if q.done then
    if q.src.get_item_count()==2 then assert(arm.pickup_target==v.entity);arm.disabled_by_script=true;return true end
  elseif not q.left then
    if hand.valid_for_read and arm.drop_target==v.entity then
      q.picked=q.picked or t
      if q.round==2 and t-q.picked<25 then return end
      api('send',q.id,q.n..':2');q.left=t
    end
  elseif v.bay==q[1].site then
    if i.get_item_count(iron)==q.round then
      assert(arm.drop_target==v.entity);log('TG_SWING '..q.n..' '..q.round)
      if q.round==1 then q.round,q.left,q.picked=2,nil,nil
      else q.done=true;arm.direction=(arm.direction+8)%16;arm.set_filter(1,iron);arm.use_filters=true end
    end
  else
    assert(hand.valid_for_read and hand.name==iron and hand.count==1)
    if v.bay==q[2].site then api('send',q.id,q.n..':1') end
  end
end
local function travel(r,t)
  if r.done then return true end
  local v=api('state',r.id);local e=v.entity;local i=inv(v.pack or e)
  if r.leg>1 then
    assert(i[2].tags.identity=='lark' and i[3].ammo==4 and i[4].grid.equipment[1].name=='solar-panel-equipment')
    assert(i[48].count==17 and i[48].quality.name==r.q)
    if r.expiry then
      if t<=r.expiry then assert(i[5].spoil_tick==r.expiry) else assert(i[5].name=='spoilage' and i[5].count==5) end
    end
  end
  if v.pack then
    assert(not v.pack.operable and not v.pack.destructible and not v.bay)
    if r.leg==3 and math.abs(e.position.y-35.5)>3 then r.detour=true end
    return
  end
  local to=r.leg==2 and r.a or r.b
  assert(v.bay==to and e.position.x==to.position.x and e.position.y==35.5 and api('visitor',e)==r.id)
  local elapsed=t-r.start;log('TG_LEG '..r.leg..' ticks='..elapsed..' speed='..5400/elapsed)
  if r.leg<3 then assert(elapsed>560 and elapsed<650) end
  if r.leg==1 then
    assert(i.is_empty());r.empty=elapsed;r.q=script.feature_flags.quality and 'uncommon' or 'normal'
    assert(i[2].set_stack{name='tg-biter-worker'});i[2].tags={identity='lark',hp=133}
    assert(i[3].set_stack{name='firearm-magazine'});i[3].ammo=4
    assert(i[4].set_stack{name='modular-armor'});assert(i[4].grid.put{name='solar-panel-equipment'})
    if script.feature_flags.spoiling then assert(i[5].set_stack{name='nutrients',count=5});i[5].spoil_tick=t+250;r.expiry=i[5].spoil_tick end
    assert(i[48].set_stack{name=copper,count=17,quality=r.q});i.set_bar(6)
    api('refuse',r.id,'From');assert(e.valid and i[48].count==17 and r.a.minable_flag and not r.b.minable_flag)
    api('send',r.id,'From');api('block_landing',r.id)
  elseif r.leg==2 then
    assert(math.abs(elapsed-r.empty)<15 and i.get_bar()==6 and api('refused'))
    for y=30,41 do put('stone-wall',50.5,y+.5) end
    api('send',r.id,'To')
  else assert(r.detour and i.get_bar()==6);r.done=true;return true end
  r.leg,r.start=r.leg+1,t
end
script.on_event(defines.events.on_tick,function(event)
  local t=event.tick
  if t<2 then return end
  if t==2 then setup() end
  local done=travel(storage.run,t)
  for _,q in ipairs(storage.lanes) do if not swings(q,t) then done=false end end
  assert(t<2800,'route timeout')
  if done then
    assert(game.surfaces[1].count_entities_filtered{type='item-entity'}==0)
    assert(game.surfaces[1].count_entities_filtered{name={'tg-mimic-pack','tg-mimic-walker'}}==0)
    log('TG_DELIVERED');script.finish_test(true)
  end
end)
