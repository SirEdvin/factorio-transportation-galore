-- Run in English with --demo or --demo-space-age. Check resolved engine text,
-- not just the presence of keys in the locale files.
local check=require('profile')
local benefits={basket={'24','48'},winding={'160','320'},range={'640','1,280'},
  metabolism={'60','120','240'},growth={'2','4'}}
script.on_init(function()
  check()
  remote.call('freeplay','set_skip_intro',true)
  remote.call('freeplay','set_disable_crashsite',true)
  log('TG_SCENE_READY')
end)
local function inspect(p)
  local tech=p.force.technologies
  local age=script.active_mods['space-age']~=nil
  assert((tech['tg-biter-culture']~=nil)==age and (tech['tg-quantum-planetary']~=nil)==age)
  storage.pending={};storage.count=0;storage.nodes={}
  local function ask(key,value,benefit)
    local id=assert(p.request_translation(value),key)
    storage.pending[id]={key=key,benefit=benefit};storage.count=storage.count+1
  end
  for name,t in pairs(tech) do
    if name:sub(1,3)=='tg-' then
      assert(t.enabled,name)
      table.insert(storage.nodes,name)
      ask('name:'..name,t.localised_name)
      ask('description:'..name,t.localised_description)
      local kind,level=name:match('^tg%-beetle%-(%a+)%-(%d+)$')
      if not kind then kind,level=name:match('^tg%-organism%-(%a+)%-(%d+)$') end
      local effects=t.prototype.effects
      assert(#effects>0,name)
      for _,effect in pairs(effects) do
        if effect.type=='unlock-recipe' then
          ask('recipe:'..effect.recipe,p.force.recipes[effect.recipe].localised_name)
        else
          assert(effect.type=='nothing',name)
          ask('effect:'..name,effect.effect_description,kind and benefits[kind][tonumber(level)])
        end
      end
    end
  end
  local egg=prototypes.item['tg-biter-egg']
  ask('item:tg-biter-egg',egg.localised_name)
  ask('description:tg-biter-egg',egg.localised_description)
  ask('recipe:tg-biter-egg',p.force.recipes['tg-biter-egg'].localised_name)
  if not script.feature_flags.spoiling then
    ask('recipe:tg-biter-discard-egg',p.force.recipes['tg-biter-discard-egg'].localised_name)
  end
  ask('recipe:tg-beetle-electric',p.force.recipes['tg-beetle-electric'].localised_name)
  local core=prototypes.item['tg-factory-organism']
  ask('item:tg-factory-organism',core.localised_name)
  ask('description:tg-factory-organism',core.localised_description)
  assert(tech['tg-cargo-mimics'] and #storage.nodes==(age and 27 or 25),serpent.line(storage.nodes))
end
script.on_event(defines.events.on_string_translated,function(e)
  local q=storage.pending and storage.pending[e.id]
  if not q then return end
  local s=e.result
  assert(e.translated and s~='' and not s:find('Unknown key') and not s:find('__%d+__'),q.key..' '..s)
  if q.benefit then assert(s:find(q.benefit,1,true),s) end
  local spring=q.key:match('^effect:tg%-beetle%-range%-(%d)$')
  if spring then
    local speed=spring=='1' and 6 or 8
    assert(s:find(' '..speed..' tiles/s',1,true) and s:find(' '..(2*speed)..' tiles/s',1,true),s)
  end
  local level=q.key:match('^name:tg%-beetle%-%a+%-(%d+)$')
    or q.key:match('^name:tg%-organism%-%a+%-(%d+)$')
  if level then assert(s:match('^%D+ '..level..'$'),s) end
  log('TG_TEXT '..q.key..' '..s)
  storage.pending[e.id]=nil
end)
script.on_event(defines.events.on_tick,function(event)
  local p=game.connected_players[1]
  if not p or storage.done then return end
  if not storage.pending then inspect(p);return end
  if next(storage.pending) then assert(event.tick<900);return end
  storage.done=true
  local f=p.force
  f.technologies['tg-clockwork-couriers'].researched=true
  f.technologies['automation-science-pack'].researched=true
  f.technologies['logistic-science-pack'].researched=true
  assert(f.add_research('tg-beetle-range-1') and f.add_research('tg-beetle-range-2'))
  assert(#f.research_queue==2 and f.research_queue[2].name=='tg-beetle-range-2')
  p.open_technology_gui('tg-beetle-range-2')
  game.take_screenshot{player=p,show_gui=true,path='research.png',force_render=true}
  log('TG_DELIVERED '..#storage.nodes..' technologies, '..storage.count..' strings')
end)
