-- The README shuttle. One unmodified player ZIP; graphical replay skips only the restart.
local check=require('profile')
local E=require('__transportation-galore__.magnetic-freight-rails.energy')
local loaded,empty=150000*12^2/75,50000*18^2/75
local function pulses(s,coil)
  local n={entity=coil,surface=s,dir=4,cfg={speed=0},
    feed=assert(s.find_entity('tg-mag-feed',coil.position)),
    bank=assert(s.find_entity('tg-mag-bank',coil.position))}
  assert(not n.feed.electric_network_id and not n.bank.electric_network_id)
  for _,charge in ipairs{0,.9,1,1.9,3,7,8,1499999,1500000,3000000} do
    local k,cost=E.boost(150000,0,60,charge)
    assert(k==math.min(2400000,math.floor(math.floor(charge)*8/5)))
    assert(cost==math.ceil(k*5/8) and cost<=charge)
  end
  n.feed.energy=1500000
  local b={mass=150000,k=E.power(n,60,150000,0)}
  assert(b.k==2400000 and n.feed.energy==0 and E.power(n,60,b.mass,b.k)==b.k)
  E.stop(n,b)
  assert(b.k==0 and n.bank.energy==300000)
  E.stop(n,b)
  assert(n.bank.energy==300000)
  for _,stored in ipairs{599999,600000} do
    b.k,n.bank.energy=2400000,stored
    E.stop(n,b)
    assert(b.k==0 and n.bank.energy==600000)
  end
  n.bank.energy=300000
  storage.probe=n.bank
  log('TG_PULSE full=1500000 recovered=300000 saturated=600000')
end
local cold
local ore,shell,copper='iron-ore','tg-mag-shell','copper-plate'
script.on_init(function()
  check()
  remote.call('freeplay','set_skip_intro',true)
  remote.call('freeplay','set_disable_crashsite',true)
  local s=game.surfaces[1]
  s.always_day=true
  s.request_to_generate_chunks({0,0},2); s.force_generate_chunk_requests()
  local tiles={}
  for x=-13,13 do for y=-6,6 do tiles[#tiles+1]={name='stone-path',position={x,y}} end end
  s.set_tiles(tiles,true,true,true)
  for _,e in pairs(s.find_entities_filtered{area={{-13,-6},{14,7}},type={'tree','resource','simple-entity'}}) do e.destroy() end
  local startup={}
  for name,v in pairs(settings.startup) do if name:sub(1,3)=='tg-' then startup[name]=v.value end end
  log('TG_SCENE_READY '..serpent.line(script.active_mods)..' '..serpent.line(startup))
end)
script.on_load(function() cold=storage.saved end)
local function setup(s)
  check()
  local f=game.forces.player
  assert(settings.startup['tg-enable-magnetic-freight-rails'].value and not f.recipes[shell].enabled)
  f.technologies['tg-magnetic-freight-rails'].researched=true
  assert(f.recipes[shell].enabled)
  local p=game.connected_players[1]
  if p then assert(p.teleport({10,5})) end
  local function at(role,x,y,d,cfg)
    local name='tg-mag-'..role
    assert(f.recipes[name].enabled)
    local spec={name=name,force=f,position={x,y},direction=d,raise_built=true,create_build_effect_smoke=false}
    if not cfg then return assert(s.create_entity(spec)) end
    spec.name,spec.inner_name,spec.tags='entity-ghost',name,{tg_mag=cfg}
    local ghost=assert(s.create_entity(spec))
    local _,e=ghost.revive{raise_revive=true}
    assert(e and e.valid and e.direction==d)
    return e
  end
  if not game.is_multiplayer() then
    assert(s.create_entity{name='electric-energy-interface',position={3,-3},force=f})
    assert(s.create_entity{name='substation',position={0,-3},force=f})
  end
  storage.src=at('station',-7.5,.5,4,{address=1,target=2})
  storage.dst=at('station',8.5,.5,12,{receiver=true,address=2})
  for i=-6,6 do
    local x=i+.5
    if i==-6 or i==6 then
      at('coil',x,-.5,4,{brake=i==6,speed=i==6 and 0 or 12})
      at('coil',x,1.5,12,{brake=i==-6,speed=i==-6 and 0 or 18})
    elseif i==0 then
      at('branch',x,-.5,4,{1,2})
      at('branch',x,1.5,12,{2,1})
    else at('rail',x,-.5,4); at('rail',x,1.5,12) end
  end
  storage.bank=assert(s.find_entity('tg-mag-bank',{6.5,-.5}))
  storage.boost=assert(s.find_entity('tg-mag-feed',{-5.5,-.5}))
  storage.brake=assert(s.find_entity('tg-mag-bank',{-5.5,1.5}))
  if game.is_multiplayer() then
    pulses(s,at('coil',-10.5,-4.5,4))
    storage.out=assert(s.find_entity('tg-mag-launch',storage.src.position))
    storage.home=assert(s.find_entity('tg-mag-launch',storage.dst.position))
    storage.return_feed=assert(s.find_entity('tg-mag-feed',{6.5,1.5}))
    storage.out.energy,storage.home.energy=162500,162500
    storage.return_feed.energy=empty*5/8
  end
  assert(storage.src.insert{name=shell,count=1}==1 and storage.src.insert{name=ore,count=50}==50)
  assert(storage.dst.insert{name=copper,count=800}==800)
end
script.on_event(defines.events.on_tick,function(event)
  local t,s=event.tick,game.surfaces[1]
  if t<2 or storage.done then return end
  if not storage.src then setup(s) end
  local src,dst=storage.src,storage.dst
  if storage.probe then
    assert(storage.probe.energy==300000)
    if t==180 then
      assert(not storage.launch and storage.out.energy==162500 and storage.boost.energy==0)
      storage.boost.energy=loaded*5/8
    end
  end
  local boxes=s.find_entities_filtered{name='tg-mag-hold'}
  local b=boxes[1]
  local a,m,z=src.get_item_count(ore),b and b.get_item_count(ore) or 0,dst.get_item_count(ore)
  local block=dst.get_item_count(copper)
  assert(#boxes<=1 and a+m+z==50 and (a==50 or m==50 or z==50))
  assert(src.get_item_count(shell)+(b and b.get_item_count(shell) or 0)==1)
  assert(block==(storage.cleared and 700 or 800))
  if cold and not storage.resumed then
    check(); assert(t==storage.saved+1 and b==storage.box and b.position.x==storage.saved_x and m==50)
    storage.resumed=true; log('TG_COLD '..t..' x='..b.position.x..' held='..m..' '..serpent.line(script.active_mods))
  end
  if b then
    local x,y=b.position.x,b.position.y
    if not storage.box then
      assert(m==50 and x==-7.5 and not b.operable and not b.prototype.selectable_in_game)
      storage.box=b; log('TG_LOADED '..t..' shell='..b.unit_number)
    end
    assert(b==storage.box and b.get_inventory(defines.inventory.chest).weight==(m==50 and 150000 or 50000))
    if m==50 and y==-.5 then
      if not storage.launch then
        assert(storage.bank.energy==0 and storage.boost.energy<storage.charge)
        if storage.probe then assert(storage.out.energy==0 and storage.boost.energy==0) end
        storage.launch=t; log('TG_BOOST '..t..' feed='..storage.charge..' -> '..storage.boost.energy)
      end
      if x>-4 and x<5 and x~=storage.x then
        assert(math.abs(x-storage.x-.8)<.01,'coast '..x..' prev '..storage.x)
        storage.coast=(storage.coast or 0)+1
        if game.is_multiplayer() and not storage.saved and x>-2 then
          storage.saved,storage.saved_x=t,x; game.server_save('tg'); log('TG_SAVED '..t..' x='..x)
        end
      end
    end
    if m==50 and x==8.5 and not storage.full then
      assert(storage.coast>=9 and z==0 and block==800 and storage.bank.energy>0 and storage.bank.energy<=loaded/8)
      if storage.probe then assert(storage.bank.energy==loaded/8) end
      storage.full=t; log('TG_BRAKED '..t..' coast='..storage.coast..' bank='..storage.bank.energy..' held=50')
    end
    if storage.full and t==storage.full+120 then
      assert(m==50 and z==0 and x==8.5 and block==800)
      log('TG_WAIT '..t..' held=50 copper=800')
      assert(dst.remove_item{name=copper,count=100}==100); storage.cleared=t
    end
    if z==50 and not storage.received then
      assert(storage.cleared and t>storage.cleared and block==700)
      storage.received=t; log('TG_RECEIPT '..t..' ore='..z)
    end
    if storage.received and y==1.5 and x<0 then storage.back=true end
    if storage.back and x==-7.5 then
      assert(a==0 and m==0 and z==50 and block==700 and (not storage.saved or storage.resumed))
      assert(storage.brake.energy>0 and storage.brake.energy<=empty/8)
      if storage.probe then
        assert(storage.bank.energy==loaded/8 and storage.brake.energy==empty/8)
        assert(storage.home.energy==0 and storage.return_feed.energy==0)
      end
      storage.done=true; log('TG_DELIVERED '..t..' ore=0+0+50 copper=700+100 empty shell='..b.unit_number..' bank='..storage.brake.energy)
      if cold then script.finish_test(true) else game.print('Delivery complete. Close Factorio.') end
    end
    storage.x=x
  end
  storage.charge=storage.boost.energy
  if not game.is_multiplayer() and not cold and (t%4==1 or storage.done) then
    game.take_screenshot{surface=s,position={.5,0},resolution={1024,432},zoom=1.48,
      path=string.format('%04d.png',t),show_gui=false,force_render=true,hide_clouds=true}
    log(string.format('TG_FRAME %d %d %d %d %d',t,a,m,z,block))
  end
  assert(t<720,'stalled '..serpent.line(src.custom_status)..' '..serpent.line(dst.custom_status)..' '..serpent.line(b and b.position))
end)
