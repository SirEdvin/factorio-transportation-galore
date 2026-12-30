local display={}
local back=-1.16
local function mount(u)
  return {entity=u,offset={0,back}}
end
function display.service(n,active)
  if n.motion and n.motion.valid then n.motion.destroy() end
  n.motion=nil
  if active and n.entity.valid and (n.role=='nest' or n.serving and n.serving.action=='pick') then
    local loading=n.role=='provider'
    n.motion=rendering.draw_animation{animation='tg-biter-'..n.role,surface=n.surface,target=loading and mount(n.serving.entity) or n.entity,
      render_layer=loading and 'air-object' or 'higher-object-above',animation_frame=0,
      animation_speed=16/(loading and 60 or 90)}
  end
end
function display.retract(n,w)
  -- Keep the grip at the handoff point as the empty worker turns away.
  local p=w.entity.position
  rendering.draw_animation{animation='tg-biter-requester',surface=n.surface,
    target={entity=n.entity,offset={p.x-n.x,p.y-n.y+back+(w.energy<=0 and .05 or 0)}},
    render_layer='air-object',animation_frame=0,animation_speed=.5,time_to_live=56}
end
function display.worker(w)
  local u=w.entity
  if not u.valid then return end
  local name,second,lines=nil,nil,{}
  if w.bag then
    for _,f in pairs(w.bag.get_contents()) do
      if not name then name=f.name elseif f.name~=name then second=f.name end
      local quality=script.feature_flags.quality and (',quality='..f.quality) or ''
      lines[#lines+1]='[item='..f.name..quality..'] × '..f.count
    end
  end
  local tired=w.energy<=0
  local pose=tired and (name and 'spent' or 'tired') or name and 'haul' or 'walk'
  if not w.body then
    w.body=rendering.draw_animation{animation='tg-biter-'..pose,surface=u.surface,target=mount(u),render_layer='above-inserters'}
  elseif w.body.orientation_target then
    w.body.orientation_target=nil
    w.body.target=mount(u)
  end
  w.body.animation='tg-biter-'..pose
  w.body.animation_speed=w.leg and (tired and .15 or name and .52 or .31) or 0
  if w.badge then w.badge.destroy(); w.badge=nil end
  if w.second then w.second.destroy(); w.second=nil end
  if name then
    local function badge(item,x)
      return rendering.draw_sprite{sprite='item/'..item,target={entity=u,offset={x,back-(tired and .33 or .38)}},
        surface=u.surface,x_scale=.39,y_scale=.39,render_layer='entity-info-icon'}
    end
    w.badge=badge(name,second and -.19 or 0)
    if second then w.second=badge(second,.19) end
  end
  u.custom_status={label=w.alert or {'tg-biter.status',math.floor(w.energy),table.concat(lines,'  ')},
    diode=w.alert and defines.entity_status_diode.red or defines.entity_status_diode.green}
end
return display
