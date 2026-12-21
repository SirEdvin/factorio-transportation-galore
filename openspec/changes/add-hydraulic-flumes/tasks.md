# Tasks

## 1. Prove the carrier before building the network

- [ ] 1.1 Add a reusable headless harness with isolated config, saves, write data and mod lists for base alone and Space Age. Document the shared two-edition invocation once, record the exact Factorio 2.1 build and loaded mods, and prove that missing scenario markers or failed exits fail the run. Use this matrix for all gameplay checks below.
- [ ] 1.2 Probe a short native transport-line loop with a bend, gated split, stop and restart. Demonstrate single-file spacing, no ordinary belt or inserter access, a readable moving crate in the client, intact contents after cold reload and exact recovery on removal. If native motion fails, repeat the same checks with discrete queues and native inventory custody; stop for review if neither passes. Retain the evidence and only the passing approach in production.
- [ ] 1.3 Confirm the selected carrier's stack transfers with a partial refusal, a tagged or damaged item and, where available, mixed qualities and a perishable across an outage and reload. Compare against native aging, including spoil products; verify exact owners on retry and visible pre-transfer refusal for any stack that cannot be preserved. Stop if ordinary freight cannot be transported safely.

## 2. Build a repeatable closed trip

- [ ] 2.1 Add flume-local settings, prototypes, recipes, technology and locale with thin mod entry points. Load a new and an existing map, research and craft the complete set from base ingredients in both editions, and confirm the startup switch defaults on independently of other methods.
- [ ] 2.2 Connect oriented channels, bends and a powered pump to a vanilla water inlet. Verify rejection of other fluids, partial fill, exact water debit for initial fill and extensions, no ongoing debit after disconnection, and actual electrical consumption through discharge, stop and automatic restart.
- [ ] 2.3 Implement local connectivity updates and retained fill. Cut, reverse, repair and extend a branch; join and separate two pumps. Check only valid filled paths run, retained sections are not charged twice and neighboring forces, surfaces and vanilla transport remain isolated.
- [ ] 2.4 Implement loader, collector, finite queues and physical return through the pump. Write and play the README starter loop with real inserters: start without crates, add one, observe two cycles with a partial last load, then load a different item on the return. Reconcile all stock and verify no overtaking or injection into a full queue.
- [ ] 2.5 Block the collector first completely, then partially, then block its empty exit. Confirm visible backpressure without stopping water, no repeated unloading and exact drain after reopening. Cold-start a separate process during transit and each waiting state; compare positions, water, ownership and deliveries with uninterrupted play.

## 3. Route, build and recover

- [ ] 3.1 Implement and document the two-way sluice and alternating merge. Run a split/rejoin loop with both approaches busy, then one unavailable. Verify fair successful turns, automatic bypass, a lone input proceeding, and the same next turn after reload.
- [ ] 3.2 Wire the sluice and mark its exits. Exercise positive, negative, cancelling red/green and disconnected S inputs. Force a blocked and a stagnant exit, switch before and after admission, and verify only waiting crates can change route and water keeps flowing.
- [ ] 3.3 Add the covered pair with reach indication. Cross another working stream; compare time and capacity against equal open distance. Test a blocked exit, invalid alignment, excessive reach and end replacement with cargo inside; verify independent traffic and exact recovery.
- [ ] 3.4 Handle blueprint placement, ghost revival and removal with filtered events where supported. Have robots reconstruct a wired, populated loop out of order. Check ghost isolation, correct orientations, pairing and wiring, no copied stock or turns, and delivery after supplying the new loop.
- [ ] 3.5 Implement single-owner cleanup. Mine occupied stations and sections by hand and robot, destroy them, and repeat with full receiving inventories and blocked spill positions. Verify every crate and payload is retrievable exactly once, including after reload, and untouched queues resume after repair.
- [ ] 3.6 Document and implement disabled-save recovery. Cold-load a populated copy with the setting off, verify crafting and transport stop while stock is mineable, remove part of the system, save and re-enable. Check retained versus recovered stock, no replay, and normal vanilla and other available method operation throughout.

## 4. Finish the playable installation

- [ ] 4.1 Create original industrial artwork and animations, leaving editable Blender sources outside the mod. In the graphical client inspect rotations, corners, crossings, lifting arms, gate selection, load markers, ripples beneath queues and localized faults. Verify still versus dry channels and diagnosis without color alone.
- [ ] 4.2 Tune recipes and service against the worked route. Measure repeated steady-state useful deliveries, round-trip time and fleet size; expand actual recipes including supply, return, extra handling, gate and branch costs. Compare to enough yellow belts at equal distance and rate, document differences and repeat the README example with final values.
- [ ] 4.3 Retire unneeded movement handlers and restrict wake checks to relevant devices. Verify no recurring work when absent, no idle channel scans, wake after power, water, inventory or wire changes, and no visits to every stalled follower beside a flowing route.

## 5. Verify the packaged change

- [ ] 5.1 Build the versioned ZIP from `transportation-galore/info.json` with the root `LICENSE` inside the mod directory, excluding tests and source art. Inspect its contents and rerun the documented matrix against the exact package; require explicit successful scenario results in both editions.
- [ ] 5.2 Benchmark matched copies of one factory per edition with flumes disabled, enabled but absent, built and idle, and a small active split loop. Repeat equal warm-up and timing windows with interleaved baselines. Report engine and package identity, counts, delivered items and update ms/tick with variation; investigate any repeatable idle regression before acceptance.
- [ ] 5.3 Record a short real-client demonstration from the packaged example showing loading, gate selection, blocked delivery, recovery and empty return. Verify playback and include the clip and benchmark results with the implementation PR.

## Implementation handoff — smoke only

The implementation is in `transportation-galore/hydraulic-flumes/`. A short
2.1.25 belt witness admitted an ordinary belt into a loop carrying a blueprint
book. The shipped path instead uses private surface containers and one seat per
travel tile. A native transfer witness moved 30 magazines, accepted 10 into a
partial stack and retained 20 with three rounds in the open magazine.

`python3 -B tools/smoke.py tests/flumes.lua` ran the README loop on Factorio
2.1.25 build 88022 in base and Space Age. Each primed 31 tiles from 124 water,
disconnected the pipe, loaded one crate and saved on the straight exit at tick
139. The same crate resumed at 140, held 30 iron ore at a full collector from
181 through 331, delivered 30 at 346 and returned empty through the pump to
the loader at 691. The player ZIP includes LICENSE, not tests or Blender
sources. `--demo` records the same trip without restarting the client.

The requested smoke replaces the broader acceptance runs, not the behavior.
Leave the original mixed and deferred rows open: no full harness or carrier
matrix, progression or setting transitions, break/repair and recovery cases,
aging/quality comparisons, multi-crate contention, wiring, covered crossing,
robot/blueprint trials, full visual survey, throughput tuning or benchmarks.
The sizing example is a calculation, not a measured result.
