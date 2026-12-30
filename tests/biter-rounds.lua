local scene=require('biter-scene')
scene.prepare()
local ammo,iron,feed=scene.ammo,scene.iron,scene.feed
local function factory(s)
  local function make(name,x,y,d)
    return assert(s.create_entity{name=name,position={x,y},force='player',direction=d or 0,create_build_effect_smoke=false})
  end
  for x=-14,13 do make('transport-belt',x+.5,-.5,4) end
  for _,y in ipairs{-5,5} do
    make('assembling-machine-2',13.5,y-1.5).set_recipe('iron-gear-wheel')
    make('substation',17,y-1);make('electric-energy-interface',20,y-1)
    make('inserter',11.5,y-1.5,12)
  end
  for _,p in pairs(game.connected_players) do p.teleport({-2,8});p.zoom=1 end
end
local function capture(t,s)
  local function shot(name,alt)
    game.take_screenshot{surface=s,position={1,-1},resolution={992,544},zoom=1,path=name..'.png',
      show_gui=false,show_entity_info=alt,force_render=true,hide_clouds=true}
  end
  if t==120 then shot('idle',false) end
  if t==770 then shot('working',false);shot('alt',true) end
  if t>=540 and t<=1800 and t%2==0 then shot(string.format('%03d',(t-540)/2),false) end
end
local function inspect(l,t)
  local n=l.n
  local units=game.surfaces[1].find_entities_filtered{name='tg-cargo-biter',area={{-14,l.y-2},{12,l.y+3}}}
  local u=units[1];assert(#units<=1)
  if u then
    assert(not l.rest and (not l.u or u==l.u));l.u=u
    assert(tonumber(u.custom_status.label[2])>=0)
  end
  local a,b,c=n[3].get_item_count(),n[4].get_item_count(),n[5].get_item_count()
  local loaded=n[2].get_item_count()==0
  if loaded and not l.load then
    assert(a+b+c==0 and u and math.abs(u.position.x+3)<1)
    l.load=t;l.speed=u.speed
    local caption=u.custom_status.label[3]
    assert(caption:find(ammo,1,true) and (not l.mixed or caption:find(iron,1,true)))
    log('TG_PICK '..l.y..' '..t..' '..caption..' speed='..u.speed)
  end
  if a>0 and not l.a then
    assert(u and math.abs(u.position.x-1)<1 and a==(l.mixed and 8 or 4) and b+c==0 and u.speed>l.speed)
    l.a=t;l.speed=u.speed
  end
  if b>0 and not l.b then
    assert(u and math.abs(u.position.x-5)<1 and b==(l.mixed and 20 or 6) and l.a and c==0 and u.speed>l.speed)
    l.b=t;l.speed=u.speed
  end
  if c>0 and not l.c then
    assert(u and math.abs(u.position.x-9)<1 and c==(l.mixed and 10 or 8) and l.b and u.speed>l.speed)
    assert(n[3].get_item_count(ammo)+n[5].get_item_count(ammo)+(l.mixed and 0 or n[4].get_item_count(ammo))==18)
    assert(not l.mixed or n[4].get_item_count(iron)==20)
    l.c=t;log('TG_DROPS '..l.y..' '..l.a..' '..l.b..' '..l.c)
  end
  if l.c and not u and not l.rest then
    l.rest=t;assert(n[1].get_item_count(feed)==0 and n[1].get_item_count('tg-biter-saddle')==1)
    log('TG_SLEEP '..l.y..' '..t..' pellets=4')
  end
end
script.on_event(defines.events.on_tick,function(e)
  local t=e.tick
  if t<2 or storage.done then return end
  if t==2 then
    factory(game.surfaces[1])
    storage.lines={}
    for _,y in ipairs{-5,5} do
      local f=y>0 and game.create_force('mixed') or game.forces.player
      f.technologies['tg-biter-capacity'].researched=true
      local n=scene.line(y,y>0,f)
      scene.stock(n[2],ammo,18);if y>0 then scene.stock(n[2],iron,20) end
      scene.stock(n[1],feed,4);scene.hatch(n[1],1)
      table.insert(storage.lines,{n=n,y=y,mixed=y>0})
    end
  end
  if not script.test_arg then capture(t,game.surfaces[1]) end
  for _,l in ipairs(storage.lines) do inspect(l,t) end
  local a,b=storage.lines[1].rest,storage.lines[2].rest
  if a and b and t>math.max(a,b)+240 then
    assert(scene.bags(ammo)+scene.bags(iron)==0)
    storage.done=true
    log('TG_DELIVERED automatic 4/6/8 and mixed 8/20/10');script.finish_test(true)
  end
  assert(t<4000,'stalled '..serpent.line(storage.lines))
end)