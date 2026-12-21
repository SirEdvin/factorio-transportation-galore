# Design

## Context

The checkout has a Factorio 2.1 base manifest and no playable methods or runtime harness. Other proposals are independent. In particular, the proposed clockwork couriers follow programmed floor directions; these animals choose jobs and walk between linked stops. See `proposal.md` for the use case and `specs/domesticated-cargo-biters/spec.md` for the contract.

The installed 2.1.25 `doc-html/{prototype,runtime}-api.json` and `data/base/prototypes/` are the reference, not evidence that a prototype has passed in-game tests. Transport Drones suggests the usefulness of visible depots; Pyanodon's Alien Life caravans demonstrate scripted destinations and feeding. Borrow neither road simulation, individual schedules nor assets.

## Goals / Non-Goals

- Give players control over safe corridors, stock levels and colony size. The smallest loop needs one nest, loader, unloader and stocked trough; no dispenser or wire is compulsory.
- Keep one authoritative owner for each worker, load and commitment. Budget work per active trip, due station and changed connection.
- No scent diffusion, wild taming, combat orders, per-animal programs, cargo packing optimizer, rescue fleet, circuit-driven request lists, priorities, custom telemetry or cross-surface transport. Links guide travel; they are not fenced lanes or a promise to follow a precise line.

## Decisions

### Progression, hatching and appearance

Group new `tg-` prototypes, locale, art and behavior by method under `transportation-galore/`; integrate through the mod entry points, not another transport's scheduler. Start with a red/green science domestication unlock after oil processing, advanced circuits, steel and batteries. These supply the culture vessel, controls and powered saddle fittings when scattered defenses need servicing. Give carrying capacity a later chemical-science improvement independent of robot bonuses. Do not require military production or a live capture. Use the same non-spoiling pellets from synthetic chemistry or an extra nutrients recipe gated by both domestication and nutrient availability when Space Age is present. No separate feeding rules or compulsory expansion dependency.

Use a nest with inserter-accessible input storage and a finite number of berths. A nest includes dormant culture. Start an incubation only with a free berth, a deficit and a complete ration plus saddle; hold those inputs until completion or safe recovery. A scheduled completion avoids an always-on spawner and makes cancellation, refunds and caps explicit. Count paid incubations, deployed animals and sleepers once. Lower targets suppress future starts. Store resting workers inside, retaining health and energy; deploy at a free entrance only for real work. A recovered live animal is a redeployable, non-stacking worker item carrying its condition, not another free hatch. Deduct its former membership once; readmission needs a free berth.

Model original chipped-steel incubators with pulsing brood sacs, braced troughs, scent vents and paired loading clamps. Give animals a broad armored saddle, visible strapped freight and an item badge; distinguish exhausted posture from a hunched loaded gait. Animate a quicker leg cycle under load despite reduced travel speed; movement-driven animation alone would slow it. Verify a synchronized visual layer or equivalent client treatment before producing final rotations. Keep editable Blender files outside the mod. Show links and broken-link symbols only during inspection/linking, not a constantly refreshed particle field.

### One network, two kinds of navigation

Use a two-click tool to add/remove an undirected edge between real compatible nodes. Require current build authority, same force and surface both at selection and use. Connected components share jobs, not ownership. Use stable building IDs and adjacency lists. Rebuild only affected components on edits, invalidation or suspension. Cache a next-hop search per needed destination and component revision (fewest links, stable tie break); no all-pairs refresh. Recheck the next edge and live destination before service. Removing a link invalidates affected plans, not reservations for still-routable loads. Physical crossings have no routing semantics.

Blueprint only settings and internal endpoint pairs using blueprint-local references, not live IDs. Resolve copied pairs within the transformed placement as endpoints build, including ghosts in either order. Verify repeated, mirrored/rotated and partial stamps cannot cross-link; use relative endpoint offsets with validated orientation and matching reciprocal tags if needed. No connection by proximity. Do not enroll ghosts as serviced nodes.

Use a distinct player-force `unit`, collision box appropriate to gates and corridors, belt immunity, gate opening, separation and non-destructive path flags. Do not change wild prototypes or force relations. `UnitPrototype` fixes military targeting on and requires attack parameters: use a harmless attack definition, disallow attack-group joining, spawner returns and destruction on failed commands, suppress distractions and park waiting units without autonomous attack. Confirm idle behavior as well as movement. Friendly deliberate targeting is forbidden; incidental area damage is not immunity.

For each physical leg order `go_to_location` once through `LuaEntity.commandable`, to a passable service point outside the building. Leave native path caching enabled initially. Do not preflight with a second `request_path`. Defer new orders if the force pathfinder is busy. `on_ai_command_completed` is not proof of arrival: match the active unit and leg, check outcome, actual service side and distance, and revalidate the stop. Never unload through a wall. Use a sparse deadline only for overdue moving workers, not continuous progress polling. A busy pathfinder, an interrupted order or moving queue is not proof of a blocked link.

Record repeated real failures on the shared link. Exclude it from normal routing, try a connected alternate and schedule a single trial traversal with a waiting worker when due. For initial tuning try two confirmed failures, then trials after 5, 20 and 80 seconds; no queued attempts without demand. A successful crossing clears the fault. Exhaustion of the retry budget latches a visible fault until manual reactivation via inspection, which admits one trial, not the entire queue. Track combat casualties separately: initially two losses on a link within a minute latch danger with no automatic trial. A later hatch cannot reopen it. Already loaded workers reroute to their intended stop or enter recovery, never switch owners simply because a path failed.

### Dispatch without individual schedules

```text
nest -> loader -> [waypoints] -> unloader -> next loader or home
          ^                          |
          +------- stocked trough <--+
```

Stations use ordinary accessible inventories, exact item/quality stock targets and a maximum wait at the loader. No custom signal bus. Offer opt-in local circuit enable conditions on nest, loader and unloader, and a positive emergency signal at the loader. Default unwired open, emergency off. Troughs expose native contents. Gates apply to new work only. Emergency bypasses the wait only. Dispensers have no circuit logic.

Rotate eligible requests and suppliers deterministically within each component; include trough refill requests in that rotation. For an item/quality, open demand is target minus present stock and outstanding commitments, floored at zero. Available supply is present stock less pickups already promised. Start a batch timer on first eligible stock. On a departure condition reserve both sides together, choose a fed worker with a route and recheck stock, gates and remaining demand at pickup excluding that worker's own claim. Cancel stale empty pickups; release any shortfall. Convert the pickup claim into actual incoming cargo, never a second demand claim. Each accepted item replaces one incoming item with one present item. Keep only the outstanding remainder reserved while delivery is still possible. Release it once on return, death or manual recovery. A full destination sleeps until capacity changes; it is not a path failure. Keep the assigned destination after pickup even if a signal changes.

Choose a single compatible stack group. Bound by available stock, deficit, count ceiling and whole items fitting the remaining mass using live item weights; verify actual `LuaInventory.weight`. Permit exactly one indivisible overweight item alone. Set a positive speed floor and bounded additional cost for such a load so it can still complete. Do not rely on weight-limited container slots to allow this exception. A fed worker can chain the next job, otherwise visit a trough or return to its own nest.

### Feeding and work budget

Charge for each traversed leg once, using straight-line distance between service points and load at departure. This deliberately prices planned travel, not every step of a detour; detours already cost time. Persist the leg debit and fractional reserve, including on interrupted travel; settle only progress on an interrupted leg and never bill stationary queues. Check hunger on transitions. A trough serves one animal at a time for a short interval, consuming whole pellets into a retained reserve. Feed cargo is separate from energy. Seek another stocked trough if the chosen one empties. Do not repeatedly search empty troughs.

Request replenishment below a fixed low-water mark up to a stock target. Protect the last funded refill run from ordinary assignments when a trough is low. Plan to reach a stocked fallback without assuming delivery into an empty trough succeeds; allow refueling en route rather than imposing a whole-trip range cap. If all reserves fail, throttle to recovery speed for finishing or seeking food only. Park with an alert when no safe next step exists. Direct insertion at any reachable trough wakes the colony; no starvation death, background hunger or free new freight.

Use filtered lifecycle events where supported and direct ID lookup otherwise. Listen for AI completion only while orders exist. Stagger bounded station observations for silent inserter or circuit changes; update only changed offers and requests. Schedule only due hatches, batch deadlines, meals, trials and overdue legs. Retire completed work and unregister periodic handlers when nothing requires observation. Never walk sleepers, rescan surfaces, recompute routes on every tick or issue movement for cosmetic effects. Count observations, orders, route rebuilds, retries and useful deliveries separately from uninstrumented engine time.

### Cargo, casualties and interruption

Keep stacks in a worker-owned `game.create_inventory` while carried, not name/count tables. Limit actual pickup with `LuaItemStack.transfer_stack` and use native transfers into station/wreck inventories. Verify changed counts and remaining stacks even on partial refusal. A capacity estimate is not a lock against inserters. Preserve quality, ammo, equipment, tags and spoil timing. Verify location-sensitive spoil results against ordinary storage; if a class cannot travel safely, visibly refuse it before pickup, never silently approximate. Reconcile genuinely changed contents with the reservation before crediting delivery. Destroy temporary inventories only after proving empty.

Mark a deconstructed endpoint unavailable immediately. Return undeliverable loads to the loader; if neither endpoint is safe, retain a marked, collectable worker and payload. On death move contents plus a damaged saddle to a durable, accessible salvage container. A repair recipe consumes that saddle and replacement materials, never creates a worker. Make wrecks resistant to secondary destruction, not subject to timed expiry; allow inserters, mining and construction deconstruction. If placement, removal or transfer cannot complete, retain the exact remainder and last position in persistent recovery storage, alert and offer local retry/collection via inspection or tool. No unverified ground spills or infinite respawn loops. Use the same custody rule for lost homes, paid incubations and destroyed station stocks. A terminal transition must ignore duplicate destruction callbacks.

### Worked comparison: supplying a wall

Provisional tuning, not measured parity. Compare an isolated pair 32 tiles apart, four normal firearm magazines every 36 seconds (6.67/min), steady demand, one-way freight with empty return. Assume a flat safe path, existing oil supply, no productivity and the same external cargo insertion/extraction. From 2.1.25 `base/prototypes/item.lua`, each magazine is 10 kg. Start at 40 kg and a separate 12-item ceiling. Price a later, unupgraded requester setup for the same service; it is not available at domestication unlock.

- Robot: one midpoint roboport covers both stops (25-tile radius). Four one-item robots at 0.05 tiles/tick fly 64 tiles each per cycle. From `entity/flying-robots.lua` and `entity/entities.lua`, each takes 21.33 s plus an ideal 0.768 s of charging at 500 kW. Each costs `64 * (5 + 0.05 / 0.05) = 384 kJ`. Four flights plus the dedicated port's `50 kW * 36 s` cost **3,336 kJ** per batch. A shared existing port makes the incremental robot cost much lower.
- Colony: one animal walks 32 loaded tiles at 2 tiles/s and 38 empty at 3 tiles/s including a six-tile trough detour. Allow 4 s total transfer and average feeding service: **32.67 s** per cycle. A 40 kJ/tile empty rate rising to 60 at rated load gives `32 * 60 + 38 * 40 = 3,440 kJ` feed equivalent. Budget five pellets for one coal, 20 petroleum gas and water: coal at 4 MJ plus the gas's alternative yield of one 12 MJ solid fuel gives 3.2 MJ per pellet, or **1.075 pellets/batch** over time. This opportunity cost is not delivered electrical energy. Retain unused credit; include chemistry draw, supply inserter, actual travel and queue times in final measurements rather than claiming exact parity.

Construction comparison at common intermediates from `base/prototypes/recipe.lua`, without modules. Proposed prices below use columns in the order shown. Use direct links and a free linking shortcut. Include one dedicated chemical plant; the initial hatch also consumes feed. Existing upstream oil, power distribution, common logistics and incidental connections are outside both budgets.

| Installation | Steel | Gears | Green circuits | Red circuits | Electric engines | Batteries | Pipes |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Roboport | 45 | 45 | 0 | 45 | 0 | 0 | 0 |
| Provider + requester | 16 | 0 | 6 | 2 | 0 | 0 | 0 |
| Four robots including frames | 4 | 0 | 12 | 8 | 4 | 8 | 0 |
| **Robot total** | **65** | **45** | **18** | **55** | **4** | **8** | **0** |
| Nest | 30 | 25 | 0 | 36 | 0 | 0 | 0 |
| Loader + unloader | 16 | 8 | 6 | 8 | 0 | 0 | 0 |
| Trough | 5 | 4 | 4 | 3 | 0 | 0 | 0 |
| Saddle | 5 | 3 | 3 | 5 | 0 | 2 | 0 |
| Chemical plant | 5 | 5 | 5 | 0 | 0 | 0 | 5 |
| **Colony total** | **61** | **45** | **18** | **52** | **0** | **2** | **5** |

The animal saves later engine parts in exchange for recurring feed logistics, vulnerability and congestion. Validate actual station service, throughput, feed production and extra hardware in both editions. Compare a light batch and a lone overweight machine too: robot cost is per flight, not mass. Tune before release; do not make those numbers public guarantees.

## Risks / Trade-offs

- **Native AI may attack or stall.** Prove ground collision, gate passage, noncombat waiting, busy paths and true arrival before building the colony around it. A native success result alone is insufficient.
- **Duplicating a saddle or losing a stack is worse than a paused route.** Prove partial transfers, cargo effects, death, robot salvage and disablement early. Stop for review if no option passes the same behavioral checks.
- **Idle script time can hide engine overhead.** Compare repeated total milliseconds per update, not just Lua time. Separate baseline noise from repeatable regressions and keep completed deliveries visible in every active comparison.

## Migration Plan

Initialize empty method state on existing saves; no world scan or wild-unit conversion. Persist workers, links, claims, held inventories, deadlines and fault states in synchronized save data. Reattach only needed handlers on load; never reissue surviving commands merely because a save loaded. Reconcile invalid identities during configuration changes or the next eligible event.

Use an independent, default-on `tg-enable-cargo-biters` startup setting. When off, retain inert compatibility prototypes and recovery access rather than deleting occupied entities. Hide new production and prevent new work, settle paid inputs, convert deployed workers and their loads to local recovery exactly once, clear stale commitments and leave stored assets collectable. Re-enable from remaining assets only. Exercise this on copies before shipping. For rollback to a version without these prototypes, restore the pre-upgrade backup; disabling this method is not uninstalling the mod.
