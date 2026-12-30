local scene=require('biter-scene')
scene.prepare(32,32)
local egg,discard,tech='tg-biter-egg','tg-biter-discard-egg','tg-cargo-biters'
local spoil=script.feature_flags.spoiling
local mode=script.test_arg
local function finish(message)
  log('TG_DELIVERED '..message);script.finish_test(true)
end
local function drops(s,active)
  local function spawner(name,owner)
    return assert(s.create_entity{name=name or 'biter-spawner',position={16,16},force=owner or 'enemy'})
  end
  local function count()
    local n=0
    for _,e in pairs(s.find_entities_filtered{type='item-entity'}) do
      if e.stack.name==egg then n=n+e.stack.count;e.destroy() end
    end
    return n
  end
  spawner().destroy{raise_destroy=true}
  spawner('spitter-spawner').die('player');spawner().die('neutral');spawner(nil,'player').die('player')
  assert(count()==0)
  local total=0
  for i=1,48 do
    assert(spawner().die('player'))
    local n=count();assert(n<=1);total=total+n
  end
  log('TG_DROPS '..total..'/48');assert(active and total>24 and total<48 or not active and total==0)
end
local function machine(s,name,recipe)
  local function make(key,x) return assert(s.create_entity{name=key,position={x,8},force='player'}) end
  make('electric-energy-interface',0);make('substation',4)
  local e=make(name,8.5);e.set_recipe(recipe);return e
end
script.on_event(defines.events.on_tick,function(event)
  local t,s,f=event.tick,game.surfaces[1],game.forces.player
  if t<2 or mode=='wild' and storage.due and t<storage.due-1 then return end
  local synth,nest,void=f.recipes[egg],f.recipes['tg-biter-nest'],f.recipes[discard]
  if mode=='disabled' then
    assert(not settings.startup['tg-enable-cargo-biters'].value and not nest.enabled and not synth.enabled)
    assert(not void or not void.enabled);drops(s,false);return finish('no colony recipes or drops')
  end
  if t==2 then
    assert(not nest.enabled and not synth.enabled and (void~=nil)==not spoil)
    local amount=0
    for _,v in pairs(nest.ingredients) do if v.name==egg then amount=amount+v.amount end end
    assert(amount==2 and #synth.products==1 and synth.products[1].name==egg)
    log('TG_BASES '..serpent.line(game.default_map_gen_settings.autoplace_controls['enemy-base']))
    if mode=='peaceful' then assert(s.peaceful_mode) end
    if mode=='spoil-only' then assert(spoil and not script.active_mods['space-age']) end
    drops(s,true)
    f.technologies[tech].researched=true
  elseif t==4 then
    assert(nest.enabled and synth.enabled==(mode=='synthetic'),serpent.line({mode,nest.enabled,synth.enabled}))
    local other=game.create_force('test-colony');assert(not other.recipes[egg].enabled)
    f.technologies[tech].researched=false
  elseif t==6 then
    assert(not synth.enabled and not nest.enabled)
    f.technologies[tech].researched=true
  elseif t==8 then
    assert(synth.enabled==(mode=='synthetic'))
    if mode=='peaceful' then return finish('peaceful requires wild eggs') end
    if mode=='synthetic' then
      local e=machine(s,'chemical-plant',egg);storage.plant=e
      assert(e.insert{name=scene.feed,count=50}==50)
      assert(e.insert_fluid{name='water',amount=500}==500 and e.insert_fluid{name='petroleum-gas',amount=200}==200)
      return
    end
    local chest=assert(s.create_entity{name='steel-chest',position={-8.5,-8.5},force=f})
    local inv=chest.get_inventory(defines.inventory.chest);storage.inv=inv
    storage.due=t+432000
    for i,q in ipairs(script.feature_flags.quality and {'normal','uncommon'} or {'normal'}) do
      assert(inv[i].set_stack{name=egg,count=1,quality=q})
      assert(inv[i].spoil_tick==(spoil and storage.due or 0),inv[i].spoil_tick)
      assert(inv[i+4].transfer_stack(inv[i]))
      if mode=='spoil-only' then inv[i+4].spoil_tick=t+60 end
    end
    if mode=='spoil-only' then storage.due=t+60;return end
    storage.units=s.count_entities_filtered{type='unit'}
    game.server_save('tg');log('TG_SAVED '..storage.due)
  elseif mode=='synthetic' and t==2200 then
    local e=storage.plant
    assert(e.products_finished==1 and e.get_output_inventory().get_item_count(egg)==1 and e.get_item_count(scene.feed)==0)
    return finish('one synthetic egg')
  elseif storage.due and (mode=='wild' or mode=='spoil-only') then
    local inv=storage.inv
    if t==storage.due-1 then
      assert(not synth.enabled and nest.enabled)
      for i=5,script.feature_flags.quality and 6 or 5 do
        assert(inv[i].name==egg and inv[i].spoil_tick==(spoil and storage.due or 0))
      end
      log('TG_FRESH '..t)
    elseif spoil and t==storage.due then
      -- on_tick runs before the engine processes this tick's expiry.
      assert(inv[5].spoil_tick==t and not prototypes.item[egg].spoil_to_trigger_result)
    elseif spoil and t==storage.due+1 then
      assert(inv.is_empty(),serpent.line(inv.get_contents()))
      if storage.units then assert(s.count_entities_filtered{type='unit'}<=storage.units) end
      return finish('expired without product or hatch at '..storage.due)
    elseif not spoil and t==storage.due then
      assert(void.enabled and #void.products==0 and inv[5].name==egg)
      storage.bin=machine(s,'assembling-machine-1',discard)
      assert(storage.bin.get_inventory(defines.inventory.crafter_input).transfer_from_stack(inv[5])==1)
    elseif t==storage.due+180 then
      assert(inv.is_empty() and storage.bin.products_finished==1 and storage.bin.get_item_count()==0)
      return finish('stable until discarded')
    end
  end
end)
