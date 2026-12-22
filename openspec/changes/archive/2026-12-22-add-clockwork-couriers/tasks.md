# Tasks

**Implementation handoff — smoke only.** `python3 -B tools/smoke.py tests/couriers.lua`
ran the same loop in base and Space Age on 2.1.25 (build 88022). In the early
carrier probe, native speed 0.05 moved from x = −0.5 to 0.4375 in 20 ticks,
short of the tile center. Checked same-surface substeps reached the exact
center and retained a physical car vulnerable to a locomotive. The probe
confirmed the separate basket survived impact, not full spill recovery.

The packaged trip wound on coal, picked up 12 plates, saved leaving a
protected junction at tick 615 and resumed at 616. Both editions reported
one waiting visitor with 49 tiles left, delivered all 12 at tick 902 after a
slot opened, and returned empty to the winder by 1100. All six phases exited
0. The base client replayed that scene without a restart or audio; the
[clip](../../../docs/couriers.gif) adds counters from its own inventory log.

The rows below combine implementation with additional checks. Leave them
open: no deliberate failed-assertion run, expanded collision, routing, fuel,
quality, interruption, blueprint, circuit or startup-transition suite,
multiplayer join, broad regressions, benchmark or extended recovery demo.
These checks are deferred, not passed. The balance figures are estimates.

## 1. Carrier feasibility gate

- [ ] 1.1 Reuse or add an isolated Factorio 2.1 harness outside the mod. Document one repeatable invocation for the courier cases below with base-only and Space Age profiles, fresh saves and a cold-reload pass. Prove each profile's engine build, actual mod list and load result; verify the harness rejects a failed assertion.
- [ ] 1.2 Probe the narrow non-rideable carrier from design decision 1 in both profiles. Record repeated 20-tick tile advances, cardinal pivots, center error, mid-leg reload and parked drift. Verify players cannot board and that motion, stopping and an attached animation are legible in a real client.
- [ ] 1.3 Exercise live belt cargo, ground rail, train impact, placed obstacles, opposing and queued couriers and a reserved crossing. Verify belt flow and heading, no clipping or friendly ramming, and exactly one recoverable load on train death. Measure sleeping and active cost. If native motion fails, apply the same checks to bounded substeps; record the choice and stop before production assets if neither passes.

## 2. Walk, stop and recover

- [ ] 2.1 Add method-local settings, `tg-` prototypes, locale, entry-point integration and versioned state. Verify clean startup with the method on and off, no new hard dependency, no runtime courier work before placement and no changes to other handlers.
- [ ] 2.2 Implement placement, absolute arrows, tile reservations and distance accounting. Verify new parked couriers, 3 tiles/s straight travel, all four turns, missing arrows, queues, final-step exhaustion after 64 tiles and no cost while stationary. Confirm results after removing the leading courier and reloading during a turn.
- [ ] 2.3 Implement local and remote rotation and hand winding, collapse causes and map alerts. Test opposite headings, a wall, exhaustion and a following queue. Verify the affected force sees the cause, followers do not alert, removing the obstruction alone does not restart the beetle and an authorized remote wind restores full range without moving any cargo remotely.
- [ ] 2.4 Create the original scarab and arrow models with editable Blender sources outside the package. Verify at factory zoom that legs, key, heading, basket, remaining-range readout, upright waiting, folded breakdown and standing recovery are distinct; document activation and rescue controls.

## 3. Complete the pre-electric trip

- [ ] 3.1 Add dedicated storage docks, four-way exits, filters, service controls and original dock art. Verify manual and inserter access only to intended inventories, U-turns, incompatible visits taking the configured exit, one type and quality per basket, top-ups, limits below 12 and quality controls only where available.
- [ ] 3.2 Implement stop and pass-through loading. Run the five-then-seven case, a lower minimum with excess stock and an empty pass. Check one second of loading when supplied, no premature reservation of real goods, no repeated transfer on blocked departure and accurate scoop and basket visuals.
- [ ] 3.3 Implement progressive stop unloading and one-pass deficit delivery. Start at four of five with a full basket; prove one item transfers initially, repeated consumption empties a stop visitor and a pass-through leaves with eleven. Verify one-second supplied service, tipping visuals, full and removed destinations, and conserved partial loads after cold reload.
- [ ] 3.4 Add the burner winder with a finite flywheel, both service modes and original drive animation. Verify wood and coal input, partial-fuel accounting, no cargo burning or full-buffer consumption, two-second supplied winding, last-tile docking, interrupted recharge, an empty pass and no free departure at zero range.
- [ ] 3.5 Add the electric winder and unlock at electronics for new and existing forces. Reuse the same service checks under grid loss and restoration; verify distinct motor art, stored-energy indication, no double charging and continued burner operation without power.
- [ ] 3.6 Implement starting crafts and document the reference route in README.md. Rebuild it with a fresh force before power, reach repeated deliveries with the same beetle and compare actual ingredients, return distance, elapsed service, sustained flow and fuel per trip with a yellow belt at equal demand. Record any geometry or tuning deviation from the design estimate.

## 4. Protect crossings and sort cargo

- [ ] 4.1 Add the default protected crossing, mechanical junction craft and visible mode switch. Verify straight headings, four continually occupied approaches taking turns, a blocked exit leaving the crossing usable, and interrupted traversal releasing both reservations after removal or reload.
- [ ] 4.2 Implement routing mode with per-exit filters and separate distribution history. Test empty, any cargo, Otherwise, exact quality, comparisons and unrestricted quality. Verify strict alternation, no skipping a physically blocked designated exit, no advance after a failed crossing and an unmatched load collapsing outside the junction until manually restarted.
- [ ] 4.3 Gate individual exits at circuit-network unlock and document a working overflow example. Verify disabled exact matches fall back before ranking, all matching gates closed causes silent waiting, an admitted turn survives a signal change and re-enabling wakes waiting traffic. Check sorter indicators, filter icons and ordinary unwired arrows in the client.

## 5. Deploy, collect and report

- [ ] 5.1 Add separate beetle storage and Wind, Deploy and Collect controls to both winders. Check placement activation, hand/inserter supply, visitor priority, full winding at launch, blocked release, full reserve on collection and loaded visitors passing through ordinary service. Reconcile deployed and stored counts after interrupted operations and reload.
- [ ] 5.2 Implement circuit mode selection and independently optional contents, occupancy, visitor cargo, spring, flywheel and reserve signals. Document the controls and test mode changes, disconnected inputs, no conflicting simultaneous commands and correct readouts on real wires without stale outputs.
- [ ] 5.3 Add opt-in force-and-surface fleet statistics. Exercise every state change, late subscription, collection, destruction, force changes and surface isolation. Verify total equals the sum of disjoint states, stored items are excluded and disabling fleet output leaves local readings intact with no fleet scans.

## 6. Preserve assets and configuration

- [ ] 6.1 Round-trip infrastructure through a real blueprint and construction robots. Compare directions, modes, thresholds, quality filters, wiring and signals; check that no courier, item, stored energy, temporary reservation or arbitration history is copied. Verify deconstruction of loaded equipment with limited storage.
- [ ] 6.2 Complete mining, combat and train-loss handling. Reconcile source, basket, partial destination, recovered inventories and ground drops by actual item and metadata in both profiles, including crowded terrain, tagged or worn goods, quality and normal spoilage where available. Confirm no second native payout or surviving beetle after destruction.
- [ ] 6.3 Implement the startup-disable path and document backup and recovery. Cold-load a populated copy disabled, recover some stock, then re-enable. Verify no hidden transfers, consumption, alerts, duplicated energy or returning extracted items. Exercise vanilla logistics and every other installed method; explicitly record any method not yet implemented.

## 7. Integrated release evidence

- [ ] 7.1 Build the versioned ZIP from `transportation-galore/` using manifest name and version, placing the root LICENSE inside its mod directory. Check contents exclude tools and sources. Run the full isolated matrix on that archive, including interrupted trips and a multiplayer reload or join; record actual engine versions, profile lists, cargo totals and exit status.
- [ ] 7.2 Benchmark the same factory and engine with the method disabled, enabled but unbuilt, idle and running a small installation. Include staggered waiting, collapsed and wired variants. Report unit counts, delivered items, update times, repeat spread and baseline deltas in each profile. Investigate any reproducible idle or unused regression and verify no dormant-fleet traversal.
- [ ] 7.3 Replay the documented installation in the graphical client and capture a short in-game demonstration for the implementation PR. Show loaded travel across belts, sorting, winding, backpressure, a breakdown alert and remote recovery. Check that the README route, packaged behavior and recorded results agree.
