-- Entity inventories keep a surface and position for spoil trigger effects.
return function(kind, name)
  return {
    type = kind, name = name, hidden = true,
    flags = {'not-on-map', 'not-blueprintable', 'not-deconstructable', 'not-selectable-in-game',
      'hide-alt-info', 'no-automated-item-removal', 'no-automated-item-insertion',
      'no-logistic-connection', 'not-flammable', 'placeable-off-grid'},
    selectable_in_game = false, collision_mask = {layers = {}},
    collision_box = {{-0.1, -0.1}, {0.1, 0.1}},
    picture = util.empty_sprite(), max_health = 1,
  }
end