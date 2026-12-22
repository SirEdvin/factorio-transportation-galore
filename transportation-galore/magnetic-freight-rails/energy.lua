-- Integer grams, joules and millitiles/s. K = (80/3) * kg * speed² / 2.
local E={pulse=2400000,fee=162500,catch=32000}
function E.cost(work) return math.ceil(5*work/8) end
function E.target(m,v) return math.floor(m*v*v/75) end
function E.speed(m,k) return math.floor(1000*math.sqrt(75*k/m)) end
function E.boost(m,k,v,charge)
  local added=math.max(0,math.min(E.target(m,v)-k,E.pulse,math.floor(math.floor(charge)*8/5)))
  return k+added,E.cost(added)
end
function E.brake(m,k,v,remaining)
  -- Under denial, reserve only as much work here as the later coils cannot do.
  local target=remaining and math.min(k,remaining*E.pulse) or E.target(m,v)
  local removed=math.min(E.pulse,math.max(0,k-target))
  return k-removed,math.floor(removed/8)
end
local function flash(n,name)
  local pulse=rendering.draw_animation{animation='tg-mag-'..name,target=n.entity,surface=n.surface,
    orientation=n.dir/16,animation_speed=.5,time_to_live=16,render_layer='higher-object-above'}
  pulse.animation_frame=0 -- start at the correct end regardless of the launch tick
end
function E.power(n,v,m,k,cap)
  if not n.feed.valid then return k end
  local result,cost=E.boost(m,k,v,math.min(n.feed.energy,cap or E.cost(E.pulse)))
  if cost>0 then
    n.feed.energy=n.feed.energy-cost
    flash(n,'boost')
  end
  return result
end
function E.stop(n,b,remaining)
  local k,credit=E.brake(b.mass,b.k,n.cfg.speed,remaining)
  if k<b.k then
    if n.bank.valid then n.bank.energy=math.min(600000,n.bank.energy+credit) end
    flash(n,'regen')
  end
  b.k=k
end
return E
