local methods = {
  require('mechanical-bucket-brigade.control'),
  require('railway-postal-service.control'),
  require('clockwork-couriers.control'),
  require('domesticated-cargo-biters.control'),
  require('hydraulic-flumes.control'),
  require('magnetic-freight-rails.control'),
  require('quantum-exchange.control'),
  require('cargo-mimics.control'),
  require('factory-organism.control'),
}

for _,method in ipairs(methods) do if method.register then method.register() end end

local function configure()
  for _, method in ipairs(methods) do method.configure() end
end
script.on_init(configure)
script.on_configuration_changed(configure)
script.on_load(function()
  for _, method in ipairs(methods) do method.load() end
end)

local function write_blueprint(plan,mapping)
  local indices={}
  for index,e in pairs(mapping) do
    if e.valid and e.unit_number then indices[e.unit_number]=index end
  end
  for index, e in pairs(mapping) do
    if e.valid then
      for _, method in ipairs(methods) do method.blueprint(e, plan, index, indices) end
    end
  end
end

script.on_event(defines.events.on_player_setup_blueprint, function(event)
  local player = game.get_player(event.player_index)
  local plan = event.record
  if not plan then
    local stack = event.stack or player.blueprint_to_setup
    if not (stack and stack.valid_for_read) then stack = player.cursor_stack end
    if stack and stack.valid_for_read and stack.is_blueprint then plan = stack end
  end
  if not plan or not plan.valid or not plan.is_blueprint_setup() then return end
  write_blueprint(plan,event.mapping.get())
end)
