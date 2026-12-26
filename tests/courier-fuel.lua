-- Chemical fuel with a real burnt result, absent from the base-game fuel set.
local cell=table.deepcopy(data.raw.item.coal)
cell.name,cell.fuel_value,cell.burnt_result='tg-test-cell','1600kJ','stone'
data:extend{cell}
