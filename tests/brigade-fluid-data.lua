-- Two inputs (one temperature limited), one output. Only in the probe mod.
local recipe = table.deepcopy(data.raw.recipe['heavy-oil-cracking'])
recipe.name = 'tg-probe-steam'
recipe.ingredients[2] = {type='fluid', name='steam', amount=40, minimum_temperature=200, maximum_temperature=450}
local mixed=table.deepcopy(recipe)
mixed.name='tg-probe-mixed'
mixed.main_product='light-oil'
mixed.results[#mixed.results+1]={type='item',name='iron-plate',amount=1}
data:extend{recipe,mixed}
