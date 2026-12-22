# Tasks

Use Factorio 2.1.25 with isolated base and Space Age mods and saves. Extend the existing shuttle fixture (`python3 -B tools/smoke.py tests/postal.lua`) for the trip checks below. Use the graphical client for actual input, panels and visuals, not synthetic events alone.

## 1. Prove the interactions before depending on them

- [ ] 1.1 In an isolated client, try fitting a real inventory-backed selection tool with a single click on each supported host. Require one target, one item charged, no drag or secondary vanilla action, and no charge on refusal. If needed, test the build-linked alternative against identical criteria. Stop for review if neither passes.
- [ ] 1.2 Prove the vehicle panel can identify the exact opened host on a train with two locomotives, cargo and fluid wagons. Check native fuel, schedule, freight and fluid controls, target switching and closure. Try the companion panel only if necessary; stop if neither path meets the same checks.
- [ ] 1.3 Save a baseline with a loaded legacy postal wagon and spare old item. On a copy, prove retained identity and a lossless, non-repeatable exchange of that item for a bare wagon and loose rack including quality and stored vehicle data. Stop for review on loss or duplication before retiring the old recipe.

## 2. Fit, inspect and reuse a rack

- [ ] 2.1 Replace the wagon unlock in postal data and runtime recipe setup; add the kit, localized controls and feedback. Check new and researched forces can craft the kit without a vehicle, stations still unlock, and the old wagon cannot be crafted. Update the README recipe and fitting instructions.
- [ ] 2.2 Wire the proven gesture to one paid attachment per eligible vehicle. Verify loaded hosts retain their identity and contents. Attempt moving, artillery, already fitted, ghost, ambiguous, remote, unauthorized and competing clicks; verify exact item and node counts and that the cargo-biter link tool still works.
- [ ] 2.3 Connect the panel to independent route selection, four slots, retrieval and empty-rack removal. Exercise full inventories, moving and loaded removal, stale clicks after refitting, two players and quality round-trips. Verify one returned kit, no lingering controls, and a fresh unassigned rack on reuse. Document removal.
- [ ] 2.4 Restrict postal blueprint handling to stations. Round-trip a mixed train and wired stations by hand and robot; inspect exported data, rebuilt vehicles and subsequent manual fitting for no rack, request, route or cargo inheritance. Check old tags, cloning, existing targets and force merges without losing live routes. Correct the README blueprint description.

## 3. Deliver and recover mail on real trains

- [ ] 3.1 Replace the wagon-name check with local fitted-host lookup. Replace the tagged wagon fixture with the production fitting and route logic through test-only setup. Run each host through pickup, occupied receiver, cold reload, recoupling and reverse delivery. Check exact mail and remaining rounds, original ore counts, normal pumping, refueling, passenger access, signals, waits and unchanged schedule.
- [ ] 3.2 Run mixed bare and fitted traffic with distinct routes. Verify full-rack refusal, empty receiver and filter rules, absent receiver and coverage warnings, shared edits, rename and recovery. Vary red/green, power and cooldown; verify no replay after stops or reversals, correct passes on both axes at speed and no wrong-layer catches on overlapping track where available. Document a repeatable wall-supply trip.
- [ ] 3.3 Integrate single-owner cleanup for mining, robot deconstruction, death and delayed notifications. Remove a fully loaded host and a station around a catch, including obstructed drops. Account for all four stacks, one kit and native inventory exactly once after retry; verify spoilage, metadata, alert cleanup and no orphan helpers.
- [ ] 3.4 Apply the proven legacy transition and document backups. Upgrade the populated baseline, reload twice and check no extra racks or lost mail, spare value or freight. Repeat with the startup switch off, retrieve and detach, re-enable and verify no replay, no unintended retrofits and continued operation of the other methods.

## 4. Review the mounted hardware and integrated trip

- [ ] 4.1 Fit the rack and bag sprites to each host and prepare the rack icon using editable sources outside the package. Check turns, contact and clearance. Before integration show uncaptioned idle and working routes beside vanilla equipment at normal zoom with Alt off, check routing separately and obtain explicit visual approval.
- [ ] 4.2 Benchmark matched disabled, enabled without units, parked idle and active runs with two arms and one rack. Record engine, counts, update time and variation; increase remote traffic and verify local work, catches and misses. Compare actual throughput and energy for the design's 100-tile trip against the robot estimate; reject apparent savings from skipped deliveries.
- [ ] 4.3 Build the versioned ZIP using `info.json` and the root `LICENSE`. Check it excludes probes and editable art. Repeat delivery, blockage, cold reload and disabled-save checks against the package in both profiles. Follow the README in the client and record a short fitting, missed catch and delivery demonstration for review.

## Workflow follow-up

- Before any future spec sync, reconcile the still-open `railway-postal-service` draft against this replacement. Do not archive competing versions of the same capability.
