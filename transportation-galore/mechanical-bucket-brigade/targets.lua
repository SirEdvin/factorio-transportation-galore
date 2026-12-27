local cfg=require('mechanical-bucket-brigade.settings')
local resolve=require('mechanical-bucket-brigade.contact').resolve
local display=require('mechanical-bucket-brigade.display')
local links=require('mechanical-bucket-brigade.links')
local targets={tool='tg-brigade-target'}

-- A ghost is intent only. Never use a prototype inventory number for transfer.
local function building(n,q,key)
  local e=resolve(n.entity,q,key=='take')
  if e then return e end
  for _,ghost in pairs(n.entity.surface.find_entities_filtered{position=q,force=n.entity.force,type='entity-ghost'}) do
    local p=ghost.ghost_prototype
    if p.is_building and not p.name:match('^tg%-') and p.selectable_in_game then
      local banned=key=='take' and 'no-automated-item-removal' or 'no-automated-item-insertion'
      if not p.has_flag(banned) and (p.get_inventory_size(defines.inventory.chest) or 0)>0
        or p.two_direction_only~=nil and not p.maximum_temperature and p.fluid_capacity>0 then return ghost end
      for _,box in pairs(p.fluidbox_prototypes) do
        if box.production_type==(key=='take' and 'output' or 'input') then return ghost end
      end
    end
  end
end

function targets.get(n,p,key)
  local q=cfg.tile(n,p)
  if not p.peer then return building(n,q,key) end
  local peer=links.at(n.entity.surface,n.entity.force,q,true)
  return peer and peer.entity,peer
end

function targets.clear(index)
  local views=storage.brigade.previews
  for _,o in pairs(views[index] or {}) do if o.valid then o.destroy() end end
  views[index]=nil
end

local function mark(list,p,q,radius,ghost)
  list[#list+1]=rendering.draw_circle{surface=p.surface,target=q,players={p},width=2,radius=radius,
    color=ghost and {.6,.76,1} or {.97,1,.78},filled=not ghost and radius<.2}
end

function targets.preview(p,v)
  targets.clear(p.index)
  if not storage.brigade.enabled then return end
  local list={}
  local s=p.surface
  if v then
    local n=v.n
    display.guide(n,n.cfg,p,list,true)
    if v.key then
      for _,e in pairs(s.find_entities_filtered{position=n.entity.position,radius=12,force=p.force,name={cfg.crane,'entity-ghost'}}) do
        if e~=n.entity and not e.to_be_deconstructed() and (e.name==cfg.crane or e.ghost_name==cfg.crane)
            and cfg.offset(n,e.position.x-n.entity.position.x,e.position.y-n.entity.position.y,true) then
          mark(list,p,e.position,.79,e.type=='entity-ghost')
        end
      end
      for x=-5.5,5.5 do for y=-5.5,5.5 do
        local point=cfg.offset(n,x,y)
        if point then
          local q=cfg.tile(n,point)
          local e=building(n,q,v.key)
          if e then mark(list,p,q,.14,e.type=='entity-ghost') end
        end
      end end
    end
  else
    local stack=p.cursor_stack
    local item=stack and stack.valid_for_read and stack.prototype or p.cursor_ghost and p.cursor_ghost.name
    if item and item.place_result then
      for _,e in pairs(s.find_entities_filtered{position=p.position,radius=24,force=p.force,name=cfg.crane}) do
        local n=storage.brigade.nodes[e.unit_number]
        if n then display.guide(n,n.cfg,p,list,item.place_result.name==cfg.crane) end
      end
    elseif p.selected and p.selected.name==cfg.crane and p.selected.force==p.force then
      local n=storage.brigade.nodes[p.selected.unit_number]
      if n then display.guide(n,n.cfg,p,list,true) end
    end
  end
  if #list>0 then storage.brigade.previews[p.index]=list end
end

function targets.toggle(v,event,c)
  local n,key,q=v.n,v.key,event.cursor_position
  local base=n.entity.position
  local point=cfg.offset(n,math.floor(q.x)+.5-base.x,math.floor(q.y)+.5-base.y)
  for _,e in pairs(event.entities) do
    if e.valid and e.force==n.entity.force and (e.name==cfg.crane or e.type=='entity-ghost' and e.ghost_name==cfg.crane)
        and math.abs(q.x-e.position.x)<2 and math.abs(q.y-e.position.y)<2 then
      point=cfg.offset(n,e.position.x-base.x,e.position.y-base.y,true)
      break
    end
  end
  if not point then return end
  local list=c[key]
  local target=targets.get(n,point,key)
  for i,t in ipairs(list) do
    if t.f==point.f and t.r==point.r or target and target==targets.get(n,t,key) then
      table.remove(list,i);return true
    end
  end
  if not target or target.to_be_deconstructed() then return end
  list[#list+1]=point
  return true
end
return targets
