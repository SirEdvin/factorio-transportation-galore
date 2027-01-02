-- Factorio has one on_tick slot per mod. Each method retires independently.
local handlers={}
local function tick(event)
  if handlers.brigade then handlers.brigade(event) end
  if handlers.postal then handlers.postal(event) end
  if handlers.quantum then handlers.quantum(event) end
  if handlers.magnetic then handlers.magnetic(event) end
  if handlers.mimics then handlers.mimics(event) end
  if handlers.organism then handlers.organism(event) end
end
return function(key,fn)
  handlers[key]=fn
  script.on_event(defines.events.on_tick,next(handlers) and tick or nil)
end