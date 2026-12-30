-- Expand actual one-product recipes at normal quality. Share intermediate yields.
local check=require('profile')
local plates={brigade={410,0},['red-48']={552,0},['tg-flume-pump']={345,18},['tg-flume-advanced-pump']={375,44},
  ['mag-4']={1567.4,959},['mag-8']={1998.2,1327},courier={36,0},['colony-1']={436.8,260.5},
  ['colony-3']={554.8,309.5},['colony-defense']={826.8,489.5},handling={56,6},
  pair={806.8,480},port={405,225},['robots-1']={520.8,263.5},
  ['robots-10']={843,458},['robots-44']={2035.2,1327}}
local function bill(id,parts)
  local raw={['tg-biter-egg']=0,['iron-plate']=0,['copper-plate']=0,wood=0,water=0,coal=0,lubricant=0,['petroleum-gas']=0,stone=0}
  local function expand(name,n)
    if raw[name] then raw[name]=raw[name]+n;return end
    local r=assert(game.forces.player.recipes[name],name)
    assert(#r.products==1 and r.products[1].name==name,name)
    local count=n/r.products[1].amount
    if name=='tg-flume-channel' then count=math.ceil(count) end
    for _,v in pairs(r.ingredients) do expand(v.name,count*v.amount) end
  end
  for name,n in pairs(parts) do expand(name,n) end
  log('TG_BILL '..id..' '..serpent.line(parts)..' => '..serpent.line(raw))
  local expected=plates[id]
  if expected then
    assert(math.abs(raw['iron-plate']-expected[1])<.001 and math.abs(raw['copper-plate']-expected[2])<.001,id)
  end
  return raw
end
script.on_init(function()
  check()
  for _,length in ipairs{24,48,60,80,100,200} do
    local b=bill('red-'..length,{['fast-transport-belt']=length})
    assert(b['iron-plate']==length*11.5 and b['copper-plate']==0)
  end
  bill('intake',{['offshore-pump']=1})
  bill('brigade',{['tg-brigade-crane']=5})
  bill('shared-storage',{['steel-chest']=2})
  for _,pump in ipairs{'tg-flume-pump','tg-flume-advanced-pump'} do
    bill(pump,{['tg-flume-channel']=207,
      ['tg-flume-crate']=52,[pump]=1,pipe=5,['offshore-pump']=1})
  end
  local steel=bill('steel-water',{['tg-flume-channel']=207,
    ['tg-flume-steel-crate']=52,['tg-flume-pump']=1,pipe=5,['offshore-pump']=1})
  assert(steel['iron-plate']==449 and steel['copper-plate']==18 and steel.wood==0)
  for _,name in ipairs{'tg-flume-channel','tg-flume-crate','tg-flume-steel-crate','tg-mag-rail','tg-biter-feed','transport-belt','fast-transport-belt'} do
    local r=game.forces.player.recipes[name]
    log('TG_YIELD '..name..' '..r.products[1].amount..' '..serpent.line(r.ingredients))
  end
  for _,n in ipairs{4,8} do
    bill('mag-'..n,{['tg-mag-rail']=114-n,['tg-mag-coil']=n,['tg-mag-station']=2,['tg-mag-shell']=1})
  end
  bill('courier',{['tg-beetle']=1,['tg-beetle-arrow']=2,['tg-beetle-loader']=1,['tg-beetle-unloader']=1,['tg-beetle-burner']=1})
  for _,n in ipairs{1,3} do
    local colony=bill('colony-'..n,{['tg-biter-nest']=1,['tg-biter-provider']=1,['tg-biter-requester']=n,['tg-biter-saddle']=1})
    assert(colony['tg-biter-egg']==2)
  end
  local defense=bill('colony-defense',{['tg-biter-nest']=2,['tg-biter-provider']=1,['tg-biter-requester']=3,['tg-biter-saddle']=1})
  assert(defense['tg-biter-egg']==4)
  assert(bill('belt-defense',{['transport-belt']=82})['iron-plate']==123)
  bill('handling',{inserter=4,['steel-chest']=1})
  bill('pair',{['tg-quantum-exchange-chamber']=2})
  bill('port',{roboport=1})
  for _,n in ipairs{1,10,44} do
    local boxes=n==10 and 2 or 1
    bill('robots-'..n,{roboport=n==44 and 2 or 1,['passive-provider-chest']=boxes,['requester-chest']=boxes,['logistic-robot']=n})
  end
  log('TG_SCENE_READY')
end)
script.on_event(defines.events.on_tick,function() log('TG_DELIVERED bills');script.finish_test(true) end)