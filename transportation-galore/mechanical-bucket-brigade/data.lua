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
  -- Untagged blueprints and repair ghosts identify automatic arms by prototype alone.
  local fresh = role == 'crane'
  local model = fresh and 'arm' or role
  local icon = art .. model .. '-icon.png'
  local station = role == 'station'
  local body = {
    type = 'container', name = name, icon = icon, icon_size = 64,
    flags = {'placeable-player', 'player-creation', 'hide-alt-info'},
    minable = {mining_time = 0.4, result = name}, max_health = 250,
    inventory_size = station and 8 or 0, quality_affects_inventory_size = false,
    collision_box = {{-0.8, -0.8}, {0.8, 0.8}}, selection_box = {{-1, -1}, {1, 1}},
    direction_count = 4, picture = {sheet = {filename = art .. model .. '.png', size = 256, scale = 0.5}},
    radius_visualisation_specification = {distance = 12.5, draw_in_cursor = true, draw_on_selection = true,
      sprite = {filename = art .. 'reach.png', size = 1600, scale = 0.5}},
  }
  if not station then
    table.insert(body.flags, 'no-automated-item-removal')
    table.insert(body.flags, 'no-automated-item-insertion')
  end
  if fresh then body.radius_visualisation_specification.draw_on_selection=false end
  if fresh or role == 'arm' or role == 'junction' then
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
    {type = 'recipe', name = name, enabled = false, hidden = not (fresh and enabled), ingredients = ingredients,
     results = {{type = 'item', name = name, amount = 1}}},
  }
  if fresh and enabled then table.insert(tech.effects, {type = 'unlock-recipe', recipe = name}) end
end
machine('crane', 38, 22)
machine('arm', 38, 22)
machine('station', 39, 22, 1)
machine('junction', nil, 1, 1)
local speed = table.deepcopy(tech)
speed.name = 'tg-brigade-speed'
speed.icon = art .. 'brigade-speed.png'
speed.prerequisites = {tech.name}
speed.effects = {{type = 'nothing', effect_description = {'tg-brigade.speed'}}}
data:extend{tech, speed, {type = 'custom-input', name = 'tg-brigade-toggle', key_sequence = 'CONTROL + B'}}

-- Linked open-gui passes clicks through to chests; consume only with this temporary cursor.
local select={mode={'any-entity'},border_color={.3,1,.6},cursor_box_type='entity'}
data:extend{{type='selection-tool',name='tg-brigade-target',icon=art..'arm-icon.png',icon_size=64,
  flags={'only-in-cursor','spawnable'},hidden=true,stack_size=1,select=select,alt_select=select}}

for _, sound in ipairs{'lift', 'latch'} do
  data:extend{{type = 'sound', name = prefix .. sound, category = 'game-effect',
    filename = art .. sound .. '.ogg', volume = sound == 'lift' and 0.32 or 0.57}}
end
data:extend{
  {type='custom-input',name='tg-open-brigade',key_sequence='',linked_game_control='open-gui',consuming='none'},
  {type='custom-input',name='tg-brigade-reclaim',key_sequence='CONTROL + SHIFT + U'},
}

for _,k in ipairs{'heel','jib','knuckle','bail','ladle0','ladle1','ladle2','ladle3','glint','liquid','jet',
    'bundle','shade-heel','shade-jib','shade-ladle0'} do
  data:extend{{type='sprite',name=prefix..'reach-'..k,filename=art..'reach-'..k..'.png',
    size=(k:find('heel') or k:find('jib')) and 256 or 128,scale=.5}}
end
