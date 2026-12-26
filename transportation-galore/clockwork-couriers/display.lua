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
  n.scoop_index=nil
end

local function animation(n,name,speed,layer)
  return rendering.draw_animation{animation=prefix..name,surface=n.entity.surface,target=n.entity,
    render_layer=layer or 'higher-object-above',animation_speed=speed,animation_frame=0}
end
local function sprite(n,name,offset,scale,alt,rotation)
  return rendering.draw_sprite{sprite=name,surface=n.entity.surface,target={entity=n.entity,offset=offset},
    x_scale=scale,y_scale=scale,orientation=rotation,only_in_alt_mode=alt,
    render_layer=alt and 'air-entity-info-icon' or 'air-object'}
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
  local label=not enabled and 'off' or b.cause or b.wait or b.action or (b.flight and 'jumping') or b.state
  local goods=s.valid_for_read and {'', '[item='..s.name..'] × ',s.count,
    script.feature_flags.quality and {'',' ',s.quality.localised_name} or ''} or text('empty')
  local info=text('status',text(label),math.floor(b.joules/5000),goods)
  status(b,info,b.state=='moving')
  if b.dock and b.dock.entity.valid and not b.dock.winder then status(b.dock,info,b.state=='working') end
  local folded=b.cause or b.rising
  local name=(folded and 'fold' or 'walk')..b.dir
  if not art.body then art.body=animation(b,name,0,'above-inserters') end
  if art.body.animation~=prefix..name then art.body.animation=prefix..name end
  art.body.animation_speed=enabled and b.state=='moving' and .8 or 0
  if folded then art.body.animation_frame=b.pose or 7
  elseif b.state~='moving' then art.body.animation_frame=0 end
  local item=s.valid_for_read and s.name or nil
  if art.goods and (not item or b.shown~=item or b.facing~=b.dir or b.folded~=folded) then
    art.goods.destroy(); art.goods=nil
  end
  if item and not art.goods then
    local d=delta[b.dir+1]
    art.goods=sprite(b,'item/'..s.name,{-.218*d[1],-.218*d[2]-(folded and .23 or .34)},.62)
    b.shown,b.facing,b.folded=item,b.dir,folded
  end
  if b.flight then display.flight(b,b.progress/b.flight.ticks) end
end

function display.flight(b,u)
  local a,d=b.art,delta[b.dir+1]
  if not u then
    for _,k in ipairs{'flight','shadow'} do if a[k] then a[k].destroy();a[k]=nil end end
    a.body.visible=true
    if a.goods then a.goods.render_layer='air-object'; a.goods.target={entity=b.entity,offset={-.218*d[1],-.218*d[2]-.34}} end
    return
  end
  local h=4*u*(1-u)*2.65
  if not a.flight then
    a.body.visible=false
    a.shadow=rendering.draw_sprite{sprite=prefix..'shade-jump'..b.dir,surface=b.entity.surface,target=b.entity,render_layer='higher-object-above'}
    a.flight=rendering.draw_sprite{sprite=prefix..'jump'..b.dir,surface=b.entity.surface,target=b.entity,render_layer='air-object'}
  end
  a.shadow.target={entity=b.entity,offset={.16+.31*h,.09+.14*h}}
  a.flight.target={entity=b.entity,offset={0,-h}}
  if a.goods then
    a.goods.render_layer='air-entity-info-icon'
    a.goods.target={entity=b.entity,offset={-.218*d[1],-.218*d[2]-.34-h}}
  end
end

function display.energy(n)
  local value=n.drive and n.drive.energy or n.energy
  local level=math.floor(value/1000)
  if n.kj~=level or not n.art.wheel then
    n.kj=level
    n.art.wheel=n.art.wheel or animation(n,'wheel',0)
    n.art.wheel.animation_speed=storage.couriers.enabled and value/(2*n.spring)*.64 or 0
    local label=text('energy',level,2*n.spring/1000)
    status(n,storage.couriers.enabled and label or text('off'),value>=n.spring)
    for _,v in pairs(storage.couriers.views) do
      if v.node==n and v.energy and v.energy.valid then v.energy.caption=label end
    end
  end
end

function display.dock_status(n)
  if n.visitor then display.beetle(n.visitor)
  else status(n,text(not storage.couriers.enabled and 'off' or n.cfg.pass and 'pass' or 'stop'),true) end
end

function display.station(n)
  display.clear(n)
  local role,art,e,c=n.role,n.art,n.entity,n.cfg
  if role=='arrow' then
    art.exit=sprite(n,prefix..'turn',{0,0},1,true,e.direction/16)
    return
  end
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
  art.tool=animation(n,n.winder and 'chuck' or role,0,'air-object')
  -- Keep the cast rim above the service heads, including a neighboring scoop.
  art.roller=animation(n,'roller',0,'air-entity-info-icon')
  art.roller.animation_frame=e.direction/4
  if n.winder then display.energy(n)
  else
    display.dock_status(n)
    if c.filter then art.filter=sprite(n,'item/'..c.filter.name,{0,.2},.36,true) end
  end
end

local function ease(t)
  t=math.max(0,math.min(1,t))
  return t*t*(3-2*t)
end

function display.tool(n,progress,index)
  if not n.art.tool then return end
  local frames=n.winder and 48 or 24
  local j=progress and math.min(frames-1,math.floor(progress*frames)) or 0
  local same_pose=n.role=='loader' and n.art.tool.animation_frame==j
  if not same_pose then n.art.tool.animation_frame=j end
  if n.role=='loader' then
    -- Preview the selected batch, never reserve or move the stack before commit.
    if index then
      n.scoop_index=index
      n.art.load=sprite(n,'item/'..n.inv[index].name,{-.468,-.16},.43)
      n.art.load.render_layer='air-entity-info-icon' -- above the opaque air-object scoop
    end
    local load=n.art.load
    if not load then return end
    local slot=progress and n.inv[n.scoop_index]
    if not slot or not slot.valid_for_read or load.sprite~='item/'..slot.name or (j>=15 and n.visitor.art.goods) then
      load.destroy(); n.art.load,n.scoop_index=nil,nil
      return
    end
    if same_pose or j>15 then return end
    -- Follow model.py's scoop until it tips, then settle into the facing basket.
    local reach,drop=ease((j-2)/8),ease((j-9)/6)
    local d=delta[n.visitor.dir+1]
    local x=(.306*reach-.468)*(1-drop)-.218*d[1]*drop
    local y=(-.16-.30*ease(j/6)-.126*reach)*(1-drop)-(.34+.218*d[2])*drop
    load.target={entity=n.entity,offset={x,y}}
    load.x_scale,load.y_scale=.43+.19*drop,.43+.19*drop
    return
  end
  if n.role~='unloader' or j<8 then return end
  local b=n.visitor
  local goods=b and b.art.goods
  if not goods then return end
  -- Move the existing stack icon with the jaws. Cargo stays in the basket until commit.
  if b.facing then
    b.facing=nil -- restore the basket pose on the next refresh, including interrupted lifts
    goods.render_layer='elevated-higher-object'
    goods.x_scale,goods.y_scale=.43,.43
  end
  local d=delta[b.dir+1]
  local rim=-.218*(1-ease((j-7)/3))
  local x=rim*d[1]-.49*ease((j-13)/5)
  local y=rim*d[2]-.34-.305*ease((j-10)/4)+.37*ease((j-17)/3)
  goods.target={entity=b.entity,offset={x,y}}
end
return display
