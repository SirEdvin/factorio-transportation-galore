-- Native gestures only. Follow TG_EDIT; inspect real charge throughout.
local check=require('profile')
script.on_init(function()
  check()
  remote.call('freeplay','set_skip_intro',true);remote.call('freeplay','set_disable_crashsite',true)
  local s=game.surfaces[1];s.always_day=true
  s.request_to_generate_chunks({0,0},2);s.force_generate_chunk_requests()
  local tiles={}
  for x=-18,18 do for y=-12,12 do tiles[#tiles+1]={name='stone-path',position={x,y}} end end
  s.set_tiles(tiles,true,true,true)
  for _,e in pairs(s.find_entities_filtered{area={{-18,-12},{19,13}},type={'tree','resource','simple-entity','cliff'}}) do e.destroy() end
  log('TG_SCENE_READY')
end)
local function mark(step) storage.step=step;log('TG_EDIT '..step) end
local function setup(p)
  local s=p.surface
  p.force.technologies['circuit-network'].researched=true
  p.force.technologies['tg-magnetic-freight-rails'].researched=true
  assert(p.teleport({-5.5,3.5}));p.zoom=1
  local function at(role,x,y,d,cfg)
    local g=assert(s.create_entity{name='entity-ghost',inner_name='tg-mag-'..role,force=p.force,
      position={x,y},direction=d,tags={tg_mag=cfg or {}}})
    local _,e=g.revive{raise_revive=true};return assert(e)
  end
  storage.src=at('station',-7.5,.5,4,{address=1,target=2})
  storage.dst=at('station',8.5,.5,12,{receiver=true,address=2})
  for i=-6,6 do
    if i==-6 or i==6 then
      local c=at('coil',i+.5,-.5,4,{brake=i==6,speed=i==6 and 0 or 60})
      if i==-6 then storage.coil=c end
      at('coil',i+.5,1.5,12,{brake=i==-6,speed=i==-6 and 0 or 18})
    else at('rail',i+.5,-.5,4);at('rail',i+.5,1.5,12) end
  end
  storage.launch=assert(s.find_entity('tg-mag-launch',storage.src.position))
  storage.feed=assert(s.find_entity('tg-mag-feed',storage.coil.position))
  storage.launch.energy=162500;storage.feed.energy=1500000
  assert(storage.src.insert{name='iron-plate',count=10}==10)
  mark('coil')
end
local function child(r,name)
  if r.name==name then return r end
  for _,e in ipairs(r.children) do local found=child(e,name);if found then return found end end
end
local function shot(p,key)
  game.take_screenshot{player=p,show_gui=true,path=key..'.png',force_render=true}
end
script.on_event(defines.events.on_tick,function(event)
  local p=game.connected_players[1]
  if not p or storage.done then return end
  if not storage.step then setup(p);return end
  assert(storage.launch.energy==162500 and storage.feed.energy==1500000)
  assert(storage.src.get_item_count('iron-plate')==10 and storage.dst.get_item_count()==0)
  assert(p.surface.count_entities_filtered{name='tg-mag-hold'}==0)
  local step=storage.step
  local root=p.gui.screen.tg_mag
  if root then
    local speed=child(root,'target_speed');assert(speed)
    local status=storage.coil.custom_status.label
    local value=tonumber(speed.caption);assert(value==tonumber(status[4]))
    local mode=status[3][1]
    local d=p.gui.screen.tg_value_picker
    if d and not storage.open then shot(p,'speed');storage.open=true end
    if step=='coil' and storage.open and not d and p.opened==root and value==60 then mark('one')
    elseif step=='one' and value==1 and mode=='tg-mag.boost' then mark('max')
    elseif step=='max' and value==120 and mode=='tg-mag.boost' then shot(p,'boost');mark('brake')
    elseif step=='brake' and value==120 and mode=='tg-mag.brake' then mark('zero')
    elseif step=='zero' and value==0 and mode=='tg-mag.brake' then shot(p,'brake');mark('brake-one')
    elseif step=='brake-one' and value==1 and mode=='tg-mag.brake' then mark('restore')
    elseif step=='restore' and value==12 and mode=='tg-mag.boost' then mark('loader') end
    return
  end
  if step=='loader' and not p.opened then p.opened=storage.src;mark('plate');return end
  if step=='wire' and event.tick==storage.test+115 then p.opened=storage.src;mark('reopened');return end
  local panel=p.gui.relative.tg_mag
  local width=p.display_resolution.width/p.display_scale<1536 and 212 or 332
  if not panel or p.opened~=storage.src then return end
  local item=child(panel,'sample').elem_value
  local count=tonumber(child(panel,'quantity').caption)
  local result=child(panel,'forecast').caption
  if step=='plate' and item=='iron-plate' and count==400 and result[1]=='tg-mag.prediction' then
    assert(tonumber(result[2])==(50000+400*prototypes.item[item].weight)/1000)
    local points=panel.body.planner.checkpoints.children[1].children
    assert(points[4].caption[1]=='tg-mag.boost' and points[7].caption[1]=='tg-mag.brake')
    shot(p,'loaded');storage.panel=panel;mark('cancel')
  elseif step=='cancel' and p.gui.screen.tg_value_picker then mark('escape')
  elseif step=='escape' and not p.gui.screen.tg_value_picker then
    assert(panel==storage.panel and item=='iron-plate' and count==400 and result[1]=='tg-mag.prediction')
    mark('ore')
  elseif step=='ore' and item=='iron-ore' and count==400 and result[1]=='tg-mag.bad-count' then mark('shell')
  elseif step=='shell' and item=='tg-mag-shell' and result[1]=='tg-mag.bad-shell' then mark('clear')
  elseif step=='clear' and not item and result[1]=='tg-mag.prediction' and tonumber(result[2])==50 then
    shot(p,'empty');storage.panel=panel;storage.test=event.tick;mark('wire')
  elseif step=='reopened' then
    if event.tick==storage.test+155 then
      assert(panel.style.maximal_width==width and not child(panel,'quantity').visible)
      shot(p,'reopened');storage.pole.destroy()
    elseif event.tick==storage.test+190 then
      assert(panel.style.maximal_width==width)
      shot(p,'detached');storage.done=true;log('TG_DELIVERED forecast only; no shell, cargo or charge spent')
    end
  elseif step=='wire' then
    local elapsed=event.tick-storage.test
    if elapsed==25 then
      storage.pole=assert(p.surface.create_entity{name='medium-electric-pole',position={-10.5,2.5},force=p.force})
      local red=defines.wire_connector_id.circuit_red
      assert(storage.pole.get_wire_connector(red,true).connect_to(storage.src.get_wire_connector(red,true)))
    elseif elapsed==75 then
      assert(panel==storage.panel and result[1]=='tg-mag.prediction' and panel.style.maximal_width==width);shot(p,'wired')
    elseif elapsed==105 then p.opened=nil
    end
  end
end)
