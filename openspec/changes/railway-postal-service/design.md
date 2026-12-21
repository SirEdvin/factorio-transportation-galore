# Design

## Context

See `proposal.md` for the trip. The 2.1 package has a base-only manifest, no Lua entry points and no test harness. Other proposed methods are not runtime dependencies. Keep postal code and assets together and register them from the mod entry points, composing with any handlers already present when implementation starts.

[Renai Transportation](https://mods.factorio.com/mod/RenaiTransportation) shows how legible moving-wagon interactions can be. Its [impact and trapdoor handling](https://github.com/Kiplacon/RenaiTransportation/blob/d234847288702cabb7ac70ebf5fb9ec1a68a5065/script/event/entity_damaged.lua) uses damage events; some operations advance a schedule. Neither is appropriate for a harmless catch. [Project Cybersyn](https://mods.factorio.com/mod/cybersyn) coordinates provider/requester service. Here the player chooses coverage and supplies the traffic. Neither mod supplies code, assets or dependencies.

The API observations below come from the Factorio 2.1.25 runtime and prototype JSON shipped with the local engine. They are not engine test results.

## Goals / Non-Goals

**Goals:** Make the catch a precise, visible event. Keep the freight simulation native. A player must be able to locate and recover each stack even if its route ceases to exist.

**Non-Goals:** No logistics requests, path prediction, schedule edits, per-address slot reservations, return packaging, train braking, extra stops, wagon equipment grids or patches to other mods' rolling stock. No promise that a named route physically reaches every receiver.

## Decisions

### The route authorizes the wagon, not the train

Store addresses and unordered route memberships under the owning force and surface in `storage`. Use stable local IDs, unique names within each kind and references from stations, wagons and occupied slots. A sender selects the intended destination, not a second origin address. Check the wagon's current route for that destination at both ends. Editing coverage takes effect on every assigned wagon; never relabel an occupied slot when reassigning a wagon. Renaming a registry entry changes its display name, whereas reassigning a station changes just one reference. Keep addresses with no receivers.

Open the localized manager from a shortcut or wagon, defaulting to the current surface with a surface selector. Show routes, assigned wagons, addresses and receiver counts; expose the four slots beside native freight with retrieval actions, not a writable inventory. Validate actor, force, live entity, reach for physical actions and current slot identity again on click. Reject stale actions rather than acting on replacement cargo.

Maintain receiver membership on build, mode/address changes and removal. A built receiver counts even when blocked; ghosts do not. Re-evaluate affected mail on those changes, pickup, route edits, spoilage and removal. Use a scoped map alert on the wagon with the missing address, recognizable like a train's no-path warning. Prefer a custom alert over misreporting a real path failure. Refresh only outstanding warnings for affected players, clear only postal warnings and include joining players. No timeout for a physically unreachable but registered address.

Blueprint tags carry station configuration and, for included rolling stock, the route name and address names, never save-local IDs or inventory. Resolve in the destination scope on actual construction, including robot revival, independent of build order. Validate tag shape, names, filter prototypes and scope before binding. Compare normalized address sets, not list order. On a name conflict, reuse an equivalent previously suffixed copy or choose the first free suffix. Invalid tags leave an unconfigured, recoverable entity. Preserve native wires and do not rewrite freight settings.

### One stack, one owner

Use a `tg-` cargo-wagon variant with the normal footprint, freight inventory, weight and running characteristics. An extra wagon would break existing station lengths; reserving freight slots would change wait conditions. Key one four-slot `game.create_inventory` and parallel destination IDs by wagon `unit_number`, not train ID. Keep real stacks in fixed positions; never sort or reconstruct them from counts. Verify script-inventory spoilage against normal freight before relying on it, including changed or vanished products. Reconcile metadata with actual stacks; never refresh freshness by reloading.

Use a one-slot container accessible to ordinary inserters, without quality expansion. The station mode governs postal transfers; use the optional receiving filter only after matching the address. A nonempty receiving slot blocks delivery rather than merging. Take the first eligible rack slot in stable order, skipping mismatches. Capacity is shared without fairness guarantees.

```text
sender slot --> wagon slot + address --> empty receiver slot
                         |
                         +--> manual retrieval or removal recovery
```

On crossing, recheck both entities, scope, track, movement, latch, mode, circuit enable, power, cooldown, route, contents and destination slot. Resolve all metadata before the single `LuaItemStack.swap_stack` into an empty slot. On refusal leave ownership and recovery state unchanged. On success bind or clear the address and start recovery in the same synchronous handler before optional effects. No deferred cargo move, animation callback or replay on load. Manual retrieval similarly needs a legal whole-stack destination. Prove refusal, exact metadata and one owner in the engine, not merely equal total counts.

### Detect a crossing, not a nearby train

No 2.1.25 event reports arbitrary wagon crossings. Train-state events miss steady travel; tie triggers would fire away from arms. Register arm and wagon lifecycle events with native filters where supported. Bind each arm to a specific straight rail and transfer point on a chosen layer; reject duplicates from either side. Show the selected rail during placement. Rail removal invalidates the binding; rebind only matching replacement geometry. Resolve ghost order safely without charging for an invalid placement.

Use a station-local approach window, not a global train loop. Gate local searches on nearby rail-block occupancy (`trains_in_block`), covering approaches from both sides across signals. Occupancy is a hint, not proof: a distant train can occupy a long block. Probe a narrow `find_entities_filtered` window for the postal prototype and track nearby candidates each tick. Size the lead distance to exceed maximum tested displacement over the wake interval plus a sample and wagon bounds. Validate at both speed extremes and every wake phase; do not rely on the center ever landing on a particular tile. Avoid repeated whole-train work when no wagon is crossing.

Project consecutive wagon positions onto the rail axis. A crossing needs real motion through the transfer line, including an exact-line sample only once. Latch each arm/wagon pair on passage, including a skipped passage, until the wagon clears the zone. Do not retry on cooldown expiry, a stop or reversal inside it. Order multiple crossings by progression along travel, breaking ties by stable entity ID. Persist the observation and latch across cold saves. Discard discontinuities such as teleportation; a fresh stationary observation is not a crossing.

`LuaEntity.rail_layer` applies to signals, not wagons. Use rail identity, rail-end layer and alignment; `LuaTrain.get_rails()` proves only train-wide occupancy. For stacked tracks prove the individual wagon's track, testing ordered traversal from the train end with carriage spacing if membership is ambiguous. A long train can span both layers. Fail closed on ambiguity and stop for design review if supported geometries cannot be resolved reliably. Never substitute XY proximity or drop elevated service silently.

Remove fast updates when no crossing, recovery or animation needs them. Keep only the necessary bounded approach checks for possible pairs, plus outstanding alert maintenance; unregister unused handlers. No per-tick sweep of trains, wagons, station inventories or the map. Benchmark empty blocks and unrelated traffic in the same block.

### Power and visual timing

`ContainerPrototype` provides inventory and circuit connections, not an electric motor. Prototype a hidden, non-generating electric energy interface bound to the station lifecycle. Check real supplied energy before transfer and advance the arm's powered return at the supplied rate. No player-facing charge, prepayment cycle or stored blackout catch. Sample the configured enable condition at crossing. Power loss after success pauses recovery, never reverses ownership. Prove power accounting, helper cleanup and wire behavior before final art.

Model a worn steel shoulder, striped fork and hanging canvas bag in Blender. Send presents the bag; Receive reaches with an empty fork. At the crossing, snap the bag between fork and exterior rack, then animate the heavy return. Show rack occupancy in motion without exposing contents as freight. Raise the head on a braced tower for elevated track. Use distinct silhouettes, not color alone. Derive visuals from authoritative cargo and recovery state; no persistent per-wagon animation loop. Keep editable sources outside the mod.

### Progression and worked balance (provisional tuning)

Try 50 automation and logistic science packs each after `automated-rail-transportation`, when an ore shuttle first makes the trip useful. Use one inserter, two steel plates, two gears and two electronic circuits per station for the arm and controls. Upgrade a cargo wagon with two steel plates and two electronic circuits for its rack. No extra postal research for elevated service. Start with one second of recovery at 30 kW and 100 W idle per station. These are tuning inputs, not acceptance thresholds.

Compare eight magazines per minute over 100 tiles, after warm-up. The same ore train passes a sender then a receiver once per minute and returns empty of mail. Feed eight magazines together before pickup, drain before the next pass. Count only the extra parts over the existing wagon, train, rail, fuel and stops. Both systems use the same external input/output inserters and existing power distribution, excluded on both sides. The inserters consumed in crafting arms are included.

| Normal-quality system | Incremental build at common intermediates | Energy per minute |
| --- | --- | --- |
| Two stations and one rack upgrade | 6 steel, 6 gears, 8 electronic circuits, 2 iron plates | 2 x (30 kW x 1 s + 0.1 kW x 59 s) = 71.8 kJ |
| Dedicated robot corridor: 3 ports, passive provider, requester, 10 robots | 171 steel, 145 gears, 56 electronic circuits, 157 advanced circuits, 20 pipes, 20 batteries, 150 lubricant | 9.6 MJ flight + 9 MJ port idle = 18.6 MJ |

Source: 2.1.25 `base/prototypes/recipe.lua`, `entity/flying-robots.lua`, `entity/entities.lua`. The robot comparison is a later unlock. Assume ports alongside the ends and midpoint, no payload/speed research, one magazine per flight, no backhaul. Each round trip uses 200 x (5 + 0.05 / 0.05) = 1,200 kJ. At 60 ticks/s and 500 kW charging, flight plus ideal recharge takes about 69.1 seconds; ten robots allow about 8.69 trips/min before detours and queues. Three dedicated ports draw 3 x 50 kW continuously. Existing ports remove their incremental build and idle cost. Check realized steady rate and resize the comparison if necessary; these estimates are not measurements.

The large discount is intentional. A train that misses a catch can cost a full headway. There is no on-demand dispatch and four blocked slots can starve the whole route. Preserve inexpensive construction and operation rather than pricing rail twice or adding distance charges.

## Risks / Trade-offs

- Missed or wrong-layer catches → gate on an instrumented moving-train trial, including signals, overlapping track and long trains, before committing to detection or artwork.
- Private cargo outlives its wagon → register destruction, detach custody once and use a single recovery path. Prefer mining buffers or a safe local spill. Keep unresolved real stacks in the original inventory with an actionable local recovery option if placement fails; never destroy a nonempty inventory. For stations, account for native mining first and rescue only what would otherwise be lost. Test death, robot removal and delayed notifications separately.
- Hidden costs or false idle wins → count actual exchanges, blocked passes, local checks and outstanding warnings alongside update time. Reject an apparently faster run that missed deliveries.
- Shared capacity and stale coverage → expose address, reason and retrieval per slot. Do not redirect, expire or silently reassign mail.

## Migration Plan

Initialize empty postal state for existing saves; never retrofit existing trains. Keep entity and item prototypes loadable with the postal startup switch off. Hide unlocks and suppress new production and transfers, retain native freight, local removal and recovery controls, suspend alerts and preserve route and custody data. Resume from live ownership on re-enable, without replaying missed crossings. Restore subscriptions on load without mutating saved state there. Verify the off/on path on copied populated saves. Roll back via the pre-change backup, not by stripping prototypes from a live save.
