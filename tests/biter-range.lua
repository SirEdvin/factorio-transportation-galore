local scene=require('biter-scene')
local ammo,feed,row=scene.ammo,scene.feed,scene.row
scene.prepare(1300,78)
local function lane(y,ordered,kind)
  local name=kind=='heavy' and 'rocket-silo' or ammo
  local count=name==ammo and 12 or 1
  local route=ordered and {row(3,'loader',name,count),row(5,'unloader',name,count)} or nil
  -- Both branches of the fork are 3-4-5 triangles. The home trough is on the return branch.
  local n=scene.stamp({{'nest',-3.5,y+1.5,{2}},{'trough',0,y+2,{1,3,4}},
    {'loader',0,y-4,{2,4}},{'loader',4,y-1,{2,3,5}},
    {'unloader',kind=='far' and 1280 or 1279,y-1,{4},{item=scene.item(name),target=count}}},route,ordered)
  local slot=n[1].get_inventory(defines.inventory.chest)[1]
  assert(slot.set_stack{name='tg-biter-worker'});slot.tags={hp=150,energy=380} -- 3.5 + 6 empty tiles
  scene.stock(n[3],name,count)
  if kind~='empty' then scene.stock(n[2],feed,kind=='three' and 3 or 8) end
  return {n=n,y=y,kind=kind,name=name,count=count}
end
local function inspect(l,t,s)
  local n,y=l.n,l.y
  if l.kind=='three' and t==1200 then
    assert(n[2].get_item_count()==3 and n[3].get_item_count()==12)
    scene.stock(n[2],feed,5);l.kind='exact'
  end
  if l.kind~='exact' then
    assert(n[3].get_item_count(l.name)==l.count and n[5].get_item_count()==0,l.kind)
    return
  end
  if not l.u then
    l.u=s.find_entities_filtered{name='tg-cargo-biter',area={{-6,y-5},{7,y+5}}}[1]
    assert(l.u or t<1800,'no dispatch')
  end
  local u=l.u
  if not u or not u.valid then return end
  local x,j=u.position.x,tonumber(u.custom_status.label[2])
  if not l.pick and n[3].get_item_count()==0 then
    assert(j==128000 and u.health==150 and n[2].get_item_count()==4,serpent.line{j,u.health,x})
    l.pick=t;log('TG_PICK '..t..' '..j)
  end
  if x>20 and x<1260 and not u.disabled_by_script then
    assert(u.speed>.025,'exhausted travel '..u.speed)
  end
  if not l.drop and n[5].get_item_count()>0 then
    assert(l.pick and j==51200 and x>1278 and n[5].get_item_count(ammo)==12,serpent.line{j,x,t})
    l.drop=t;log('TG_DROP '..t..' '..j)
  end
  if l.drop and not l.back and j==0 then
    assert(x<1 and n[2].get_item_count()==4)
    l.back=t;log('TG_RETURN '..t..' '..j)
  end
  if l.back and not l.fed and n[2].get_item_count()==0 then
    assert(j==128000);l.fed=t
  end
end
script.on_event(defines.events.on_tick,function(e)
  local t,s=e.tick,game.surfaces[1]
  if t<2 then return end
  if t==2 then
    game.get_player(1).teleport({-25,-25});storage.lanes={}
    for i,kind in ipairs{'exact','far','heavy','three','empty'} do
      for _,sign in ipairs{-1,1} do
        table.insert(storage.lanes,lane(sign*i*14,sign==1,kind))
      end
    end
    local n=scene.stamp({{'nest',-7.5,-1.5,{2}},{'trough',-4,-1,{1,3}},
      {'loader',0,-1,{2,4}},{'unloader',1275,-1,{3},{item=scene.item(ammo),target=12}}})
    storage.outpost=n;scene.hatch(n[1],1);scene.stock(n[2],feed,12);scene.stock(n[3],ammo,12)
  end
  if t%12~=0 then return end
  for _,l in ipairs(storage.lanes) do inspect(l,t,s) end
  local n=storage.outpost
  if n[4].get_item_count(ammo)==12 and not storage.first then
    assert(n[2].get_item_count(feed)==8 and n[3].get_item_count()==0)
    storage.first=t
  end
  if storage.first and not storage.repeat_at and n[2].get_item_count(feed)==4 then
    assert(n[4].remove_item{name=ammo,count=12}==12)
    scene.stock(n[3],ammo,12);storage.repeat_at=t
  end
  if storage.repeat_at and n[4].get_item_count(ammo)==12 then
    assert(n[3].get_item_count()==0 and scene.bags(ammo)==0)
    for _,l in ipairs(storage.lanes) do
      if l.kind=='exact' then assert(l.fed and not l.u.valid and l.n[5].get_item_count(ammo)==12) end
    end
    if s.count_entities_filtered{name='tg-cargo-biter'}==0 then
      assert(n[2].get_item_count(feed)==3,n[2].get_item_count(feed))
      log('TG_DELIVERED both modes, two outpost rounds '..storage.first..' '..storage.repeat_at..' '..t)
      script.finish_test(true)
    end
  end
  assert(t<165000,serpent.line{storage.first,storage.repeat_at,n[2].get_item_count(),n[4].get_item_count()})
end)
