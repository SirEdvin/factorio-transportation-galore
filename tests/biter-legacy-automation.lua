-- Generate migration inputs on 9e6c6c2 only. Preserve the smoke directory with the old ZIP.
local scene=require('biter-scene')
local profile=require('profile')
local ore,crate='iron-ore','tg-flume-crate'
local cold
scene.prepare()
script.on_load(function() cold=storage.saved end)

local function plan(s)
  local inv=game.create_inventory(2)
  local bp=inv[1]
  bp.set_stack{name='blueprint'}
  local map=bp.create_blueprint{surface=s,force='player',area={{-1,.1},{8.9,2.9}},include_entities=true}
  for i,e in pairs(map) do
    if e==storage.pump then bp.set_blueprint_entity_tag(i,'tg_flume','water') end
  end
  storage.export=bp.export_stack()
  helpers.write_file('loop.txt',storage.export,false,0)
  assert(inv[2].import_stack(storage.export)==0)
  storage.plans=inv
  storage.ghosts=inv[2].build_blueprint{surface=s,force='player',position={20,10},skip_fog_of_war=true,raise_built=true}
  assert(#storage.ghosts==21,#storage.ghosts)
end

local function setup(s)
  game.speed=6
  assert(script.active_mods['transportation-galore']=='0.1.1')
  game.forces.player.technologies['tg-hydraulic-flumes'].researched=true
  local function at(name,x,y,d)
    return assert(s.create_entity{name=name,force='player',position={x,y},direction=d or 0,raise_built=true})
  end
  at('electric-energy-interface',-5,5);at('substation',0,5)
  for x=0,8 do
    local e=at(x==1 and 'tg-flume-loader' or 'tg-flume-channel',x+.5,.5,x==8 and 8 or 4)
    if x==1 then storage.src=e end
    e=at(x==6 and 'tg-flume-collector' or 'tg-flume-channel',x+.5,2.5,x==0 and 0 or 12)
    if x==6 then storage.dst=e end
  end
  at('tg-flume-channel',8.5,1.5,8)
  storage.pump=at('tg-flume-pump',.5,1.5)
  assert(at('pipe',-.5,1.5).add_fluid_segment_fluid(1,{name='water',amount=80})==80)
  scene.stock(storage.dst,'copper-plate',700);scene.stock(storage.dst,ore,43)
  storage.burner=at('tg-beetle-burner',-15.5,6.5,4);scene.stock(storage.burner,'coal',2)
  at('tg-beetle-electric',-12.5,6.5,4)
  storage.drive=s.find_entity('tg-beetle-drive',{-12.5,6.5});storage.drive.energy=234567
  local source=at('tg-brigade-station',4,24,4);scene.stock(source,'iron-plate',30)
  at('tg-brigade-arm',16,24,4)
  for _,x in ipairs{4,16} do s.find_entity('tg-brigade-drive',{x,24}).energy=10000 end
  local n=scene.stamp({{'nest',-31.5,-17.5,{2}},{'trough',-28,-17,{1,3}},
    {'loader',-24,-17,{2,4}},{'unloader',26,-17,{3},{item=scene.item(scene.ammo),target=6}}})
  scene.stock(n[3],scene.ammo,6);scene.stock(n[2],scene.feed,4);scene.hatch(n[1],1)
end

local function ledger(s)
  local a,b=storage.src,storage.dst
  local boats=s.find_entities_filtered{name='tg-flume-float'}
  table.sort(boats,function(x,y) return x.unit_number<y.unit_number end)
  assert(#boats==5 and a.get_item_count(crate)==1 and a.get_item_count(ore)==11)
  assert(b.get_item_count(ore)==50 and b.get_item_count('copper-plate')==700)
  local tag=a.get_inventory(defines.inventory.chest)[8].tags
  assert(tag.hp==133 and tag.energy==9876)
  local row={game.tick,'loader=11+1','collector=50+700',tag.hp,tag.energy}
  for i,e in ipairs(boats) do
    local count=e.get_item_count(ore)
    assert(count==(i==1 and 41 or 48) and e.get_item_count(crate)==1)
    row[#row+1]=string.format('%d:%g,%g:%d',e.unit_number,e.position.x,e.position.y,count)
  end
  local p=boats[4].position
  assert(p.x>8 and p.x<8.375 and p.y>.5 and p.y<.625,serpent.line(p))
  assert(storage.mid.valid and s.find_entity('tg-brigade-bucket',{4,24}).get_item_count('iron-plate')==30)
  for _,x in ipairs{4,16} do assert(s.find_entity('tg-brigade-drive',{x,24}).energy==0) end
  local u=assert(s.find_entities_filtered{name='tg-cargo-biter'}[1])
  assert(scene.bags(scene.ammo)==6 and u.position.x>-24 and u.position.x<26)
  assert(storage.drive.energy==234567 and tonumber(storage.burner.custom_status.label[2])==640)
  row[#row+1]=string.format('relay=30:0+0 winders=%d+640000 worker=%g,%g:%d:6',storage.drive.energy,
    u.position.x,u.position.y,u.custom_status.label[2])
  local roles={}
  for _,g in ipairs(storage.ghosts) do roles[g.ghost_name]=true end
  assert(roles['tg-flume-loader'] and roles['tg-flume-collector'] and roles['tg-flume-pump'])
  assert(roles.pipe and #storage.plans[2].get_blueprint_entities()==21)
  return table.concat(row,' ')
end

script.on_event(defines.events.on_tick,function(event)
  local t,s=event.tick,game.surfaces[1]
  if t<2 then return end
  if t==2 then setup(s) end
  if t==90 then
    assert(s.find_entity('tg-brigade-drive',{4,24}).energy==0)
    storage.mid=assert(s.create_entity{name='tg-brigade-arm',position={10,24},force='player',direction=12,raise_built=true})
  end
  if not storage.fed and scene.bags(scene.ammo)==6 then
    storage.fed=t
    scene.stock(storage.src,ore,251);scene.stock(storage.src,crate,6)
    local slot=storage.src.get_inventory(defines.inventory.chest)[8]
    assert(slot.set_stack{name='tg-biter-worker'});slot.tags={hp=133,energy=9876}
    plan(s)
  end
  if not storage.start and storage.fed and storage.src.get_item_count(crate)<6 then storage.start=t end
  if storage.start and t==storage.start+450 then
    log('TG_LEDGER '..ledger(s));storage.saved=t;game.server_save('tg');log('TG_SAVED')
  elseif storage.saved and t==storage.saved+1 then
    profile();log('TG_REOPEN '..ledger(s))
    if cold then log('TG_DELIVERED legacy');script.finish_test(true) end
  end
  assert(t<2500,'setup stalled '..serpent.line{storage.fed,storage.start})
end)
