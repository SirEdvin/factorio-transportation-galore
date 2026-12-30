-- Screen-owned machines use Factorio's title bar and a separate circuit frame.
local window={}
function window.title(frame,root,caption)
  local title=frame.add{type='flow'};title.style.vertical_align='center'
  title.add{type='label',style='frame_title',caption=caption}.drag_target=root
  local space=title.add{type='empty-widget',style='draggable_space'};space.drag_target=root
  space.style.horizontally_stretchable=true;space.style.height=24
  return title.add{type='sprite-button',name='close',sprite='utility/close',style='frame_action_button',tooltip={'gui.close'}}
end
function window.body(parent,width)
  local pane=parent.add{type='frame',name='body',style='inside_shallow_frame',direction='vertical'}
  pane.style.width=width;pane.style.padding=12
  return pane
end
function window.circuit(parent,width)
  local frame=parent.add{type='frame',name='circuit',direction='vertical',caption={'gui-control-behavior.circuit-connection'}}
  local pane=window.body(frame,width)
  pane.style.padding=0
  return frame,pane
end
function window.header(parent,caption,repeated)
  local bar=parent.add{type='frame',style=repeated and 'repeated_subheader_frame' or 'subheader_frame'}
  bar.style.horizontally_stretchable=true;bar.style.left_padding=12
  if caption then bar.add{type='label',style='heading_2_label',caption=caption} end
  return bar
end
function window.group(parent,name)
  local f=parent.add{type='flow',name=name,direction='vertical'}
  f.style.horizontally_stretchable=true;f.style.padding=12;f.style.vertical_spacing=6
  return f
end
return window
