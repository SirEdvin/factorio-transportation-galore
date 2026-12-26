local enabled = settings.startup['tg-enable-mechanical-bucket-brigade'].value
local prefix = 'tg-brigade-'
local art = '__transportation-galore__/mechanical-bucket-brigade/art/'
local tech = {
  type = 'technology', name = 'tg-mechanical-bucket-brigade',
  icon = art .. 'mechanical-bucket-brigade.png', icon_size = 256,
  enabled = enabled, hidden = not enabled, prerequisites = {'logistic-science-pack'},
  unit = {count = 50, time = 20, ingredients = {{'automation-science-pack', 1}, {'logistic-science-pack', 1}}},
  effects = {},
}

local function machine(role, plates, gears, circuits)
  local name = prefix .. role
  local icon = art .. role .. '-icon.png'
  local station = role == 'station'
  local body = {
    type = 'container', name = name, icon = icon, icon_size = 64,
    flags = {'placeable-player', 'player-creation', 'hide-alt-info'},
    minable = {mining_time = 0.4, result = name}, max_health = 250,
    inventory_size = station and 8 or 0, quality_affects_inventory_size = false,
    collision_box = {{-0.8, -0.8}, {0.8, 0.8}}, selection_box = {{-1, -1}, {1, 1}},
    direction_count = 4, picture = {sheet = {filename = art .. role .. '.png', size = 256, scale = 0.5}},
    radius_visualisation_specification = {distance = 12.5, draw_in_cursor = true, draw_on_selection = true,
      sprite = {filename = art .. 'reach.png', size = 1600, scale = 0.5}},
  }
  if not station then
    table.insert(body.flags, 'no-automated-item-removal')
    table.insert(body.flags, 'no-automated-item-insertion')
  end
  if role == 'junction' then
    local connector = {points = {wire = {red = {-0.79, -0.15}, green = {0.79, -0.15}},
      shadow = {red = {-0.12, 1}, green = {1.46, 1}}}}
    body.circuit_connector = {connector, connector, connector, connector}
    body.circuit_wire_max_distance = 9
  end
  local ingredients = {
    {type = 'item', name = plates and 'iron-plate' or 'tg-brigade-arm', amount = plates or 1},
    {type = 'item', name = 'iron-gear-wheel', amount = gears},
  }
  if circuits then table.insert(ingredients, {type = 'item', name = 'electronic-circuit', amount = circuits}) end
  data:extend{body,
    {type = 'item', name = name, icon = icon, icon_size = 64, subgroup = 'inserter',
     order = 'z[brigade]-' .. role, place_result = name, stack_size = 50, hidden = not enabled},
    {type = 'recipe', name = name, enabled = false, hidden = not enabled, ingredients = ingredients,
     results = {{type = 'item', name = name, amount = 1}}},
  }
  if enabled then table.insert(tech.effects, {type = 'unlock-recipe', recipe = name}) end
end
machine('arm', 38, 22)
machine('station', 39, 22, 1)
machine('junction', nil, 1, 1)
local speed = table.deepcopy(tech)
speed.name = 'tg-brigade-speed'
speed.icon = art .. 'brigade-speed.png'
speed.prerequisites = {tech.name}
speed.effects = {{type = 'nothing', effect_description = {'tg-brigade.speed'}}}
data:extend{tech, speed, {type = 'custom-input', name = 'tg-brigade-toggle', key_sequence = 'CONTROL + B'}}

for _, sound in ipairs{'lift', 'latch'} do
  data:extend{{type = 'sound', name = prefix .. sound, category = 'game-effect',
    filename = art .. sound .. '.ogg', volume = sound == 'lift' and 0.32 or 0.57}}
end
local function clips(dir, x, y, long)
  local radius = long and 3 or 1.5
  local length = long and 640 or 448
  for _, fill in ipairs{'full', 'empty'} do
    local id = (long and 'long-' or '') .. dir .. '-' .. fill
    local frame = {filename = art .. id .. '.png', width = x == 0 and 384 or length,
      height = y == 0 and 384 or length, scale = 0.5,
      shift = {x*radius + (x < 0 and 0.5 or 0), y*radius - 1.25}}
    for _, phase in ipairs(long and {'extend', 'return'} or {'extend', 'return', 'reset', 'idle'}) do
      local clip = table.deepcopy(frame)
      clip.type, clip.name = 'animation', prefix .. phase .. '-' .. id
      clip.frame_count, clip.line_length, clip.allow_reducing_frames = 25, 5, false
      -- Native playback advances before display. Keep frame 20 in this stroke, not the next loop.
      if phase == 'extend' then
        clip.frame_sequence = {1,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20}
      elseif phase == 'return' then
        clip.frame_sequence = {21,21,22,23,24,25,15,14,13,12,11,10,9,8,7,6,5,4,3,2,1}
      end
      if phase == 'idle' then clip.frame_count = 1 end
      if phase == 'reset' then clip.frame_count, clip.run_mode = 6, 'forward-then-backward' end
      data:extend{clip}
    end
  end
end
for dir, offset in pairs{e = {1, 0}, w = {-1, 0}, n = {0, -1}, s = {0, 1}} do
  clips(dir, offset[1], offset[2], false)
  clips(dir, offset[1], offset[2], true)
end
