-- Graphical only. Open the loader, edit its minimum, then reopen with Ctrl+Shift+G.
local scene=require('courier-scene')
scene.prepare(24,16)
local function field(root)
  for _,e in pairs(root.children) do
    if e.type=='textfield' then return e end
    local found=field(e)
    if found then return found end
  end
end
script.on_event(defines.events.on_tick,function(event)
  local p=game.connected_players[1]
  if not p or event.tick<4 then return end
  if not storage.loader then
    p.opened=nil
    assert(p.teleport({.5,4.5}))
    p.zoom=1
    p.force.technologies['circuit-network'].researched=true
    storage.loader=scene.put('loader',0,0,4,p.force)
    storage.burner=scene.put('burner',-3,0,4,p.force)
    storage.electric=scene.put('electric',3,0,4,p.force)
    storage.junction=scene.put('junction',6,0,4,p.force)
    scene.probe(storage.burner)
    scene.probe(storage.junction)
    assert(storage.loader.insert{name='iron-plate',count=12}==12)
    log('TG_WINDOW ready')
  end
  local r=p.gui.relative.tg_beetle or p.gui.screen.tg_beetle
  if not r then storage.root=nil;return end
  if storage.root~=r then
    storage.root=r
    local f=field(r)
    local name=p.opened==r and 'junction' or p.opened.name
    log('TG_OPEN '..name..' value='..(f and f.text or '-'))
    if p.opened==storage.loader then
      storage.visits=(storage.visits or 0)+1
      if storage.visits==2 then
        assert(f.text=='17' and storage.loader.get_item_count()==0)
        log('TG_THRESHOLD 17')
      elseif storage.visits==3 then
        assert(f.text=='')
        log('TG_FULL blank')
      end
    end
  end
end)
