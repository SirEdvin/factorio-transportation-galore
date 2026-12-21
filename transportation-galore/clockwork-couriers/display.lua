local cfg=require('clockwork-couriers.settings')
local display={}
local prefix='tg-beetle-'
local icon={type='item',name='tg-beetle'}
local delta={{0,-1},{1,0},{0,1},{-1,0}}
display.delta=delta
local function text(key,...) return {'tg-beetle.'..key,...} end
display.text=text

function display.alert(b,clear)
  local alerts=storage.couriers.alerts
  alerts[b.id]=not clear and b or nil
  if not b.entity.valid then return end
  for _,p in pairs(game.connected_players) do
    if clear or p.force~=b.entity.force then
      p.remove_alert{type=defines.alert_type.custom,entity=b.entity,icon=icon}
    else p.add_custom_alert(b.entity,icon,text(b.cause),true) end
  end
end

function display.clear(n)
  for _,obj in pairs(n.art) do if obj.valid then obj.destroy() end end
  n.art={}
end

local function animation(n,name,speed,layer)
  return rendering.draw_animation{animation=prefix..name,surface=n.entity.surface,target=n.entity,
    render_layer=layer or 'higher-object-above',animation_speed=speed,animation_frame=0}
end
local function sprite(n,name,offset,scale,alt,rotation)
  return rendering.draw_sprite{sprite=name,surface=n.entity.surface,target={entity=n.entity,offset=offset},
    x_scale=scale,y_scale=scale,orientation=rotation,only_in_alt_mode=alt,render_layer='air-object'}
end
local function status(n,label,ok)
  n.entity.custom_status={label=label,diode=ok and defines.entity_status_diode.green or defines.entity_status_diode.yellow}
end
function display.cancel_expiry(b)
  local due=storage.couriers.due
  if b.expiry and due[b.expiry] then
    due[b.expiry][b.id]=nil
    if not next(due[b.expiry]) then due[b.expiry]=nil end
  end
  b.expiry=nil
end
function display.beetle(b)
  if not b.entity.valid then return end
  local art,s=b.art,b.slot
  local enabled=storage.couriers.enabled
  -- Native spoilage can change a basket even while the clutch is disengaged.
  local due=storage.couriers.due
  local expiry=enabled and s.valid_for_read and s.spoil_tick>0 and math.max(game.tick+1,s.spoil_tick+1) or nil
  if b.expiry~=expiry or expiry and not (due[expiry] and due[expiry][b.id]) then
    display.cancel_expiry(b)
    b.expiry=expiry
    if expiry then due[expiry]=due[expiry] or {}; due[expiry][b.id]=b end
  end
  local label=not enabled and 'off' or b.cause or b.wait or b.action or b.state
  local goods=s.valid_for_read and {'', '[item='..s.name..'] × ',s.count,
    script.feature_flags.quality and {'',' ',s.quality.localised_name} or ''} or text('empty')
  local info=text('status',text(label),math.floor(b.joules/5000),goods)
  status(b,info,b.state=='moving')
  if b.dock and b.dock.entity.valid and not b.dock.winder then status(b.dock,info,b.state=='working') end
  local folded=b.cause or b.rising
  local name=(folded and 'fold' or 'walk')..b.dir
  if not art.body then art.body=animation(b,name,0,'above-inserters') end
  if art.body.animation~=prefix..name then art.body.animation=prefix..name end
  art.body.animation_speed=enabled and b.state=='moving' and .4 or 0
  if folded then art.body.animation_frame=b.pose or 7
  elseif b.state~='moving' then art.body.animation_frame=0 end
  local item=s.valid_for_read and s.name or nil
  if art.goods and (not item or b.shown~=item or b.facing~=b.dir or b.folded~=folded) then
    art.goods.destroy(); art.goods=nil
  end
  if item and not art.goods then
    local d=delta[b.dir+1]
    art.goods=sprite(b,'item/'..s.name,{-.12*d[1],-.12*d[2]-(folded and .16 or .29)},.41)
    b.shown,b.facing,b.folded=item,b.dir,folded
  end
  if art.note then art.note.destroy(); art.note=nil end
  if b.state~='moving' then
    art.note=rendering.draw_text{surface=b.entity.surface,target={entity=b.entity,offset={0,.42}},
      text=text(label),alignment='center',color={1,.95,.7},scale=.68,only_in_alt_mode=not b.cause}
  end
end

function display.energy(n)
  local value=n.drive and n.drive.energy or n.energy
  local level=math.floor(value/1000)
  if n.kj~=level or not n.art.wheel then
    n.kj=level
    n.art.wheel=n.art.wheel or animation(n,'wheel',0)
    n.art.wheel.animation_speed=storage.couriers.enabled and value/1600000 or 0
    status(n,storage.couriers.enabled and text('energy',level) or text('off'),level>=320)
  end
end

function display.dock_status(n)
  if n.visitor then display.beetle(n.visitor)
  else status(n,text(not storage.couriers.enabled and 'off' or n.cfg.pass and 'pass' or 'stop'),true) end
end

function display.station(n)
  display.clear(n)
  local role,art,e,c=n.role,n.art,n.entity,n.cfg
  if role=='arrow' then return end
  if role=='junction' then
    status(n,text(c.sort and 'sort' or 'cross'),true)
    if c.sort then
      art.sort=animation(n,'sort',storage.couriers.enabled and .08 or 0)
      for i,exit in ipairs(c.exits) do
        if exit.rule=='item' and exit.filter then
          local d=delta[cfg.direction(e,i)+1]
          art[i]=sprite(n,'item/'..exit.filter.name,{d[1]*.45,d[2]*.45},.33,true)
        end
      end
    end
    return
  end
  art.exit=sprite(n,prefix..(c.pass and 'pass' or 'stop'),{0,0},1.22,false,e.direction/16)
  if n.winder then display.energy(n)
  else
    art.tool=animation(n,role,0)
    display.dock_status(n)
    if c.filter then art.filter=sprite(n,'item/'..c.filter.name,{0,.2},.36,true) end
  end
end

function display.tool(n,progress)
  local art=n.art
  if n.winder then
    if not progress then
      if art.tool then art.tool.destroy(); art.tool=nil end
      return
    end
    art.tool=art.tool or animation(n,'chuck',0,'air-object')
  end
  if art.tool then art.tool.animation_frame=progress and math.min(7,math.floor(progress*8)) or 0 end
end
return display
