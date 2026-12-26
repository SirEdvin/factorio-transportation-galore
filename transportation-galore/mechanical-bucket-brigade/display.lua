local pose = require('mechanical-bucket-brigade.reach')
local cfg = require('mechanical-bucket-brigade.settings')
local clearance = require('mechanical-bucket-brigade.clearance')
local on_tick = require('on-tick')
local display = {}
local function clear(object)
  if object and object.valid then object.destroy() end
end

local icon = {type = 'item', name = 'tg-brigade-arm'}
local function warn(e)
  if e.valid then
    local n=storage.brigade.nodes[e.unit_number]
    e.force.add_custom_alert(e,icon,{n and n.obstruction and 'tg-brigade.obstructed' or 'tg-brigade.conflict'},true)
  end
end

local function renew()
  for _, e in pairs(storage.brigade.conflicts) do warn(e) end
end

local function alert(node, active)
  local alerts, e = storage.brigade.conflicts, node.entity
  if not alerts then return end -- Legacy labels are converted together on the first update.
  if active and not alerts[node.id] then
    if not next(alerts) then script.on_nth_tick(120, renew) end
    alerts[node.id] = e
    warn(e)
  elseif not active and alerts[node.id] then
    alerts[node.id] = nil
    if e.valid then e.force.remove_alert{type = defines.alert_type.custom, entity = e, icon = icon} end
    if not next(alerts) then script.on_nth_tick(120, nil) end
  end
end

function display.init()
  local b = storage.brigade
  if b.conflicts then return end
  b.conflicts = {}
  for _, n in pairs(b.nodes) do
    if n.conflict and n.entity.valid then display.ports(n, b.enabled) end
  end
end

function display.load()
  local b = storage.brigade
  if b and not b.conflicts then
    script.on_nth_tick(7, function()
      script.on_nth_tick(7, nil)
      display.init()
    end)
  elseif b and next(b.conflicts) then
    script.on_nth_tick(120, renew)
  end
end

function display.remove(node)
  alert(node, false)
  display.stop(node)
  for _,o in pairs(node.parts or {}) do clear(o) end
  node.parts = nil
  clear(node.clip)
  clear(node.label)
  for _, marker in pairs(node.markers) do clear(marker) end
  node.markers = {}
end

local function distance(a, b)
  local p, q = a.entity.position, b.entity.position
  return math.abs(q.x-p.x) + math.abs(q.y-p.y)
end

local function frame(n, now)
  local pair = n.pair
  if not pair or not n.entity.valid then return end
  local beat = pair.beat or 40
  local t = math.min(40,math.max(0,40*(now-pair.finish+beat)/beat))
  if pair.direct then
    local pour = not pair.direct.pick and pair.direct.fluid
    pose(n,pair.direct.pos,t,false,nil,pour)
  elseif pair.a.entity.valid and pair.b.entity.valid then
    local p,q = pair.a.entity.position,pair.b.entity.position
    local dest = {x=(p.x+q.x)/2,y=(p.y+q.y)/2}
    pose(n,dest,t,true,(pair.a == n) == (not pair.coupled) and 1 or -1)
  end
end

local function animate(event)
  for _,n in pairs(storage.brigade.moving) do frame(n,event.tick) end
end

function display.listen()
  local b = storage.brigade
  on_tick('brigade',b and b.moving and next(b.moving) and animate or nil)
end

function display.stop(n)
  local moving = storage.brigade.moving
  if not moving[n.id] then return end
  moving[n.id] = nil
  if not next(moving) then display.listen() end
end

function display.pose(n)
  display.stop(n)
  if not n.entity.valid then return end
  n.parts = n.parts or {}
  if n.pair and storage.brigade.enabled then
    storage.brigade.moving[n.id] = n
    display.listen()
    frame(n,game.tick)
  else
    pose(n,n.entity.position,0)
  end
end

function display.status(n,key)
  if n.conflict or n.obstruction or not n.entity.valid then return end
  local state = key or n.mode
  if n.state == state then return end
  n.state = state
  n.entity.custom_status = {label={'tg-brigade.'..state},diode=key and defines.entity_status_diode.yellow
    or defines.entity_status_diode.green}
end

local function cue(n,point,pick,list,player,block)
  local e=n.entity;local p=e.position;local x,y=point.x,point.y
  local c=pick and {.28,.94,.88} or {1,.69,.19}
  local function draw(fn,args)
    args.surface=e.surface;args.color=c;args.only_in_alt_mode=not player
    if player then args.players={player} else args.forces={e.force} end
    list[#list+1]=fn(args)
  end
  local function line(a,b) draw(rendering.draw_line,{from=a,to=b,width=3}) end
  if block then
    c={1,.28,.13}
    local box=block.selection_box
    draw(rendering.draw_rectangle,{left_top=box.left_top,right_bottom=box.right_bottom,width=4,filled=false})
    line(box.left_top,box.right_bottom)
  end
  draw(rendering.draw_line,{from=p,to=point,width=2,dash_length=.31,gap_length=block and .44 or .15})
  if pick then
    draw(rendering.draw_circle,{target=point,width=3,radius=.54,filled=false})
    for i=-1,1,2 do line({x+i*.32,y},{x+i*.69,y}) end
  else
    draw(rendering.draw_rectangle,{left_top={x-.5,y-.5},right_bottom={x+.5,y+.5},width=3,filled=false})
    for i=-1,1,2 do line({x+i*.28,y-.13},{x,y+.17}) end
  end
end

function display.guide(n,settings,player,list,reach)
  if player then
    list[#list+1]=rendering.draw_circle{surface=n.entity.surface,target=n.entity,color={.85,.88,.79,.78},
      width=2,radius=6,filled=false,players={player}}
    if reach then list[#list+1]=rendering.draw_circle{surface=n.entity.surface,target=n.entity,
      color={.53,.81,1,.75},width=3,radius=12,filled=false,players={player}} end
  end
  if settings.version then
    for _,key in ipairs(cfg.roles) do
      for _,p in ipairs(settings[key]) do
        local q=cfg.tile(n,p)
        cue(n,q,key=='take',list,player,clearance.blocker(n.entity,q))
      end
    end
  end
  if settings.pick then cue(n,cfg.tile(n,settings.pick),true,list,player) end
  if settings.drop then cue(n,cfg.tile(n,settings.drop),false,list,player) end
end

function display.ports(node, enabled)
  local e = node.entity
  clear(node.label)
  for _, marker in pairs(node.markers) do clear(marker) end
  node.markers = {}
  local state = not enabled and 'disabled' or node.obstruction and 'obstructed' or node.conflict and 'conflict' or node.mode
  node.state = state
  local label = enabled and node.obstruction or {'tg-brigade.' .. state}
  e.custom_status = {label = label, diode = (node.conflict or node.obstruction) and defines.entity_status_diode.red
    or enabled and defines.entity_status_diode.green or defines.entity_status_diode.yellow}
  if state == 'conflict' or state=='obstructed' then
    node.label = rendering.draw_sprite{sprite='utility/warning_icon',surface=e.surface,
      target={entity=e,offset={0,.81}},x_scale=.32,y_scale=.32,only_in_alt_mode=true,render_layer='entity-info-icon'}
  elseif node.mode ~= 'arm' and node.mode~='crane' then
    local input=node.mode=='load' or node.mode=='merge'
    local p=cfg.tile(node,{f=input and -1 or 1,r=0})
    cue(node,p,input,node.markers)
  end
  display.guide(node,node.cfg,nil,node.markers)
  alert(node, state == 'conflict' or state=='obstructed')
  for d, peer in pairs(node.outputs) do
    if peer.entity.valid then
      local p, q = e.position, peer.entity.position
      local span = distance(node, peer)
      node.markers[#node.markers+1] = rendering.draw_line{surface = e.surface, width = 3, color = {0.35, 0.93, 0.79},
        from = {p.x + (q.x-p.x)/span, p.y + (q.y-p.y)/span}, only_in_alt_mode = true,
        to = {q.x - (q.x-p.x)/span, q.y - (q.y-p.y)/span}, draw_on_ground = true}
    end
  end
end

function display.sound(name, a, b)
  local p, q = a.entity.position, b.entity.position
  a.entity.surface.play_sound{path = 'tg-brigade-' .. name, position = {(p.x+q.x)/2, (p.y+q.y)/2}}
end

return display
