-- Exercise the channel editor with real GUI elements and native circuit networks.
-- Call the handlers in the test mod's own state so a rewire and confirmation
-- can be issued in one tick, without waiting for the periodic refresh.
local check=require('profile')
local ui=require('__transportation-galore__.hydraulic-flumes.gui')
local cfg=require('__transportation-galore__.hydraulic-flumes.settings')
local red=defines.wire_connector_id.circuit_red
local ev=defines.events
script.on_init(function()
  check()
  remote.call('freeplay','set_skip_intro',true)
  remote.call('freeplay','set_disable_crashsite',true)
  local s=game.surfaces[1]
  s.request_to_generate_chunks({0,0},2);s.force_generate_chunk_requests()
  local tiles={}
  for x=-6,6 do for y=-6,6 do tiles[#tiles+1]={name='stone-path',position={x,y}} end end
  s.set_tiles(tiles,true,true,true)
  log('TG_SCENE_READY')
end)
script.on_event(ev.on_tick,function(event)
  local p=game.get_player(1)
  if not p or event.tick<2 or storage.done then return end
  local s=p.surface
  local function at(name,x)
    return assert(s.create_entity{name=name,force=p.force,position={x+.5,2.5}})
  end
  local function port(e) return e.get_wire_connector(red,true) end
  if not storage.channel then
    assert(p.teleport({.5,.5}));assert(p.clear_cursor())
    local e=at('tg-flume-channel',0)
    storage.channel=e
    storage.first,storage.second=at('constant-combinator',-3),at('constant-combinator',3)
    assert(port(e).connect_to(port(storage.first)))
    return
  end
  local e=storage.channel
  local n={id=e.unit_number,role='channel',entity=e,live=true,force=p.force,surface=s,dir=0,reason='flow'}
  n.cfg=cfg.read(n,{side=3,gates={pickup={signal={type='virtual',name='signal-A'},op='≥',limit=-15}}})
  storage.flumes={enabled=true,views={},nodes={[n.id]=n}}
  local function edit(element,name)
    ui.edit{element=element,player_index=p.index,name=name or ev.on_gui_click,button=defines.mouse_button_type.left}
  end
  ui.open{entity=e,player_index=p.index}
  local v=assert(storage.flumes.views[p.index])
  edit(v.gates.pickup.right)
  local d=assert(v.picker)
  assert(d.field.text=='-15' and d.steps[1]==-2147483648 and d.steps[#d.steps]==2147483647)
  for i=2,#d.steps do assert(d.steps[i]>d.steps[i-1]) end
  local function slide(i)
    d.slider.slider_value=i;edit(d.slider,ev.on_gui_value_changed)
    assert(tonumber(d.field.text)==d.steps[i] and d.accept.enabled)
  end
  slide(1);slide(#d.steps);slide(2)
  assert(tonumber(d.field.text)<0)
  local old=port(e).network_id
  assert(port(e).disconnect_from(port(storage.first)))
  assert(port(e).connect_to(port(storage.second)) and port(e).network_id~=old)
  edit(d.accept)
  assert(not v.picker and v.root.enabled and n.cfg.gates.pickup.limit==-15)
  edit(v.gates.pickup.right)
  d=assert(v.picker);assert(d.field.text=='-15')
  ui.close(p.index);storage.done=true
  log('TG_DELIVERED signed slider and same-tick network replacement')
  script.finish_test(true)
end)
