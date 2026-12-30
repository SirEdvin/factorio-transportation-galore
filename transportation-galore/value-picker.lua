-- The native signal chooser cannot include a constant, and item-with-quality
-- always returns an exact quality. Keep the missing choices in the same window.
local picker={}
local quality=script.feature_flags.quality
local function text(key,...) return {'tg-picker.'..key,...} end
local function sprite(kind,name)
  return (kind=='virtual' and 'virtual-signal' or kind or 'item')..'/'..name
end

function picker.show(button,value)
  button.sprite=nil;button.quality=nil;button.caption='';button.tooltip=''
  if type(value)=='number' then
    button.caption=tostring(value)
    button.style.font_color={1,1,1}
    button.style.hovered_font_color={0,0,0}
    button.style.width=math.max(40,16+#button.caption*10)
    button.tooltip=text('constant',value)
  else
    button.style.width=40
    if not value then return end
    button.sprite=sprite(value.type,value.name)
    local proto=prototypes[value.type=='virtual' and 'virtual_signal' or value.type or 'item'][value.name]
    button.tooltip=proto.localised_name
    if quality and (value.type or 'item')=='item' then
      button.quality=value.quality
      local rule=value.comparator and value.comparator..' ' or ''
      button.tooltip={'',proto.localised_name,'\n',rule,value.quality and prototypes.quality[value.quality].localised_name or text('any')}
    end
  end
end

function picker.slot(parent,name,value)
  local b=parent.add{type='sprite-button',name=name,style='slot_button'}
  picker.show(b,value)
  return b
end

-- Dense small numbers, then 10, 20, ... 100, 200, ... . The field owns
-- the exact value; approximating the thumb never changes the typed integer.
local function steps(min,max)
  if min<0 then
    local negative,values=steps(0,-min),{}
    for i=#negative,2,-1 do values[#values+1]=-negative[i] end
    for _,x in ipairs(steps(0,max)) do values[#values+1]=x end
    return values
  end
  local values={min}
  if max<=120 then
    for i=min+1,max do values[#values+1]=i end
    return values
  end
  for power=0,9 do
    for n=1,9 do
      local x=n*10^power
      if x>=max then values[#values+1]=max;return values end
      if x>values[1] then values[#values+1]=x end
    end
  end
  return values
end
local function sync(d)
  local n=tonumber(d.field.text)
  d.accept.enabled=n~=nil and n%1==0 and n>=d.min and n<=d.max
  if not d.accept.enabled then return end
  local i=1
  while d.steps[i+1] and d.steps[i+1]<=n do i=i+1 end
  d.slider.slider_value=i
end
local function constants(d,value)
  local box=d.root.add{type='frame',style='inside_shallow_frame',direction='vertical'}
  box.style.padding=10
  if d.signal then box.add{type='label',caption=text('or-constant')}.style.font='default-bold' end
  local row=box.add{type='flow'};row.style.vertical_align='center'
  d.steps=steps(d.min,d.max)
  d.slider=row.add{type='slider',minimum_value=1,maximum_value=#d.steps,value_step=1}
  d.slider.style.width=174
  d.field=row.add{type='textfield',numeric=true,allow_negative=d.min<0,allow_decimal=false,
    text=tostring(type(value)=='number' and value or math.max(0,d.min)),tooltip=text('range',d.min,d.max)}
  d.field.style.width=112;d.field.style.horizontal_align='right'
  d.accept=row.add{type='button',style='green_button',caption=text('set')}
  sync(d);d.field.focus();d.field.select_all()
end

local function select_group(d,group)
  d.group=group
  local query=d.search.text:lower():gsub('[-_ ]','')
  for _,button in ipairs(d.groups.children) do button.toggled=query=='' and button.tags.group==group end
  d.grid.clear()
  for _,entry in ipairs(d.entries) do
    if query=='' and entry.group==group or query~='' and entry.key:find(query,1,true) then
      local b=d.grid.add{type='sprite-button',style='slot_button',sprite=sprite(entry.type,entry.name),
        tags={type=entry.type,name=entry.name},tooltip=entry.label}
      b.toggled=d.choice and d.choice.name==entry.name and d.choice.type==entry.type or false
    end
  end
  d.scroll.scroll_to_top()
end
local function choices(d,p,value,mode)
  d.entries={}
  local groups={}
  local function include(kind,set)
    for name,proto in pairs(set) do
      if not proto.hidden and not (kind=='virtual' and proto.special) then
        local group=proto.group.name
        groups[group]=true
        if value and value.name==name and (value.type or 'item')==kind then
          d.group=group;d.choice={type=kind,name=name}
        end
        d.entries[#d.entries+1]={type=kind,name=name,group=group,key=name:lower():gsub('[-_ ]',''),label=proto.localised_name}
      end
    end
  end
  include('item',prototypes.item)
  if d.signal or mode=='cargo' then include('fluid',prototypes.fluid) end
  if d.signal then include('virtual',prototypes.virtual_signal) end
  local pane=d.root.add{type='frame',style='inside_shallow_frame',direction='vertical'}
  pane.style.padding=6
  d.groups=pane.add{type='table',column_count=7,style='slot_table'}
  for name,group in pairs(prototypes.item_group) do
    if groups[name] then
      d.group=d.group or name
      d.groups.add{type='sprite-button',sprite='item-group/'..name,tooltip=group.localised_name,tags={group=name}}.style.size={58,48}
    end
  end
  d.scroll=pane.add{type='scroll-pane',horizontal_scroll_policy='never',vertical_scroll_policy='always'}
  d.scroll.style.width=420;d.scroll.style.height=math.min(320,math.max(100,math.floor(p.display_resolution.height/p.display_scale)-372))
  d.grid=d.scroll.add{type='table',column_count=10,style='slot_table'}
  if quality then
    local row=pane.add{type='flow'};row.style.vertical_align='center'
    if d.ops then
      local items,index={},1
      for i=2,#d.ops do
        items[i-1]=d.ops[i]
        if value and value.comparator==d.ops[i] then index=i-1 end
      end
      d.op=row.add{type='drop-down',items=items,selected_index=index,enabled=value~=nil and value.quality~=nil}
      d.op.style.width=70
    end
    d.qualities=row.add{type='flow'};d.qualities.style.horizontal_spacing=0
    d.quality=value and value.quality or d.signal and 'normal' or nil
    if not d.signal then
      d.qualities.add{type='sprite-button',sprite='utility/any_quality',tooltip=text('any'),toggled=not d.quality}.style.size=32
    end
    for name,q in pairs(prototypes.quality) do
      if not q.hidden and p.force.is_quality_unlocked(name) then
        d.qualities.add{type='sprite-button',sprite='quality/'..name,tags={quality=name},tooltip=q.localised_name,toggled=name==d.quality}.style.size=32
      end
    end
    row.add{type='empty-widget'}.style.horizontally_stretchable=true
    d.confirm=row.add{type='sprite-button',style='green_button',sprite='utility/check_mark',tooltip=text('confirm'),enabled=d.choice~=nil}
    d.confirm.style.size=32;d.confirm.style.padding=2
  end
  select_group(d,d.group)
end

function picker.open(p,owner,value,mode,options)
  local root=p.gui.screen.add{type='frame',name='tg_value_picker',direction='vertical'}
  options=options or {}
  local d={root=root,owner=owner,signal=mode=='signal',ops=options.ops,
    min=options.min or (mode=='signal' and -2147483648 or 0),max=options.max or 2147483647}
  local title=root.add{type='flow'};title.style.vertical_align='center'
  title.add{type='label',style='frame_title',caption=options.title or text(mode=='cargo' and 'filter' or mode)}.drag_target=root
  local space=title.add{type='empty-widget',style='draggable_space'};space.drag_target=root
  space.style.horizontally_stretchable=true;space.style.height=24
  if mode~='constant-only' then
    d.search=title.add{type='textfield',tooltip=text('search')};d.search.style.width=156
    d.find=title.add{type='sprite-button',sprite='utility/search',style='frame_action_button',tooltip=text('search')}
  end
  d.cancel=title.add{type='sprite-button',sprite='utility/close',style='frame_action_button',tooltip=text('cancel')}
  if d.search then choices(d,p,type(value)=='table' and value or nil,mode) end
  if d.signal or mode=='constant-only' then constants(d,value) end
  root.auto_center=true
  return d
end

function picker.dismiss(v)
  if v.picker and v.picker.root.valid then v.picker.root.destroy() end
  if v.picker and v.root.valid then v.root.enabled=true end
  v.picker=nil
end

-- nil: keep editing; false: cancel; otherwise return the completed choice.
function picker.edit(d,event)
  local e=event.element
  local parent=e
  while parent and parent~=d.root do parent=parent.parent end
  if not parent then return end
  if e==d.field then
    if event.name==defines.events.on_gui_text_changed then sync(d)
    elseif event.name==defines.events.on_gui_confirmed and d.accept.enabled then return tonumber(e.text) end
  elseif e==d.slider and event.name==defines.events.on_gui_value_changed then
    d.field.text=tostring(d.steps[e.slider_value]);sync(d)
  elseif e==d.search and event.name==defines.events.on_gui_text_changed then select_group(d,d.group)
  elseif event.name==defines.events.on_gui_click then
    if e==d.cancel then return false
    elseif e==d.find then d.search.focus();d.search.select_all()
    elseif e==d.accept then return tonumber(d.field.text)
    elseif e.parent==d.groups then d.search.text='';select_group(d,e.tags.group)
    elseif e.parent==d.qualities then
      d.quality=e.tags.quality
      if d.op then d.op.enabled=d.quality~=nil end
      for _,b in ipairs(d.qualities.children) do b.toggled=b==e end
    elseif e.parent==d.grid then
      d.choice=e.tags
      if not d.confirm or d.choice.type~='item' then return d.choice end
      for _,b in ipairs(d.grid.children) do b.toggled=b==e end
      d.confirm.enabled=true
    elseif e==d.confirm then
      if d.choice.type=='item' then d.choice.quality=d.quality end
      if d.op and d.quality then d.choice.comparator=d.ops[d.op.selected_index+1] end
      return d.choice
    end
  end
end
return picker
