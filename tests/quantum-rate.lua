-- Exercise the packaged transfer code with native chamber slots before enabling routing.
local check=require('profile')
local cargo=require('__transportation-galore__.quantum-exchange.cargo')
local X=require('__transportation-galore__.quantum-exchange.exchange')
local age=script.active_mods['space-age']
local iron,copper,weight='iron-plate','copper-plate','tg-counterweight'
local chamber='tg-quantum-exchange-chamber'
script.on_init(function() check();log('TG_SCENE_READY') end)
local function endpoint(s,x,quality)
  s.request_to_generate_chunks({x,0},1);s.force_generate_chunk_requests()
  local e=assert(s.create_entity{name=chamber,force='player',position={x+.5,.5},quality=quality,raise_built=true})
  local bank=assert(s.find_entities_filtered{name='tg-quantum-bank',position=e.position}[1])
  log('TG_BANK '..bank.quality.name..' '..bank.electric_buffer_size..' '..bank.input_flow_limit)
  assert(not bank.electric_network_id and bank.electric_buffer_size==10000000)
  return {entity=e,bank=bank,inv=e.get_inventory(defines.inventory.chest),credit=0,armed=true,cfg={mass=0}}
end
local function load(n,item,count)
  n.inv.clear();n.credit=0;n.bank.energy=10000000;n.armed=true
  assert(n.inv.insert{name=item,count=count}==count)
end
local function trade(a,b,left,right)
  local beforeA,beforeB=a.bank.energy+a.credit,b.bank.energy+b.credit
  local x,y=X.step({due=game.tick},a,b)
  assert(x=='success' and y==x,x..'/'..y)
  local spentA,spentB=beforeA-a.bank.energy-a.credit,beforeB-b.bank.energy-b.credit
  assert(spentA==left and spentB==right,spentA..'/'..spentB..' expected '..left..'/'..right)
end
local function tariff(a,b)
  for _,row in ipairs{{400,4000000},{395,4500000},{390,5000000},{385,5500000},
      {380,6000000},{375,7000000},{370,8000000},{365,10000000},{360,12000000}} do
    load(a,iron,400);load(b,copper,row[1])
    if row[2]>10000000 then
      assert(X.step({},a,b)=='funding' and a.credit==2000000 and b.credit==2000000)
      a.bank.energy=10000000
      assert(X.step({},a,b)=='partner-funding' and a.inv.get_item_count(iron)==400)
      b.bank.energy=10000000
    end
    trade(a,b,row[2],row[2]);assert(a.inv.get_item_count(copper)==row[1] and b.inv.get_item_count(iron)==400)
    log('TG_PRICE '..row[1]..'/400 '..row[2])
  end
  load(a,iron,400);load(b,copper,359)
  assert(X.step({},a,b)=='balance' and a.bank.energy==10000000 and b.bank.energy==10000000)
  load(a,weight,9);load(b,weight,9);assert(a.inv.insert{name=iron,count=10}==10)
  local pair={}
  assert(X.step(pair,a,b)=='funding' and a.credit==2000000 and b.credit==2000000)
  a.bank.energy=10000000;b.bank.energy=10000000
  assert(X.step(pair,a,b)=='sync');pair.due=game.tick
  assert(a.inv.insert{name=iron,count=1}==1 and X.step(pair,a,b)=='balance' and not pair.due)
  assert(a.inv.remove{name=iron,count=1}==1 and X.step(pair,a,b)=='sync' and pair.due==game.tick+180)
  trade(a,b,12000000,12000000)
  assert(a.inv.get_item_count(weight)==9 and b.inv.get_item_count(weight)==9 and b.inv.get_item_count(iron)==10)
end
local function reversible(a,b)
  local planetary=a.entity.surface~=b.entity.surface
  a.cfg.planetary,b.cfg.planetary=planetary,planetary
  load(a,weight,55);load(b,weight,55)
  for i,n in ipairs{a,b} do
    local inv=n.inv
    assert(inv[2].set_stack{name='firearm-magazine',count=1,quality=i==2 and age and 'uncommon' or 'normal'})
    inv[2].ammo=i+1
    assert(inv[4].set_stack{name='tg-biter-worker',count=1});inv[4].tags={origin=i}
    assert(inv[8].set_stack{name='blueprint-book',count=1})
    assert(inv[8].get_inventory(defines.inventory.item_main).insert{name='blueprint',count=i}==i)
    assert(inv.weight>500000)
  end
  local function verify(n,i)
    local inv=n.inv
    assert(inv[1].name==weight and inv[1].count==55 and inv[2].ammo==i+1)
    assert(inv[2].quality.name==(i==2 and age and 'uncommon' or 'normal'))
    assert(inv[4].tags.origin==i and inv[8].get_inventory(defines.inventory.item_main).get_item_count()==i)
    assert(inv.get_item_count()==58)
  end
  -- Obstruct one destination after a real prefix has moved, without a production fault hook.
  local inv=a.inv
  local obstruction=game.create_inventory(1);obstruction.insert{name=iron,count=1}
  local blocked=false
  a.inv=setmetatable({},{__len=function() return #inv end,__index=function(_,k)
    if k==4 and not inv[4].valid_for_read and inv[2].valid_for_read then
      assert(not b.inv[2].valid_for_read);blocked=true;return obstruction[1]
    end
    return inv[k]
  end})
  assert(X.step({due=game.tick},a,b)=='fault' and blocked)
  a.inv=inv;obstruction.destroy();verify(a,1);verify(b,2)
  assert(a.armed and b.armed and a.bank.energy==10000000 and b.bank.energy==10000000)
  assert(not a.recharge and not b.recharge)
  local retry={}
  assert(X.step(retry,a,b)=='sync' and retry.due==game.tick+180)
  trade(a,b,4000000,4000000);verify(a,2);verify(b,1)
  if planetary then
    assert(a.recharge==game.tick+18000 and b.recharge==a.recharge)
    a.armed,b.armed=true,true
    assert(X.step({},a,b)=='recharge')
    -- Reverse the native slots directly; this is not a second dispatch.
    assert(cargo.exchange(a.inv,b.inv));verify(a,1);verify(b,2)
    log('TG_ROLLBACK planetary retry qualified, paid once')
    return
  end
  a.armed,b.armed=true,true
  trade(a,b,4000000,4000000);verify(a,1);verify(b,2)
  a.armed,b.armed=true,true
  a.bank.energy,b.bank.energy=4000000,4000000
  local pair={};assert(X.step(pair,a,b)=='sync');b.inv.clear()
  assert(X.step(pair,a,b)=='partner' and not pair.due and a.bank.energy==4000000)
  log('TG_ROLLBACK '..b.entity.surface.name..' prefix restored, interrupted sync')
end
local function tune(s,x,frequency)
  local g=assert(s.create_entity{name='entity-ghost',inner_name=chamber,force='player',position={x+.5,10.5},
    tags={tg_quantum={frequency=frequency}}})
  local _,e=g.revive{raise_revive=true};assert(e)
  local bank=assert(s.find_entity('tg-quantum-bank',e.position));bank.energy=10000000
  return {e=e,bank=bank}
end
script.on_event(defines.events.on_tick,function(event)
  local t=event.tick
  if t==2 then
    check()
    local s=game.surfaces[1]
    local a,b,far=endpoint(s,-10),endpoint(s,0),endpoint(s,110)
    tariff(a,b)
    for _,other in ipairs{b,far} do for _,count in ipairs{10,100} do
      load(a,iron,count);load(other,copper,count);trade(a,other,4000000,4000000)
    end end
    if age then
      local v=endpoint(game.planets.vulcanus.create_surface(),-10)
      assert(a.entity.surface.planet.name=='nauvis' and v.entity.surface.planet.name=='vulcanus')
      reversible(endpoint(s,-20),v)
    end
    reversible(a,b)
    local q=endpoint(s,25,age and 'legendary' or 'normal')
    load(q,iron,100);load(b,copper,100);trade(q,b,age and 3000000 or 4000000,4000000)
    storage.bank=q.bank;q.bank.energy=0
    s.create_entity{name='substation',position={29,0},force='player'}
    s.create_entity{name='electric-energy-interface',position={32,0},force='player'}
    storage.rate=1000000*q.entity.quality.default_multiplier/60
    storage.a,storage.b=tune(s,-10,427),tune(s,0,427)
    assert(storage.a.e.insert{name=iron,count=100}==100 and storage.b.e.insert{name=copper,count=90}==90)
  elseif t==20 then storage.initial=storage.bank.energy
  elseif t==40 then
    local rate=(storage.bank.energy-storage.initial)/20
    assert(math.abs(rate-storage.rate)<.01,rate..' expected '..storage.rate)
    log('TG_RATE '..rate)
    local a,b=storage.a,storage.b
    assert(a.bank.energy==8000000 and b.bank.energy==8000000)
    a.bank.energy,b.bank.energy=10000000,10000000
    assert(a.e.remove_item{name=iron,count=100}==100 and a.e.destroy{raise_destroy=true})
  elseif t==70 then
    assert(storage.b.e.custom_status.label[1]=='tg-q.alone' and storage.b.bank.energy==10000000)
    storage.a=tune(game.surfaces[1],-10,427)
    assert(storage.a.e.insert{name=iron,count=100}==100)
  elseif t==290 then
    for _,n in ipairs{storage.a,storage.b} do
      assert(n.bank.energy==8000000 and n.e.custom_status.label[1]=='tg-q.funding')
    end
    assert(storage.a.e.get_item_count(iron)==100 and storage.b.e.get_item_count(copper)==90)
    log('TG_DELIVERED tariff, rollback, replacement forfeits excess');script.finish_test(true)
  end
end)
