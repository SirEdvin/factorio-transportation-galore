local display={}
function display.service(n,active)
  if n.motion and n.motion.valid then n.motion.destroy() end
  n.motion=nil
  if active and n.entity.valid then
    n.motion=rendering.draw_animation{animation='tg-biter-'..n.role,surface=n.surface,target=n.entity,
      render_layer='higher-object-above',animation_speed=.14}
  end
end
function display.worker(w)
  local u=w.entity
  if not u.valid then return end
  local name,amount
  if w.bag then
    amount=w.bag.get_item_count()
    for i=1,#w.bag do if w.bag[i].valid_for_read then name=w.bag[i].name; break end end
  end
  local tired=w.energy<=0
  local pose=tired and (name and 'spent' or 'tired') or name and 'haul' or 'walk'
  if not w.body then
    w.body=rendering.draw_animation{animation='tg-biter-'..pose,surface=u.surface,target=u,
      orientation_target=u,use_target_orientation=true,render_layer='above-inserters'}
  end
  w.body.animation='tg-biter-'..pose
  w.body.animation_speed=w.leg and (tired and .15 or name and .52 or .31) or 0
  if w.badge then w.badge.destroy(); w.badge=nil end
  if name then
    w.badge=rendering.draw_sprite{sprite='item/'..name,target={entity=u,offset={0,-.96}},
      surface=u.surface,x_scale=.58,y_scale=.58,render_layer='air-object'}
  end
  u.custom_status={label={'tg-biter.status',math.floor(w.energy),name and ('[item='..name..'] × '..amount) or ''},
    diode=w.alert and defines.entity_status_diode.red or defines.entity_status_diode.green}
end
return display
