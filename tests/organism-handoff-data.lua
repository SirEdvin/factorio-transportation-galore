-- Companion only: choose a specific input among two, and a hot machine output.
local sink=table.deepcopy(data.raw.recipe['heavy-oil-cracking'])
sink.name='tg-probe-steam-input'
sink.ingredients[2]={type='fluid',name='steam',amount=40,minimum_temperature=200,maximum_temperature=450}
local source=table.deepcopy(data.raw.recipe['heavy-oil-cracking'])
source.name='tg-probe-steam-output'
source.results={{type='fluid',name='steam',amount=20,temperature=400}}
source.main_product='steam'
source.icon=data.raw.fluid.steam.icon
source.icons=nil
local feed=table.deepcopy(data.raw.recipe['iron-gear-wheel'])
feed.name='tg-probe-feed'
feed.ingredients={{type='item',name=mods['space-age'] and 'nutrients' or 'iron-plate',amount=2}}
for _,r in ipairs{source,sink,feed} do r.auto_recycle=false end
data:extend{source,sink,feed}
local bulk=table.deepcopy(feed)
bulk.name='tg-organism-bulk'
bulk.ingredients={{type='item',name='iron-plate',amount=100}}
local banned=table.deepcopy(data.raw.container['steel-chest'])
banned.name='probe-locked';banned.next_upgrade=nil
table.insert(banned.flags,'no-automated-item-removal')
data:extend{bulk,banned}

-- Exercise recipe metadata independently of the vanilla barrel loop.
local partial=table.deepcopy(data.raw.recipe['iron-gear-wheel'])
partial.name='tg-probe-partial-gears'
partial.results[1].amount=4
partial.results[1].ignored_by_stats=2
local mixed=table.deepcopy(source)
mixed.name='tg-probe-partial-steam'
mixed.results[1].ignored_by_stats=5
local receiver=table.deepcopy(sink)
receiver.name='tg-probe-partial-consumer'
receiver.ingredients[2].ignored_by_stats=20
for _,r in ipairs{partial,mixed,receiver} do r.auto_recycle=false end
data:extend{partial,mixed,receiver}
