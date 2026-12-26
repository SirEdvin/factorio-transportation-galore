local scene=require('brigade-scene')
local make,crane=scene.make,scene.crane
local profile=require('profile')
local steam,check,near=scene.steam,scene.check,scene.near
local iron='iron-plate'
local left,right={f=-5.5,r=.5},{f=5.5,r=.5}
local function chest(x,y,count)
  local c=make('steel-chest',x,y)
  if count then assert(c.insert{name=iron,count=count}==count) end
  return c
end
local function setup()
  if game.get_player(1) then game.get_player(1).teleport({-12,-12}) end
  game.speed=4
  local a=crane(0,0,{f=-4.5,r=3.5},{f=4.5,r=-3.5})
  storage.a=a
  a.src=chest(-4.5,3.5,45);a.dst=chest(4.5,-3.5)
  chest(-2.5,1.5,17)
  local out=crane(0,10,{f=-4.5,r=4.5},right)
  out.src=chest(-4.5,14.5,7);storage.out=out
  local hot=crane(0,20,left,right);storage.hot=hot
  hot.src=make('storage-tank',-5.5,20.5);hot.dst=make('chemical-plant',5.5,20.5)
  hot.dst.disabled_by_script=true;hot.dst.set_recipe('tg-probe-steam')
  for i=1,hot.dst.fluids_count do
    local f=hot.dst.get_fluid_filter(i)
    if f and f.name=='steam' then hot.k=i end
  end
  assert(hot.k);hot.cap=hot.dst.get_fluid_capacity(hot.k)
  near(hot.src.add_fluid(1,steam(50,421.25)),50)
  local stale=crane(0,30,left,right);storage.stale=stale
  stale.src=chest(-5.5,30.5,11);stale.dst=chest(5.5,30.5)
  local recipe=crane(0,40,left,right);storage.recipe=recipe
  recipe.src=chest(-5.5,40.5,12);recipe.dst=make('assembling-machine-2',5.5,40.5)
  recipe.dst.disabled_by_script=true;recipe.dst.set_recipe('iron-gear-wheel')
  local b=crane(20,0,left);local c=crane(26,0,nil,right)
  storage.b,storage.c=b,c
  b.src=make('storage-tank',14.5,.5);c.dst=make('storage-tank',31.5,.5)
  near(b.src.add_fluid(1,steam(50,421.25)),50)
  local missing=crane(20,10,left,right);storage.missing=missing
  missing.src=chest(14.5,10.5,22)
  local partial=crane(20,20,left,right);storage.partial=partial
  partial.src=chest(14.5,20.5,30);partial.dst=chest(25.5,20.5,95)
  partial.dst.get_inventory(defines.inventory.chest).set_bar(2)
  for _,n in ipairs{a,out,hot,stale,recipe,b,c,missing,partial} do assert(not n.drive.electric_network_id) end
end
local function count(name)
  local total=0
  for _,o in pairs(rendering.get_all_objects('transportation-galore')) do
    if o.type=='sprite' and o.visible and o.sprite=='tg-brigade-reach-'..name then total=total+1 end
  end
  return total
end
local function at(name,x,y)
  for _,o in pairs(rendering.get_all_objects('transportation-galore')) do
    if o.type=='sprite' and o.visible and o.sprite=='tg-brigade-reach-'..name then
      local p=o.target.position
      if math.abs(p.x-x)<.05 and math.abs(p.y-y)<.05 then return end
    end
  end
  error(serpent.line{name,x,y})
end
script.on_event(defines.events.on_tick,function(event)
  local t=event.tick
  if t<2 or storage.done then return end
  if t==2 then profile();setup() end
  local a,b,c,h=storage.a,storage.b,storage.c,storage.hot
  local r,s,m,p=storage.recipe,storage.stale,storage.missing,storage.partial
  assert(a.src.get_item_count()+a.bucket.get_item_count()+a.dst.get_item_count()==45)
  assert(storage.out.drive.energy==20000 and storage.out.src.get_item_count()==7)
  if t==61 then
    assert(a.src.get_item_count()==15 and a.bucket.get_item_count()==30 and a.drive.energy==10000)
    at('bundle',-4.5,2.74);at('liquid',-5.5,19.74)
  elseif t==87 then
    assert(r.drive.energy==0 and s.drive.energy==0 and h.drive.energy==0 and m.drive.energy==10000)
    assert(s.dst.destroy());s.dst=chest(5.5,30.5)
    r.dst.set_recipe('iron-stick')
    near(h.dst.add_fluid(h.k,steam(h.cap-7.5,421.25)),h.cap-7.5)
  elseif t==101 then
    assert(a.dst.get_item_count()==30 and a.drive.energy==0)
    assert(r.bucket.get_item_count()==12 and r.dst.get_item_count()==0)
    assert(s.bucket.get_item_count()==11 and s.dst.get_item_count()==0)
    assert(b.drive.energy==0 and c.drive.energy==10000)
    assert(p.dst.get_item_count()==100 and p.bucket.get_item_count()==25)
    check(h.dst.get_fluid(h.k),h.cap,421.25)
    at('liquid',23,-.41);assert(count('jet')==2)
  elseif t==141 then
    check(c.dst.get_fluid(1),50,421.25);assert(c.drive.energy==0)
    assert(not b.src.get_fluid(1) and not h.src.get_fluid(1))
    for _,v in ipairs{r,s,p,h,a} do v.drive.energy=20000 end
  elseif t==300 then
    assert(p.drive.energy==20000 and h.drive.energy==20000 and m.drive.energy==10000)
    assert(p.dst.remove_item{name=iron,count=30}==30)
    check(h.dst.remove_fluid(h.k,50),50,421.25)
    m.dst=chest(25.5,10.5)
  elseif t==610 then
    assert(r.dst.get_item_count(iron)==12 and s.dst.get_item_count(iron)==11)
    assert(a.dst.get_item_count()==45 and a.drive.energy==0 and m.dst.get_item_count()==22)
    assert(p.dst.get_item_count()==95 and p.bucket.get_item_count()==0 and p.drive.energy==10000)
    check(h.dst.get_fluid(h.k),h.cap-7.5,421.25);assert(h.drive.energy==10000)
    assert(count('liquid')==0 and count('bundle')==0)
    log('TG_DELIVERED direct, relay, stale, partial, missing, diagonal, 421.25 C')
    storage.done=true
    if script.test_arg then script.finish_test(true) else game.server_save('tg');log('TG_SAVED') end
  end
  if t==94 or t==107 then
    if game.is_multiplayer() then game.server_save(t==94 and 'before' or 'after') end
  end
  if t%10==1 then
    log('TG_TRACE '..table.concat({t,a.src.get_item_count(),a.bucket.get_item_count(),a.dst.get_item_count(),
      b.drive.energy,c.drive.energy,h.drive.energy,h.dst.get_fluid_count('steam'),count('liquid'),count('bundle')},' '))
  end
end)
