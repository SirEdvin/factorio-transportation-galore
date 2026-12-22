# Tasks

**Original implementation handoff — smoke only.** The feature, packaging, README and
client demonstration are implemented. The authorized run is `python3 -B
tools/smoke.py` on 2.1.25, base and Space Age: two loads crossed powered arms
and a splitter, saved before the first contact, resumed in a new process,
stopped at a full output and delivered all 60 plates after it cleared. A
separate minimal private-slot witness checked inserter exclusion, player access
flags and a Space Age egg hatch after reload. The base client captured the
same delivery scene without reload or audio. The project had no earlier method.

**Approved redesign.** The 12-tile crossing uses the same timing and retains
six-tile connections. `tests/brigade-midpoint.lua` exercises an interrupted
long stroke, reconnection and short-link priority. `tests/brigade-conflict.lua`
checks a saved conflict, native warning and repair. The current demo shows
four loads crossing a 12-tile-spaced U-shaped line and returning to rest.

Unchecked rows include deferred verification, not approval of unrun checks.
In particular there is no expanded matrix, performance or sustained-rate
measurement, exhaustive item/interrupt testing, multiplayer campaign, second
client edition, or full blueprint, circuit or setting-transition exercise.

## 1. Establish the playable pieces and prove bucket safety

- [ ] 1.1 Add or reuse a package builder and isolated Factorio harness outside `transportation-galore/`. Document one reproducible matrix invocation for the cases below. Verify a single `info.json`-named versioned ZIP root containing `LICENSE`, no test or editable art files, and separate config, write-data, mods and saves for 2.1.25 base and Space Age. Require the expected active mods, explicit case results and clean exits, including cold runs.
- [ ] 1.2 Wire `settings.lua`, `data.lua` and `control.lua` to method-local `mechanical-bucket-brigade/` code and assets, preserving any other registrations. Add the startup switch, localized three-role prototypes, items, recipes and technology. In both modes verify the actual unlocks on new and existing forces, fresh disabled behavior, prototype prefixes and recipe costs against the design.
- [ ] 1.3 Prove the private native bucket on the pinned engines before depending on it. Exercise real inserter exclusion, player access, failed swaps, tags, durability, ammunition and equipment; compare quality and spoilage (including a position-dependent result) to native controls through waiting and reload. Use the entity-backed alternative if required; stop if neither passes without loss or unintended access.

## 2. Deliver a batch over a powered line

- [ ] 2.1 Implement port orientation, placement indicators and local connection refresh. Check six- and twelve-tile straight and corner runs across each specified obstacle, midpoint priority, invalid distances, opposing outputs, ghost, force and surface isolation, conflicting inputs and automatic repair. Inspect previews in the client.
- [ ] 2.2 Implement inserter-facing station modes, bucket loading and discharge. With actual inserters verify sparse dispatch, mixed items, native stack limits, partial discharge, blocked output and automatic drain. Verify mode changes are refused while occupied or moving. Document the station controls in locale.
- [ ] 2.3 Implement shared beat selection, reservation, electrical payment, single-slot coupling and reset. Trace one direct pair and a multi-arm wave: assert disjoint pairs, one hop per beat, no debit for underfunding, one payment per participant on a paid stroke, completion on grid loss and correct owner after refusal and retry.
- [ ] 2.4 Schedule only due transitions, relevant stock, power, spoilage and circuit checks; retire inactive handlers. Instrument a test build to verify zero recurring work without units, no repeated relay visits after saturation, and automatic wake after stock, capacity or power returns. Repeat after draining and removing the final machine.
- [ ] 2.5 Document and play the 48-tile example in `README.md`. Measure sustained plates over complete cycles after warm-up against an unstacked yellow belt in both modes. Reconcile delivered quantities, power debits and actual recipes, including both stations, and update the worked comparison if tuning changes.

## 3. Distribute loads and survive interruptions

- [ ] 3.1 Implement reversible junctions and local L/R gates. Document fork orientation and signal polarity. Exercise two supplied inputs and two draining outputs, adjacent junction contention, summed red/green signals changed mid-stroke, a full branch, both blocked and reopening. Assert alternating eligible winners, no double bookings and no bypass through a closed port.
- [ ] 3.2 Preserve settings and included wires through blueprints and robot builds. Rebuild a live wired fork with a corner in different placement orders; verify empty independent machines, no copied bookings, charge or cargo, correct modes and working delivery. Confirm rotation and deconstruction cancellation refresh neighbors.
- [ ] 3.3 Handle mining, destruction and safe salvage, including helper and reservation cleanup. Remove each partner before and after contact with player and robot actions and platform mining where applicable. Check exact owners, station contents and replacement identity. Force a failed drop, verify warning and recovery after space clears across reload and disablement, with no duplicate delayed cleanup.
- [ ] 3.4 Persist paid strokes, ownership, reset and fairness. In new processes reopen snapshots on both sides of contact, during reset and in congestion. Compare next winner, total debits, stack identities, spoil results and final deliveries to uninterrupted controls in both modes.
- [ ] 3.5 Implement and document recovery-only disablement. On copies of populated saves disable just the brigade, recover some loads, then re-enable. Verify no disabled transfers or unlocks, no replay, remaining cargo and research intact, and that vanilla logistics and every other installed transport method still work. Record when no other mod method exists.

## 4. Make the handoff readable

- [x] 4.1 Create original articulated machinery, suspended buckets, station hopper and junction turntable with editable Blender sources outside the package. Verify one opposing pair in the graphical client at game scale before rendering all directions; inspect coupling alignment, silhouette, shadows and the full/empty distinction.
- [ ] 4.2 Drive smooth engine clips and positional sound from stroke transitions. Check a running wave, corner, fork, grid loss, jam, removal and reload in both clients: one latch per successful pair, no stale clips, silent stopped machinery and no per-frame Lua motion. Record a short in-game run showing delivery, blockage and recovery for the implementation PR.

## 5. Confirm the integrated package

- [ ] 5.1 Run the full isolated matrix on the final packaged payload in both modes. Record engine versions, archive identity, active mods, startup flags and results by case; demonstrate cargo conservation including buffers, in-transit stacks, legitimate spoilage, delivered items and salvage. Confirm the README example works with the player ZIP alone.
- [ ] 5.2 Benchmark matched copies of one factory per mode with brigade disabled, enabled but absent, idle, permanently backed up, active and mixed active/sleeping. Repeat the baseline around candidates with equal warm-up and timed windows. Report engine version, counts, update time and variation, delivery rate and separate diagnostic relay visits. Investigate measurable idle regressions or missed work before acceptance; include results and the gameplay clip in the single implementation PR.
