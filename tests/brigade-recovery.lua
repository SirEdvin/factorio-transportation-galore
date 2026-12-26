local scene=require('brigade-scene')
local make,crane=scene.make,scene.crane
local enabled=settings.startup['tg-enable-mechanical-bucket-brigade'].value
local phase
script.on_load(function() phase=storage.stage end)
local function save(stage)
  storage.stage=stage;game.server_save('tg');log('TG_SAVED '..stage)
end
local function pair(y,fluid)
  local n=crane(0,y,{f=-5.5,r=.5})
  n.peer=crane(6,y,nil,{f=5.5,r=.5})
  n.src=make('storage-tank',-5.5,y+.5);n.dst=make('storage-tank',11.5,y+.5)
  local batch=scene.steam(50,421.25)
  if fluid then batch.name=fluid end
  assert(n.src.add_fluid(1,batch)==50)
  return n
end
local function markers()
  local m={}
  for _,o in pairs(rendering.get_all_objects('transportation-galore')) do
    if o.type=='sprite' and o.sprite=='fluid/steam' then
      assert(o.visible and o.forces[1]==game.forces.player)
      local p=o.target.position;assert(not m[p.y]);m[p.y]=p.x
    end
  end
  return m
end
script.on_event(defines.events.on_tick,function(event)
  local t=event.tick
  if storage.stage~=phase or t<2 then return end
  if storage.cleared then
    if t<storage.last+104 then return end
    assert(not storage.e.peer.bucket.valid and not next(markers()),serpent.line{storage.e.peer.bucket.valid,markers()})
    log('TG_DELIVERED cleared surface with a loaded bucket and abandoned loads')
    script.finish_test(true);return
  end
  if not phase then
    assert(enabled)
    if t==2 then
      game.speed=4
      storage.a,storage.b,storage.c,storage.d,storage.e=pair(0),pair(8),pair(16),pair(24),pair(32)
      storage.extra=pair(40,'tg-probe-vapour')
    elseif t==92 then
      for _,n in ipairs{storage.a,storage.b,storage.c,storage.d,storage.e,storage.extra} do
        assert(not n.src.get_fluid(1) and n.drive.energy==0 and n.peer.drive.energy==10000)
      end
      assert(storage.a.e.destroy{raise_destroy=true});assert(storage.b.peer.e.destroy{raise_destroy=true})
      assert(markers()[0]==0 and not markers()[8])
    elseif t==105 then
      assert(storage.c.e.destroy{raise_destroy=true});assert(storage.d.peer.e.destroy{raise_destroy=true})
      assert(markers()[24]==6 and not markers()[16])
      assert(storage.b.e.destroy{raise_destroy=true});assert(markers()[8]==0)
      save('coupled')
    end
    return
  end
  local m=markers();assert(m[0]==0 and m[8]==0 and m[24]==6 and not m[16] and not m[32])
  for _,n in ipairs{storage.a,storage.b,storage.d} do assert(not n.dst.get_fluid(1)) end
  local c,e=storage.c,storage.e
  if phase=='coupled' then
    assert(not enabled and not e.dst.get_fluid(1) and e.peer.drive.energy==10000)
    if t>=180 then storage.last=t;save('frozen') end
    return
  end
  assert(enabled==(script.test_arg=='resumed'))
  if t==storage.last+100 then
    assert(e.drive.energy==0)
    for _,n in ipairs{c,e} do
      if enabled then scene.check(n.dst.get_fluid(1),50,421.25);assert(n.peer.drive.energy==0)
      else assert(not n.dst.get_fluid(1) and n.peer.drive.energy==10000) end
    end
    if not enabled then
      assert(not prototypes.fluid['tg-probe-vapour'] and not storage.extra.dst.get_fluid(1))
      assert(storage.extra.peer.e.destroy{raise_destroy=true})
      game.surfaces[1].clear();storage.cleared=true;return
    end
    local batch=assert(storage.extra.dst.get_fluid(1))
    assert(batch.name=='tg-probe-vapour' and batch.amount==50 and batch.temperature==421.25)
    log('TG_DELIVERED '..script.test_arg..': removal before/after coupling, frozen peer payment')
    script.finish_test(true)
  end
end)
