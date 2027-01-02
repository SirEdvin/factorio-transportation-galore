-- Each method owns its unit lookup. Only the engine subscription is shared.
local handlers={}
local function completed(event)
  if handlers.biters then handlers.biters(event) end
  if handlers.mimics then handlers.mimics(event) end
end
local commands={}
function commands.listen(method,fn)
  if handlers[method]==fn then return end
  local active=next(handlers)~=nil
  handlers[method]=fn
  if active~=(next(handlers)~=nil) then
    script.on_event(defines.events.on_ai_command_completed,not active and completed or nil)
  end
end
function commands.listening(method) return handlers[method]~=nil end
return commands
