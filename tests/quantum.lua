-- One pair, two grids. The base client records the same trip without restarting.
local check=require('profile')
local cold
local iron,copper='iron-plate','copper-plate'
local chamber='tg-quantum-exchange-chamber'
local wire=defines.wire_connector_id
script.on_init(function()
  check()
  remote.call('freeplay','set_skip_intro',true)
  remote.call('freeplay','set_disable_crashsite',true)
  local s=game.surfaces[1]
  s.always_day=true
  s.request_to_generate_chunks({0,0},2); s.force_generate_chunk_requests()
  local tiles={}
  for x=-11,11 do for y=-6,6 do
    tiles[#tiles+1]={name=math.abs(x+.5)<2 and 'water' or 'stone-path',position={x,y}}
  end end
  s.set_tiles(tiles,true,true,true)
  for _,e in pairs(s.find_entities_filtered{area={{-11,-6},{12,7}},type={'tree','resource','simple-entity'}}) do e.destroy() end
  assert(settings.startup['tg-enable-quantum-exchange-chambers'].value)
  log('TG_SCENE_READY '..serpent.line(script.active_mods))
end)
script.on_load(function() cold=storage.saved end)
local function setup(s,f)
  check()
  local player=game.connected_players[1]
  if player then assert(player.teleport({7,5})) end
  f.technologies['tg-quantum-exchange'].researched=true
  f.technologies['circuit-network'].researched=true
  assert(f.recipes[chamber].enabled and f.recipes['tg-counterweight'].enabled)
  local function endpoint(side,item)
    local x=side*4.5
    local pole=assert(s.create_entity{name='medium-electric-pole',position={side*6.5,-1.5},force=f})
    assert(s.create_entity{name='electric-energy-interface',position={side*8,-1},force=f})
    local ghost=assert(s.create_entity{name='entity-ghost',inner_name=chamber,position={x,.5},force=f,
      tags={tg_quantum={frequency=427,mass=40,remote=true,contents=true}}})
    local _,e=ghost.revive{raise_revive=true}
    local inv=e.get_inventory(defines.inventory.chest)
    assert(inv.is_empty() and #inv==8 and inv.max_weight==1000000)
    assert(e.insert{name=item,count=40}==40 and inv.weight==40000)
    for _,id in ipairs{wire.circuit_red,wire.circuit_green} do
      assert(e.get_wire_connector(id,true).connect_to(pole.get_wire_connector(id,true)))
    end
    local bank=assert(s.find_entity('tg-quantum-bank',e.position))
    assert(bank.energy==0 and math.abs(bank.input_flow_limit-1000000/60)<1)
    return {e=e,bank=bank,inv=inv,pole=pole,pulses=0}
  end
  storage.a,storage.b=endpoint(-1,iron),endpoint(1,copper)
  if script.active_mods['transportation-galore']=='0.1.1' then return end
  local function probe(x,cfg,item)
    local ghost=assert(s.create_entity{name='entity-ghost',inner_name=chamber,position={x,5.5},force=f,tags={tg_quantum=cfg}})
    local _,e=ghost.revive{raise_revive=true}
    local inv=e.get_inventory(defines.inventory.chest)
    assert(inv.insert{name='tg-counterweight',count=100}==100 and inv.weight==inv.max_weight)
    assert(inv.insert{name=iron,count=1}==0 and not inv[2].valid_for_read)
    inv.clear();assert(inv.insert{name=item,count=40}==40)
    local bank=assert(s.find_entity('tg-quantum-bank',e.position));bank.energy=10000000
    return {e=e,bank=bank,inv=inv}
  end
  storage.gated=probe(-4.5,{frequency=42,gate='G',contents=true,remote=true},iron)
  storage.local_end=probe(4.5,{frequency=42,item=copper,count=40,mass=40},copper)
  storage.bus=assert(s.create_entity{name='medium-electric-pole',position={-7.5,5.5},force=f})
end
local function signal(n,k)
  return n.pole.get_signal({type='virtual',name='signal-'..k},wire.circuit_red)
end
local function status(n) return n.e.custom_status.label[1] end
local function readout()
  local old=script.active_mods['transportation-galore']=='0.1.1'
  local digits,symbols,lines=0,0,0
  for _,o in pairs(rendering.get_all_objects('transportation-galore')) do
    if o.type=='text' then
      assert(old and o.only_in_alt_mode,'obsolete chamber text: '..serpent.line(o.text))
      if o.text=='0427' then digits=digits+1 elseif o.text=='↻' then symbols=symbols+1 end
    elseif o.type=='line' then
      assert(o.only_in_alt_mode and o.visible);lines=lines+1
    end
  end
  assert(lines==4 and digits==(old and 2 or 0) and symbols==digits)
  log('TG_READOUT digits='..digits..' symbols='..symbols..' bars='..lines/2)
end
local function check_pulse(n)
  local value=signal(n,'S')
  assert(value==0 or value==1 and storage.traded)
  n.pulses=n.pulses+value
  assert(n.pulses<=1)
end
local function move(from,to)
  assert(to[1].swap_stack(from[1]) and to[1].count==40 and from.is_empty())
end
script.on_event(defines.events.on_tick,function(event)
  local t,s,f=event.tick,game.surfaces[1],game.forces.player
  if t<2 or storage.done then return end
  if not storage.a then setup(s,f) end
  local a,b=storage.a,storage.b
  local left,right=a.inv.get_item_count(iron),b.inv.get_item_count(copper)
  local ca,ib=a.inv.get_item_count(copper),b.inv.get_item_count(iron)
  local held=storage.unload and storage.unload.get_item_count() or 0
  assert(left+ib+(storage.holding==iron and held or 0)==40 and right+ca+(storage.holding==copper and held or 0)==40)
  if cold and not storage.resumed then
    check(); assert(t==storage.saved+1 and status(a)=='tg-q.sync' and left==40 and right==40,
      status(a)..'/'..status(b)..' '..left..'/'..right..' saved='..storage.saved..' J='..a.bank.energy)
    readout()
    storage.resumed=true; log('TG_COLD '..t..' '..serpent.line(script.active_mods))
  end
  if storage.gated then
    local n,m=storage.gated,storage.local_end
    local function cable(id,attach)
      local a,b=n.e.get_wire_connector(id,true),storage.bus.get_wire_connector(id,true)
      if attach then assert(a.connect_to(b)) else assert(a.disconnect_from(b)) end
    end
    local r,g=wire.circuit_red,wire.circuit_green
    local function read(item,id) return storage.bus.get_signal({name=item},id) end
    assert(n.bank.energy==10000000 and m.bank.energy==10000000 and n.inv.get_item_count(iron)==40)
    assert(storage.bus.get_signal({type='virtual',name='signal-S'},r)==0)
    if t==25 then
      assert(status(n)=='tg-q.sync');cable(r,true);cable(g,true)
    elseif t==50 then
      assert(status(n)=='tg-q.gate' and read(iron,r)==40 and read(copper,g)==40 and read(iron,g)==0 and read(copper,r)==0)
      cable(r,false)
    elseif t==75 then
      assert(status(n)=='tg-q.gate' and read(copper,g)==40);cable(g,false)
    elseif t==100 then
      assert(status(n)=='tg-q.sync' and read(copper,g)==0 and read(iron,r)==0)
      assert(m.inv.remove{name=copper,count=1}==1 and m.inv.insert{name=iron,count=1}==1)
    elseif t==125 then
      assert(status(m)=='tg-q.item' and status(n)=='tg-q.partner')
      assert(m.inv.remove{name=iron,count=1}==1 and m.inv.insert{name=copper,count=1}==1)
    elseif t==150 then
      assert(status(n)=='tg-q.sync');cable(r,true)
    elseif t==180 then
      assert(status(n)=='tg-q.gate' and read(iron,r)==40);cable(r,false)
      n.e.destroy{raise_destroy=true};m.e.destroy{raise_destroy=true};storage.bus.destroy()
      storage.gated,storage.local_end,storage.bus=nil,nil,nil
      log('TG_WIRE local fallback, independent colors, threshold interruption, silent reconnect, no debit')
    end
  end
  if t==290 then
    assert(status(a)=='tg-q.sync' and status(b)=='tg-q.sync',status(a)..' '..status(b)..' '..a.bank.energy)
    assert(a.bank.electric_network_id~=b.bank.electric_network_id and a.bank.energy>=4000000 and b.bank.energy>=4000000)
    assert(a.pole.get_signal({name=copper},wire.circuit_green)==40 and a.pole.get_signal({name=iron},wire.circuit_green)==0)
    assert(b.e.order_deconstruction(f)); log('TG_MARK '..t..' charged='..a.bank.energy..'/'..b.bank.energy)
  elseif t==440 then
    assert(status(a)=='tg-q.unavailable' and b.e.to_be_deconstructed() and left==40 and right==40)
    assert(a.pole.get_signal({name=copper},wire.circuit_green)==0)
    log('TG_REFUSED '..t..' '..left..'/'..right..' J='..a.bank.energy..'/'..b.bank.energy)
    b.e.cancel_deconstruction(f)
  elseif t>440 and not storage.sync and status(a)=='tg-q.sync' then
    storage.sync=t; log('TG_SYNC '..t)
  elseif t==520 and game.is_multiplayer() then
    assert(storage.sync and left==40 and right==40)
    readout()
    storage.saved=t; game.server_save('tg'); log('TG_SAVED '..t)
  end
  if not storage.traded and left==0 then
    assert(storage.sync and t==storage.sync+180 and ca==40 and ib==40 and right==0)
    assert(status(a)=='tg-q.success' and status(b)=='tg-q.success')
    local share=8000000/2
    for _,n in ipairs{a,b} do
      local residual=n.bank.energy-(n.bank.electric_buffer_size-share)
      assert(residual>=0 and residual<=1000000/60+.001,residual)
    end
    storage.traded=t; log('TG_SWAP '..t..' copper='..ca..' iron='..ib..' J='..a.bank.energy..'/'..b.bank.energy)
  end
  check_pulse(a); check_pulse(b)
  if storage.traded then
    assert(left==0 and right==0)
    local age=t-storage.traded
    if age==210 then
      assert(status(a)=='tg-q.reset' and status(b)=='tg-q.reset' and a.pulses==1 and b.pulses==1)
      storage.unload=game.create_inventory(1); storage.holding=copper; move(a.inv,storage.unload)
    elseif age==234 then move(storage.unload,a.inv); storage.holding=nil
    elseif age==258 then
      assert(signal(a,'A')==1 and signal(b,'A')==0 and status(b)=='tg-q.reset')
      storage.holding=iron; move(b.inv,storage.unload)
    elseif age==282 then move(storage.unload,b.inv); storage.holding=nil
    elseif age==306 then
      assert(signal(a,'A')==1 and signal(b,'A')==1 and status(a)=='tg-q.sync' and status(b)=='tg-q.sync')
      assert(ca==40 and ib==40 and held==0 and (not storage.saved or storage.resumed))
      readout()
      storage.unload.destroy(); storage.done=true
      log('TG_DELIVERED '..t..' copper=40 iron=40 pulses=1/1 rearmed=1/1')
      if cold then script.finish_test(true) else game.print('Rearmed. Close Factorio.') end
    end
  end
  if not game.is_multiplayer() and not cold and (t%6==2 or storage.done) then
    game.take_screenshot{surface=s,position={0,0},resolution={1080,440},zoom=1.75,
      path=string.format('%04d.png',t),show_gui=false,force_render=true,hide_clouds=true}
    log(string.format('TG_FRAME %d %d %d %d %d %.0f %.0f %s %s',t,left,ca,ib,right,a.bank.energy,b.bank.energy,status(a),status(b)))
  end
  assert(t<1050,status(a)..' '..status(b))
end)
