local check=require('profile')
local cargo=require('__transportation-galore__.domesticated-cargo-biters.custody')
script.on_init(function() check();log('TG_SCENE_READY') end)
local function exercise()
  local f=game.forces.player
  local src,dst=game.create_inventory(30),game.create_inventory(30)
  local w={home={force=f}}
  local function take(name,n,expected,q)
    local j={src={inv=src},f={name=name,quality=q or 'normal'}}
    local got=cargo.pick(w,j,n)
    assert(got==expected,name..' '..got..' expected '..expected)
    return j
  end
  local function recover(n)
    assert(w.bag.get_item_count()==n)
    assert(cargo.empty(w.bag,dst) and dst.get_item_count()==n)
    assert(cargo.empty(w.bag,dst) and dst.get_item_count()==n)
    w.bag.destroy();w.bag=nil;dst.clear();src.clear()
  end
  local iron,ammo='iron-plate','firearm-magazine'
  local q=script.feature_flags.quality and 'uncommon' or 'normal'
  assert(not f.technologies['tg-biter-capacity'].researched)
  assert(src.insert{name=iron,count=30}==30 and src.insert{name='copper-plate',count=10,quality=q}==10)
  local a=take('copper-plate',10,10,q)
  local b=take(iron,30,14)
  assert(w.bag[1].quality.name==q and w.bag.weight==24000 and src.get_item_count()==16)
  assert(cargo.give(w,b,dst,14)==14 and cargo.give(w,b,dst,14)==0 and dst.get_item_count(iron)==14)
  assert(cargo.give(w,a,dst,10)==10 and w.bag.is_empty() and dst.get_item_count(a.f)==10)
  w.bag.destroy();w.bag=nil;dst.clear();src.clear()
  src.insert{name=ammo,count=18};src[1].ammo=3
  take(ammo,18,12);assert(w.bag.weight==120000 and src.get_item_count()==6)
  assert(w.bag[1].ammo==3 or src[1].ammo==3);recover(12)
  src[1].set_stack{name=ammo,count=1};src[1].ammo=3
  take(ammo,1,1);assert(w.bag[1].ammo==3)
  assert(cargo.empty(w.bag,dst) and dst[1].ammo==3 and src.is_empty());w.bag.destroy();w.bag=nil;dst.clear()
  src.insert{name=iron,count=13}
  for i=1,13 do take(iron,1,i<=12 and 1 or 0) end
  assert(src.get_item_count()==1);recover(12)
  src[1].set_stack{name='tg-biter-worker',count=1};src[1].tags={energy=315,hp=17}
  take('tg-biter-worker',1,1);assert(cargo.empty(w.bag,dst) and dst[1].tags.hp==17 and dst[1].tags.energy==315 and src.is_empty());dst.clear();w.bag.destroy();w.bag=nil
  src[1].set_stack{name='blueprint-book',count=1}
  local main=defines.inventory.item_main
  assert(src[1].get_inventory(main).insert{name='blueprint',count=1}==1)
  take('blueprint-book',1,1);assert(cargo.empty(w.bag,dst) and src.is_empty() and dst[1].get_inventory(main).get_item_count('blueprint')==1)
  dst.clear();w.bag.destroy();w.bag=nil
  src.insert{name='rocket-silo',count=2};src.insert{name=iron,count=1}
  take('rocket-silo',2,1);assert(w.bag.weight>120000);take(iron,1,0);assert(src.get_item_count()==2);recover(1)
  f.technologies['tg-biter-capacity'].researched=true
  src.insert{name=iron,count=50};take(iron,50,48);assert(src.get_item_count()==2);recover(48)
  src.insert{name=ammo,count=26};take(ammo,26,24);assert(w.bag.weight==240000 and src.get_item_count()==2);recover(24)
  if script.active_mods['space-age'] then
    src.insert{name='biter-egg',count=1};take('biter-egg',1,0);assert(not w.bag and src.get_item_count()==1)
    src.clear();src.insert{name='nutrients',count=5};src[1].spoil_tick=game.tick+90
    local deadline=src[1].spoil_tick
    local j=take('nutrients',5,5);assert(w.bag[1].spoil_tick==deadline)
    storage.w,storage.j,storage.dst=w,j,dst
  else dst.destroy() end
  src.destroy()
  log('TG_SADDLE 24/48 count, 120/240 kg, slots=12, overweight, mixed, tags, book, ammo')
end
script.on_event(defines.events.on_tick,function(e)
  if e.tick==2 then exercise() end
  if e.tick==120 then
    if storage.w then
      local w,j,d=storage.w,storage.j,storage.dst
      assert(cargo.held(w,j)==0 and cargo.give(w,j,d,5)==0)
      assert(cargo.give(w,j,d)==5 and cargo.give(w,j,d)==0 and d.get_item_count('spoilage')==5 and w.bag.is_empty())
      w.bag.destroy();d.destroy()
    end
    log('TG_DELIVERED saddle');script.finish_test(true)
  end
end)