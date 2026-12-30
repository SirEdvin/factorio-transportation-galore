local check=require('profile')
local scene={ammo='firearm-magazine',iron='iron-plate',feed='tg-biter-feed'}
function scene.prepare(right,half)
  right,half=right or 44,half or 40
  script.on_init(function()
    check()
    remote.call('freeplay','set_skip_intro',true)
    remote.call('freeplay','set_disable_crashsite',true)
    local s=game.surfaces[1];s.always_day=true
    for x=0,right,96 do s.request_to_generate_chunks({x,0},3) end
    s.force_generate_chunk_requests()
    local tiles={}
    for x=-44,right do for y=-half,half do tiles[#tiles+1]={name='stone-path',position={x,y}} end end
    s.set_tiles(tiles,true,true,true)
    for _,e in pairs(s.find_entities_filtered{area={{-44,-half},{right+1,half+1}},type={'tree','resource','simple-entity','cliff','unit','turret','unit-spawner'}}) do e.destroy() end
    log('TG_SCENE_READY '..serpent.line(script.active_mods))
  end)
end
function scene.item(name,q) return {name=name,quality=q or 'normal'} end
function scene.request(name,target,quality)
  return {item=scene.item(name,quality),target=target}
end
function scene.point(e)
  return assert(e.get_logistic_point(defines.logistic_member_index.logistic_container))
end
function scene.stamp(rows,force,surface)
  local s,f=surface or game.surfaces[1],force or game.forces.player
  f.technologies['tg-cargo-biters'].researched=true
  local ghosts,nodes={},{}
  for i,r in ipairs(rows) do
    ghosts[i]=assert(s.create_entity{name='entity-ghost',inner_name='tg-biter-'..r[1],force=f,
      position={r[2],r[3]},tags=r[1]=='nest' and {tg_colony={cfg=r[4] or {}}} or nil,raise_built=true,create_build_effect_smoke=false})
  end
  for i,g in ipairs(ghosts) do
    local _,e=g.revive{raise_revive=true};nodes[i]=assert(e)
    local r=rows[i]
    if r[1]=='provider' then assert(e.type=='container') end
    if r[1]=='requester' then
      assert(not scene.point(e).enabled)
      local cfg=r[4] or {}
      local sec=scene.point(e).get_section(1)
      if cfg.group then sec.group=cfg.group end
      for slot,order in pairs(cfg.requests or {}) do
        sec.set_slot(slot,{value={type='item',name=order.item.name,quality=order.item.quality},min=order.target})
        assert(sec.get_slot(slot).min==order.target)
      end
    end
  end
  return nodes
end
function scene.stock(e,name,count,q)
  assert(e.insert{name=name,count=count,quality=q or 'normal'}==count)
end
function scene.hatch(n,count)
  scene.stock(n,'tg-biter-saddle',count);scene.stock(n,scene.feed,2*count)
end
function scene.bags(name,q)
  local total=0
  for _,bag in pairs(game.get_script_inventories('transportation-galore')['transportation-galore'] or {}) do
    total=total+bag.get_item_count(scene.item(name,q))
  end
  return total
end
function scene.line(y,mixed,force)
  local function target(x,n,item) return {'requester',x,y-1,{requests={scene.request(item or scene.ammo,n)}}} end
  return scene.stamp({{'nest',-10.5,y-1.5},{'provider',-3,y-1},
    target(1,mixed and 8 or 4),target(5,mixed and 20 or 6,mixed and scene.iron),target(9,mixed and 10 or 8)},force)
end
return scene