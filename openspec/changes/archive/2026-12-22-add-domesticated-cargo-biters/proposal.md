# Proposal

## Why

Give an early oil factory a way to share a workforce between scattered ammunition and repair outposts before requester chests: breed armored cargo biters and lead them through safe gaps in the walls. At comparable cost to a dedicated logistic robot network, the fun is watching a sleeping colony scramble to meet demand and designing feeding stops and passable ground routes; robots still win across water, dense machinery and existing roboport coverage.

## What Changes

- Hatch a bounded workforce in artificial nests using saddles and synthetic feed, even without enemies. Optionally make the same feed from Space Age biology. Never domesticate or alter wild units.
- Link nests, stations and optional pheromone waypoints by hand. Let several sources supply several stock targets without individual schedules, continuous trails or mandatory wiring.
- Batch one item and quality per trip by weight and count, reserve incoming shipments, and allow a simple circuit override for urgent departures. Workers chain jobs, replenish distributed troughs, eat and return home.
- Keep ground traffic physical. Share navigation failures, divert to connected alternatives and suspend dangerous routes rather than repeatedly sending replacements. Recover real cargo from stranded animals and persistent saddle wrecks.
- Copy the installation, not its population or contents. Support safe reload, deconstruction and independent startup disablement. Keep resting colonies cheap and verify active cost against delivered work.

## Capabilities

### New Capabilities

- `domesticated-cargo-biters`: Demand-driven item transport by nest-owned ground animals, including route authoring, colony upkeep, station controls, delivery and recovery.

### Modified Capabilities

None.

## Impact

Add a self-contained method to `transportation-galore/` with settings, prototypes, runtime state, locale and original industrial artwork. Keep the Factorio 2.1 base dependency sufficient. No shared fleet service, dependency on neighboring proposals or change to vanilla diplomacy. The implementation needs isolated base and Space Age checks, matched performance measurements, editable art outside the package, a working README example and a short in-game PR demonstration.
