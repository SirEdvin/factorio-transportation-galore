local profile=require('profile')
local ore,shell='iron-ore','tg-mag-shell'
script.on_init(function()
  profile()
  remote.call('freeplay','set_skip_intro',true)
  remote.call('freeplay','set_disable_crashsite',true)
  local s=game.surfaces[1]
  s.always_day=true
  s.daytime=0
  s.request_to_generate_chunks({30,35},3)
  s.force_generate_chunk_requests()
  local tiles={}
  for x=-12,74 do for y=-10,45 do
    tiles[#tiles+1]={name='stone-path',position={x,y}}
  end end
  s.set_tiles(tiles,true,true,true)
  for _,e in pairs(s.find_entities_filtered{area={{-12,-10},{75,46}},type={'tree','resource','simple-entity'}}) do e.destroy() end
  log('TG_SCENE_READY')
end)
local function setup(s)
  for _,p in pairs(game.connected_players) do assert(p.teleport({-3,3})) end
  local f=game.forces.player
  f.technologies['tg-magnetic-freight-rails'].researched=true

  local function at(role,x,y,d,cfg)
    local name='tg-mag-'..role
    assert(f.recipes[name].enabled)
    local spec={name=name,force=f,position={x,y},direction=d,raise_built=true,create_build_effect_smoke=false}
    if not cfg then return assert(s.create_entity(spec)) end
    spec.name,spec.inner_name,spec.tags='entity-ghost',name,{tg_mag=cfg}
    local ghost=assert(s.create_entity(spec))
    local _,e=ghost.revive{raise_revive=true}
    assert(e and e.valid and e.direction==d)
    return e
  end
  local function lane(y,brake)
    local a=at('station',.5,y+.5,4,{address=1,target=2})
    local b=at('station',16.5,y+.5,12,{receiver=true,address=2})
    for i=2,14 do
      local x=i+.5
      if i==2 then at('coil',x,y-.5,4,{speed=12})
      elseif i==8 then at('branch',x,y-.5,4,{1,2})
      elseif i==14 and brake then at('coil',x,y-.5,4,{brake=true,speed=0})
      else at('rail',x,y-.5,4) end
      if i==14 or i==2 then at('coil',x,y+1.5,12,{speed=i==2 and 0 or 18,brake=i==2})
      elseif i==8 then at('branch',x,y+1.5,12,{2,1})
      else at('rail',x,y+1.5,12) end
    end
    for _,e in ipairs{a,b} do s.find_entity('tg-mag-launch',e.position).energy=325000 end
    s.find_entity('tg-mag-feed',{2.5,y-.5}).energy=3000000
    s.find_entity('tg-mag-feed',{14.5,y+1.5}).energy=3000000
    return a,b
  end
  storage.a,storage.b=lane(0,true)
  storage.c,storage.d=lane(7,false)
  assert(storage.b.insert{name='copper-plate',count=800}==800)
end
local function feed()
  for _,e in ipairs{storage.a,storage.c} do
    assert(e.insert{name=shell,count=1}==1 and e.insert{name=ore,count=50}==50)
  end
end
local function alert(p,b,reason)
  local count,kind=0,defines.alert_type.custom
  for _,types in pairs(p.get_alerts{type=kind}) do
    for _,a in pairs(types[kind] or {}) do
      if a.target==b and a.icon.name==shell then
        assert(a.message[1]=='tg-mag.'..reason,serpent.line(a.message));count=count+1
      end
    end
  end
  assert(count==(reason and 1 or 0),serpent.line{reason,count})
end
local function inspect(old)
  local labels,marks,cargo,shoes=0,{},0,0
  for _,o in pairs(rendering.get_all_objects('transportation-galore')) do
    if o.type=='text' then
      assert(old,'world text: '..serpent.line(o.text))
      assert(o.only_in_alt_mode)
      if type(o.text)=='table' and (o.text[1]=='tg-mag.full' or o.text[1]=='tg-mag.overrun') then labels=labels+1
      else marks[o.text]=true end
    elseif o.type=='sprite' and o.sprite=='item/iron-ore' and o.visible then cargo=cargo+1
    elseif o.type=='sprite' and o.sprite=='tg-mag-shoes' then shoes=shoes+1 end
  end
  assert(labels==(old and 2 or 0),'duplicate shell captions '..labels)
  if old then
    assert(marks['A → B'] and marks['→↓'] and marks['→−0'])
  else
    local function status(role,x,y)
      return game.surfaces[1].find_entity('tg-mag-'..role,{x,y}).custom_status.label
    end
    local boost,brake=status('coil',2.5,-.5),status('coil',14.5,-.5)
    assert(boost[1]=='tg-mag.coil-setting' and boost[3][1]=='tg-mag.boost' and tonumber(boost[4])==12)
    assert(brake[2]=='→' and brake[3][1]=='tg-mag.brake' and tonumber(brake[4])==0)
    assert(status('branch',8.5,-.5)[2]=='→ ↓' and status('rail',3.5,1.5)[2]=='←')
  end
  assert(cargo==2 and shoes==3,serpent.line{cargo,shoes})
  for _,b in ipairs{storage.held,storage.wreck} do
    assert(b.valid and b.get_item_count(ore)==50 and b.get_item_count(shell)==1)
  end
  assert(storage.b.custom_status.label[1]=='tg-mag.full' and storage.d.get_item_count(ore)==0)
  log('TG_INSPECT captions='..labels..' loads='..cargo..' shoes='..shoes)
end
local cold
script.on_load(function() cold=storage.saved end)
script.on_event(defines.events.on_tick,function(event)
  local t,s=event.tick,game.surfaces[1]
  if t==2 then setup(s);feed()
  elseif t==100 then
    storage.held=assert(s.find_entity('tg-mag-hold',storage.a.position))
    storage.wreck=assert(s.find_entity('tg-mag-hold',storage.c.position))
  elseif t==355 then
    assert(storage.wreck.position.x==15 and storage.wreck.position.y==6.5)
    inspect(script.active_mods['transportation-galore']=='0.1.1')
    if not script.test_arg then
      storage.saved=true;game.server_save('tg');log('TG_SAVED')
    end
  elseif t==365 and script.test_arg then
    profile();inspect(false)
    if cold then assert(storage.saved) else
      alert(game.get_player(1),storage.held,'full');alert(game.get_player(1),storage.wreck,'overrun')
    end
    assert(storage.b.remove_item{name='copper-plate',count=100}==100)
  elseif t==595 and script.test_arg then
    assert(storage.b.get_item_count(ore)==50 and storage.held.position.x==.5)
    assert(storage.held.get_item_count(shell)==1 and storage.held.get_item_count(ore)==0)
    assert(storage.wreck.get_item_count(ore)==50 and storage.wreck.get_item_count(shell)==1)
    alert(game.get_player(1),storage.held,nil)
    log('TG_DELIVERED full cleared, wreck held; ore=50+50 shells=1+1');script.finish_test(true)
  end
end)