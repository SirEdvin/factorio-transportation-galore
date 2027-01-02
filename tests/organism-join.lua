-- Loopback-only companion entry point. Copy organism-resume.lua alongside it.
-- Connect one full client, wait for TG_WAIT_JOIN, then connect a second one.
local step=require('organism-resume')
local s=require('organism-scene')
script.on_event(defines.events.on_player_joined_game,function(event)
  local b=storage
  if event.player_index==1 then b.start=game.tick+1
  else
    assert(event.player_index==2 and b.paused and game.tick_paused)
    assert(s.read(b.left.c).elapsed==59 and s.read(b.right.c).elapsed==23)
    b.joined=true;game.tick_paused=false;log('TG_JOINED')
  end
end)
script.on_event(defines.events.on_tick,function(event)
  local b=storage
  if not b.start or event.tick<b.start or b.done then return end
  local t=event.tick-b.start
  step(t,b,b.joined)
  if t==659 then
    b.paused=true;game.tick_paused=true;log('TG_WAIT_JOIN')
  elseif t==760 then
    assert(b.joined and #game.connected_players==2)
    b.done=true;log('TG_DELIVERED joined twins')
  end
end)
