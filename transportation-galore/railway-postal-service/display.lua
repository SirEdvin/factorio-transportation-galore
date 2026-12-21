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
    render_layer=name=='bag' and 'air-object' or (n.high or n.rack) and 'elevated-higher-object' or 'above-inserters'}
end

function display.rack(w)
  if not w.entity.valid then return end
  if not w.art.frame then w.art.frame = sprite(w, 'rack', {0,-1.3}, 0) end
  for i=1,4 do
    if w.mail[i] and not w.art[i] then w.art[i] = sprite(w, 'bag', {0,-1.34}, i-2.5)
    elseif not w.mail[i] and w.art[i] then w.art[i].destroy(); w.art[i] = nil end
  end
end

function display.pose(a, approaching)
  local e, d, art = a.entity, directions[a.entity.direction], a.art
  local ready = storage.postal.enabled and a.rail and a.rail.valid
  local progress = a.remaining / 30000
  local step = ready and math.floor(math.abs(2*progress-1)*6+.5) or 0
  if a.mode=='send' and not approaching and progress==0 then step=0 end
  local height = a.high and 3 or 0
  if not art.fork then
    if a.high then art.tower = sprite(a, 'tower', {0,-2}) end
    art.fork = rendering.draw_animation{animation='tg-postal-'..d[3], animation_speed=0,
      surface=e.surface, target={entity=e, offset={d[1]*1.35,d[2]*1.35-1.42-height}},
      render_layer=a.high and 'elevated-higher-object' or 'above-inserters'}
  end
  art.fork.animation_frame = step
  local receive = a.mode=='receive'
  local bag = ready and ((receive and progress>.5) or (not receive and progress<.5 and approaching))
    and a.slot.valid_for_read
  if bag then
    local reach = .65+step*.36
    local offset = {reach*d[1],reach*d[2]-1.12-height}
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
      text=label, alignment='center', color={1,.9,.65}, scale=.85, only_in_alt_mode=not not ready}
  end
end

return display
