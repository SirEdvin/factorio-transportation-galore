-- Only set placement tags and fund the drives. Production code owns every stroke.
local profile=require('profile')
script.on_init(function()
  profile()
  remote.call('freeplay','set_skip_intro',true)
  remote.call('freeplay','set_disable_crashsite',true)
  local s=game.surfaces[1]
  s.always_day=true
  s.daytime=0
  s.request_to_generate_chunks({0,0},2)
  s.force_generate_chunk_requests()
  local tiles={}
  for x=-32,49 do for y=-32,59 do
    tiles[#tiles+1]={name='stone-path',position={x,y}}
  end end
  s.set_tiles(tiles,true,true,true)
  for _,e in pairs(s.find_entities_filtered{area={{-32,-32},{50,60}},type={'tree','resource','simple-entity'}}) do e.destroy() end
  log('TG_SCENE_READY')
end)

local function make(name,x,y,d)
  return assert(game.surfaces[1].create_entity{name=name,position={x,y},direction=d or 0,
    force='player',raise_built=true,create_build_effect_smoke=false})
end
local function steam(amount,temp) return {name='steam',amount=amount,temperature=temp} end
local function near(a,b,epsilon) assert(math.abs(a-b)<=(epsilon or 1e-6),serpent.line{a,b}) end
local function check(f,amount,temp)
  assert(f and f.name=='steam');near(f.amount,amount);near(f.temperature,temp,.001)
end
local function linked(x,y,take,put,d,settings)
  local name='tg-brigade-crane'
  local cfg=settings or {}
  cfg.version,cfg.take,cfg.put=1,take,put
  local s=game.surfaces[1]
  local ghost=assert(s.create_entity{name='entity-ghost',inner_name=name,position={x,y},force='player',
    direction=d or 4,tags={tg_brigade=cfg}})
  local _,e=ghost.revive{raise_revive=true};assert(e)
  local drive=assert(s.find_entity('tg-brigade-drive',{x,y}));drive.energy=20000
  return {e=e,drive=drive,bucket=assert(s.find_entity('tg-brigade-bucket',{x,y}))}
end
local function crane(x,y,pick,drop,d)
  return linked(x,y,{pick},{drop},d)
end
return {make=make,crane=crane,linked=linked,steam=steam,check=check,near=near}
