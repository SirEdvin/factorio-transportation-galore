-- Factorio has one on_tick slot per mod. Both users can retire independently.
local handlers={}
local function tick(event)
  if handlers.postal then handlers.postal(event) end
  if handlers.quantum then handlers.quantum(event) end
end
return function(key,fn)
  handlers[key]=fn
  script.on_event(defines.events.on_tick,next(handlers) and tick or nil)
end