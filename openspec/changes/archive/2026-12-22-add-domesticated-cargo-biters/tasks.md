# Tasks

## Implementation handoff — smoke scope only

The implementation is in `transportation-galore/domesticated-cargo-biters/`,
with the playable example in `README.md`, Blender sources under `art/biters/`
and the continuous base-client replay in `docs/biters.gif`. The requested
acceptance is one short trip, not the full verification plan below. Each row
includes checks beyond that trip, so none is marked fully verified.

`python3 -B tools/smoke.py tests/biters.lua` passed with the packaged 0.1.0
mod on Factorio 2.1.25 build 88022, both base only and Space Age. Five tagged
ghosts were revived out of order. One animal hatched and ate four pellets,
loaded four magazines (40 kg), saved at tick 733, resumed at 734 and walked
via a dispenser. At 1035 the full unloader held 800 copper and the saddle
still held four magazines. Opening one slot allowed a single receipt at 1135.
The worker returned home at 1411: magazines 0 + 0 + 4, copper 700 + 100,
eight pellets left at the trough. `--demo` records this trip without a restart.

Deferred by request: the rest of the feasibility and lifecycle cases, including
combat, congestion, unusual stacks and spoilage, recovery and startup changes,
full progression, repeated and competing jobs, wired controls, player/robot
blueprint gestures, alternate layouts, expanded client checks, balance and
performance measurements. No hosted CI or multiplayer acceptance is claimed.

## 1. Prove native behavior before relying on it

- [ ] 1.1 Add or reuse a repeatable headless harness outside the mod. Document one invocation running the colony cases below against isolated configs, mod lists, write directories and disposable saves for 2.1 base without expansions and Space Age. Confirm actual versions, active mods, clean exits and per-case pass markers; reject missing markers and exercise a separate-process reload.
- [ ] 1.2 Probe an owner-force unit in both editions before building dispatch. Demonstrate repeated arrivals around machinery, gate passage, belt crossings, a narrow queue and a sealed destination without obstacle damage, false handoffs or repeated orders. Record position, outcome and command count through interruption and reload. Prove friendly turrets ignore it, hostiles can kill it and it neither attacks nor joins fights while waiting, moving or hit. Compare wild behavior and diplomacy with a control.
- [ ] 1.3 Probe native stack transfers through partial acceptance, blockage, death and cold reload. Compare metadata and spoil effects against ordinary storage, including tagged, damaged, partially used, equipped, nested and quality-bearing samples where available. Demonstrate a recoverable fallback when the ground and receiving inventory are full, including a startup-off reload. Record any unsafe item class and prove pre-pickup refusal, not post-pickup loss.
- [ ] 1.4 Prove blueprint endpoint remapping on two adjacent rotated copies built out of order and visible saddle/leg synchronization in the graphical client before committing to the representation. Any fallback for these or the preceding probes must pass the same checks; stop for review before dependent work if no approach passes.

## 2. Establish the colony and its links

- [ ] 2.1 Add method-local `tg-` prototypes, English locale, startup switch and research under `transportation-galore/`. Verify research-to-hatch progression from ordinary ingredients on peaceful and enemy-free maps, without logistic robotics or expansion biology. Verify the optional Space Age nutrients recipe yields the same stable feed alongside the base recipe and vanishes cleanly in base.
- [ ] 2.2 Implement inserter-fed nests, finite housing, scheduled incubation and stored workers. Exercise the population target, lowering it mid-hatch, empty inputs, paid input recovery, breeding gate, loss and replacement. Confirm one saddle and the intended ration per hatch, no surplus culling and no duplicate on reload.
- [ ] 2.3 Implement the linking tool, inspection overlay, dispenser waypoints and affected-network route invalidation. In game, join, split and reconnect direct and branched routes. Prove crossings stay separate, links work in reverse and invalid, unauthorized, cross-force or cross-surface endpoints cannot transfer cargo. Document the linking gesture.
- [ ] 2.4 Support player and robot construction, ghost revival, blueprint settings and internal links. Stamp complete and partial copies in different orientations and build orders. Verify no links back to originals and no duplicated stock, workers, reservations or suspended state. Remove an endpoint and confirm dependent routes invalidate.

## 3. Deliver and feed through actual stations

- [ ] 3.1 Connect nest deployment, station arrival, unloading, job chaining and rest using native movement and verified arrival. Run two complete unwired ammunition cycles with inserters, including a second loader served before returning home, then consume stock again to wake a sleeper. Document this playable example in `README.md`.
- [ ] 3.2 Implement exact item/quality stock requests, fair rotation and paired supply/demand reservations. Race multiple nests and loaders for a shortfall, remove reserved stock before pickup, fill a destination in transit and then clear it. Assert bounded commitments, partial credit, resumed delivery and progress at both outposts.
- [ ] 3.3 Enforce mass and count limits, an isolated overweight exception, capacity research and load-dependent movement and food cost. Compare light, heavy, mixed-quality and oversized loads before and after research; verify measured weight, count, actual travel and debits, including unusual stacks from 1.3.
- [ ] 3.4 Add maximum-wait batching and minimal optional circuits. Exercise full, demand-satisfying, timed and emergency departures with real wires. Show emergency cannot bypass a disabled gate or unavailable resources, gates do not cancel paid work, timers survive additions and reload, and trough contents read correctly. Document settings and signal semantics in station tooltips.
- [ ] 3.5 Add distributed feeding, travel debits, finite meal time and automatic trough requests. Deliver feed under competing demand, empty the selected trough en route, drain every trough, then directly restock one. Verify exhaustion without death, cargo consumption or free dispatch; resume without resets. Check fractional credit, unchanged resting reserves and cold reload during a meal.

## 4. Survive interruptions without losing freight

- [ ] 4.1 Add shared blockage tracking, detours, single delayed trials, finite suspension and manual reactivation. Block a common link with several workers queued; compare with brief congestion and pathfinder saturation. Verify independent traffic continues, trial intervals increase, attempts stop at the limit across reload, and one successful repaired crossing clears the alert. Document recovery controls.
- [ ] 4.2 Implement combat-loss suspension and persistent salvage. Kill loaded workers on a shared link, verify armor and pacifism, stop automatic crossings despite replacement hatches and require manual clearance. Confirm marked wrecks survive waiting and reload; recover exact contents separately by player, inserter and construction robot, then repair a damaged saddle without a free hatch.
- [ ] 4.3 Handle stranded collection, return to source, occupied recovery space and removal of nests, stations, dispensers and wrecks. Exercise player mining, destruction, robot deconstruction, severed links and failed transfers. Reconcile all stocks, held cargo, sleepers, paid inputs and reservations, redeploy a recovered animal once and verify no duplicate callbacks or stranded freight.
- [ ] 4.4 Implement durable save transitions and inert startup-off recovery. On populated copies cold-load at each custody boundary, including paid incubation, waiting, loaded movement, partial unloading, blocked retries and wreck recovery. Compare with uninterrupted runs. Disable, collect some assets, then re-enable; prove no new disabled work, no replay, and normal vanilla and any other installed transport operation. Document safe disablement versus uninstall.

## 5. Verify the complete installation

- [ ] 5.1 Finish original industrial art and animations, retaining editable Blender sources outside the package. Check both clients at game scale for incubation, loading, faster loaded footwork at slower speed, visible cargo, exhausted gait, feeding, resting, link inspection and wrecks. Record a short in-game delivery and recovery demonstration for the implementation PR.
- [ ] 5.2 Reproduce the design's wall route against a dedicated logistic network at equal useful throughput. Record actual recipes, building and worker counts, feed production, service and return times, effective energy and completed deliveries over repeated cycles in both editions. Compare light and overweight cases, tune and update the worked README example with measured trade-offs.
- [ ] 5.3 Build the versioned ZIP using `transportation-galore/info.json` with the root `LICENSE` inside the versioned mod directory. Inspect package contents and run the complete documented harness against the packaged mod in both editions, including existing-save startup transitions. Confirm no assets, tests or unrelated method dependencies leaked into the wrong scope.
- [ ] 5.4 Benchmark the same factory, engine, warm-up and measurement window repeatedly without the feature, enabled with nothing built, with all workers resting, and with a small active colony. Record engine/mod versions, stations, worker counts, deliveries and total ms/update with spread and spikes. Separately count idle visits, movement orders, route rebuilds and retries under synchronized dispatch and a sealed branch. Require negligible unused impact and healthy throughput without retry storms; investigate regressions rather than reporting Lua time alone.
