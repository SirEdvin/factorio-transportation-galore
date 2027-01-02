local scene=require('courier-scene')
local function api(k,...) return remote.call('tg-mimic-test',k,...) end
local function ui(k,...) return remote.call('tg-test-ui',k,...) end
local bay,chest='tg-mimic-bay','tg-cargo-mimic'
local red=defines.wire_connector_id.circuit_red
local iron={type='item',name='iron-plate',quality='normal'}
local id={type='virtual',name='signal-T',quality='normal'}
local function put(name,x,y)
  return (assert(game.surfaces[1].create_entity{name=name,position={x+.5,y+.5},force='player',raise_built=true,create_build_effect_smoke=false},name))
end
scene.prepare(128,70,function(f)
  f.technologies['automation'].researched=true;f.technologies['circuit-network'].researched=true;f.technologies['tg-cargo-mimics'].researched=true
end)
local function wire(e,x,y)
  local pole=put('medium-electric-pole',x+2,y-2)
  assert(e.get_wire_connector(red,true).connect_to(pole.get_wire_connector(red,true)))
  return pole
end
local function setup(r,p)
  game.surfaces[1].daytime=0;p.zoom=1;assert(p.teleport({24.5,24.5}));p.game_view_settings.show_entity_info=false
  p.clear_items_inside();p.insert{name=bay,count=8};p.insert{name=chest,count=3};p.insert{name='steel-chest',count=3};p.insert{name='inserter',count=10};p.clear_recipe_notifications()
  local opts={contents=true,id=id,gate={left={type='item',name='iron-gear-wheel'},op='<',right=50}}
  local names={'Stores','Plates','Gears','Cable','Circuits'}
  for i,name in ipairs(names) do
    local x=12+4*i
    if i==5 and not script.test_arg then x=26 end
    if i==1 and not script.test_arg then x=22 end
    local b=put(bay,x,20);local wired=i==3 or i==4
    r[i]={b=b};api('name',b,name,wired and opts or nil)
    if wired then
      r[i].pole=wire(b,x,20) end
    if i==2 or i==4 or i==5 then
      local e=put(chest,x,20);local n=api('visitor',e);r[i].e=e;r[i].id=n
      assert(e.insert{name='iron-plate',count=20}==20 and e.insert{name='copper-cable',count=85}==85)
      local inv=e.get_inventory(defines.inventory.chest);inv.set_bar(18)
      if i==4 then
        for k=3,17 do inv[k].set_stack{name='copper-plate',count=100} end
        api('program',n,{{name='Gears',conditions={{left=iron,op='≥',right=20},{station='Cable'}}},{name='Plates',conditions={{left=iron,op='=',right=-2147483648}}}})
      elseif i==5 then
        api('program',n,{{name='Plates',conditions={{left=iron,op='≥',right=20}}},{name='Gears',conditions={{left=iron,op='=',right=0}}}});api('mode',n,true)
      else api('program',n,{{name='Gears',conditions={{left=iron,op='≥',right=20}}},{name='Plates',conditions={{left=iron,op='=',right=0}}}}) end
    end
  end
  r.far=put(bay,103,20);api('name',r.far,'Mill')
  put('steel-chest',24,26);r.started=game.tick;log('TG_VIEW scale='..p.display_scale)
end
local function find(e,fn)
  if fn(e) then return e end
  for _,child in pairs(e.children) do local result=find(child,fn);if result then return result end end
end
local ev=defines.events
local function get(key,i,j)
  local root=assert(ui('view'),'no view')
  return (assert(find(root,function(e) local t=e.tags;return t.action==key and t.i==i and t.j==j end),key))
end
local function click(key,i,j) ui('edit',get(key,i,j)) end
local function field() local _,d=ui('view');return assert(find(assert(d,'no dialog'),function(e) return e.type=='textfield' and e.tooltip[1]=='tg-picker.range' end)) end
local function change(e,s,confirm) e.text=s;ui('edit',e,ev.on_gui_text_changed);if confirm then ui('edit',e,ev.on_gui_confirmed) end end
local function named(query)
  local _,d=ui('view');local f=assert(find(d,function(e) return e.type=='textfield' end));change(f,query,true)
end
local function test(r,p,t)
  local q=r[2];local function state() return api('state',q.id) end
  if t==2 then p.opened=r[1].b
  elseif t==3 then click('rename');named('Iron');assert(api('settings',r[1].b)=='Iron');p.opened=nil
  elseif t==4 then p.opened=q.e
  elseif t==6 then
    assert(p.opened==q.e);click('right',1,1);change(field(),'-2147483648',false);assert(state().rows[1].conditions[1].right==20)
    ui('edit',field(),ev.on_gui_confirmed);assert(state().rows[1].conditions[1].right==-2147483648)
    click('above',2);assert(state().rows[1].name=='Plates');click('below',1);click('destination',1);named('circ');assert(state().rows[1].name=='Circuits')
    click('location',1);named('plat');click('above',1,2);assert(state().rows[1].conditions[1].station=='Plates');click('join',1,2);assert(state().rows[1].conditions[2].join=='or')
    click('above',1,2)
    local moved=state().rows[1].conditions
    assert(moved[1].left.name=='iron-plate' and moved[2].station=='Plates' and moved[2].join=='or','reorder changed OR')
    click('below',1,1);assert(state().rows[1].conditions[2].join=='or')
    click('add');named('gear');click('location',3);named('plat');assert(#state().rows==3)
    click('remove',3);local _,d=ui('view');ui('edit',find(d,function(e) return e.tags.action=='remove-now' end));assert(#state().rows==2)
    p.opened=nil
  elseif t==8 then p.opened=r[4].e
  elseif t==10 then
    if p.display_resolution.width/p.display_scale<1590 then click('circuit') end
    local e=get('contents');e.state=false;ui('edit',e,ev.on_gui_checked_state_changed);local _,cfg=api('settings',r[4].b);assert(not cfg.contents and cfg.id)
    r[4].pole.destroy()
  elseif t==11 then
    local _,_,wired=ui('view');assert(not wired);p.opened=nil
  elseif t==12 then p.opened=r[5].e
  elseif t==14 then local _,_,_,s,win=ui('view');assert(s[1]=='tg-mimic.busy' and tonumber(win[2])==1,serpent.line{s,win});p.opened=nil
  elseif t==16 then p.opened=q.e
  elseif t==18 then
    click('right',1,2);local f=field();change(f,'43');local group=game.permissions.create_group('blocked');group.add_player(p);group.set_allows_action(defines.input_action.paste_entity_settings,false)
    ui('edit',f,ev.on_gui_confirmed);assert(state().rows[1].conditions[2].right==-2147483648 and not ui('view'));group.destroy();p.opened=nil
  elseif t==20 then api('mode',r[5].id,false);p.opened=q.e
  elseif t==22 then click('send');named('mill');assert(state().pack and state().booked==r.far);p.opened=nil
  elseif t==23 then ui('walk',state().entity)
  elseif t==25 then
    local e=get('mode');e.switch_state='right';ui('edit',e,ev.on_gui_switch_state_changed);assert(state().auto and state().pack)
    e=get('mode');e.switch_state='left';ui('edit',e,ev.on_gui_switch_state_changed);assert(not state().auto and state().booked==r.far);p.opened=nil
  elseif t==27 then
    p.opened=r[4].e
  elseif t==29 then
    click('right',1,1);local old=field();change(old,'111');api('send',r[4].id,'Iron');r.old=old
    assert(not r[4].e.valid)
  elseif t==31 then
    assert(not r.old.valid and not ui('view'));api('mode',r[5].id,false);api('send',r[5].id,'Cable')
  elseif t>32 and state().bay==r.far then
    local replacement=api('state',r[5].id)
    assert(replacement.bay==r[4].b and replacement.rows[1].conditions[1].right==20)
    ui('edit',r.old,ev.on_gui_confirmed)
    assert(api('state',r[5].id).rows[1].conditions[1].right==20)
    assert(state().entity.get_item_count()==105 and not state().auto);log('TG_DELIVERED');script.finish_test(true)
  end
end
script.on_event(ev.on_tick,function(event)
  local r,p=storage,game.get_player(1)
  if not p or event.tick<4 then return end
  if not r.started then setup(r,p) end
  local t=event.tick-r.started
  if script.test_arg then return test(r,p,t) end
  if t==25 then game.take_screenshot{player=p,show_gui=true,path='start.png',force_render=true};log('TG_DELIVERED') end
  local v=api('state',r[2].id)
  if v.pack and v.target=='Mill' then
    if not r.walk and v.entity.position.x>=23.25 then
      game.speed=.05;r.walk=t;log('TG_WALK '..serpent.line(v.entity.position))
    elseif r.walk and ui('view') and not r.window then r.window=t;log('TG_OPEN_WALK')
    elseif r.window and ui('view') and v.auto~=r.last then
      log('TG_MODE '..tostring(v.auto)..' '..v.target);r.last=v.auto
    elseif r.window and not ui('view') then game.speed=1 end
  end
  if r.walk and not r.window and not r.hit and p.selected==v.entity then r.hit=true;log('TG_SELECTED_WALK') end
  if v.bay==r.far and not r.landed then
    assert(not v.auto and v.entity.get_item_count()==105);log('TG_MILL');r.landed=true
  end
  if t%60==0 then
    local a,b,c,s=ui('view');local v=api('state',r[2].id)
    local function brief(v) return {v.status,v.auto,v.rows,v.entity.position,v.entity.get_item_count()} end
    local snap=serpent.line{a and a.name,b and b.name,c,s,brief(v),p.get_item_count('iron-plate')}
    if r.snap~=snap then log('TG_GUI '..snap);r.snap=snap end
  end
end)