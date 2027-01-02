-- Save while both fleets own native commands. No simulation edits on load.
local colony=require('biter-scene')
local check=require('profile')
local first=require('case')
local cold
colony.prepare(370,32)
script.on_load(function() cold=storage.saved end)
local function api(key,...) return remote.call('tg-mimic-test',key,...) end
local function put(name,x)
  return (assert(game.surfaces[1].create_entity{name=name,position={x+.5,16.5},force='player',raise_built=true},name))
end
local function setup()
  game.speed=5
  game.forces.player.technologies['tg-cargo-mimics'].researched=true
  local n=colony.stamp{{'nest',.5,.5},{'provider',10,1},{'requester',16,1,{requests={colony.request('iron-plate',20)}}}}
  colony.hatch(n[1],1);colony.stock(n[1],colony.feed,4);colony.stock(n[2],'iron-plate',20)
  storage.nest,storage.src,storage.dst=n[1],n[2],n[3]
  local a,b=put('tg-mimic-bay',1),put('tg-mimic-bay',first=='biters' and 351 or 22)
  api('name',a,'Supply');api('name',b,'Mill');storage.b=b
  local e=put('tg-cargo-mimic',1);storage.id=api('visitor',e)
  assert(e.insert{name='copper-plate',count=17}==17)
end
script.on_event(defines.events.on_tick,function(event)
  local t=event.tick
  if t<2 then return end
  if t==2 then setup() end
  if storage.saved and not cold then return end
  local a,b=api('listeners')
  if not cold then
    assert(t<4000,'worker did not launch')
    if a and not storage.sent then
      api('send',storage.id,'Mill');storage.sent=t
    elseif storage.sent then
      local v=api('state',storage.id)
      assert(a and b and v.entity.commandable.has_command and v.pack.get_item_count()==17)
      assert(v.booked==storage.b)
      -- Wait for travel, not a fixed tick that can fall during unfolding.
      if v.entity.position.x<=2.5 then return end
      local worker=assert(game.surfaces[1].find_entities_filtered{name='tg-cargo-biter'}[1])
      assert(worker.commandable.has_command)
      storage.saved=t;game.server_save('tg');log('TG_SAVED '..first)
    end
    return
  end
  if not storage.resumed then
    check();assert(a and b and t>cold,'both subscriptions must survive reload')
    storage.resumed=true;log('TG_BOTH '..t)
  end
  local v=api('state',storage.id)
  local home=storage.nest.get_item_count('tg-biter-worker')==1
  local delivered=storage.dst.get_item_count('iron-plate')
  if home and delivered==20 and b or v.bay and a then
    local done=home and 'biters' or 'mimics'
    assert(done==first,done..' finished before '..first)
    if not storage.one then log('TG_FIRST '..done..' '..t);storage.one=true end
  end
  if home and v.bay and delivered==20 then
    assert(storage.one and not a and not b and v.bay==storage.b and not v.pack)
    assert(v.entity.get_item_count('copper-plate')==17 and api('visitor',v.entity)==storage.id)
    assert(storage.src.get_item_count()==0 and colony.bags('iron-plate')==0)
    assert(game.surfaces[1].count_entities_filtered{name={'tg-mimic-pack','tg-mimic-walker','tg-cargo-biter'}}==0)
    log('TG_DELIVERED '..first..' '..t);script.finish_test(true)
  end
  assert(t-cold<4400,serpent.line{a,b,v.status,delivered,home})
end)
