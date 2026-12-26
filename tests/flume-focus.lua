-- Graphical client: try 1, reopen, type 2, Escape and reopen once more.
local check=require('profile')
local place=require('flume-scene')
script.on_init(function()
  check()
  remote.call('freeplay','set_skip_intro',true)
  remote.call('freeplay','set_disable_crashsite',true)
  local s=game.surfaces[1]
  s.always_day=true
  s.request_to_generate_chunks({0,0},2);s.force_generate_chunk_requests()
  s.set_tiles({{name='stone-path',position={-4,-2}}},true,true,true)
  log('TG_SCENE_READY')
end)
local function setup(s,p)
  assert(p.teleport({-.5,.5}));p.zoom=1.5
  storage.pump=place(s,p.force,-4,-2,4,'pump',{target=0})
  log('TG_GUI_READY')
end
script.on_event(defines.events.on_tick,function(event)
  local t=event.tick
  if t<2 or storage.done then return end
  local p=game.connected_players[1]
  if not p then return end
  if not storage.pump then setup(game.surfaces[1],p);log('TG_SCALE '..p.display_scale) end
  local ui=p.gui.screen.tg_flume
  if ui and not storage.last then
    storage.i=(storage.i or 0)+1
    assert(p.opened==ui)
    local field=ui.panels.main.fleet.target
    log('TG_VIEW '..storage.i..' target='..field.text)
    if storage.i==1 then
      local g=game.permissions.create_group('observer');g.add_player(p)
      g.set_allows_action(defines.input_action.paste_entity_settings,false)
      assert(not p.permission_group.allows_action(defines.input_action.paste_entity_settings))
    elseif storage.i==2 then
      assert(field.text=='0','denied pump edit persisted: '..field.text)
      p.permission_group.set_allows_action(defines.input_action.paste_entity_settings,true)
      log('TG_DENIED')
    elseif storage.i==3 then
      assert(field.text=='2','authorized target '..field.text)
      assert(p.teleport({24,5}));storage.far=t
    end
  end
  if storage.far and t==storage.far+20 then
    assert(not ui and not p.opened,'stale focus')
    assert(p.teleport({-.5,.5}));storage.done=true;log('TG_DELIVERED settings, refusal, focus')
    game.take_screenshot{player=p,resolution={800,480},path='panel.png',show_gui=false,force_render=true}
  end
  storage.last=ui~=nil
end)
