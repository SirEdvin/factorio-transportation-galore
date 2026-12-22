local display = {}
local directions = {[0]={0,-1,'n'}, [4]={1,0,'e'}, [8]={0,1,'s'}, [12]={-1,0,'w'}}
display.directions = directions

function display.clear(n)
  for _, obj in pairs(n.art) do if obj.valid then obj.destroy() end end
  n.art = {}
end

local function sprite(n, name, offset, slot)
  local e = n.entity
  return rendering.draw_sprite{sprite='tg-postal-'..name, surface=e.surface,
    target={entity=e, offset=offset}, orientation_target=slot and e,
    use_target_orientation=slot ~= nil, oriented_offset=slot and {0,slot},
    render_layer=(name=='bag' or name=='stowed') and 'air-object' or (n.high or n.rack) and 'elevated-higher-object' or 'above-inserters'}
end

-- Align the first pan with the wagon centre, where the crossing is sampled.
local pockets = {0,-1,1,-2}
function display.rack(w)
  if not w.entity.valid then return end
  if not w.art.frame then w.art.frame = sprite(w, 'rack', {0,-1.3}, -.5) end
  for i=1,4 do
    if w.mail[i] and not w.art[i] then w.art[i] = sprite(w, 'stowed', {0,-1.3}, pockets[i])
    elseif not w.mail[i] and w.art[i] then w.art[i].destroy(); w.art[i] = nil end
  end
end

function display.pose(a, approaching)
  local e, d, art = a.entity, directions[a.entity.direction], a.art
  local ready = storage.postal.enabled and a.rail and a.rail.valid
  local progress = a.remaining / 30000
  local receive = a.mode=='receive'
  -- The presentation never gates a crossing. Only paid recovery drives the return.
  local step = ready and math.floor(16*progress+.5) or 0
  if ready and approaching and progress==0 and receive~=a.slot.valid_for_read then
    step = a.reach or 0
  end
  local bag = ready and a.slot.valid_for_read and ((receive and progress>0) or (not receive and progress==0 and approaching))
  local height = a.high and 3 or 0
  -- At contact the jaws must be above the roof but below the canvas.
  local layer = step>=8 and 'wires-above' or a.high and 'elevated-higher-object' or 'above-inserters'
  if not art.fork then
    if a.high then
      art.tower = sprite(a, 'tower', {0,-2})
      art.mast_shadow = rendering.draw_sprite{sprite='tg-postal-tower-shadow', surface=e.surface,
        target={entity=e,offset={2,0}},render_layer='object-under'}
    end
    art.fork = rendering.draw_animation{animation='tg-postal-'..d[3], animation_speed=0,
      surface=e.surface, target={entity=e, offset={d[1]*1.35,d[2]*1.35-1-height}},
      render_layer=layer}
  end
  if not art.shadow then
    art.shadow = rendering.draw_animation{animation='tg-postal-'..d[3]..'-shadow', animation_speed=0,
      surface=e.surface,render_layer='object-under',target={entity=e,
        offset={d[1]*1.35+1.58-28/64+height*1.05,d[2]*1.35+.39+height*.255}}}
  end
  local frame = receive and step+17 or step
  local moved = art.fork.animation_frame~=frame
  if moved then
    art.fork.animation_frame = frame
    if art.fork.render_layer~=layer then art.fork.render_layer=layer end
  end
  if art.shadow.animation_frame~=frame then art.shadow.animation_frame = frame end
  if bag and (not art.bag or moved) then
    local u = step/16
    local reach = .48+2.39*u
    local offset = {reach*d[1],reach*d[2]-1.05-.24*u-.27*math.sin(math.pi*u)-height}
    if not art.bag then art.bag = sprite(a, 'bag', offset)
    else art.bag.target = {entity=e, offset=offset} end
  elseif not bag and art.bag then art.bag.destroy(); art.bag = nil end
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
