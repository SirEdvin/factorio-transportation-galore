-- Graphical only. See README for the station, inventory and junction gestures.
local scene=require('courier-scene')
scene.prepare(24,16)
local quality=script.feature_flags.quality
local function mark(step)
  storage.step=step
  log('TG_WINDOW '..step)
end
local function item(e)
  if quality then return e.sprite end
  return e.elem_value and 'item/'..e.elem_value or ''
end
local function field(root,key)
  for _,row in ipairs(root.body.settings.children) do
    if row[key] then return row[key] end
  end
end
local function shot(p,name)
  game.take_screenshot{player=p,show_gui=true,force_render=true,path=name..'.png'}
end
script.on_event(defines.events.on_tick,function(event)
  local p=game.connected_players[1]
  if not p or event.tick<4 or storage.done then return end
  if not storage.loader then
    p.opened=nil
    assert(p.teleport({.5,4.5}))
    p.zoom=1
    p.force.technologies['circuit-network'].researched=true
    if quality then p.force.technologies['quality-module'].researched=true end
    storage.loader=scene.put('loader',0,0,4,p.force)
    storage.burner=scene.put('burner',-3,0,4,p.force)
    storage.electric=scene.put('electric',3,0,4,p.force)
    storage.unloader=scene.put('unloader',-2,0,4,p.force)
    storage.junction=scene.put('junction',2,0,4,p.force,{exits={
      {{name='iron-plate'},[5]={name='battery'}},{{name='coal'}}}})
    scene.probe(storage.burner)
    storage.bus=scene.probe(storage.junction)
    storage.stock=p.get_item_count('iron-plate')
    assert(storage.loader.insert{name='iron-plate',count=12}==12)
    mark('ready')
  end
  local r=p.gui.relative.tg_beetle or p.gui.screen.tg_beetle
  if not r then storage.root=nil;return end
  local step=storage.step
  local f=p.opened~=r and field(r,'threshold')
  local opened=storage.root~=r
  storage.root=r
  if opened then log('TG_OPEN '..(p.opened==r and 'junction' or p.opened.name)..' '..serpent.line(f and f.caption)) end
  if p.opened==storage.loader then
    assert(f and f.type=='sprite-button')
    local toggle,full=f.parent.children[1],f.parent.children[3]
    assert(toggle.caption[1]=='tg-beetle.minimum' and full.caption[1]=='tg-beetle.full-load')
    if step=='ready' and opened then assert(not toggle.state and full.visible and not f.visible) end
    if step=='ready' and f.caption=='0' then assert(toggle.state and f.visible);mark('pass')
    elseif step=='pass' and f.caption=='1' then mark('one')
    elseif step=='one' and f.caption=='48' then mark('maximum')
    elseif step=='maximum' and f.caption=='17' and storage.loader.get_item_count()==0 then
      assert(p.get_item_count('iron-plate')==storage.stock+12);mark('reopen')
    elseif step=='reopen' and opened then
      assert(f.caption=='17' and storage.loader.get_item_count()==0);mark('clear')
    elseif step=='clear' and not toggle.state and full.visible then mark('full')
    elseif step=='full' and opened then
      assert(not toggle.state and full.visible)
      storage.input=scene.probe(storage.loader);mark('signal')
    elseif step=='signal' and f.sprite=='virtual-signal/signal-B' then
      assert(toggle.state and f.visible);mark('signal-reopen')
    elseif step=='signal-reopen' and opened then
      assert(f.sprite=='virtual-signal/signal-B' and f.visible)
      storage.input.destroy();mark('offline')
    elseif step=='offline' and not f.visible then
      assert(toggle.state and full.visible);storage.input=scene.probe(storage.loader);mark('rewire')
    elseif step=='rewire' and f.visible then
      assert(f.sprite=='virtual-signal/signal-B');mark('reset')
    elseif step=='reset' and not toggle.state then
      assert(full.visible);storage.input.destroy();mark('station')
    elseif step=='station' and item(field(r,'cargo_filter'))=='item/iron-plate' then
      local slot=field(r,'cargo_filter')
      if not quality or slot.tooltip[4]=='>= ' then mark('filtered') end
    elseif step=='filtered' and opened then
      local slot=field(r,'cargo_filter')
      assert(item(slot)=='item/iron-plate' and (not quality or slot.tooltip[4]=='>= '));mark('unload')
    end
  elseif p.opened==storage.unloader then
    if step=='unload' and f.caption=='2147483647' then mark('stock')
    elseif step=='stock' and opened then assert(f.caption=='2147483647');mark('zero')
    elseif step=='zero' and f.caption[1]=='tg-beetle.unlimited' then mark('junction') end
  elseif p.opened==r and step=='junction' then
    assert(#r.body.children==4)
    for _,row in ipairs(r.body.children) do assert(#row.slots.children==5) end
    local east,south=r.body.children[1].slots,r.body.children[2].slots
    local label=r.body.children[1].children[1]
    assert(label.caption[1]=='tg-beetle.east')
    assert(item(south.slot1)=='item/coal' and south.slot1.enabled)
    if not storage.changed then
      assert(label.tooltip[1]=='tg-beetle.channel' and label.tooltip[2]=='E')
      assert(item(east.slot5)=='item/battery')
      if item(east.slot1)~='' then return end
      storage.changed=event.tick
      local section=storage.bus.get_or_create_control_behavior().get_section(1)
      section.set_slot(1,{value={type='virtual',name='signal-E',quality='normal'},min=1024})
      for j,key in ipairs{'iron-plate','copper-plate','iron-ore','coal','battery','copper-ore'} do
        section.set_slot(j+1,{value={type='item',name=key,quality='normal'},min=1024})
      end
    elseif event.tick==storage.changed+60 then
      assert(label.tooltip[1]=='tg-beetle.group' and label.tooltip[2]=='E' and tonumber(label.tooltip[3])==1024)
      assert(not east.slot1.enabled and not east.slot5.enabled)
      assert(item(east.slot1)=='item/battery' and item(east.slot5)=='item/iron-ore')
      shot(p,'junction');storage.bus.destroy()
    elseif event.tick==storage.changed+120 then
      assert(label.tooltip[1]=='tg-beetle.side')
      assert(east.slot1.enabled and item(east.slot1)=='' and item(east.slot5)=='item/battery')
      shot(p,'manual');storage.done=true
      log('TG_DELIVERED Full, 0, 1, 48, 17, signal, reconnect, inventory, stock, quality and independent exits')
    end
  end
end)
