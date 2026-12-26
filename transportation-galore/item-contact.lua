-- Inventory numbers alias across classes. Establish the role before opening a slot.
local inv=defines.inventory
local function inspect(e,pick,liquid)
  local p=e.prototype
  if not p.is_building or not p.selectable_in_game or e.name:match('^tg%-')
    or not e.operable or e.to_be_deconstructed() then return end
  local items=not e.has_flag(pick and 'no-automated-item-removal' or 'no-automated-item-insertion')
  local role=e.get_inventory_name(inv.chest)
  if role=='chest' or role=='linked_container_main' then
    if items then return e.get_inventory(inv[role]) end
    return
  end
  local port,recipe,quality
  if e.get_inventory_name(inv.crafter_input)=='crafter_input' then
    recipe,quality=e.get_recipe()
    -- Automatic recipes (furnaces) expose their input before choosing a recipe.
    if not recipe and p.fluid_boxes_off_when_no_fluid_recipe~=nil then return end
    local key=pick and 'crafter_output' or 'crafter_input'
    if items and e.get_inventory_name(inv[key])==key then
      port=e.get_inventory(inv[key])
      if port and (#port==0 or pick and port~=e.get_output_inventory()) then port=nil end
    end
  end
  return port,recipe,quality,liquid and liquid(e,recipe,pick)
end

return function(owner,pos,pick,liquid)
  local target,inventory,recipe,quality
  for _,e in pairs(owner.surface.find_entities_filtered{position=pos,force=owner.force}) do
    local port,r,q,fluid=inspect(e,pick,liquid)
    if port or fluid then
      if target then return end
      target,inventory,recipe,quality=e,port,r,q
    end
  end
  return target,inventory,recipe,quality
end
