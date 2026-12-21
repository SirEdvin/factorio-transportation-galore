# Tasks

## 1. Prove the engine boundaries

Run the same named freight scenarios in both isolated Factorio 2.1.25 profiles throughout. Keep experiments out of the player ZIP. Before building on an unproven behavior, require its checks below. Any fallback must pass the same checks; stop for review if neither approach works.

- [x] 1.1 Reuse or add a versioned packager and reusable headless runner. Document one invocation for both profiles; verify the ZIP name and single internal directory against `transportation-galore/info.json`, root `LICENSE` inside it, no test or Blender payloads, and clean map creation with isolated config, mods, write-data and saves. Record hashes, version, settings and actual loaded mods (base alone versus Space Age with its bundled dependencies). Reject missing or duplicate scenario passes, errors and nonzero exits.
- [ ] 1.2 Probe the proposed cargo owner and real station chest. Compare weight, live inserter access, partial transfer, destruction and separate-process reload against native storage with unique stacks, quality, tags, ammo, equipment, durability, contents and spoilage where available. Require normal aging and effects, no access to sealed cargo and exact remaining owners; test protected native storage if script inventories fail.
- [ ] 1.3 Probe finite electrical input and brake output on a metered network. Verify funded debit, depleted refusal, disconnected stored charge, useful recovery under demand, saturation, mode changes and cold reload. Reconcile all joules including initial and final buffers; if using local reuse instead, prove a real reduction in subsequent grid demand with no replay.
- [ ] 1.4 Exercise a minimal rotated diagonal, corner and junction with a fast visible shell and swept impact in an isolated client. Verify aligned ports, detection of a thin target skipped by endpoint sampling, actual damage to a friendly damageable target and retrievable inventory on blocked terrain. Check a secondary moving target; require stable hit order on replay before expanding the layout.

## 2. Deliver a repeatable shuttle

- [ ] 2.1 Add the independent startup setting, `tg-` prototypes, research, recipes and localization under `transportation-galore/`. Verify fresh and existing forces can research and craft a full loop with base ingredients, no other method enabled, and no edits to vanilla rail, train or robot prototypes. Document the unlock and components in `README.md`.
- [ ] 2.2 Implement directional ports, cached runs and local invalidation for player, robot and script lifecycle events. Build and rotate straights, diagonals, both curve types, crossings, merges and branches in different orders; reject incompatible headings, forces and surfaces. Check mined, destroyed, replaced and revived pieces against live connectivity beside a functioning vanilla railway.
- [ ] 2.3 Implement the station berth, shell supply, inserter buffer, wired stock readout, address selection and route tracing. Verify full and partial loads, excess stock, missing shell, unmatched or cyclic paths, and no launch debit on refusal. Confirm reconfiguration or repair wakes a waiting station and that circuit readings exclude held freight.
- [ ] 2.4 Implement mass-based segment travel, powered target-speed boosts, coasting, braking and capture. Assert loaded versus empty speed, longer stopping zones at equal speed for heavier loads, charge exhaustion, powered restart and one ordered effect per crossed boundary at high speed. Reconcile a repeated acceleration/braking loop including rejected regeneration and power restoration.
- [ ] 2.5 Close the two-lane loop with physical empty returns. Run the documented README layout through at least two automatic deliveries with the same shell; reconcile source, held, delivered and returned identities. Repeat with a full receiver, partial unload, missing destination before release and broken return before departure; prove exact resumption after each repair without free transport.

## 3. Coordinate traffic and make failure recoverable

- [ ] 3.1 Implement address switches, automatic clearance and wake-up on release. Contend a crossing and merge from both sides with multiple shells and a slower leader. Assert stable fair order, no overlap, no lock on a blocked exit that prevents unrelated passage, and binding exit choice through a switch edit. Document approach brake placement and how to clear a blocked section.
- [ ] 3.2 Implement denied-entry braking, tangent derailments and energy-limited runout. Compare safe and unsafe approaches to the same crossing, gentle versus tight bends, station overshoot, and a guideway removed under or ahead of a moving shell. Verify impact location, residual travel, lock release, no wrong delivery and no free braking.
- [ ] 3.3 Resolve swept impacts in travel order, including characters, vehicles, enemies, structures, track and other freight. In a controlled accident, compare hit and near-miss targets, resistant obstacles and a secondary derailment. Assert bounded energy, no repeated contact, correct native damage and a terminal owner for each payload. Document friendly damage and recovery precautions.
- [ ] 3.4 Add unpowered recovery of stalled shells, wrecks and interrupted station service. Exercise player and robot deconstruction, station death, destroyed shell, inaccessible wreck, full player inventory, contested claims and retry after reload. Check remaining stack metadata, normal spoilage, correct shell count and no cargo paid both by mining and recovery.
- [ ] 3.5 Implement saved progress, conditional handlers and independent shutdown. Cold-load copies during flight, arbitration, impact, partial unloading and recovery; compare ordered effects with uninterrupted controls. Disable on a populated copy, verify no new placement, draw, damage, movement or dispatch, claim remaining cargo while off and re-enable without replay. Verify vanilla traffic and every other installed method still work; record if none exist. Document safe disable versus uninstall.

## 4. Make the route readable and tune a real installation

- [ ] 4.1 Add original industrial artwork and directional effects, retaining editable Blender sources outside the package. Check actual client views in both editions for orientation, clearances, loaded and empty shells, acceleration versus recovery pulses, station capture and wreck legibility at gameplay zoom.
- [ ] 4.2 Implement on-demand loaded and return previews, fault markers and recovery controls. Compare predicted speeds, limits and stopping positions with observed clear and denied runs. Confirm adding a brake removes the correct warning, warnings do not veto launch, non-color cues remain legible and closing inspection retires the overlay.
- [ ] 4.3 Preserve validated station, switch and coil settings in blueprints. Build a rotated copy with real construction robots, including out-of-order ghosts. Verify the configured trip after supplying a fresh shell, unchanged original traffic, and no copied inventory, charge, locks, helpers or trips. Include the copy and wiring instructions in the working example.
- [ ] 4.4 Build the design's matched 60-tile, 4-item/s shuttle and dedicated robot control. Verify sustained useful throughput after warm-up; compare actual recipes, fleet sizes, both lanes, service hardware, idle draw, charge deltas, returned energy and net joules per item. Repeat with equal-mass different-count cargo, shared ports and changed robot research. Tune and record deviations from the worked example in both editions.

## 5. Verify the integrated candidate

- [ ] 5.1 Run the packaged scenario matrix in both editions and a real multiplayer late join during disputed entry, runout and partial service. Compare same-tick server and client traces for ordered movement, damage, reservations, energy and cargo; require clean exits, no desync and no replay after reconnect. Record exact candidate identity and every scenario result.
- [ ] 5.2 Benchmark the same factory and engine with method absent, enabled but unbuilt, fully idle and a small active loop. Repeat matched windows with the same warm-up; report versions, unit counts, delivered work, median and tail update times and both unused deltas against baseline. Verify no movement callbacks at rest, zero unbuilt station checks and no passive-track polling as dormant track grows. Investigate repeatable idle cost beyond baseline noise before acceptance.
- [ ] 5.3 Reproduce the README trip from the player ZIP in the graphical client and record a short in-game demonstration for the implementation PR. Show loaded delivery, braking, the empty return and a controlled derailment with recovery; verify the recording plays and the installation matches the tested package.

## Implementation handoff — smoke scope only

The requested acceptance run is one shuttle, not the full QA plan. The unchecked rows combine implementation with additional trials or measurements; those checks are deferred, not waived. Keep this change active.

`python3 -B tools/smoke.py tests/magnetic.lua` used isolated create, server save and cold test processes in each profile. Factorio 2.1.25 build 88022 loaded `base` 2.1.25, `transportation-galore` 0.1.0 and external `tg-smoke` 0.0.1; the expansion run additionally loaded `quality`, `elevated-rails`, `recycler` and `space-age` 2.1.25. All six TG startup switches were on. All six phases exited zero with their own single expected marker and clean shutdown.

Both profiles: shell 62 boosted at tick 144, saved on the coast at 165 and resumed at 166 at the same position with 50 ore. It braked into a **free berth with a full chest** at 209. All 50 stayed sealed through 329. Removing 100 of 800 copper let B receive 50 ore at 342. The same empty shell returned at 385; native pass at 386. The base `--demo` replay uses the same package and scene without the restart. The clip covers that trip only, not a crash.

SHA-256 receipts:

* `transportation-galore_0.1.0.zip` (single matching directory, root license included; no tests, source art or demo): `7bbdd92fdc2055b09f49d6377b7dd5ec41859c76be95b53b25176b2839dbf5d7`
* `tests/magnetic.lua`: `bf958c7ae7fb893d8ab850ca4dfc1662a95c57263af1f765d9f39b6b9fe3f629`
* Headless: `63787c3e163c6cb78ba3886c2ed27c4605a357a02d18822c547110e16eff2544`; graphical base: `6ded6a0782fd701a4c8b3f20fbb0a3f0a297f2f11ab2c141f86b70ef7238c14f`

No contention, destructive impact, recovery or startup-transition trials, broad cargo/energy/blueprint/GUI checks, multiplayer, sustained balance comparison, profiling or benchmarks. Back up before changing startup settings or downgrading.
