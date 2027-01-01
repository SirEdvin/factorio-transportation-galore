-- Inject only after timing the original archive. Confirm full settlement and
-- check that sleeping cores don't enter inventory dispatch at either interval.
local dispatch=require('factory-organism.dispatch')
local original=dispatch.run
local calls=0
dispatch.run=function(c,allowance)
  calls=calls+1
  return original(c,allowance)
end
remote.add_interface('tg-organism-bench',{
  settled=function(id)
    if not id then
      assert(not next(storage.organism.cores) and not script.get_event_handler(defines.events.on_tick))
      return
    end
    local c=assert(storage.organism.cores[id])
    local n=0
    for _,node in pairs(c.nodes) do if node.kind=='machine' then n=n+1 end end
    assert(n==32 and not c.tip and not c.shoot and not next(c.pending) and not next(c.changing),serpent.line{n,c.growth})
    assert(calls>0);calls=0
  end,
  sleeping=function() assert(calls==0) end
})
