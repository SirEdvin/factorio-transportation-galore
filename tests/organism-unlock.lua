-- Fresh startup, new forces, populated startup switch and ordinary construction.
local check=require('profile')
local cfg=require('__transportation-galore__.factory-organism.settings')
local name=cfg.name
local bill={['raw-fish']=10,wood=20,['electronic-circuit']=10,['iron-gear-wheel']=5}
local function verify(f,known)
  local tech=f.technologies[name]
  assert(tech.enabled==cfg.enabled and tech.researched==known)
  assert(f.recipes[name].enabled==(known and cfg.enabled))
  for branch,levels in pairs(cfg.levels) do
    for level=1,#levels-1 do
      local t=f.technologies[cfg.tech(branch,level)]
      assert(t.enabled==cfg.enabled and #t.prototype.effects==1 and t.prototype.effects[1].type=='nothing')
    end
  end
  assert(f.technologies['tg-clockwork-couriers'].enabled)
end
script.on_init(function()
  check();remote.call('freeplay','set_skip_intro',true);remote.call('freeplay','set_disable_crashsite',true)
  local s=game.surfaces[1];s.request_to_generate_chunks({0,0},2);s.force_generate_chunk_requests()
  local tiles={}
  for x=-10,10 do for y=-8,8 do tiles[#tiles+1]={name='stone-path',position={x,y}} end end
  s.set_tiles(tiles,true,true,true)
  for _,e in pairs(s.find_entities_filtered{area={{-10,-8},{11,9}},type={'tree','resource','simple-entity','cliff'}}) do e.destroy() end
  log('TG_SCENE_READY')
end)
local ran=false
local function save(stage)
  storage.stage=stage;game.server_save('tg');log('TG_SAVED '..stage)
end
local function start(f)
  local fresh=game.create_force('untrained')
  verify(f,false);verify(fresh,false)
  local recipe=f.recipes[name]
  assert(#recipe.ingredients==4 and not recipe.prototype.allowed_effects.productivity)
  for _,v in pairs(recipe.ingredients) do assert(bill[v.name]==v.amount) end
  assert(#recipe.products==1 and recipe.products[1].name==name and recipe.products[1].amount==1)
  assert(not f.recipes[name..'-recycling'] and prototypes.item[name].get_spoil_ticks('normal')==0)
  local fish=prototypes.item['raw-fish']
  assert((fish.get_spoil_ticks('normal')>0)==(script.active_mods['space-age']~=nil))
  assert(prototypes.entity.fish.mineable_properties.products[1].name=='raw-fish')
  if not cfg.enabled then
    assert(script.test_arg=='disabled' and not prototypes.item[name].place_result)
    log('TG_DELIVERED disabled startup');script.finish_test(true);return
  end
  assert(prototypes.item[name].place_result.name==name)
  f.technologies[name].researched=true;verify(f,true)
  local function progression(branch,values)
    assert(cfg.rate(f,branch)==values[1])
    for i=2,#values do
      f.technologies[cfg.tech(branch,i-1)].researched=true
      assert(cfg.rate(f,branch)==values[i] and cfg.rate(fresh,branch)==values[1])
    end
  end
  progression('metabolism',{30,60,120,240});assert(cfg.rate(f,'growth')==1)
  progression('growth',{1,2,4});assert(cfg.rate(f,'metabolism')==240)
  verify(fresh,false)
  storage.core=assert(game.surfaces[1].create_entity{name=name,position={-6.5,.5},force=f,raise_built=true})
  save('enabled')
end
script.on_event(defines.events.on_tick,function(event)
  if event.tick<2 then return end
  local f=game.forces.player
  if not ran then
    ran=true
    if not storage.stage then start(f);return end
    assert(storage.core.valid and storage.core.operable==cfg.enabled)
    verify(f,true);verify(game.forces.untrained,false)
    f.reset_technology_effects();verify(f,true)
    if storage.stage=='enabled' then assert(not cfg.enabled);save('suspended');return end
    assert(storage.stage=='suspended' and cfg.enabled and script.test_arg=='restored')
    assert(cfg.rate(f,'metabolism')==240 and cfg.rate(f,'growth')==4)
    local p=assert(game.get_player(1));assert(p.teleport({.5,.5}));p.clear_items_inside()
    if script.active_mods['space-age'] then
      assert(p.insert{name='raw-fish',count=1}==1)
      p.get_main_inventory().find_item_stack('raw-fish').spoil_tick=event.tick+3
    end
    storage.prepare=event.tick+20
  elseif storage.prepare and event.tick==storage.prepare then
    local p=game.get_player(1)
    if script.active_mods['space-age'] then
      assert(p.get_item_count('raw-fish')==0 and p.get_item_count('spoilage')==1)
    end
    for item,n in pairs(bill) do assert(p.insert{name=item,count=n}==n) end
    assert(p.begin_crafting{recipe=name,count=1}==1)
    storage.start=event.tick
  elseif storage.start then
    local p=game.get_player(1)
    assert(event.tick-storage.start<1200)
    if p.crafting_queue_size>0 then return end
    assert(p.get_item_count(name)==1 and p.remove_item{name=name,count=1}==1)
    assert(p.cursor_stack.set_stack{name=name,count=1})
    local pos={4.5,.5};p.build_from_cursor{position=pos}
    assert(not p.cursor_stack.valid_for_read)
    local e=assert(p.surface.find_entity(name,pos))
    assert(p.mine_entity(e,true) and not e.valid)
    assert(p.get_item_count('iron-gear-wheel')==5 and p.get_item_count(name)==0)
    assert(p.get_item_count('wood')==0 and p.get_item_count('raw-fish')==0 and p.get_item_count('electronic-circuit')==0)
    log('TG_DELIVERED research, craft, place, salvage '..(event.tick-storage.start));script.finish_test(true)
  end
end)
