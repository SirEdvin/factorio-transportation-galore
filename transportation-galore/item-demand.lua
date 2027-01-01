-- Test one item as an inserter would. A successful decision admits one whole load.
return function(machine,input,stack,recipe,quality)
  if not recipe and machine.get_inventory_name(defines.inventory.crafter_input)~='crafter_input' then
    return input.can_insert(stack)
  end
  local name,grade=stack.name,stack.quality.name
  local out=machine.get_output_inventory()
  if out.is_full() or not input.can_insert{name=name,quality=grade,count=1} then return false end
  if not recipe then return input.is_empty() end
  local p,c=recipe.prototype,prototypes.utility_constants
  local crafts=p.overload_multiplier
  if crafts==0 then
    crafts=1+math.ceil(c.dynamic_recipe_overload_factor*machine.crafting_speed/recipe.energy)
    crafts=math.max(c.minimum_recipe_overload_multiplier,math.min(c.maximum_recipe_overload_multiplier,crafts))
  end
  -- Automatic furnaces can keep filling their product stack past the assembler limit.
  if machine.prototype.fluid_boxes_off_when_no_fluid_recipe~=nil then
    for _,product in ipairs(recipe.products) do
      if product.type=='item' and out.get_item_count_filtered{name=product.name}>=crafts*(product.amount or product.amount_max) then return false end
    end
  end
  for i,ing in ipairs(recipe.ingredients) do
    if ing.type=='item' and ing.name==name and p.get_ingredient_quality(i,quality).name==grade then
      local shortfall=crafts*ing.amount-input.get_item_count{name=name,quality=grade}
      return shortfall>0,shortfall
    end
  end
  return false
end
