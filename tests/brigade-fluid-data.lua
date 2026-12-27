-- Two inputs (one temperature limited), one output. Only in the probe mod.
local recipe = table.deepcopy(data.raw.recipe['heavy-oil-cracking'])
recipe.name = 'tg-probe-steam'
recipe.ingredients[2] = {type='fluid', name='steam', amount=40, minimum_temperature=200, maximum_temperature=450}
local mixed=table.deepcopy(recipe)
mixed.name='tg-probe-mixed'
mixed.main_product='light-oil'
mixed.results[#mixed.results+1]={type='item',name='iron-plate',amount=1}
data:extend{recipe,mixed}

-- Three crafts fit exactly, so the final two plates are both wanted and all that fits.
local bulk=table.deepcopy(data.raw.recipe['iron-gear-wheel'])
bulk.name='tg-probe-bulk'
bulk.ingredients[1].amount=34
bulk.allow_inserter_overload=false
bulk.auto_recycle=false
data:extend{bulk}

local tank=table.deepcopy(data.raw['storage-tank']['storage-tank'])
tank.name='probe-reservoir'
tank.next_upgrade=nil
data:extend{tank}
for _,role in ipairs{'stock','insertion','removal'} do
  local chest=table.deepcopy(data.raw.container['steel-chest'])
  chest.name='probe-'..role
  chest.next_upgrade=nil
  if role~='stock' then table.insert(chest.flags,'no-automated-item-'..role) end
  data:extend{chest}
end

-- Simulate removing and restoring a fluid provider across the recovery saves.
if settings.startup['tg-enable-mechanical-bucket-brigade'].value then
  local fluid=table.deepcopy(data.raw.fluid.steam)
  fluid.name='tg-probe-vapour'
  data:extend{fluid}
end
