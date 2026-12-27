-- Graphical client: click each centered building; press Escape after TG_CLOSE.
local check=require('profile')
local red=defines.wire_connector_id.circuit_red
local views={
  {'fast-inserter'}, {'roboport'}, {'tg-brigade-crane','tg_crane'},
  {'tg-flume-pump','tg_flume'}, {'tg-flume-channel','tg_flume'},
  {'tg-beetle-loader','tg_beetle','tg-beetle.reports'},
  {'tg-biter-loader','tg_colony','tg-biter.gate'},
  {'tg-quantum-exchange-chamber','tg_quantum','tg-q.wire'},
  {'tg-postal-station','tg_postal','tg-postal.green'}, {'tg-mag-station','tg_mag'}
}
require('courier-scene').prepare(124,24,function(f)
  -- Unlock controls before a player joins, not over the review captures.
  f.technologies['circuit-network'].researched=true
  f.technologies['tg-cargo-biters'].researched=true
end)
local function setup(p)
  check()
  p.opened=nil;p.zoom=1
  local f,s=p.force,p.surface
  local function at(name,x,y,d)
    return (assert(s.create_entity{name=name,position={x,y},force=f,direction=d or 0,raise_built=true},name))
  end
  storage.rows={}
  for i,spec in ipairs(views) do
    local x=12*i-6
    if spec[2]=='tg_postal' then x=x+1;at('straight-rail',x,1,4) end
    local e=at(spec[1],x,4)
    storage.rows[i]={e=e,pole=at('medium-electric-pole',x+3.5,4.5)}
  end
  storage.index=1
  log('TG_SCALE '..p.display_scale..' '..serpent.line(p.display_resolution))
end
local function root(p,name)
  local a,b=p.gui.relative[name],p.gui.screen[name]
  assert(not (a and b),'duplicate '..name)
  return a or b
end
local function visible(element,key,shown)
  local count,found=0,false
  local function walk(e,active)
    active=active and e.visible
    if e.type=='label' or e.type=='checkbox' or e.type=='button' then
      local c=e.caption
      if type(c)=='table' and c[1]==key then count=count+1;found=active end
      if type(c)=='table' then assert(not c[1]:match('%.apply$') and not c[1]:match('%.save$')) end
    end
    for _,child in pairs(e.children) do walk(child,active) end
  end
  walk(element,true)
  assert(count==1,key..' '..count);assert(found==shown,key..' visibility')
end
script.on_event(defines.events.on_tick,function(event)
  local t,p=event.tick,game.connected_players[1]
  if not p or t<12 or storage.done then return end
  if not storage.rows then setup(p) end
  local i=storage.index
  local row,spec=storage.rows[i],views[i]
  if not row then storage.done=true;log('TG_DELIVERED windows');return end
  local e,name,key=row.e,spec[2],spec[3]
  if not row.ready then
    assert(p.teleport({e.position.x,e.position.y+4}));p.zoom=1
    assert(p.can_reach_entity(e))
    row.ready=t;log('TG_OPEN '..i..' '..e.name);return
  end
  if row.close then
    if not p.opened and t>row.close+5 then
      if name then assert(not root(p,name),'orphan '..name) end
      assert(p.is_cursor_empty());storage.index=i+1
    end
    return
  end
  if not row.start then
    if not p.opened then return end
    if name then row.panel=assert(root(p,name),name) else assert(p.opened==e) end
    row.start=t
  end
  local age=t-row.start
  if name then assert(row.panel.valid and root(p,name)==row.panel,name..' replaced') end
  if age==50 or age==150 or age==250 then
    local state=age==50 and 'local' or age==150 and 'wired' or 'detached'
    if key then visible(row.panel,key,age==150)
    elseif name=='tg_flume' or name=='tg_crane' then assert(row.panel.panels.circuit.visible==(age==150)) end
    game.take_screenshot{player=p,show_gui=true,force_render=true,path=e.name..'-'..state..'.png'}
    log('TG_VIEW '..i..' '..state)
  elseif age==75 or age==175 then
    local a,b=e.get_wire_connector(red,true),row.pole.get_wire_connector(red,true)
    if age==75 then assert(a.connect_to(b)) else assert(a.disconnect_from(b)) end
  elseif age==275 then row.close=t;log('TG_CLOSE '..i) end
end)
