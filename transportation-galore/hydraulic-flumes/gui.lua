local net=require('hydraulic-flumes.network')
local view=require('hydraulic-flumes.display')
local cfg=require('hydraulic-flumes.settings')
local circuit=require('hydraulic-flumes.circuit')
local ui={}
local ops={'<','=','>'}
local quality=script.feature_flags.quality
local services={'pass','pickup','delivery'}
local function allowed(p,action)
  return not p.permission_group or p.permission_group.allows_action(defines.input_action[action])
end
local function access(p,n)
  return storage.flumes.enabled and n and (n.motor or n.role=='channel') and n.live and n.entity.valid and n.force==p.force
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
  local root,n=v.root,v.node
  local g=n.group
  root.clear()
  local function button(parent,key,enabled)
    return parent.add{type='button',name=key,caption={'tg-flume.'..key},enabled=enabled~=false}
  end
  v.confirm=confirm and g or nil
  v.original,v.direction,v.mirror=n.cfg,n.dir,n.entity.mirroring
  if confirm then
    local warning=root.add{type='label',caption={'tg-flume.warning',#g.nodes}}
    warning.style.single_line=false
    warning.style.maximal_width=400
    local row=root.add{type='flow'}
    button(row,'cancel');button(row,'confirm')
  elseif n.motor then
    local actual=g.conflict and '—' or g.afloat
    local capacity=math.max(0,g.capacity-1)
    local requested=circuit.request(n)
    root.add{type='label',caption={'tg-flume.fleet',actual,requested,capacity}}
    if not g.conflict and g.afloat>math.min(requested,capacity) then
      root.add{type='label',caption={'tg-flume.draining'}}
    end
    local stock=root.add{type='flow'}
    v.stock=stock.add{type='label',caption={'tg-flume.stock',n.inv.get_item_count()}}
    button(stock,'deposit');button(stock,'withdraw')
    v.wired=root.add{type='checkbox',caption={'tg-flume.wired'},state=n.cfg.wired}
    local fleet=root.add{type='flow'}
    fleet.add{type='label',caption={'tg-flume.target'}}
    v.target=fleet.add{type='textfield',numeric=true,allow_negative=false,allow_decimal=false,text=tostring(n.cfg.target)}
    v.target.style.width=110
    button(fleet,'apply')
    root.add{type='line'}
    root.add{type='label',caption=n.mode and {'tg-flume.mode',{'fluid-name.'..n.mode}} or {'tg-flume.select'}}
    local row=root.add{type='flow'}
    for _,mode in ipairs{'water','lubricant'} do
      local unlocked=mode=='water' or n.force.technologies['tg-flume-lubricant'].researched
      local b=button(row,mode,unlocked and not g.mixed and (not g.fluid or g.fluid==mode) and n.mode~=mode)
      if not unlocked then b.tooltip={'tg-flume.research'} end
    end
    button(root,'flush',g.fluid~=nil and allowed(p,'flush_opened_entity_fluid_system'))
    button(root,'close')
  else
    local c=n.cfg
    local function list(keys,index)
      local items={}
      for i,k in ipairs(keys) do items[i]={'tg-flume.'..k} end
      return root.add{type='drop-down',items=items,selected_index=index}
    end
    v.service=list(services,c.service=='pickup' and 2 or c.service=='delivery' and 3 or 1)
    root.add{type='label',caption={'tg-flume.neighbor'}}
    v.side=list(cfg.directions,(c.service and cfg.side(n) or (n.dir+3)%4)+1)
    local row=root.add{type='flow'}
    row.add{type='label',caption={'tg-flume.filter'}}
    v.filter=row.add{type='choose-elem-button',elem_type=quality and 'item-with-quality' or 'item'}
    if c.filter then v.filter.elem_value=quality and {name=c.filter.name,quality=c.filter.quality or 'normal'} or c.filter.name end
    if quality then v.any=row.add{type='checkbox',caption={'tg-flume.any'},state=not (c.filter and c.filter.quality)} end
    local gate=c.condition
    local line=root.add{type='flow'}
    v.enable=line.add{type='checkbox',caption={'tg-flume.enable'},state=gate~=nil}
    v.signal=line.add{type='choose-elem-button',elem_type='signal'}
    if gate then v.signal.elem_value=gate.signal end
    v.op=line.add{type='drop-down',items=ops,selected_index=gate and (gate.op=='=' and 2 or gate.op=='>' and 3) or 1}
    v.op.style.width=65
    v.limit=line.add{type='textfield',numeric=true,allow_negative=true,allow_decimal=false,text=tostring(gate and gate.limit or 0)}
    v.limit.style.width=110
    local actions=root.add{type='flow'}
    button(actions,'close');button(actions,'apply')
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
  local v={node=n,root=root}
  storage.flumes.views[p.index]=v
  show(p,v)
  p.opened=root
end
function ui.moved(event)
  local v=storage.flumes.views[event.player_index]
  if v and not access(game.get_player(event.player_index),v.node) then ui.close(event.player_index) end
end
function ui.click(event)
  local v=storage.flumes.views[event.player_index]
  if not v then return end
  local p,n,e=game.get_player(event.player_index),v.node,event.element
  if not access(p,n) or not v.root.valid or p.opened~=v.root or not allowed(p,'gui_click') then return ui.close(p.index) end
  if not e.valid or not e.enabled or not (e.parent==v.root or e.parent and e.parent.parent==v.root) then return end
  if e.type~='button' then return end
  if e.name=='close' then return ui.close(p.index) end
  if v.original~=n.cfg or v.direction~=n.dir or v.mirror~=n.entity.mirroring then return ui.close(p.index) end
  if (e.name=='apply' or e.name=='water' or e.name=='lubricant') and not allowed(p,'paste_entity_settings') then
    return ui.close(p.index)
  end
  if e.name=='apply' then
    if n.motor then
      if not tonumber(v.target.text) then return end
      n.cfg=cfg.read(n,{target=tonumber(v.target.text),wired=v.wired.state})
    else
      local side=v.side.selected_index-1-n.dir
      local tag={service=services[v.service.selected_index],side=(v.mirror and -side or side)%4}
      local f=v.filter.elem_value
      if f then
        tag.filter={name=quality and f.name or f}
        if quality and not v.any.state then tag.filter.quality=f.quality or 'normal' end
      end
      if tag.service~='pass' and v.enable.state then
        tag.condition={signal=v.signal.elem_value,op=ops[v.op.selected_index],limit=tonumber(v.limit.text)}
      end
      local settings=cfg.read(n,tag)
      if tag.condition and not settings.condition then p.print({'tg-flume.invalid'});return end
      n.cfg=settings
      n.refused=nil
      view.section(n)
    end
    return ui.close(p.index)
  elseif e.name=='deposit' or e.name=='withdraw' then
    if not allowed(p,'inventory_transfer') then return end
    local main=p.get_main_inventory()
    if not main or not n.inv.valid then return end
    local from,to=main,n.inv
    if e.name=='withdraw' then from,to=to,from end
    for i=1,#from do
      local slot=from[i]
      if slot.valid_for_read and slot.name=='tg-flume-crate' and to.transfer_from_stack(slot)>0 then break end
    end
    v.stock.caption={'tg-flume.stock',n.inv.get_item_count()}
    return
  elseif e.name=='confirm' and v.confirm==n.group and allowed(p,'flush_opened_entity_fluid_system') then
    net.flush(n)
  elseif e.name=='water' or e.name=='lubricant' then net.select(n,e.name) end
  show(p,v,e.name=='flush')
end
return ui
