# Tasks

## 1. Prove the moving handoff before committing to art

Run the shared railway fixture in isolated Factorio 2.1.25 base and Space Age profiles throughout. Include elevated rails without the rest of Space Age where installed. Stop for design review rather than dropping a required geometry or weakening custody if a feasibility check fails.

- [x] 1.1 Add or reuse a headless harness outside the mod, with separate mod lists, saves and write paths. Document the invocation and verify fresh and cold runs report engine, loaded mods, phase assertions and successful exits, including a base run without expansion content.
- [ ] 1.2 Instrument a real moving wagon on both axes at crawl and maximum supported speeds in both directions. Vary sampling phase and adjacent signals; compare crossings with independent passage counts and prove exact-line, skipped-coordinate, stop, reverse and clear/re-enter cases without polling trains globally.
- [ ] 1.3 Prove wagon-specific rail identity on adjacent, stacked and crossing lines including a consist spanning both layers. Log the selected rail per passage and require no missed eligible or wrong-layer catches.
- [ ] 1.4 Exercise a single real stack swap between a one-slot station and an isolated four-slot inventory, forcing refusal then retry. Compare unique stacks, ammunition, durability, tags, nested contents, available qualities and spoilage against native freight through cold reload. Verify safe recovery on owner destruction and blocked drops before adopting that store.

## 2. Deliver a working freight trip

- [ ] 2.1 Add method-local `tg-` prototypes, startup switch, locale and red/green research after automated rail transportation under `transportation-galore/`. Verify new and existing forces can unlock and craft both devices with no expansion or other method required and no vanilla prototype edits.
- [ ] 2.2 Bind the configurable station to one cardinal straight transfer point per layer. Show placement feedback and test conflicting opposite arms, successive arms, unsupported rails, rail removal/replacement and robot build order for correct binding, refunds and no orphan helpers.
- [ ] 2.3 Implement local approach checks, crossing latches and powered cooldown using the proven geometry. Replay the passage matrix and verify both modes skip circuit-disabled, blacked-out and recovering passes without deferred action; measure slower brownout recovery and no rollback after power loss.
- [ ] 2.4 Connect scoped route coverage, inserter-fed Send and address-first filtered Receive to wagon-owned slots. Run two complete shuttle cycles; verify partial dispatch, wrong-route rejection, all four slots for one address, fifth-stack refusal, unavailable first receiver and successful later receipt with exactly one owner.
- [ ] 2.5 Run a mixed consist with normal and non-postal modded stock. Compare to the same freight route without mail: normal cargo capacity and inserter access, contents signals, full/empty waits, speed, stops, groups, schedules and interrupts remain independent. Check higher quality still gives four rack slots.

## 3. Give players control and recovery

- [ ] 3.1 Build the localized shortcut and wagon-accessible manager, station controls and route selector. In the client verify default surface, surface switching, counts, shared edits, different routes on one train, address rename versus station reassignment and isolation across forces and surfaces.
- [ ] 3.2 Implement slot inspection and removal only. Verify real player reach, insufficient room, attempted insertion, concurrent retrieval, stale clicks and late join; confirm the selected stack leaves once, replacement cargo stays put and ordinary freight remains usable.
- [ ] 3.3 Add wagon-local destination warnings. Dispatch before construction, remove the last receiver and edit coverage in transit. Confirm map location, retention over repeated passes, no warnings for temporary blocks, no effect on actual train alerts and selective clearing after restoration or withdrawal.
- [ ] 3.4 Round-trip station settings, wires and wagon route definitions through blueprint export/import and construction robots. Exercise fresh and repeated imports, reordered address sets, conflicting names, malformed tags and a new surface; verify no overwrite, duplicate definitions, live cargo or stale actions.
- [ ] 3.5 Document the ore-shuttle and wall-ammunition example in `README.md`. Follow it in a fresh client from research through route assignment, inserter supply, delivery and manual recovery; confirm the train keeps its original schedule.

## 4. Preserve cargo through interruptions

- [ ] 4.1 Persist slot ownership, routes, crossing observations and recovery progress. Cold-load immediately before and after transfer, during cooldown and with blocked mail; split and rejoin trains. Compare against uninterrupted controls for exact owners, deadlines and one eventual delivery.
- [ ] 4.2 Handle mining, deconstruction, cancellation, destruction and delayed cleanup through one recovery decision per owner. Exercise both devices before and after catches with full inventories and obstructed terrain. Reconcile recovered stacks, remaining freight, alerts and helpers, including a retry after cleanup.
- [ ] 4.3 Test startup disablement on copies of populated saves in both profiles. Verify dormant arms, disabled production, accessible stored items, uninterrupted freight and every other installed method; withdraw mail while disabled and re-enable to prove no replay or resurrection. Document the safe switch and backup procedure.

## 5. Integrate artwork and verify the packaged trip

- [ ] 5.1 Create original Blender sources outside the player package and ship station, elevated tower, wagon rack, canvas bags and icons with the mod. Check all orientations, Send versus Receive posture, occupied racks, catch timing and recovery at game scale in the graphical client, including overlapping track and power loss.
- [ ] 5.2 Run the 100-tile, eight-magazines-per-minute comparison over repeated trips after warm-up. Record actual recipes, delivered throughput, power and missed passes against a robot corridor that sustains the same rate. Separate existing rail costs and update the documented tuning without adding postage or fuel penalties.
- [ ] 5.3 Build the versioned player ZIP from `info.json` with the root `LICENSE` inside the mod directory. Check its inventory excludes test drivers and editable assets. Record its hash and repeat end-to-end delivery, unavailable receiver, cold reload and startup-switch checks against the packaged mod in base and Space Age.
- [ ] 5.4 Benchmark the same factory and traffic with postal service disabled, enabled but absent, built idle and actively delivering with two arms and one postal wagon. Repeat matched windows, include long occupied blocks and extra remote traffic, and report engine, unit counts, update times, variation, local work and successful catches. Reject missed work or material idle overhead.
- [ ] 5.5 Record a short real-client demonstration of a moving pickup, skipped blocked receiver and eventual delivery alongside ordinary freight. Attach the clip and verification results to the implementation PR and confirm the attachment plays.

## Smoke-only implementation handoff

The requested verification scope is one mixed train trip, not the full QA plan.
Run `python3 -B tools/smoke.py tests/postal.lua` for both profiles; add `--demo`
for the base client. The fixture checks pickup, an occupied receiver, a cold
reload with mail still aboard, reverse delivery, ammunition and freight counts.
Unchecked rows include deferred verification even where the behavior is implemented.
No benchmarks, expanded geometry or interruption matrix, startup-switch trials,
multiplayer campaign or manual walkthrough are claimed. Keep the change open.

One feasibility correction to the design: a script inventory transformed food
but suppressed an egg hatch. A private four-slot native container preserved both
on reload. It moves to the wagon at exchange, spoil deadlines and removal, not
on every travel tick. A moving elevated wagon over ground track matched only
the elevated train collision layer; check that per carriage as well as rail
membership rather than inferring the layer from the entire train.
