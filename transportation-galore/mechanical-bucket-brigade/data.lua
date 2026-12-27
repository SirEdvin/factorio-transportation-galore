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

local name = prefix .. 'crane'
local icon = art .. 'arm-icon.png'
local connector = {points={wire={red={-1.48,.236},green={1.48,.236}},
  shadow={red={-.716,1.54},green={2.244,1.54}}}}
data:extend{
  {type = 'container', name = name, icon = icon, icon_size = 64,
    flags = {'placeable-player', 'player-creation', 'hide-alt-info',
      'no-automated-item-removal', 'no-automated-item-insertion'},
    minable = {mining_time = 0.4, result = name}, max_health = 250,
    inventory_size = 0, quality_affects_inventory_size = false,
    collision_box = {{-1.8,-1.8},{1.8,1.8}}, selection_box = {{-2,-2},{2,2}},
    direction_count = 4, picture = {sheet = {filename = art .. 'crane.png', size = 384, scale = 0.5}},
    radius_visualisation_specification = {distance = 12.5, draw_in_cursor = true, draw_on_selection = false,
      sprite = {filename = art .. 'crane-reach.png', size = 1600, scale = 0.5}},
    circuit_connector = {connector, connector, connector, connector}, circuit_wire_max_distance = 9},
  {type = 'item', name = name, icon = icon, icon_size = 64, subgroup = 'inserter',
    order = 'z[brigade]-crane', place_result = name, stack_size = 50, hidden = not enabled},
  {type = 'recipe', name = name, enabled = false, hidden = not enabled,
    ingredients = {{type = 'item', name = 'iron-plate', amount = 38},
      {type = 'item', name = 'iron-gear-wheel', amount = 22}},
    results = {{type = 'item', name = name, amount = 1}}},
}
if enabled then table.insert(tech.effects, {type = 'unlock-recipe', recipe = name}) end
local speed = table.deepcopy(tech)
speed.name = 'tg-brigade-speed'
speed.icon = art .. 'brigade-speed.png'
speed.prerequisites = {tech.name}
speed.effects = {{type = 'nothing', effect_description = {'tg-brigade.speed'}}}
data:extend{tech, speed}

local select={mode={'any-entity'},border_color={.3,1,.6},cursor_box_type='entity'}
data:extend{{type='selection-tool',name='tg-brigade-target',icon=icon,icon_size=64,
  flags={'only-in-cursor','spawnable'},hidden=true,stack_size=1,select=select,alt_select=select}}

for _, sound in ipairs{'lift', 'latch'} do
  data:extend{{type = 'sound', name = prefix .. sound, category = 'game-effect',
    filename = art .. sound .. '.ogg', volume = sound == 'lift' and 0.32 or 0.57}}
end
data:extend{
  {type='custom-input',name='tg-brigade-reclaim',key_sequence='CONTROL + SHIFT + U'},
}

for _,k in ipairs{'heel','jib','knuckle','bail','ladle0','ladle1','ladle2','ladle3','glint','liquid','jet',
    'bundle','shade-heel','shade-jib','shade-ladle0'} do
  data:extend{{type='sprite',name=prefix..'reach-'..k,filename=art..'reach-'..k..'.png',
    size=(k:find('heel') or k:find('jib')) and 256 or 128,scale=.5}}
end
