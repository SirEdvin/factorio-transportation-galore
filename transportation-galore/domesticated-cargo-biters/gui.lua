local window=require('machine-window')
local plans=require('domesticated-cargo-biters.plans')
local net=require('domesticated-cargo-biters.network')
local workers=require('domesticated-cargo-biters.workers')
local cargo=require('domesticated-cargo-biters.custody')
local picker=require('value-picker')
local selector=require('circuit-selector')
local housing=require('domesticated-cargo-biters.housing')
local ui={}
local function allowed(p,action)
  return p.controller_type~=defines.controllers.spectator and
    (not p.permission_group or p.permission_group.allows_action(defines.input_action[action]))
end
local function access(p,n)
  return storage.colony.enabled and net.live(n) and p.surface==n.surface and p.force==n.force
    and allowed(p,'build') and p.force.technologies['tg-cargo-biters'].researched
end
local function text(k,...) return {'tg-biter.'..k,...} end
local function clear(v)
  if v then for _,draw in ipairs(v.art) do if draw.valid then draw.destroy() end end end
end
local function overlay(p,n,v)
  for id,edge in pairs(n.edges) do
    local other=storage.colony.nodes[id]
    if edge.fault and net.live(other) then
      for _,paint in ipairs{{.025,.018,.012,.92},{1,.16,.03}} do
        table.insert(v.art,rendering.draw_line{surface=n.surface,from=n.entity,to=other.entity,players={p},
          width=paint[1]==1 and 3 or 7,color=paint})
      end
      for _,node in ipairs{n,other} do
        table.insert(v.art,rendering.draw_circle{surface=n.surface,players={p},width=4,color={1,.55,.18},
          target=node.entity,radius=node.half+.25})
      end
    end
  end
end
function ui.cancel(p)
  local previews=storage.colony.previews
  clear(previews[p.index]);previews[p.index]=nil
end
function ui.preview(p)
  local c=storage.colony
  ui.cancel(p)
  if not c.enabled or not p.connected then return end
  local cursor=p.cursor_stack
  local item=cursor and cursor.valid_for_read and cursor.name or p.cursor_ghost and p.cursor_ghost.name.name
  local placing=item=='tg-biter-nest' or item=='tg-biter-provider' or item=='tg-biter-requester'
  local selected=p.selected and c.nodes[p.selected.unit_number]
  if not placing and not (selected and selected.group and access(p,selected)) then return end
  local v={art={}}
  c.previews[p.index]=v
  if not placing then overlay(p,selected,v) end
  for _,n in pairs(placing and c.nodes or selected.group.nest) do
    if n.role=='nest' and net.live(n) and n.surface==p.surface and n.force==p.force then
      local r=net.reach
      for _,fill in ipairs{true,false} do
        table.insert(v.art,rendering.draw_rectangle{surface=n.surface,players={p},filled=fill,width=3,
          color=fill and {.045,.115,.07,.13} or {.6,.95,.66,.92},draw_on_ground=true,
          left_top={n.x-r,n.y-r},right_bottom={n.x+r,n.y+r}})
      end
    end
  end
end
function ui.redraw()
  for _,p in pairs(game.connected_players) do if storage.colony.previews[p.index] then ui.preview(p) end end
end
function ui.close(p)
  local v=storage.colony.views[p.index]
  if v then
    storage.colony.views[p.index]=nil
    picker.dismiss(v)
    clear(v)
    if v.root.valid then
      if p.opened==v.root then p.opened=nil end
      v.root.destroy()
    end
  end
end
local function inventory(parent,inv)
  local field=parent.add{type='inventory',slots_per_row=10,handle_cursor_split=false,handle_cursor_transfer=false}
  field.inventory=inv
  return field
end
local function nest(v,p)
  local n,root=v.node,v.root
  local main=root.add{type='frame',name='main',direction='vertical'}
  v.close=window.title(main,root,n.entity.localised_name)
  local panes=main.add{type='flow',name='panes'};panes.style.horizontal_spacing=12
  local function panel(key,width)
    local frame=panes.add{type='frame',name=key,direction='vertical',style='inside_shallow_frame'}
    frame.style.padding=12;frame.style.width=width;frame.style.vertically_stretchable=true
    return frame
  end
  local player=p.get_main_inventory()
  if player and p.controller_type~=defines.controllers.remote then
    local bag=panel('bag',426)
    bag.add{type='label',caption={'gui.character'}}
    local scroll=bag.add{type='scroll-pane'};scroll.style.maximal_height=420
    v.player=inventory(scroll,player)
  end
  local body=panel('home',426)
  local status=body.add{type='flow'};status.style.vertical_align='center'
  v.diode=status.add{type='sprite',style='status_image'}
  v.status=status.add{type='label'}
  local preview=body.add{type='entity-preview'};preview.entity=n.entity
  preview.style.height=132;preview.style.horizontally_stretchable=true
  v.count=body.add{type='label',name='population',tooltip=text('apron')}
  v.count.style.font='default-bold';v.count.style.top_margin=8;v.count.style.bottom_margin=8
  v.stock=inventory(body,n.inv);v.stock.enabled=v.player~=nil
  v.circuit=root.add{type='frame',name='circuit',direction='vertical'}
  v.circuit.style.width=274
  v.circuit.caption={'gui-control-behavior.circuit-connection'}
  local controls=v.circuit.add{type='frame',style='inside_shallow_frame',direction='vertical',name='controls'}
  controls.style.horizontally_stretchable=true
  local function section(key,cfg)
    local wires=selector.header(controls,key,cfg)
    return window.group(controls,key),wires
  end
  local gate=n.cfg.breed
  local circuit
  circuit,v.wires=section('input',n.cfg)
  v.gate=circuit.add{type='checkbox',name='breed',state=gate.enabled,caption=text('breed'),style='caption_checkbox'}
  local row=circuit.add{type='flow'};v.condition=row
  row.style.vertical_align='center'
  v.signal=row.add{type='choose-elem-button',elem_type='signal'}
  v.signal.elem_value=gate.signal
  v.op=row.add{type='drop-down',items=selector.ops};v.op.style.width=64
  for i,op in ipairs(selector.ops) do if op==gate.op then v.op.selected_index=i end end
  v.right=picker.slot(row,'right',gate.right or gate.limit)
  circuit,v.output=section('output',{})
  v.contents=circuit.add{type='checkbox',style='caption_checkbox',state=false,caption={'gui-control-behavior-modes.read-contents'}}
  v.empty=circuit.add{type='checkbox',style='caption_checkbox',state=false,caption={'gui-control-behavior-modes.container-read-empty-slots'},
    tooltip={'gui-control-behavior-modes.container-read-empty-slots-description'}}
  local report=circuit.add{type='flow'};report.style.vertical_align='center'
  report.add{type='label',caption={'gui-control-behavior-modes-guis.output-signal'}}
  report.style.horizontally_stretchable=true;report.style.horizontal_align='right'
  v.report=report.add{type='choose-elem-button',elem_type='signal'}
  root.auto_center=true
end
-- The chest still owns the outputs. Reflect settings pasted or edited by a second player.
local function outputs(v,red,green)
  local b=v.node.entity.get_or_create_control_behavior()
  local wires=b.output_networks
  v.output.parent.visible=wires~=nil
  if wires then
    v.output.red.state=wires.red;v.output.green.state=wires.green
    selector.update(v.output,red,green)
  end
  v.contents.state=b.read_contents;v.empty.state=b.read_empty_slots
  v.report.parent.visible=b.read_empty_slots
  if b.read_empty_slots then v.report.elem_value=b.empty_slots_signal end
end
local function inspect(v)
  local n=v.node
  local red,green=net.networks(n)
  local wired=red~=nil or green~=nil
  if v.circuit.visible~=wired then
    v.circuit.visible=wired
    v.root.force_auto_center()
  end
  v.condition.visible=v.gate.state
  if v.circuit.visible then selector.update(v.wires,red,green);outputs(v,red,green)
  elseif v.picker then picker.dismiss(v) end
  local status=n.entity.custom_status
  v.status.caption=status and status.label or text('ready')
  local diode=defines.entity_status_diode
  v.diode.sprite=status and status.diode==diode.red and 'utility/status_not_working' or
    status and status.diode==diode.yellow and 'utility/status_yellow' or 'utility/status_working'
  local away=0
  for _ in pairs(n.away) do away=away+1 end
  v.count.caption=text('count',housing.count(n),away)
end
local actions=defines.inventory_actions
local function transfer(v,p,event)
  if not v.player or v.picker or not allowed(p,'gui_inventory_action') then return end
  if p.controller_type==defines.controllers.remote or not v.player.inventory or v.player.inventory~=p.get_main_inventory() then
    ui.close(p);return
  end
  local field,a=event.element,event.action
  if field~=v.player and field~=v.stock then return end
  local inv=field.inventory
  if not inv or not inv.valid then return end
  if a==actions.cursor_transfer and allowed(p,'cursor_transfer') then p.cursor_transfer(inv,event.slot)
  elseif a==actions.cursor_split and allowed(p,'cursor_split') then p.cursor_split(inv,event.slot)
  else
    for _,key in ipairs{'stack_transfer','stack_split','inventory_transfer','inventory_split'} do
      if a==actions[key] and allowed(p,key) then
        p.stack_transfers{source_inventory=inv,index=event.slot,target=field==v.player and v.node.inv or p,transfer_type=a}
        return
      end
    end
  end
end
function ui.open(p,n)
  local old=storage.colony.views[p.index]
  if old and old.resume and old.node==n and old.root.valid then old.resume=nil;return end
  ui.close(p)
  if not n or not access(p,n) or not allowed(p,'open_gui') then return end
  local root
  if n.role=='nest' then
    p.opened=nil
    root=p.gui.screen.add{type='frame',style='invisible_frame',name='tg_colony',direction='horizontal'}
    root.style.vertical_align='top'
  else
    -- Only attach a panel if a failed approach needs a retry button.
    local fault=false
    for _,edge in pairs(n.edges) do if edge.fault and not edge.trial then fault=true;break end end
    if not fault then return end
    root=p.gui.relative.add{type='flow',name='tg_colony',direction='vertical',
      anchor={gui=defines.relative_gui_type.container_gui,position=defines.relative_gui_position.right,name=n.entity.name}}
  end
  local cfg=n.cfg
  local v={art={},node=n,root=root,cfg=cfg,group=n.group,buttons={}}
  storage.colony.views[p.index]=v
  overlay(p,n,v)
  if n.role=='nest' then nest(v,p);inspect(v);p.opened=root end
  for id,edge in pairs(n.edges) do
    local z=storage.colony.nodes[id]
    if edge.fault and not edge.trial then
      local button=(v.circuit and root.main or root).add{type='button',caption=text('trial',z.x,z.y),tooltip=text(edge.fault,z.x,z.y)}
      if not v.circuit then button.style.maximal_width=204 end
      v.buttons[#v.buttons+1]={button=button,edge=edge,id=id}
    end
  end
end
function ui.closed(p,event)
  local v=storage.colony.views[p.index]
  if v and v.picker and event.name==defines.events.on_gui_closed then
    picker.dismiss(v)
    v.resume=true
  else ui.close(p) end
  ui.cancel(p)
end
local function current(p,v)
  local n=v.node
  local owner=v.circuit and v.root or n.entity
  if not v.root.valid or not access(p,n) or not allowed(p,'open_gui') or
      (p.opened~=owner and not (v.resume and not p.opened)) or
      (p.controller_type~=defines.controllers.remote and not p.can_reach_entity(n.entity)) then
    ui.close(p);return false
  end
  if v.resume then
    if p.opened_gui_type==defines.gui_type.none then p.opened=owner end
    v.resume=nil
    if p.opened~=owner then ui.close(p);return false end
  end
  if v.cfg~=n.cfg or v.group~=n.group then
    ui.open(p,n);return false
  end
  return true
end
function ui.refresh()
  for index,v in pairs(storage.colony.views) do
    if current(game.get_player(index),v) and v.wires then inspect(v) end
  end
end

local function commit(v,e,p,value)
  local n=v.node
  local cfg=plans.settings(n.role,n.cfg)
  if v.wires then
    local gate=cfg.breed
    if not net.connected(n) then ui.open(p,n);return end
    if e==v.contents or e==v.empty or e==v.report or e==v.output.red or e==v.output.green then
      local b=n.entity.get_or_create_control_behavior()
      if e==v.output.red or e==v.output.green then
        local wires=b.output_networks
        if wires and allowed(p,'set_control_behavior_output_networks') then wires[e.name]=e.state;b.output_networks=wires end
      elseif allowed(p,'set_circuit_mode_of_operation') then
        if e==v.contents then b.read_contents=e.state
        elseif e==v.empty then b.read_empty_slots=e.state
        elseif not e.elem_value or selector.signal(e.elem_value) then b.empty_slots_signal=e.elem_value end
      end
      inspect(v);return
    end
    local input=e==v.wires.red or e==v.wires.green
    if not allowed(p,input and 'set_control_behavior_input_networks' or 'set_circuit_condition') then ui.open(p,n);return end
    if e==v.gate then gate.enabled=e.state
    elseif e==v.signal then gate.signal=e.elem_value or gate.signal;e.elem_value=gate.signal
    elseif e==v.op then gate.op=selector.ops[e.selected_index]
    elseif e==v.right then
      gate.right,gate.limit=nil,nil
      if type(value)=='table' then gate.right=value else gate.limit=value end
      picker.show(v.right,value)
    elseif input then cfg['input_'..e.name]=e.state
    else return end
    n.cfg=plans.settings(n.role,cfg);v.cfg=n.cfg
    workers.observe(n);inspect(v);return
  end
end
function ui.edit(event)
  local c,p=storage.colony,game.get_player(event.player_index)
  local v=c.views[p.index]
  if not v or not current(p,v) then return end
  local n,e,ev=v.node,event.element,defines.events
  if not e or not e.valid or not e.enabled then return end
  if v.circuit and event.name==ev.on_gui_inventory_action then return transfer(v,p,event) end
  if e==v.close and event.name==ev.on_gui_click then return ui.close(p) end
  if not allowed(p,'paste_entity_settings') or not allowed(p,'gui_click') then ui.close(p);return end
  if v.picker then
    local d=v.picker
    if not d.owner.valid or not d.owner.enabled then return picker.dismiss(v) end
    local value=picker.edit(d,event)
    if value==nil then return end
    picker.dismiss(v)
    if value~=false then commit(v,d.owner,p,value) end
    return
  end
  local parent=e.parent
  while parent and parent~=v.root do parent=parent.parent end
  if not parent then return end
  if event.name==ev.on_gui_checked_state_changed or event.name==ev.on_gui_elem_changed or event.name==ev.on_gui_selection_state_changed then
    commit(v,e,p);return
  end
  if event.name~=ev.on_gui_click then return end
  if e==v.right and net.connected(n) and v.gate.state then
    local gate=n.cfg.breed
    v.picker=picker.open(p,e,gate.right or gate.limit,'signal')
    v.root.enabled=false;return
  end
  for _,entry in ipairs(v.buttons) do
    if event.element==entry.button and n.edges[entry.id]==entry.edge and access(p,c.nodes[entry.id]) then
      net.retry(entry.edge); ui.open(p,n); return
    end
  end
end
function ui.rescue(event)
  local p,c=game.get_player(event.player_index),storage.colony
  if p.controller_type==defines.controllers.remote or not allowed(p,'begin_mining') or not allowed(p,'inventory_transfer') then return end
  local inv=p.get_main_inventory()
  if not inv then return end
  local w=p.selected and c.workers[p.selected.unit_number]
  if w and w.entity.force==p.force and p.can_reach_entity(w.entity) and not w.leg then
    workers.recover(w,false,inv); return
  end
  for _,o in pairs(c.salvage) do
    local e=o.entity
    if o.hidden and e.valid and e.force==p.force and e.surface==p.surface and
        net.distance(event.cursor_position,e.position)<2 and p.can_reach_entity(e) then cargo.expose(o,inv); return end
  end
end
return ui
