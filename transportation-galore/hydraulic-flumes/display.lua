local view={}
local prefix='tg-flume-'
local diode=defines.entity_status_diode
local function text(key,...) return {'tg-flume.'..key,...} end
function view.status(n)
  if not n.entity or not n.entity.valid then return end
  local reason=n.fault or n.wait or (n.refused and 'refused') or 'flow'
  if reason==n.reason then return end
  n.reason=reason
  local label=text(reason)
  if n.span or n.role=='exit' then label=text('reach',label,n.length or 0) end
  n.entity.custom_status={label=label,diode=reason=='flow' and diode.green or n.fault and diode.red or diode.yellow}
  if n.note then n.note.destroy(); n.note=nil end
  if n.warning then n.warning.destroy(); n.warning=nil end
  if reason=='refused' or n.role=='pump' and n.fault and reason~='off' then
    n.warning=rendering.draw_sprite{sprite='utility/warning_icon',surface=n.surface,
      target={entity=n.entity,offset={0,-.55}},x_scale=.29,y_scale=.29,render_layer='entity-info-icon'}
  end
  if reason=='full' or reason=='gate' or reason=='refused' or n.role=='pump' and n.fault then
    n.note=rendering.draw_text{text=label,surface=n.surface,only_in_alt_mode=true,target={entity=n.entity,offset={0,-1}},
      color={1,.84,.42},alignment='center',scale=.82,scale_with_zoom=true}
  end
end
function view.clear(n)
  for _,o in pairs(n.art) do if o.valid then o.destroy() end end
  n.art={}
  if n.note and n.note.valid then n.note.destroy() end
  if n.warning and n.warning.valid then n.warning.destroy() end
  n.warning=nil
  n.note,n.reason,n.machine,n.water=nil,nil,nil,nil
end
local function draw(n,name,layer,speed,angle)
  local spec={surface=n.surface,target=n.entity,render_layer=layer,orientation=angle or n.dir/4}
  local o
  if speed then
    spec.animation,spec.animation_speed,spec.animation_frame=prefix..name,speed,0
    o=rendering.draw_animation(spec)
  else
    spec.sprite=prefix..name
    o=rendering.draw_sprite(spec)
  end
  n.art[#n.art+1]=o
  return o
end
function view.gate(n,port,still)
  if still then n.machine.animation_frame=port==2 and 0 or 7
  elseif n.selected~=port then
    n.machine.animation_speed=(port==2 and -7 or 7)/n.group.period
    n.group.lifts[n.id]=n
  end
  n.selected=port
end
function view.section(n)
  if not n.entity or not n.entity.valid then return end
  view.clear(n)
  local angle=n.corner and n.corner/4
  draw(n,angle and 'elbow-bed' or 'bed','cargo-hatch',nil,angle or 0)
  if n.fill>0 then
    local speed=n.fault and 0 or 8/n.group.period
    if angle and n.corner~=n.dir then speed=-speed end
    n.water=draw(n,angle and 'bend' or 'water','higher-object-under',speed,angle)
    -- Sample adjacent windows of the same three-tile current.
    local along=math.floor(n.dir%2==0 and n.y or n.x)
    n.water.animation_frame=(along*((n.dir==0 or n.dir==3) and 8 or -8))%24
    if n.fluid=='lubricant' then n.water.color=n.fault and {.5,.64,.22,1} or {.85,1,.28,1}
    elseif n.fault then n.water.color={.55,.68,.73,1} end
  end
  if angle then
    draw(n,'elbow','higher-object-above',nil,angle)
  else
    local open={[n.dir]=true}
    if n.role=='sluice' then open[(n.dir+1)%4]=true end
    for _,a in pairs(n.inputs) do open[(a.dir+(a.outputs[2]==n and 3 or 2))%4]=true end
    if not next(n.inputs) then open[(n.dir+2)%4]=true end
    for side=0,3 do
      if not open[side] then draw(n,'rim','higher-object-above',nil,((side+1)%4)/4) end
    end
  end
  local role=n.advanced and 'advanced-pump' or n.role
  local part=n.dir==0 and role or role..'-'..n.dir
  if n.role=='entrance' or n.role=='exit' then
    local hood=draw(n,part,'higher-object-above',nil,0)
    if not n.length then hood.color={1,.4,.32,1} end
  elseif n.role~='channel' then
    n.machine=draw(n,part,'train-stop-top',n.role=='pump' and not n.fault and .35 or 0,0)
    if n.role=='sluice' then view.gate(n,n.selected or 1,true) end
  end
  local mark=n.dir%2==1 and 'sluice-vertical' or 'sluice-mark'
  draw(n,n.role=='sluice' and mark or 'channel-mark','air-entity-info-icon').only_in_alt_mode=true
  view.status(n)
end
function view.lift(n)
  n.machine.animation_speed=8/n.group.period
  n.group.lifts[n.id]=n
end
-- Spoilage is native, including in stopped queues. Wake the marker, not the queue.
function view.unschedule(b)
  if not b.expiry then return end
  local due=storage.flumes.expiry
  local bucket=due[b.expiry]
  if bucket then
    bucket[b.id]=nil
    if not next(bucket) then due[b.expiry]=nil end
  end
  b.expiry=nil
end
function view.boat(n,recheck)
  local b=n.boat
  local item=b.slot.valid_for_read and b.slot.name or nil
  if recheck and b.hull and b.hull.x_scale==1 then
    -- Replace pre-elbow sprites and their taller cargo offset, never the native box.
    b.hull.destroy()
    if b.goods then b.goods.destroy() end
    b.hull,b.goods,b.item=nil,nil,nil
  end
  if not b.hull then
    b.hull=rendering.draw_sprite{sprite=prefix..'crate',surface=n.surface,target=b.box,
      x_scale=.58,y_scale=.58,render_layer='above-inserters'}
  end
  b.hull.visible=n.entity~=nil
  local due=storage.flumes.expiry
  if b.item~=item or recheck then
    view.unschedule(b)
    local tick=item and b.slot.spoil_tick or 0
    if tick>0 and storage.flumes.enabled then
      b.expiry=2*(math.floor(math.max(tick,game.tick)/2)+1)
      due[b.expiry]=due[b.expiry] or {}
      due[b.expiry][b.id]=b
    end
  end
  b.owner=n
  if b.item~=item then
    if b.goods then b.goods.destroy(); b.goods=nil end
    b.item=item
    if item then
      b.goods=rendering.draw_sprite{sprite='item/'..item,surface=n.surface,target={entity=b.box,offset={0,-.15}},
        x_scale=.37,y_scale=.37,render_layer='air-object'}
    end
  end
  if b.goods then b.goods.visible=b.hull.visible end
end
return view
