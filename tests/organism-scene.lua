local check=require('profile')
local scene={core='tg-factory-organism',asm='assembling-machine-2',chest='steel-chest'}
script.on_init(function()
  check();remote.call('freeplay','set_skip_intro',true);remote.call('freeplay','set_disable_crashsite',true)
  local s=game.surfaces[1];s.request_to_generate_chunks({0,0},4);s.force_generate_chunk_requests()
  local tiles={}
  for x=-100,100 do for y=-50,50 do tiles[#tiles+1]={name='stone-path',position={x,y}} end end
  s.set_tiles(tiles,true,true,true)
  for _,e in pairs(s.find_entities_filtered{area={{-100,-50},{100,50}},type={'tree','resource','simple-entity','cliff'}}) do e.destroy() end
  log('TG_SCENE_READY')
end)
function scene.put(name,x,y,recipe,force)
  local e=assert(game.surfaces[1].create_entity{name=name,force=force or 'player',position={x+.5,y+.5},raise_built=true})
  if recipe then e.set_recipe(recipe);assert(e.get_recipe().name==recipe) end
  return e
end
function scene.read(e) return remote.call('tg-organism-test','read',e.unit_number) end
function scene.balance(e,t,g) remote.call('tg-organism-test','balance',e.unit_number,t,g) end
function scene.set(e,k,v) remote.call('tg-organism-test','set',e.unit_number,k,v) end
function scene.hold(e,stop) remote.call('tg-organism-test','hold',e.unit_number,'run',stop) end
function scene.interval(v) remote.call('tg-organism-test','interval',v) end
function scene.near(value,expected) assert(math.abs(value-expected)<1e-7,serpent.line{value,expected}) end
function scene.input(e) return e.get_inventory(defines.inventory.crafter_input) end
function scene.stock(e,name,n) assert(e.insert{name=name,count=n}==n) end
function scene.port(e,name)
  for i=1,e.fluids_count do local filter=e.get_fluid_filter(i);if filter and filter.name==name then return i end end
  error('No '..name..' port on '..e.name)
end
return scene
