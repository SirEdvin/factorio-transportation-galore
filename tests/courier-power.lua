local check=require('profile')
local cold
script.on_init(function()
  check()
  remote.call('freeplay','set_skip_intro',true)
  remote.call('freeplay','set_disable_crashsite',true)
  local s=game.surfaces[1]
  s.always_day=true
  s.request_to_generate_chunks({0,0},2)
  s.force_generate_chunk_requests()
  local tiles={}
  for x=-9,8 do for y=-6,6 do tiles[#tiles+1]={name='stone-path',position={x,y}} end end
  s.set_tiles(tiles,true,true,true)
  for _,e in pairs(s.find_entities_filtered{area={{-9,-6},{9,7}},type={'tree','resource','simple-entity'}}) do e.destroy() end
  log('TG_SCENE_READY '..serpent.line(script.active_mods))
end)
script.on_load(function() cold=storage.saved end)
local function near(a,b) assert(math.abs(a-b)<.001,a..' expected '..b) end
local function inspect()
  local w=storage.winder
  local helpers=w.surface.find_entities_filtered{name={'tg-beetle-drive','tg-beetle-drive-160','tg-beetle-drive-320'}}
  assert(#helpers==1 and w.valid)
  local d=helpers[1]
  assert(d.electric_network_id and d.electric_network_id==storage.grid.electric_network_id)
  near(d.input_flow_limit,storage.rate)
  near(d.electric_buffer_size,storage.size)
  return d
end
local function research(kind,tier)
  local old=inspect()
  local before=old.energy
  if kind=='range' then storage.size=storage.size*2 else storage.rate=storage.rate*2 end
  game.forces.player.technologies['tg-beetle-'..kind..'-'..tier].researched=true
  local d=inspect()
  assert(kind=='range' and d==old or kind=='winding' and not old.valid)
  near(d.energy,before)
  log('TG_UPGRADE '..kind..tier..' helper='..d.unit_number..' joules='..before)
end
script.on_event(defines.events.on_tick,function(event)
  local t,s=event.tick,game.surfaces[1]
  if t<2 then return end
  if t==2 then
    local tech=game.forces.player.technologies
    tech['tg-clockwork-couriers'].researched=true
    tech.electronics.researched=true
    tech['automation-science-pack'].researched=true
    tech['logistic-science-pack'].researched=true
    local function build(name,x,y)
      return assert(s.create_entity{name=name,position={x,y},force='player',raise_built=true})
    end
    storage.grid=build('electric-energy-interface',-5,3)
    storage.grid.power_production=0;storage.grid.power_usage=0;storage.grid.energy=10000000
    build('substation',-2,3)
    storage.winder=build('tg-beetle-electric',3.5,2.5)
    storage.rate,storage.size=80000/60,3200000
  end
  if t<15 then return end
  local d=inspect()
  if storage.last then near(d.energy,math.min(storage.size,storage.last+storage.rate)) end
  near(d.energy+storage.grid.energy,t<=1200 and 10000000 or 15000000)
  if t==1200 then storage.grid.energy=storage.grid.energy+5000000 end
  if cold and not storage.resumed then
    check();assert(t==storage.saved+1 and storage.upgraded)
    log('TG_COLD '..t..' joules='..d.energy..' rate='..d.input_flow_limit)
    storage.resumed=true
  end
  if t==30 then research('range',1) end
  if t==45 then research('winding',1) end
  if t==60 then research('winding',2) end
  if t==75 then research('range',2);storage.upgraded=true end
  d=inspect()
  if t==90 then
    assert(storage.upgraded and d.energy>0 and d.energy<640000)
    storage.saved=t;game.server_save('tg');log('TG_SAVED '..t..' joules='..d.energy)
  end
  storage.last=d.energy
  if t==2550 then
    assert(storage.resumed and d.energy==12800000)
    log('TG_DELIVERED flywheel '..d.unit_number..' full='..d.energy)
    script.finish_test(true)
  end
end)
