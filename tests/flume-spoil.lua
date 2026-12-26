-- A full steel batch would spoil into more than one 50-item ore stack.
if mods['space-age'] then
  local aging=table.deepcopy(data.raw.item['iron-plate'])
  aging.name,aging.spoil_ticks,aging.spoil_result='tg-test-aging',3600,'iron-ore'
  data:extend{aging}
end
