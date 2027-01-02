local check=require('profile')
local tech,bay,chest='tg-cargo-mimics','tg-mimic-bay','tg-cargo-mimic'
local function bill(list,expected)
  for _,v in pairs(list) do
    assert(expected[v.name]==v.amount,serpent.line(v))
    expected[v.name]=nil
  end
  assert(not next(expected),serpent.line(expected))
end
script.on_init(function()
  check()
  remote.call('freeplay','set_skip_intro',true)
  remote.call('freeplay','set_disable_crashsite',true)
  log('TG_SCENE_READY')
end)
script.on_event(defines.events.on_tick,function(event)
  if event.tick<2 then return end
  if not storage.player then
    check()
    for key,v in pairs(settings.startup) do
      if key:match('^tg%-enable%-') then assert(v.value==(key=='tg-enable-cargo-mimics'),key) end
    end
    local p=assert(game.get_player(1));local f=p.force;local other=game.create_force('untrained')
    local t=f.technologies[tech]
    assert(t.enabled and not t.researched and t.research_unit_count==100 and t.research_unit_energy==1800)
    bill(t.research_unit_ingredients,{['automation-science-pack']=1,['logistic-science-pack']=1})
    local prereqs={['steel-processing']=true,['advanced-circuit']=true,['circuit-network']=true}
    for name in pairs(t.prerequisites) do assert(prereqs[name]);prereqs[name]=nil;f.technologies[name].researched=true end
    assert(not next(prereqs))
    for name in pairs(f.technologies) do if name:find('mimic') then assert(name==tech) end end
    local unlock={[bay]=true,[chest]=true}
    for _,v in pairs(t.prototype.effects) do assert(v.type=='unlock-recipe' and unlock[v.recipe]);unlock[v.recipe]=nil end
    assert(not next(unlock))
    assert(not f.recipes[bay].enabled and not f.recipes[chest].enabled)
    t.researched=true
    for _,name in ipairs{bay,chest} do
      local r=f.recipes[name]
      assert(r.enabled and not other.recipes[name].enabled and prototypes.item[name].place_result.name==name)
      assert(#r.products==1 and r.products[1].name==name and r.products[1].amount==1)
      assert(r.energy==(name==bay and 5 or 30))
    end
    bill(f.recipes[bay].ingredients,{['steel-plate']=4,['electronic-circuit']=10,['advanced-circuit']=2})
    bill(f.recipes[chest].ingredients,{['steel-chest']=5,['electronic-circuit']=100,['advanced-circuit']=50})
    for name,count in pairs{['steel-plate']=8,['steel-chest']=5,['electronic-circuit']=120,['advanced-circuit']=54} do
      assert(p.insert{name=name,count=count}==count)
    end
    assert(p.begin_crafting{recipe=bay,count=2}==2 and p.begin_crafting{recipe=chest,count=1}==1)
    storage.player=p
  elseif storage.player.get_item_count(chest)==1 then
    assert(storage.player.get_item_count(bay)==2)
    log('TG_DELIVERED');script.finish_test(true)
  end
end)
