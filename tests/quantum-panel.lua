local check=require('profile')
local age=script.active_mods['space-age']
local name='tg-quantum-exchange-chamber'
local iron,copper='iron-plate','copper-plate'
local function prepare(s,x)
  s.always_day=true;s.request_to_generate_chunks({x,0},2);s.force_generate_chunk_requests()
  local tiles={}
  for i=x-12,x+11 do for j=-9,9 do tiles[#tiles+1]={name='stone-path',position={i,j}} end end
  s.set_tiles(tiles,true,true,true)
  for _,e in pairs(s.find_entities_filtered{area={{x-12,-9},{x+12,9}},type={'tree','resource','simple-entity','cliff'}}) do e.destroy() end
end
script.on_init(function()
  check();remote.call('freeplay','set_skip_intro',true);remote.call('freeplay','set_disable_crashsite',true)
  prepare(game.surfaces[1],0)
  if age then prepare(game.planets.vulcanus.create_surface(),0) end
  log('TG_SCENE_READY')
end)
local function make(s,x,item,count)
  local e=assert(s.create_entity{name=name,position={x+.5,.5},force='player',raise_built=true})
  local bank=assert(s.find_entity('tg-quantum-bank',e.position));bank.energy=10000000
  assert(e.insert{name=item,count=count}==count)
  return {e=e,bank=bank}
end
local function factory(s)
  local function make(name,x,y,d)
    return assert(s.create_entity{name=name,force='player',position={x,y},direction=d or 0})
  end
  for x=-11,10 do make('transport-belt',x+.5,-3.5,4) end
  for _,x in ipairs{-9,8} do
    make('assembling-machine-2',x+.5,.5).set_recipe('iron-gear-wheel')
    make('inserter',x+.5,-1.5)
    make('medium-electric-pole',x<0 and -10.5 or 10.5,2.5)
    make('electric-energy-interface',x,5)
  end
end
local function capture(tag,alt)
  for _,n in ipairs{storage.a,storage.b} do
    local s=n.e.surface
    game.take_screenshot{surface=s,position={0,0},resolution={768,384},zoom=1,show_gui=false,
      show_entity_info=alt,hide_clouds=true,force_render=true,path=s.name..'-'..tag..'.png'}
    if not age then break end
  end
end
local function panel(p,n)
  p.opened=nil;assert(p.teleport({n.e.position.x,4.5},n.e.surface));p.zoom=1
  p.opened=n.e
end
script.on_event(defines.events.on_tick,function(event)
  local t,p=event.tick,game.connected_players[1]
  if not p or t<3 or storage.done then return end
  if not storage.a then
    p.force.technologies['tg-quantum-exchange'].researched=true
    if age then p.force.technologies['tg-quantum-planetary'].researched=true end
    factory(p.surface)
    if age then factory(game.planets.vulcanus.surface) end
    storage.a=make(p.surface,-5,iron,40)
    storage.b=make(age and game.planets.vulcanus.surface or p.surface,4,copper,40)
    panel(p,storage.a);log('TG_PANEL');return
  end
  local a,b=storage.a,storage.b
  if t==35 then capture('idle',false) end
  local status=a.e.custom_status.label[1]
  if not storage.second and status=='tg-q.alone' then
    storage.second=t;p.opened=nil;assert(p.teleport({b.e.position.x,4.5},b.e.surface))
  elseif storage.second and t==storage.second+15 then
    assert(p.can_reach_entity(b.e));p.opened=b.e;log('TG_SECOND '..t)
  elseif status=='tg-q.sync' and not storage.start then
    storage.start=t;log('TG_SYNC '..t)
  elseif status=='tg-q.success' and not storage.receipt then
    assert(t==storage.start+180 and a.e.get_item_count(copper)==40 and b.e.get_item_count(iron)==40)
    assert(a.bank.energy==6000000 and b.bank.energy==6000000)
    storage.receipt=t;log('TG_RECEIPT '..t..' 40/40 4 MJ per end')
  end
  if storage.start then
    local dt=t-storage.start
    if dt==96 then capture('working',false);capture('alt',true) end
    if dt<=216 and dt%2==0 then capture(string.format('%03d',dt/2),false) end
    if dt==218 then
      assert(storage.receipt);storage.done=true;log('TG_DELIVERED '..t);game.print('Done. Close Factorio.')
    end
  end
end)