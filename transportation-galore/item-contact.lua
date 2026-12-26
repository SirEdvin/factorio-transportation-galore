-- Resolve the exact building and current port at contact, never a nearby substitute.
local inv=defines.inventory
local kinds={'container','logistic-container','assembling-machine','furnace'}
local with_tanks={table.unpack(kinds)}
with_tanks[#with_tanks+1]='storage-tank'
return function(owner,pos,pick,liquid)
  local target
  for _,e in pairs(owner.surface.find_entities_filtered{position=pos,type=liquid and with_tanks or kinds,force=owner.force}) do
    if e.operable and not e.to_be_deconstructed() and not e.name:match('^tg%-') and
      (liquid or not e.has_flag(pick and 'no-automated-item-removal' or 'no-automated-item-insertion')) then
      if target then return end
      target=e
    end
  end
  if not target then return end
  if target.type=='storage-tank' then return target end
  local items=not target.has_flag(pick and 'no-automated-item-removal' or 'no-automated-item-insertion')
  if target.type=='container' or target.type=='logistic-container' then
    return target,items and target.get_inventory(inv.chest)
  end
  local recipe,quality=target.get_recipe()
  if target.type=='assembling-machine' and not recipe then return end
  return target,items and target.get_inventory(pick and inv.crafter_output or inv.crafter_input),recipe,quality
end
