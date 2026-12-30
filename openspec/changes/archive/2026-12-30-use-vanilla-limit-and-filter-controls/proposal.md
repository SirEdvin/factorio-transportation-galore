# Proposal

## Why

Setting a flume to load while iron ore is below 48 takes a separate Constant/Signal switch, a text box and a second set of quality checkboxes. Players already know how to pick an operand on an arithmetic combinator and a cargo filter on an inserter. The same gestures should work across transport windows. For cargo biters, setting the stock needed at each stop should suffice without also programming the trip.

## What Changes

- Show a circuit condition as a signal, comparison and one clickable right operand. Pick a signed constant or another signal there, without a separate mode switch.
- Open a slider and exact whole-number entry from the displayed value for every numeric limit. Only the courier loader adds a signal choice to a standalone limit when wired.
- Use inserter-style filter slots. Choose supported quality rules inside the picker, not under each slot. Keep five-slot lists where they exist and single choices where only one item is meaningful.
- **BREAKING** Every ordinary channel automatically takes on the left and puts on the right, facing downstream. Either native flip shortcut swaps banks without reversing flow. Share one filter row. Only a wired channel offers **Disable Take if** and **Disable Put if**, with no manual operation switches.
- Let one crate deliver plates and collect gears in the same visit, loading only when empty. Two vanilla inserters can filter independently and work without waiting for a crate; the flume needs just one channel tile on an existing loop.
- Preserve accepted values and manual settings under circuit control. A completed selection takes effect without a window-wide Apply. Cancelling an edit changes nothing.
- Use physical station departures. Loaders wait for Full unless given a constant (zero replaces pass-through) or a wired signal.
- **BREAKING** Replace courier junction modes and gates with first-match routing, five slots per side, automatic directional signal groups and a recoverable No route alert.
- **BREAKING** Replace separate colony loaders, unloaders, troughs, pheromone dispensers, links and ordered routes with separate provider and requester stations inside overlapping nest coverage. Attach the corresponding chest to each original bay. Use native requester groups and circuit Set requests without robot service. Workers follow Factorio paths, not player waypoints.
- Craft a nest with two slightly damaged biter eggs. Give it food to breed and reusable saddles to dispatch. A nest replenishes its home reserve in batches. If a returning worker and saddle cannot both fit, they travel together to another reachable nest or wait outside with an alert. Support native egg expiry or disposal and a costly synthetic source only on maps with enemy bases disabled.
- Use one ammunition supply to refill scattered defenses before logistic robots. Moving a wall means moving a station, not rebuilding a belt branch. A belt wins on sustained demand or across a factory without safe walking space.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `hydraulic-flumes`: Two-sided service, independent conditions, five shared filters and both pumps' manual fleet targets.
- `mechanical-bucket-brigade`: Whole-arm condition and five mixed item/fluid filters.
- `clockwork-couriers`: Loader and unloader limits, station and junction exit filters.
- `domesticated-cargo-biters`: Provider stock, grouped and circuit requests, ground dispatch, nest breeding, egg availability, saddle return and safe recovery.
- `magnetic-freight-rails`: Coil speed limits and the loaded-run predictor's sample quantity and item.
- `quantum-exchange-chambers`: Item and mass thresholds, keeping frequency an identifier.
- `railway-postal-service`: Optional receive filter, without changing route management.

## Impact

Affects the method windows, GUI events, English strings, player examples and fixtures. Flumes change service and fittings. Courier junctions change routing and circuit inputs; reconfigure old junctions. Document how to reposition front/rear contacts and update blueprints. Colony changes cover prototypes, recipes, controls, logistics, alerts, artwork, blueprints and benchmarks. Drain old colonies and rebuild; do not convert manual orders into requests. Retain the early-oil unlock and existing feed and pannier progression. No new dependency or change to unrelated transfer rules.
