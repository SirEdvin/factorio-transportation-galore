-- One trip, two loads. Public chests at the ends, native bucket inventories in between.
local iron, copper = 'iron-plate', 'copper-plate'
local check_profile = require('profile')
local cold
script.on_init(function()
  check_profile()
  remote.call('freeplay', 'set_skip_intro', true)
  remote.call('freeplay', 'set_disable_crashsite', true)
  local surface = game.surfaces[1]
  surface.always_day = true
  surface.request_to_generate_chunks({12, 7}, 1)
  surface.force_generate_chunk_requests()
  local tiles = {}
  for x = -2, 28 do for y = -2, 15 do
    tiles[#tiles+1] = {name = 'stone-path', position = {x, y}}
  end end
  surface.set_tiles(tiles, true, true, true)
  for _, e in pairs(surface.find_entities_filtered{area = {{-2,-2}, {29,16}}, type = {'tree', 'simple-entity', 'resource'}}) do
    e.destroy()
  end
  log('TG_SCENE_READY')
end)
script.on_load(function() cold = storage.saved end)

local function check_cost(force)
  local first = force.technologies['tg-mechanical-bucket-brigade']
  local speed = force.technologies['tg-brigade-speed']
  assert(speed.prerequisites[first.name] and not speed.researched)
  for _, tech in ipairs{first, speed} do
    assert(tech.enabled and not tech.prototype.hidden)
    assert(tech.research_unit_count == 50 and tech.research_unit_energy == 1200)
    local packs = {}
    for _, pack in pairs(tech.research_unit_ingredients) do packs[pack.name] = pack.amount end
    assert(#tech.research_unit_ingredients == 2 and packs['automation-science-pack'] == 1
      and packs['logistic-science-pack'] == 1)
  end
  local function expand(name, count, bill)
    if bill[name] then bill[name] = bill[name] + count; return end
    local recipe = force.recipes[name]
    assert(#recipe.products == 1 and recipe.products[1].name == name)
    local crafts = count / recipe.products[1].amount
    for _, part in pairs(recipe.ingredients) do expand(part.name, part.amount * crafts, bill) end
  end
  local line, belts = {[iron]=0, [copper]=0}, {[iron]=0, [copper]=0}
  expand('tg-brigade-arm', 3, line)
  expand('tg-brigade-station', 2, line)
  expand('fast-transport-belt', 48, belts)
  assert(line[iron] == 414 and line[copper] == 3 and belts[iron] == 552 and belts[copper] == 0)
  log('TG_PRICE line='..serpent.line(line)..' belts='..serpent.line(belts))
end

local function setup(s)
  check_profile()
  assert(settings.startup['tg-enable-mechanical-bucket-brigade'].value)
  local force = game.forces.player
  check_cost(force)
  force.technologies['tg-mechanical-bucket-brigade'].researched = true
  local function make(name, x, y, d)
    return assert(s.create_entity{name = name, position = {x,y}, force = force,
      direction = d or 0, raise_built = true})
  end
  storage.power = make('electric-energy-interface', 6, 9)
  make('substation', 9, 9)
  make('substation', 21, 4)
  for y = 0, 13 do make('transport-belt', 13.5, y+0.5) end
  for _, role in ipairs{'arm','station','junction'} do assert(force.recipes['tg-brigade-'..role].enabled) end
  storage.source = make('tg-brigade-station', 4, 4, 4)
  make('tg-brigade-arm', 10, 4, 4)
  storage.split = make('tg-brigade-junction', 16, 4, 4)
  make('tg-brigade-arm', 16, -2, 4)
  local gate = make('constant-combinator', 18.5, 1.5)
  local red = defines.wire_connector_id.circuit_red
  assert(gate.get_wire_connector(red,true).connect_to(storage.split.get_wire_connector(red,true)))
  gate.get_or_create_control_behavior().get_section(1).set_slot(1,
    {value={type='virtual',name='signal-L',quality='normal'}, min=1})
  make('tg-brigade-arm', 16, 10, 4)
  local ghost = assert(s.create_entity{name = 'entity-ghost', inner_name = 'tg-brigade-station',
    position = {22,10}, direction = 4, force = force, tags = {tg_brigade_mode = 'unload'}})
  local _, sink = ghost.revive{raise_revive = true}
  storage.sink = assert(sink)
  assert(storage.source.insert{name = iron, count = 60} == 60)
  assert(sink.insert{name = copper, count = 800} == 800)
  storage.buckets = {}
  for i, pos in ipairs{{4,4},{10,4},{16,4},{16,10},{22,10}} do
    local bucket = assert(s.find_entity('tg-brigade-bucket', pos))
    assert(not bucket.operable and not bucket.prototype.selectable_in_game)
    storage.buckets[i] = bucket
  end
  assert(#s.find_entities_filtered{name='tg-brigade-bucket'} == 6)
  storage.sender = s.find_entity('tg-brigade-drive',{4,4})
  storage.receiver = s.find_entity('tg-brigade-drive',{10,4})
  log('TG_ENABLED '..serpent.line(script.active_mods))
end

script.on_event(defines.events.on_tick, function(event)
  local t, s = event.tick, game.surfaces[1]
  if t < 2 or storage.done then return end
  if not storage.source then setup(s) end
  if cold and not storage.resumed then
    check_profile()
    assert(t > 90 and t < 100)
    storage.resumed = true
    log('TG_COLD '..t)
  end
  local sink = storage.sink
  local delivered = sink.get_item_count(iron)
  local total = storage.source.get_item_count(iron) + delivered
  local counts = {}
  for i, bucket in ipairs(storage.buckets) do
    counts[i] = bucket.get_item_count(iron)
    total = total + counts[i]
    assert(counts[i] <= 30)
  end
  assert(total == 60, 'plate conservation at '..t..': '..total)
  if t % 20 == 1 then log('TG_COUNTS '..t..' '..table.concat(counts, ',')..' delivered='..delivered) end
  if t == 79 then
    assert(storage.power.destroy())
    assert(storage.sender.energy == 20000 and storage.receiver.energy == 20000)
  elseif t == 90 then
    assert(counts[1] == 30 and counts[2] == 0, table.concat(counts, ','))
    game.forces.player.technologies['tg-brigade-speed'].researched = true
    if game.is_multiplayer() then
      storage.saved = true
      game.server_save('tg')
      log('TG_SAVED sender=30 receiver=0')
    end
  elseif t == 101 then
    assert(counts[1] == 0 and counts[2] == 30)
    log('TG_CONTACT sender=0 receiver=30')
  elseif t == 119 then
    assert(s.create_entity{name='electric-energy-interface',position={6,9},force='player'})
  elseif t == 131 then
    assert(counts[2] == 0 and counts[3] == 30)
  elseif t == 141 then
    assert(counts[3] == 30)
    assert(storage.split.get_signal({type='virtual',name='signal-L'},defines.wire_connector_id.circuit_red)==1)
  elseif t == 151 then
    assert(counts[4] == 30 and s.find_entity('tg-brigade-bucket',{16,-2}).get_item_count()==0)
  elseif t >= 325 and t <= 410 then
    assert(delivered == 0 and counts[4] == 30 and counts[5] == 30 and sink.get_item_count(copper) == 800)
    if t == 410 then
      log('TG_BLOCKED relay=30 receiving=30 output=800')
      assert(sink.remove_item{name = copper, count = 800} == 800)
    end
  end
  if t >= 81 and t <= 119 then
    assert(storage.sender.energy == 10000 and storage.receiver.energy == 10000)
    assert(counts[1] == (t <= 100 and 30 or 0) and counts[1]+counts[2] == 30)
  elseif t >= 121 and t <= 161 then
    -- The empty ladle folds back at the pivot for the whole reset beat.
    local folded = 0
    for _, o in pairs(rendering.get_all_objects('transportation-galore')) do
      if o.type == 'sprite' and o.sprite == 'tg-brigade-reach-ladle0' then
        local p = o.target.position
        if math.abs(p.x-4.83)<.01 and math.abs(p.y-2.9)<.01 then folded=folded+1 end
      end
    end
    assert(folded == 1, 'source did not return to rest')
    assert(counts[1] == (t <= 160 and 0 or 30))
  end
  if not cold and not game.is_multiplayer() and t % 4 == 0 then
    game.take_screenshot{surface=s, position={13,6.6}, resolution={1024,576}, zoom=1.28,
      path=string.format('%03d.png',t/4), show_gui=false, force_render=true, hide_clouds=true}
    log(string.format('TG_FRAME %d %d %d %d',t, storage.source.get_item_count(iron), delivered, sink.get_item_count(copper)))
  end
  if t == 660 then
    assert(delivered == 60 and sink.get_item_count() == 60)
    assert(not storage.saved or storage.resumed)
    storage.done = true
    log('TG_DELIVERED iron=60 in_transit=0')
    if cold then script.finish_test(true) else game.print('Delivered 60 plates. Close Factorio.') end
  end
end)
