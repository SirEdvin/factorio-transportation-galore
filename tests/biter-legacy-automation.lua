local scene=require('biter-scene')
local profile=require('profile')
local place=require('flume-scene')
local crane=require('brigade-scene').crane
local take={service='pickup',side=3,use_filters=true,filters={{name='iron-ore'}}}
local put={service='delivery',side=3}
local pump={target=5}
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
    local tag=e==storage.pump and pump or e==storage.take and take or e==storage.put and put
    if tag then bp.set_blueprint_entity_tag(i,'tg_flume',tag) end
  end
  storage.export=bp.export_stack()
  helpers.write_file('loop.txt',storage.export,false,0)
  assert(inv[2].import_stack(storage.export)==0)
  storage.plans=inv
  storage.ghosts=inv[2].build_blueprint{surface=s,force='player',position={20,10},raise_built=true}
  assert(#storage.ghosts==21,serpent.line{#inv[2].get_blueprint_entities(),#storage.ghosts})
end

local function setup(s)
  game.speed=6
  game.forces.player.chart(s,{{-8,-4},{36,20}})
  game.forces.player.technologies['tg-hydraulic-flumes'].researched=true
  local function at(name,x,y,d)
    return assert(s.create_entity{name=name,force='player',position={x,y},direction=d or 0,raise_built=true})
  end
  at('electric-energy-interface',-5,5);at('substation',0,5)
  storage.src=at('steel-chest',1.5,-.5);storage.dst=at('steel-chest',6.5,3.5)
  storage.dst.get_inventory(defines.inventory.chest).set_bar(9)
  for x=0,8 do
    local a=place(s,'player',x,0,x==8 and 8 or 4,'channel',x==1 and take or nil)
    local b=place(s,'player',x,2,x==0 and 0 or 12,'channel',x==6 and put or nil)
    if x==1 then storage.take=a elseif x==6 then storage.put=b end
  end
  place(s,'player',8,1,8)
  storage.pump,storage.reserve=place(s,'player',0,1,0,'pump',pump)
  assert(at('pipe',-.5,1.5).add_fluid_segment_fluid(1,{name='water',amount=160})==160)
  scene.stock(storage.dst,'copper-plate',700);scene.stock(storage.dst,ore,43)
  storage.burner=at('tg-beetle-burner',-15.5,6.5,4)
  at('tg-beetle-electric',-12.5,6.5,4)
  storage.drive=s.find_entity('tg-beetle-drive',{-12.5,6.5});storage.drive.energy=234567
  local source=at('steel-chest',-.5,24.5);scene.stock(source,'iron-plate',30)
  storage.sink=at('steel-chest',20.5,24.5)
  storage.a=crane(4,24,{f=-4.5,r=.5},{f=12,r=0,peer=true})
  storage.b=crane(16,24,{f=-12,r=0,peer=true},{f=4.5,r=.5})
  storage.b.drive.energy=10000
  local n=scene.stamp({{'nest',-31.5,-17.5,{2}},{'trough',-28,-17,{1,3}},
    {'loader',-24,-17,{2,4}},{'unloader',26,-17,{3},{item=scene.item(scene.ammo),target=6}}})
  scene.stock(n[3],scene.ammo,6);scene.stock(n[2],scene.feed,4);scene.hatch(n[1],1)
end

local function ledger(s)
  local a,b=storage.src,storage.dst
  local boats=s.find_entities_filtered{name='tg-flume-float'}
  table.sort(boats,function(x,y) return x.unit_number<y.unit_number end)
  assert(#boats==5 and storage.reserve.get_item_count(crate)==1 and a.get_item_count(ore)==11)
  assert(b.get_item_count(ore)==50 and b.get_item_count('copper-plate')==700)
  local tag=a.get_inventory(defines.inventory.chest)[8].tags
  assert(tag.hp==133 and tag.energy==9876)
  local row={game.tick,'take=11+1','put=50+700',tag.hp,tag.energy}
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
  assert(storage.drive.energy==234567 and tonumber(storage.burner.custom_status.label[2])==640,
    serpent.line{game.tick,storage.start,storage.drive.energy,storage.burner.custom_status})
  row[#row+1]=string.format('relay=30:0+0 winders=%d+640000 worker=%g,%g:%d:6',storage.drive.energy,
    u.position.x,u.position.y,u.custom_status.label[2])
  local roles={}
  for _,g in ipairs(storage.ghosts) do roles[g.ghost_name]=true end
  assert(roles['tg-flume-channel'] and roles['tg-flume-pump'])
  assert(storage.b.bucket.get_item_count()==0 and storage.sink.get_item_count()==0)
  assert(roles.pipe and #storage.plans[2].get_blueprint_entities()==21)
  return table.concat(row,' ')
end

script.on_event(defines.events.on_tick,function(event)
  local t,s=event.tick,game.surfaces[1]
  if t<2 then return end
  if t==2 then setup(s) end
  if t==90 then
    assert(s.find_entity('tg-brigade-drive',{4,24}).energy==0)
    storage.mid=crane(10,24,nil,nil).e
  end
  if not storage.fed and scene.bags(scene.ammo)==6 then
    storage.fed=t
    scene.stock(storage.src,ore,251);scene.stock(storage.reserve,crate,6)
    local slot=storage.src.get_inventory(defines.inventory.chest)[8]
    assert(slot.set_stack{name='tg-biter-worker'});slot.tags={hp=133,energy=9876}
    plan(s)
  end
  if not storage.start and storage.fed and storage.reserve.get_item_count(crate)<6 then storage.start=t end
  -- Fund the current flywheel for 32 charge steps so the saved 640 kJ matches the old ledger.
  if storage.start and t==storage.start+24 then scene.stock(storage.burner,'coal',2) end
  if storage.start and not storage.saved and t>storage.start+470 and t%2==1 then
    local boats=s.find_entities_filtered{name='tg-flume-float'}
    table.sort(boats,function(x,y) return x.unit_number<y.unit_number end)
    local p=boats[4] and boats[4].position
    if not p or not (p.x>8.1 and p.x<8.3 and p.y>.5 and p.y<.625) then assert(t<2400);return end
    log('TG_LEDGER '..ledger(s));storage.saved=t;game.server_save('tg');log('TG_SAVED')
  elseif storage.saved and t==storage.saved+1 then
    profile();log('TG_REOPEN '..ledger(s))
    if cold then log('TG_DELIVERED automation');script.finish_test(true) end
  end
  assert(t<2500,'setup stalled '..serpent.line{storage.fed,storage.start})
end)
