-- Parallel shuttles: feed the sender, pass a blocked receiver, cold-load and return.
local check_profile = require('profile')
local mail, freight = 'firearm-magazine', 'iron-ore'
local cold
script.on_init(function()
  check_profile()
  remote.call('freeplay','set_skip_intro',true)
  remote.call('freeplay','set_disable_crashsite',true)
  local s = game.surfaces[1]
  s.always_day = true
  s.request_to_generate_chunks({0,1},2)
  s.force_generate_chunk_requests()
  local tiles = {}
  for x=-45,46 do for y=-28,30 do tiles[#tiles+1]={name='stone-path',position={x,y}} end end
  s.set_tiles(tiles,true,true,true)
  for _,e in pairs(s.find_entities_filtered{area={{-45,-28},{47,31}},type={'tree','resource','simple-entity'}}) do e.destroy() end
  log('TG_SCENE_READY '..serpent.line(script.active_mods))
end)
script.on_load(function() cold=storage.saved end)

local function role(e,mode,state)
  local count=0
  for _,o in pairs(rendering.get_all_objects('transportation-galore')) do
    if o.type=='text' then assert(not serpent.line(o.text):find('tg%-postal%.'),'obsolete postal caption') end
    if o.type=='sprite' and (o.sprite=='tg-postal-send' or o.sprite=='tg-postal-receive') and o.target.entity==e then
      assert(o.sprite=='tg-postal-'..mode and o.visible and not o.only_in_alt_mode)
      count=count+1
    end
  end
  assert(count==1 and e.custom_status.label[1]=='tg-postal.'..state,serpent.line{count,e.custom_status,state})
end

script.on_event(defines.events.on_tick,function(event)
  local t,s=event.tick,game.surfaces[1]
  if t==2 then
    local force=game.forces.player
    for i,mode in ipairs{'send','receive'} do
      local x=i*4+1
      assert(s.create_entity{name='straight-rail',force=force,position={x,1},direction=4,raise_built=true})
      local ghost=assert(s.create_entity{name='entity-ghost',inner_name='tg-postal-station',force=force,
        position={x,4},direction=0,tags={tg_postal={mode=mode,address='Wall',high=false}}})
      local _,e=ghost.revive{raise_revive=true}
      assert(e and e.valid)
      storage[mode]=e
    end
    assert(storage.send.insert{name=mail,count=8}==8)
  elseif t==20 then
    local labels=0
    for _,o in pairs(rendering.get_all_objects('transportation-galore')) do
      if o.type=='text' and serpent.line(o.text):find('tg%-postal%.') then labels=labels+1 end
    end
    assert(labels==2,'old captions '..labels)
    log('TG_LEGACY_CAPTION '..labels)
    storage.saved=true; game.server_save('tg');log('TG_SAVED')
  elseif cold and t==21 then
    check_profile()
    role(storage.send,'send','send');role(storage.receive,'receive','receive')
    assert(s.find_entity('straight-rail',{9,1}).destroy{raise_destroy=true})
  elseif cold and t==36 then
    role(storage.receive,'receive','track')
    assert(s.create_entity{name='straight-rail',force=game.forces.player,position={9,1},direction=4,raise_built=true})
  elseif cold and t==46 then
    role(storage.receive,'receive','receive');role(storage.send,'send','send')
    assert(storage.send.get_item_count(mail)==8 and storage.receive.get_item_count()==0)
    log('TG_DELIVERED roles, no stale caption, missing rail and repair');script.finish_test(true)
  end
end)
