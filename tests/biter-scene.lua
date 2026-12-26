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
function scene.row(index,role,name,amount,q)
  return {index=index,role=role,item=name and scene.item(name,q),amount=amount}
end
function scene.stamp(rows,route,enabled)
  local s,f=game.surfaces[1],game.forces.player
  f.technologies['tg-cargo-biters'].researched=true
  local ghosts,nodes={},{}
  for i,r in ipairs(rows) do
    local tag={index=i,links=r[4],cfg=r[5]}
    if i==1 then tag.route,tag.enabled=route,enabled end
    ghosts[i]=assert(s.create_entity{name='entity-ghost',inner_name='tg-biter-'..r[1],force=f,
      position={r[2],r[3]},tags={tg_colony=tag},raise_built=true,create_build_effect_smoke=false})
  end
  for i,g in ipairs(ghosts) do
    local _,e=g.revive{raise_revive=true};nodes[i]=assert(e)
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
function scene.line(y,manual,enabled)
  local ammo,iron,row=scene.ammo,scene.iron,scene.row
  local route=manual and {row(3,'loader',ammo,18),row(3,'loader',iron,20),row(4,'unloader',ammo,8),
    row(5,'unloader',iron,20),row(6,'unloader',ammo,10),row(2,'trough')} or nil
  return scene.stamp({{'nest',-10.5,y-1.5,{2}},{'trough',-7,y-1,{1,3,6}},
    {'loader',-3,y-1,{2,4}},{'unloader',1,y-1,{3,5},{item=scene.item(ammo),target=manual and 8 or 4}},
    {'unloader',5,y-1,{4,6},{item=scene.item(manual and iron or ammo),target=manual and 20 or 6}},
    {'unloader',9,y-1,{5,2},{item=scene.item(ammo),target=manual and 10 or 8}}},route,enabled)
end
return scene