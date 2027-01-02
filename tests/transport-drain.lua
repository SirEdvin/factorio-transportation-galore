-- Appended only to the disposable diagnostic copy, never to the timed package.
local workers=require('domesticated-cargo-biters.workers')
local housing=require('domesticated-cargo-biters.housing')
local commands=require('on-command-completed')
local calls={}
local function count(module,key)
  local fn=module[key];calls[key]=0
  module[key]=function(...)
    if game.tick>3000 then calls[key]=calls[key]+1 end
    return fn(...)
  end
end
count(workers,'dispatch');count(housing,'ready');count(housing,'count')
remote.add_interface('tg-drain',{
  colony=function(active,id,dest)
    local c=storage.colony
    log('TG_WATCH '..serpent.line(calls))
    if active then
      local edge=assert(c.nodes[id].edges[dest])
      assert(edge.fault=='blocked' and edge.attempt==3 and not edge.due and not edge.trial,serpent.line{edge.fault,edge.attempt})
      assert(calls.dispatch>0 and calls.ready>0)
    else
      assert(calls.count==100 and calls.dispatch==0 and calls.ready==0)
      assert(not next(c.workers) and not next(c.due) and not next(c.dirty))
    end
  end,
  listening=function(method)
    if method=='biters' then return commands.listening('biters') end
    return script.get_event_handler(defines.events.on_tick)~=nil
  end,
  settled=function(method,id)
    if method=='biters' then
      assert(not script.get_event_handler(defines.events.on_ai_command_completed))
      local n=assert(storage.colony.nodes[id])
      assert(n.inside==1 and n.saddles==1 and not next(n.away) and not next(storage.colony.moving))
    elseif method=='postal' then assert(not next(storage.postal.active))
    elseif method=='magnetic' then
      local b=assert(storage.mag.nodes[id].docked)
      assert(b.inv.get_item_count()==1 and b.inv.get_item_count('tg-mag-shell')==1)
      assert(not next(storage.mag.moving))
    else assert(not next(storage.quantum.pulses)) end
    assert(not script.get_event_handler(defines.events.on_tick))
  end
})
