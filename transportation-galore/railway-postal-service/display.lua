local display = {hook_offset=.74, reset_ticks=60}
local directions = {[0]={0,-1,'n'}, [4]={1,0,'e'}, [8]={0,1,'s'}, [12]={-1,0,'w'}}
display.directions = directions

function display.clear(n)
  for _, obj in pairs(n.art) do if obj.valid then obj.destroy() end end
  n.art = {}
end

local function sprite(n, name, offset, mount, flip)
  local e = n.entity
  return rendering.draw_sprite{sprite='tg-postal-'..name, surface=e.surface,
    target={entity=e, offset=offset}, orientation_target=mount and e,
    use_target_orientation=mount~=nil, oriented_offset=mount, orientation=flip and .5 or 0,
    render_layer=(name=='bag' or name=='stowed') and 'air-object' or (n.high or n.rack) and 'elevated-higher-object' or 'above-inserters'}
end

function display.rack(w)
  if not w.entity.valid then return end
  for side=1,3,2 do
    local key = 'rail'..side
    local left = side==3
    if w.sides[side] and not w.art[key] then
      w.art[key] = sprite(w,'rack',{0,-.85},{left and -.96 or .96,0},left)
    elseif not w.sides[side] and w.art[key] then
      w.art[key].destroy()
      w.art[key] = nil
    end
    for i=side,side+1 do
      if w.mail[i] and not w.art[i] then
        w.art[i] = sprite(w,'stowed',{0,-.85},{left and -1.41 or 1.41,i==side and -display.hook_offset or display.hook_offset},left)
      elseif not w.mail[i] and w.art[i] then w.art[i].destroy(); w.art[i] = nil end
    end
  end
end

function display.pose(a, approaching)
  local e, d, art = a.entity, directions[a.entity.direction], a.art
  local ready = storage.postal.enabled and a.rail and a.rail.valid
  local progress = a.remaining / display.reset_ticks
  local step = ready and math.floor(8*progress+.5) or 0
  if ready and approaching and progress==0 then step = a.reach or 0 end
  local bag = ready and ((progress>0 and a.received) or
    (progress==0 and a.mode=='send' and a.slot.valid_for_read))
  local height = a.high and 3 or 0
  local layer = step>=8 and 'wires-above' or a.high and 'elevated-higher-object' or 'above-inserters'
  if not art.hook then
    if a.high then
      art.tower = sprite(a, 'tower', {0,-2})
      art.mast_shadow = rendering.draw_sprite{sprite='tg-postal-tower-shadow', surface=e.surface,
        target={entity=e,offset={2,0}},render_layer='object-under'}
    end
    art.hook = rendering.draw_animation{animation='tg-postal-'..d[3], animation_speed=0,
      surface=e.surface, target={entity=e, offset={d[1]*.75,d[2]*.75-1-height}},
      render_layer=layer}
  end
  if not art.shadow then
    art.shadow = rendering.draw_animation{animation='tg-postal-'..d[3]..'-shadow', animation_speed=0,
      surface=e.surface,render_layer='object-under',target={entity=e,
        offset={d[1]*.75+1.58+height*1.05,d[2]*.75+.39+height*.255}}}
  end
  local moved = art.hook.animation_frame~=step
  if moved then
    art.hook.animation_frame = step
    art.hook.render_layer = layer
    art.shadow.animation_frame = step
  end
  if bag then
    -- Project the bail from the same hinge and angle as the forged hook.
    local angle = (8-step)*math.pi/13
    local reach = 1.59*math.cos(angle)+.27*math.sin(angle)
    local lift = (1.66+1.59*math.sin(angle)-.27*math.cos(angle))/math.sqrt(2)-.14+height
    local swing = .25*progress*math.sin(4*math.pi*progress)
    local offset = {reach*d[1]-swing*d[2],reach*d[2]+swing*d[1]-lift}
    -- Slide the pouch down the post and let it settle before the reset clears it.
    if a.remaining>0 and a.remaining<15 then
      local t = math.min(1,(15-a.remaining)/12)
      local drop = t*t*(3-2*t)
      offset[1],offset[2] = offset[1]*(1-drop),offset[2]*(1-drop)-.24*drop
    end
    if not art.bag then art.bag = sprite(a, 'bag', offset)
    else art.bag.target = {entity=e, offset=offset} end
  elseif art.bag then art.bag.destroy(); art.bag = nil end
  local status = not storage.postal.enabled and 'off' or not ready and 'track' or progress>0 and 'returning' or a.mode
  if status ~= a.status or not art.label then
    a.status = status
    local label = {'tg-postal.'..status}
    e.custom_status = {label=label, diode=ready and defines.entity_status_diode.green or defines.entity_status_diode.yellow}
    if art.label then art.label.destroy() end
    art.label = rendering.draw_text{surface=e.surface, target={entity=e,offset={0,.42}},
      text=label, alignment='center', color={1,.9,.65}, scale=.85, only_in_alt_mode=true}
  end
end

return display
