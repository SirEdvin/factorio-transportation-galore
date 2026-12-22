local net=require('hydraulic-flumes.network')
local ui={}
local function allowed(p,action)
  return not p.permission_group or p.permission_group.allows_action(defines.input_action[action])
end
local function access(p,n)
  return storage.flumes.enabled and n and n.motor and n.live and n.entity.valid and n.force==p.force
    and n.surface==p.surface and p.controller_type~=defines.controllers.spectator
    and allowed(p,'open_gui') and p.can_reach_entity(n.entity)
end
function ui.close(index)
  local v=storage.flumes.views[index]
  if not v then return end
  storage.flumes.views[index]=nil
  if v.root.valid then v.root.destroy() end
end
local function show(p,v,confirm)
  local root,n=v.root,v.pump
  local g=n.group
  root.clear()
  local function button(parent,key,enabled)
    return parent.add{type='button',name=key,caption={'tg-flume.'..key},enabled=enabled~=false}
  end
  v.confirm=confirm and g or nil
  if confirm then
    local warning=root.add{type='label',caption={'tg-flume.warning',#g.nodes}}
    warning.style.single_line=false
    warning.style.maximal_width=400
    local row=root.add{type='flow'}
    button(row,'cancel');button(row,'confirm')
  else
    root.add{type='label',caption=n.mode and {'tg-flume.mode',{'fluid-name.'..n.mode}} or {'tg-flume.select'}}
    local row=root.add{type='flow'}
    for _,mode in ipairs{'water','lubricant'} do
      local unlocked=mode=='water' or n.force.technologies['tg-flume-lubricant'].researched
      local b=button(row,mode,unlocked and not g.mixed and (not g.fluid or g.fluid==mode) and n.mode~=mode)
      if not unlocked then b.tooltip={'tg-flume.research'} end
    end
    button(root,'flush',g.fluid~=nil and allowed(p,'flush_opened_entity_fluid_system'))
    button(root,'close')
  end
  root.auto_center=true
end
function ui.open(event)
  local p=game.get_player(event.player_index)
  if event.in_gui or p.opened or not p.is_cursor_empty() or not p.selected then return end
  local n=storage.flumes.nodes[p.selected.unit_number]
  if not access(p,n) then return end
  ui.close(p.index)
  local root=p.gui.screen.add{type='frame',name='tg_flume',caption=n.entity.localised_name,direction='vertical'}
  local v={pump=n,root=root}
  storage.flumes.views[p.index]=v
  show(p,v)
  p.opened=root
end
function ui.click(event)
  local v=storage.flumes.views[event.player_index]
  if not v then return end
  local p,n,e=game.get_player(event.player_index),v.pump,event.element
  if not access(p,n) or not v.root.valid or p.opened~=v.root or not allowed(p,'gui_click') then return ui.close(p.index) end
  if not e.valid or not e.enabled or not (e.parent==v.root or e.parent and e.parent.parent==v.root) then return end
  if e.name=='close' then return ui.close(p.index) end
  if e.name=='confirm' and v.confirm==n.group and allowed(p,'flush_opened_entity_fluid_system') then
    net.flush(n)
  elseif e.name=='water' or e.name=='lubricant' then net.select(n,e.name) end
  show(p,v,e.name=='flush')
end
return ui
