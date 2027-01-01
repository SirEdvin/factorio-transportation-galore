-- Same factory and tick window in every case. Only the active lanes receive iron.
local case=require('case')
local function api(k,...) return remote.call('tg-mimic-test',k,...) end
local iron,gear='iron-plate','iron-gear-wheel'
local built=case~='disabled' and case~='absent' and case~='baseline'
local active=case=='active'
local blocked=case=='blocked'
require('courier-scene').prepare(58,54)
local function put(name,x,y,d)
  return (assert(game.surfaces[1].create_entity{name=name,position={x+.5,y+.5},direction=d,force='player',raise_built=true}))
end
local function lane(i)
  local y=i*10
  local a={src=put('iron-chest',6,y),load=put('inserter',7,y,12),unload=put('inserter',33,y,12),
    machine=put('assembling-machine-1',35,y),drain=put('inserter',37,y,12),sink=put('iron-chest',38,y)}
  a.machine.set_recipe(gear)
  for _,x in ipairs{4,38} do put('substation',x,y+4);put('electric-energy-interface',x+3,y+4) end
  if built then
    local start,finish='In'..i,'Out'..i
    a.home=put('tg-mimic-bay',8,y);a.dest=put('tg-mimic-bay',32,y)
    api('name',a.home,start);api('name',a.dest,finish)
    local chest=put('tg-cargo-mimic',8,y);a.id=api('visitor',chest)
    local function rule(name,op,n)
      return {name=name,conditions={{left={name=iron,type='item'},op=op,right=n}}}
    end
    api('program',a.id,{rule(finish,'≥',10),rule(start,'=',0)})
    if blocked then
      for dx=-2,2 do for dy=-2,2 do
        if math.max(math.abs(dx),math.abs(dy))==2 and not (dx==-2 and dy==0) then put('stone-wall',8+dx,y+dy) end
      end end
      assert(chest.insert{name=iron,count=10}==10)
    end
    if case~='manual' then api('mode',a.id,true) end
    if active then assert(a.src.insert{name=iron,count=200}==200) end
  end
  return a
end
script.on_nth_tick(120,function(event)
  local t=event.tick
  if t==120 then
    assert(settings.startup['tg-enable-cargo-mimics'].value==(case~='disabled' and case~='baseline'))
    if built then game.forces.player.technologies['tg-cargo-mimics'].researched=true end
    storage.rows={}
    for i=1,4 do storage.rows[i]=lane(i) end
  elseif t==3000 or t==9000 then
    assert(api('dormant')==(not built or case=='manual'))
    local total=0
    for _,a in ipairs(storage.rows) do
      local n=a.machine.products_finished
      if t==3000 then a.before=n else
        assert((n>a.before)==active and a.sink.get_item_count(gear)<=n,n)
        total=total+n-a.before
        if blocked then
          local v=api('state',a.id);assert(v.pack and v.pack.get_item_count(iron)==10 and v.status=='blocked',v.status)
        end
      end
    end
    if t==9000 then
      log('TG_BENCH_OK '..case..' gears='..total)
      if script.test_arg then
        for _,a in ipairs(storage.rows) do
          local v=api('state',a.id);assert(v.entity.destroy{raise_destroy=true})
          assert(a.home.destroy{raise_destroy=true});assert(a.dest.destroy{raise_destroy=true})
        end
      end
    end
  elseif t==9240 and script.test_arg then
    assert(api('dormant'));log('TG_DRAINED '..case);script.finish_test(true)
  end
end)
