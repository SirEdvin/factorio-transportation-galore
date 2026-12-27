-- Appended only to the disposable diagnostic copy, never to the timed package.
remote.add_interface('tg-drain',{
  listening=function(method)
    local event=method=='biters' and defines.events.on_ai_command_completed or defines.events.on_tick
    return script.get_event_handler(event)~=nil
  end,
  settled=function(method,id)
    if method=='biters' then
      local n=assert(storage.colony.nodes[id])
      assert(n.population==1 and #n.sleepers==1 and not next(storage.colony.moving))
    elseif method=='postal' then assert(not next(storage.postal.active))
    elseif method=='magnetic' then
      local b=assert(storage.mag.nodes[id].docked)
      assert(b.inv.get_item_count()==1 and b.inv.get_item_count('tg-mag-shell')==1)
      assert(not next(storage.mag.moving))
    else assert(not next(storage.quantum.pulses)) end
    assert(not script.get_event_handler(defines.events.on_tick))
  end
})
