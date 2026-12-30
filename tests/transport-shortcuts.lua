-- Exercise keyboard and quickbar entry points separately from ordinary clicks.
require('courier-scene').prepare(72,20,function(f)
  f.technologies['circuit-network'].researched=true
  assert(not prototypes.item['tg-biter-link'])
end)
local steps={
  {'loader','tg-beetle-loader','tg_beetle'},
  {'coil','tg-mag-coil','tg_mag'},
  {'switch','tg-mag-branch','tg_mag'},
  {'recovery',nil,'tg_mag'},
  {'postal',nil,'tg_postal_manager'}
}
script.on_event(defines.events.on_tick,function(event)
  local t,p=event.tick,game.connected_players[1]
  if not p or t<12 or storage.done then return end
  local i=storage.step or 1
  local step=steps[i]
  if not step then storage.done=true;log('TG_DELIVERED shortcuts');return end
  local key,entity,name=table.unpack(step,1,3)
  if not storage.ready then
    local x=10*i+.5
    assert(p.teleport({x,8.5}));p.zoom=1
    if entity then
      storage.target=assert(p.surface.create_entity{name=entity,position={x,4.5},direction=4,force=p.force,raise_built=true})
    end
    assert(not p.opened and p.is_cursor_empty())
    log('TG_SHORTCUT '..key..' '..p.display_scale);storage.ready=t;return
  end
  local root=name and (p.gui.screen[name] or p.gui.relative[name])
  if storage.snap then
    if t>storage.snap+5 and not p.opened and p.is_cursor_empty() then
      assert(not root,key);storage.ready=nil;storage.open=nil;storage.snap=nil;storage.target=nil;storage.step=i+1
    end
    return
  end
  if not p.opened then return end
  assert(root and not (p.gui.relative[name] and p.gui.screen[name]),key)
  if key=='loader' then assert(p.opened==storage.target) else assert(p.opened==root) end
  if key=='coil' then
    local speed=assert(root.body.track.settings.target_speed)
    assert(speed.type=='sprite-button' and tonumber(speed.caption)==tonumber(storage.target.custom_status.label[4]))
  end
  -- The native chest is not rendered on the tick its open event fires.
  storage.open=storage.open or t
  if t<storage.open+24 then return end
  game.take_screenshot{player=p,show_gui=true,force_render=true,path='shortcut-'..key..'.png'}
  storage.snap=t;log('TG_CANCEL '..key)
end)
