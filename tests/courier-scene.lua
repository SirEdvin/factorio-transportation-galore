local check=require('profile')
local scene={}
function scene.prepare(right,bottom,init)
  script.on_init(function()
    check()
    remote.call('freeplay','set_skip_intro',true)
    remote.call('freeplay','set_disable_crashsite',true)
    local s=game.surfaces[1]
    s.always_day=true
    for x=0,right+32,64 do s.request_to_generate_chunks({x,0},2) end
    s.force_generate_chunk_requests()
    local tiles={}
    for x=-12,right do for y=-12,bottom do tiles[#tiles+1]={name='stone-path',position={x,y}} end end
    s.set_tiles(tiles,true,true,true)
    for _,e in pairs(s.find_entities_filtered{area={{-12,-12},{right+1,bottom+1}},type={'tree','resource','simple-entity','cliff','unit-spawner','turret','unit'}}) do e.destroy() end
    if init then init(game.forces.player) end
    log('TG_SCENE_READY '..serpent.line(script.active_mods))
  end)
end
function scene.put(role,x,y,d,force,tag)
  local name=role=='beetle' and 'tg-beetle' or 'tg-beetle-'..role
  local s,p=game.surfaces[1],{x+.5,y+.5}
  if tag then
    local ghost=assert(s.create_entity{name='entity-ghost',inner_name=name,force=force,position=p,direction=d,tags={tg_courier=tag}})
    local _,e=ghost.revive{raise_revive=true}
    return assert(e,name)
  end
  return assert(s.create_entity{name=name,position=p,force=force,direction=d,orientation=d/16,raise_built=true,create_build_effect_smoke=false},name)
end
function scene.tech(force,kind,tier)
  force.technologies['tg-clockwork-couriers'].researched=true
  if tier>0 then force.technologies['automation-science-pack'].researched=true end
  if tier>1 then force.technologies['logistic-science-pack'].researched=true end
  for i=1,tier do force.technologies['tg-beetle-'..kind..'-'..i].researched=true end
end
function scene.probe(e,colour)
  local position=e.position
  local probe=assert(e.surface.create_entity{name='constant-combinator',force=e.force,
    position={position.x,position.y-1}})
  local id=colour or defines.wire_connector_id.circuit_red
  assert(probe.get_wire_connector(id,true).connect_to(e.get_wire_connector(id,true)))
  return probe
end
function scene.signal(e,letter)
  return e.get_signal({type='virtual',name='signal-'..letter},defines.wire_connector_id.circuit_red)
end
function scene.no_captions()
  for _,o in pairs(rendering.get_all_objects('transportation-galore')) do
    if o.type=='text' then
      assert(not serpent.line(o.text):find('tg%-beetle%.'),'obsolete courier caption')
    elseif o.type=='animation' and o.animation=='tg-beetle-roller' then
      assert(o.animation_frame==o.target.entity.direction/4 and not o.only_in_alt_mode,'wrong exit')
    elseif o.type=='sprite' then
      assert(o.sprite~='tg-beetle-stop' and o.sprite~='tg-beetle-pass','obsolete station arrow')
      assert(o.sprite~='utility/warning_icon' and o.sprite~='virtual-signal/signal-hourglass'
        and o.sprite~='virtual-signal/signal-P','floating courier marker')
    end
  end
end
function scene.witness(s,r)
  game.forces.player.technologies['tg-mechanical-bucket-brigade'].researched=true
  local function chest(x) return assert(s.create_entity{name='steel-chest',position={x,20.5},force='player'}) end
  r.input,r.output=chest(24.5),chest(35.5)
  local g=assert(s.create_entity{name='entity-ghost',inner_name='tg-brigade-crane',force='player',
    direction=4,position={30,20},tags={tg_brigade={version=1,take={{f=-5.5,r=.5}},put={{f=5.5,r=.5}}}}})
  local _,arm=g.revive{raise_revive=true};assert(arm)
  r.drive=assert(s.find_entity('tg-brigade-drive',arm.position))
  r.bucket=assert(s.find_entity('tg-brigade-bucket',arm.position))
  r.drive.energy=0
end
return scene
