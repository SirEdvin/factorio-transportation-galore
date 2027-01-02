-- Exercise saved circuit choices on a revived core. In the direct run,
-- keep its window open while attaching the first external wire.
local s=require('organism-scene')
local ids=defines.wire_connector_id
local function signal(l) return {type='virtual',name='signal-'..l,quality='normal'} end
local function condition(l) return {enabled=true,left=signal(l),op=6,right=0} end
local function link(b,join)
  for _,color in ipairs{'red','green'} do
    for k,e in pairs{input=b.bus,output=b.reader} do
      local a=b.c.get_wire_connector(ids['combinator_'..k..'_'..color],true)
      local z=e.get_wire_connector(ids['circuit_'..color],true)
      if join then assert(a.connect_to(z)) else assert(a.disconnect_from(z)) end
    end
  end
end
local function signals(b,run,grow)
  local rows={}
  if run then rows[#rows+1]={value=signal('A'),min=1} end
  if grow then rows[#rows+1]={value=signal('B'),min=1} end
  b.bus.get_or_create_control_behavior().get_section(1).filters=rows
end
local function verify(b,expected)
  for _,color in ipairs{'red','green'} do
    for i,letter in ipairs{'G','T','M','S','R'} do
      local value=b.reader.get_signal(signal(letter),ids['circuit_'..color])
      assert(value==expected[i],serpent.line{game.tick,color,letter,value,expected[i]})
    end
  end
end
local function setup(b)
  game.forces.player.technologies['tg-organism-growth-1'].researched=true
  -- Stale top-level switches must not become invisible vetoes.
  local tags={enabled=false,grow=false,run=condition('A'),expand=condition('B'),report=true}
  local ghost=assert(game.surfaces[1].create_entity{name='entity-ghost',inner_name=s.core,position={40.5,.5},
    force='player',tags={tg_organism=tags}})
  local _,e=ghost.revive{raise_revive=true};b.c=assert(e)
  assert(remote.call('tg-organism-test','choices',e.unit_number)==0)
  b.bus=s.put('constant-combinator',36,-3);b.reader=s.put('small-electric-pole',44,3)
  b.box=s.put(s.chest,37,0);b.iron=s.put(s.chest,43,0)
  b.src=s.put(s.asm,40,-5,'iron-gear-wheel');b.dst=s.put(s.asm,45,0,'automation-science-pack')
end
local cold=false
script.on_load(function() cold=storage.saved or false end)
script.on_event(defines.events.on_tick,function(event)
  local b,t=storage,event.tick-2
  if b.saved and not cold then return end
  if t==0 then setup(b)
  elseif t==500 then
    local c=s.read(b.c);assert(c.members[b.dst.unit_number] and c.growth==87,serpent.line(c))
    b.target=s.put(s.asm,60,0,'iron-gear-wheel')
    s.stock(b.iron,'iron-plate',12);s.stock(b.box,'copper-plate',2)
    assert(b.src.get_output_inventory()[1].set_stack{name='iron-gear-wheel',count=2})
  elseif t==550 then
    local c=s.read(b.c);assert(c.steps>0 and c.served==2 and s.input(b.dst).get_item_count()==4)
    s.near(c.transfer,4998.8);s.input(b.src).clear();s.input(b.dst).clear()
    s.stock(b.box,'copper-plate',1)
    assert(b.src.get_output_inventory()[1].set_stack{name='iron-gear-wheel',count=1})
    b.paused=c;signals(b,true,false)
    local p=game.get_player(1)
    if p then
      assert(p.teleport({b.c.position.x,b.c.position.y+4}));p.opened=b.c
      local v=p.gui.screen.tg_organism;assert(v and p.opened==v and not v.children[2].visible)
    end
    link(b,true)
  elseif t==564 then
    verify(b,{87,4998,2,2,2})
    local p=game.get_player(1)
    if p then assert(p.gui.screen.tg_organism.children[2].visible);p.opened=nil end
  elseif t==608 then
    local c=s.read(b.c)
    assert(c.steps==b.paused.steps and c.served==2 and c.growth==88,serpent.line{c,b.paused})
    s.near(c.transfer,4995.2);verify(b,{88,4995,2,2,2});signals(b,false,true)
  elseif t==627 then
    b.sleep=s.read(b.c);assert(b.sleep.served==0);verify(b,{88,4995,2,2,0})
    if not script.test_arg then b.saved=true;game.server_save('tg');log('TG_SAVED') end
  elseif t==690 then
    local c=s.read(b.c);verify(b,{88,4995,2,2,0})
    for _,k in ipairs{'growth','transfer','elapsed','budget','steps','paid','consumer'} do assert(c[k]==b.sleep[k],k) end
    signals(b,false,false);link(b,false)
  elseif t==710 then
    local c=s.read(b.c);assert(c.steps==b.sleep.steps+40 and c.elapsed==b.sleep.elapsed+20)
    verify(b,{0,0,0,0,0});b.resumed=c;link(b,true)
  elseif t==735 then
    local c=s.read(b.c);assert(c.steps==b.resumed.steps and c.elapsed==b.resumed.elapsed)
    verify(b,{c.growth,4995,2,2,0});signals(b,true,true)
  elseif t==802 then
    local c=s.read(b.c);assert(c.steps>b.resumed.steps and c.served==0)
    verify(b,{c.growth,4995,2,2,0})
    -- One source-only assembler, two gears and one copper for the same
    -- receiver. No iron remains to turn the gear source into a consumer.
    assert(b.iron.get_item_count()==0 and s.input(b.src).get_item_count()==6)
    s.input(b.dst).clear();s.stock(b.box,'copper-plate',1)
    assert(b.src.get_output_inventory()[1].set_stack{name='iron-gear-wheel',count=2})
  elseif t==865 then
    local c=s.read(b.c);assert(c.served==1 and s.input(b.dst).get_item_count()==3,serpent.line(c))
    s.near(c.transfer,5001);verify(b,{c.growth,5001,2,2,1})
  elseif t==925 then
    local c=s.read(b.c);assert(c.served==0);verify(b,{c.growth,5001,2,2,0});b.c.destroy()
  elseif t==935 then
    assert(game.surfaces[1].count_entities_filtered{name='tg-organism-meter'}==0)
    verify(b,{0,0,0,0,0})
    log('TG_DELIVERED automatic, growth hold, sleep, disconnect, reconnect, cleanup');script.finish_test(true)
  end
end)
