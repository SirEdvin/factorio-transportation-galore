-- Equal demand on separate powered networks. Count useful receipts, not departures.
local scene=require('biter-scene')
local ammo,iron,copper=scene.ammo,scene.iron,'copper-plate'
scene.prepare()
local function grid(s,f,y)
  local function at(name,x,dy)
    return assert(s.create_entity{name=name,force=f,position={x,y+dy},raise_built=true})
  end
  local g=at('electric-energy-interface',-4,6)
  g.power_production=0;g.power_usage=0;g.electric_buffer_size=2000000000;g.energy=2000000000
  for x=0,32,16 do at('substation',x,5) end
  return {g=g,buffers={},count=0},at
end
local function robots(s,distance,y,count)
  local f=game.create_force('port-'..distance)
  f.worker_robots_storage_bonus=3
  if count>1 then for i=1,5 do f.technologies['worker-robots-speed-'..i].researched=true end end
  local a,at=grid(s,f,y)
  a.port=at('roboport',distance/2,0);a.buffers={a.port}
  local inv=a.port.get_inventory(defines.inventory.roboport_robot)
  assert(inv.insert{name='logistic-robot',count=count}==count)
  local function lane(item,x1,x2,dy,target)
    local src,dst=at('passive-provider-chest',x1+.5,dy+.5),at('requester-chest',x2+.5,dy+.5)
    local point=dst.get_logistic_point(defines.logistic_member_index.logistic_container)
    local sec=point.get_section(1) or point.add_section()
    sec.set_slot(1,{value={type='item',name=item,quality='normal'},min=target})
    return {src=src,dst=dst,item=item}
  end
  a.lines=count==1 and {lane(ammo,0,32,0,8)} or {lane(iron,0,40,0,100),lane(copper,40,0,1,100)}
  log('TG_FLEET '..distance..' count='..count..' speed modifier='..f.worker_robots_speed_modifier)
  return a
end
local function pair(s,y,amount)
  local f=game.create_force('pair-'..amount)
  f.technologies['tg-quantum-exchange'].researched=true
  local a=grid(s,f,y)
  a.amount=amount
  for i,x in ipairs{0,40} do
    local ghost=assert(s.create_entity{name='entity-ghost',inner_name='tg-quantum-exchange-chamber',
      position={x+.5,y+.5},force=f,tags={tg_quantum={frequency=427,mass=amount}}})
    local _,e=ghost.revive{raise_revive=true};a[i]=assert(e)
    a.buffers[i]=assert(s.find_entity('tg-quantum-bank',e.position))
  end
  return a
end
local function energy(a)
  local n=a.g.energy;assert(n>0)
  for _,e in ipairs(a.buffers) do assert(e.electric_network_id==a.g.electric_network_id);n=n+e.energy end
  return n
end
local function measure(key,a,t)
  local e=a.g and energy(a) or a.home.get_item_count(scene.feed)
  if t==15600 then a.start=e;a.before=a.count;a.reserve=a.rest end
  if t==54000 then
    local items=a.count-a.before
    local delta=a.start-e
    log('TG_WINDOW '..key..' ticks=15600:54000 items='..items..' start='..a.start..' end='..e..' delta='..delta)
    assert(items==(key=='bulk' and 25600 or (key=='light' or key=='port40') and 2560 or 64))
    if a.home then
      assert(a.start==0 and delta==0) -- The first meal covers the whole window.
      local used=a.reserve-a.rest
      assert(math.abs(used-8*32*(80+20*8/12))<1,used)
      log('TG_RESERVE '..a.reserve..' '..a.rest..' kJ spent='..used)
    end
    if a.amount then assert(math.abs(delta-128*8000000)<1) end
  end
end
local function receive(key,a,count,t)
  if a.count==0 then log('TG_FIRST '..key..' feed=1200 receipt='..t) end
  a.count=a.count+count
end
-- Only the requester can supply this machine. Pause the section with stock
-- still at the provider, let the line drain, then restore the same section.
local function factory(s,t)
  if t==2 then
    local f=game.create_force('gear-line')
    local n=scene.stamp({{'nest',-38.5,23.5},{'provider',-33,24},
      {'requester',-21,24,{requests={scene.request(iron,12)}}}},f)
    local function at(name,x,y,d)
      return assert(s.create_entity{name=name,position={x,y},force=f,direction=d or 0})
    end
    at('electric-energy-interface',-15,19);at('substation',-18,19)
    at('inserter',-19.5,23.5,12);at('inserter',-15.5,23.5,12)
    n.out=at('steel-chest',-14.5,23.5)
    n.machine=at('assembling-machine-2',-17.5,23.5);n.machine.set_recipe('iron-gear-wheel')
    scene.hatch(n[1],1);scene.stock(n[1],scene.feed,4);scene.stock(n[2],iron,24)
    storage.line=n
  end
  local n=storage.line
  if not n then return end
  if not n.paused and n[3].get_item_count(iron)>0 then
    scene.point(n[3]).get_section(1).active=false;n.paused=t
  end
  if t==2600 or t==3600 or t==5900 then
    local done=t==5900 and 12 or 6
    assert(n.paused and n.machine.products_finished==done and n.out.get_item_count('iron-gear-wheel')==done,
      serpent.line{t,n.paused,n.machine.products_finished,n.out.get_item_count()})
    assert(n[2].get_item_count(iron)==24-2*done and n[3].get_item_count()==0 and n[1].get_item_count('tg-biter-saddle')==1)
    log('TG_GEARS '..t..' '..done)
    if t==3600 then scene.point(n[3]).get_section(1).active=true end
    if t==5900 then storage.line=nil end
  end
end
script.on_event(defines.events.on_tick,function(event)
  local t,s=event.tick,game.surfaces[1]
  if t<=5900 then factory(s,t) end
  if t==2 then
    -- Both stations are in range. The 3.5-tile approach plus 28.5 back is 32 empty.
    local nodes=scene.stamp({{'nest',3.5,-24.5},{'provider',0,-24},
      {'requester',32,-24,{requests={scene.request(ammo,8)}}}})
    storage.cases={biter={src=nodes[2],dst=nodes[3],home=nodes[1],count=0},port32=robots(s,32,-35,1),
      port40=robots(s,40,-14,10),light=pair(s,7,10),bulk=pair(s,28,100)}
  end
  if t==1200 then
    local grids={}
    for key,a in pairs(storage.cases) do
      if a.g then local id=assert(a.g.electric_network_id);assert(not grids[id],key);grids[id]=key end
    end
  end
  if t<1200 then return end
  for key,a in pairs(storage.cases) do
    local period=(key=='biter' or key=='port32') and 4800 or 300
    local due=(t-1200)%period==0
    if due then
      assert(key=='port40' or a.count==(t-1200)/period*(period==4800 and 8 or 2*(a.amount or 10)),key..' shortfall '..t..' count='..a.count)
      if a.home and t>1200 then
        assert(s.count_entities_filtered{name='tg-cargo-biter'}==0 and scene.bags(ammo)==0)
        assert(a.home.get_item_count('tg-biter-saddle')==1 and a.home.get_item_count('tg-biter-worker')==1)
        a.rest=a.home.get_inventory(defines.inventory.chest).find_item_stack('tg-biter-worker').tags.energy
      end
      if t==15600 or t==54000 then measure(key,a,t) end
    end
    if t<54000 then
      if a.port then
        for _,l in ipairs(a.lines) do
          if due then
            assert(l.src.logistic_network==a.port.logistic_network and l.dst.logistic_network==a.port.logistic_network)
            if key=='port32' then scene.stock(l.src,l.item,8)
            elseif l.src.get_item_count(l.item)<200 then scene.stock(l.src,l.item,200) end
          end
          local n=0
          if key=='port32' then n=l.dst.remove_item{name=l.item,count=8}
          elseif t%60==0 then
            n=l.dst.remove_item{name=l.item,count=2}
            assert(n==2 or t<15600,'requester shortfall '..l.item..' '..t)
          end
          if n>0 then receive(key,a,n,t) end
        end
      elseif a.home then
        if t==1200 then scene.hatch(a.home,1);scene.stock(a.home,scene.feed,4) end
        if due then scene.stock(a.src,ammo,8) end
        local n=a.dst.remove_item{name=ammo,count=8}
        if n>0 then receive(key,a,n,t) end
      else
        if due then scene.stock(a[1],iron,a.amount);scene.stock(a[2],copper,a.amount) end
        if a[1].get_item_count(copper)>0 then
          assert(a[1].remove_item{name=copper,count=a.amount}==a.amount and a[2].remove_item{name=iron,count=a.amount}==a.amount)
          receive(key,a,2*a.amount,t)
        end
      end
    end
  end
  if t==54000 then log('TG_DELIVERED matched demand');script.finish_test(true) end
end)