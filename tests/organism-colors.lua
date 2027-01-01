-- Drive the same signal the core publishes. Even on the same color, the
-- two terminals must stay independent unless the player joins the networks.
local check=require('profile')
local ids=defines.wire_connector_id
local signal={type='virtual',name='signal-G',quality='normal'}
local function set(e,v) e.get_or_create_control_behavior().get_section(1).filters={{value=signal,min=v}} end
local function link(b,color,join)
  for side,e in pairs{input=b[color],output=b.reader} do
    local a=b.core.get_wire_connector(ids['combinator_'..side..'_'..color],true)
    local z=e.get_wire_connector(ids['circuit_'..color],true)
    if join then assert(a.connect_to(z)) else assert(a.disconnect_from(z)) end
  end
end
script.on_init(function()
  check();remote.call('freeplay','set_skip_intro',true);remote.call('freeplay','set_disable_crashsite',true)
  log('TG_SCENE_READY')
end)
script.on_event(defines.events.on_tick,function(event)
  local b,t,p=storage,event.tick,game.get_player(1)
  local function verify(stop,red,green,n)
    assert((b.core.custom_status.label[1]=='tg-organism.disabled')==stop,t)
    assert(b.reader.get_signal(signal,ids.circuit_red)==red,t)
    assert(b.reader.get_signal(signal,ids.circuit_green)==green,t)
    assert(p.surface.count_entities_filtered{name='tg-organism-meter'}==n,t)
  end
  if t==2 then
    assert(p.teleport({.5,4.5}))
    local function put(name,x,y)
      return assert(p.surface.create_entity{name=name,position={x+.5,y+.5},force='player',raise_built=true})
    end
    local cfg={run={left=signal,enabled=true,right=0,op=6},report=true}
    local ghost=assert(p.surface.create_entity{name='entity-ghost',inner_name='tg-factory-organism',
      position={.5,.5},force='player',tags={tg_organism=cfg}})
    local _,core=ghost.revive{raise_revive=true};b.core=assert(core)
    b.red=put('constant-combinator',-4,0);b.green=put('constant-combinator',4,0)
    b.reader=put('small-electric-pole',0,-4)
    set(b.red,-2);link(b,'red',true)
  elseif t==20 then verify(true,100,0,1);set(b.red,1)
  elseif t==40 then verify(false,100,0,1);link(b,'red',false);link(b,'green',true);set(b.green,-1)
  elseif t==60 then verify(true,0,100,1);set(b.green,1)
  elseif t==80 then verify(false,0,100,1);set(b.red,-2);link(b,'red',true)
  elseif t==100 then verify(true,100,100,2);set(b.green,3)
  elseif t==120 then verify(false,100,100,2);link(b,'green',false)
  elseif t==140 then verify(true,100,0,1);link(b,'red',false)
  elseif t==160 then verify(false,0,0,0);link(b,'green',true);set(b.green,-1)
  elseif t==180 then verify(true,0,100,1);b.core.destroy()
  elseif t==200 then
    assert(p.surface.count_entities_filtered{name='tg-organism-meter'}==0)
    assert(b.reader.get_signal(signal,ids.circuit_green)==0)
    log('TG_DELIVERED red, green, combined inputs, isolated reports, reconnect and cleanup')
    script.finish_test(true)
  end
end)
