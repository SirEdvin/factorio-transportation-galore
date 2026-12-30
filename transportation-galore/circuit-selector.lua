local window=require('machine-window')
-- Containers and tanks have no native input_networks for scripted controls.
local selector={ops={'<','≤','=','≠','≥','>'}}
selector.compare={['<']=function(a,b) return a<b end,['≤']=function(a,b) return a<=b end,
  ['=']=function(a,b) return a==b end,['≠']=function(a,b) return a~=b end,
  ['≥']=function(a,b) return a>=b end,['>']=function(a,b) return a>b end}
local ids=defines.wire_connector_id
function selector.signal(s,item)
  if type(s)~='table' or type(s.name)~='string' then return end
  local kind=s.type or 'item'
  if kind=='item' then
    if not prototypes.item[s.name] then return end
  elseif item then return
  elseif kind=='fluid' then
    if not prototypes.fluid[s.name] then return end
  elseif kind~='virtual' or not prototypes.virtual_signal[s.name] or prototypes.virtual_signal[s.name].special then return end
  if s.quality~=nil and (type(s.quality)~='string' or not prototypes.quality[s.quality]) then return end
  return {type=kind,name=s.name,quality=s.quality}
end

function selector.inputs(c)
  if c.input_red~=false then
    if c.input_green~=false then return ids.circuit_red,ids.circuit_green end
    return ids.circuit_red
  end
  if c.input_green~=false then return ids.circuit_green end
end
function selector.read(n,signal)
  if n.cfg.input_red==false and n.cfg.input_green==false then return 0 end
  return n.entity.get_signal(signal,selector.inputs(n.cfg))
end

-- Keep at most five combined item signals, even on a large bus.
function selector.insert_item(slots,s,comparator)
  local q=s.quality or 'normal'
  for i=1,5 do
    local f=slots[i]
    if not f or s.name<f.name or s.name==f.name and q<f.quality then
      table.insert(slots,i,{name=s.name,quality=q,comparator=comparator})
      slots[6]=nil
      break
    end
  end
end

function selector.add(parent,key,c)
  local row=parent.add{type='flow',name=key..'_wires'}
  row.style.vertical_align='center';row.style.horizontally_stretchable=true
  row.add{type='label',caption={'gui-arithmetic.'..key}}.style.font='default-bold'
  row.add{type='empty-widget'}.style.horizontally_stretchable=true
  for _,color in ipairs{'red','green'} do
    row.add{type='checkbox',name=color,state=c[key..'_'..color]~=false,caption={'gui-network-selector.'..color..'-label'}}
  end
  return row
end
function selector.header(parent,key,c)
  local bar=window.header(parent,nil,key=='output')
  local row=selector.add(bar,key,c)
  row.children[1].style='heading_2_label'
  return row
end
local function indicate(box,id)
  box.enabled=id~=nil
  box.tooltip=id and {'',{'gui-control-behavior.circuit-network'},': ',id} or {'gui-network-selector.'..box.name..'-not-connected'}
end
function selector.update(row,red,green)
  indicate(row.red,red);indicate(row.green,green)
end
return selector
