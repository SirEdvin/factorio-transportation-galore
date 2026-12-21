# Tasks

**Implementation handoff — smoke scope only.** Reused `tools/build.py` and
`tools/smoke.py`. The native feasibility witness in both 2.1.25 profiles
rejected excess ballast and reversed a 1,000 / 900 kg swap in opposite slots.
`python3 -B tools/smoke.py tests/quantum.lua` then exercised the implemented
pair on separate grids in base and Space Age: refusal through tick 440,
save at 520, cold resume at 521, reciprocal delivery observed at 622,
40 plates of each type conserved, one pulse per end and staggered rearm
confirmed at 928. See the [walkthrough](../../../README.md#quantum-exchange-chambers)
and [continuous base replay](../../../docs/quantum.gif).

Unchecked rows intentionally retain their unperformed acceptance work. Deferred:
exhaustive rollback/metadata, insertion and quality cases, broader controls,
lifecycle/disablement, multiplayer, both-client inspection, tuning and benchmarks.
No parity or idle timing claims. Keep this change active.

## 1. Prove reversible cargo exchange first

- [x] 1.1 Add a reusable packaging and isolated Factorio harness outside the mod. Derive ZIP and internal directory from `info.json`, include the root `LICENSE`, and exclude probes and Blender sources. Document and run the same harness in separate base-only and Space Age profiles with private saves, mods and write paths. Require exact active mod lists, engine versions, scenario pass markers and clean exits.
- [ ] 1.2 Introduce the method's native chamber and counterweight prototypes under `transportation-galore/quantum-exchange/`. On both profiles prove native weight readings, identical slot counts across qualities, independent slot and weight refusal, positive mass, exact 90% acceptance, a just-below rejection and permanent ballast accounting. Verify real inserters retain rejected cargo.
- [ ] 1.3 Implement and exercise the reversible whole-load transfer on sparse and full inventories, including opposite heavy slots that would overload a direct swap. Compare every original stack and its final owner, tags, durability, ammunition, health, equipment, nested contents, quality and spoilage deadlines where supported. Inject refusal at each movement boundary, verify exact restoration, no stranded staging inventory and one successful retry. Stop for review before continuing if either edition fails the safety proof.

## 2. Establish independent, discoverable pairs

- [ ] 2.1 Wire up the dedicated startup switch, chemical-science research, recipes and localized descriptions. Verify new and existing forces can unlock and craft both items in each edition without off-world ingredients, and that disabled starts leave unrelated research and transport unchanged.
- [ ] 2.2 Implement frequency controls and event-driven registration. Show the partner or conflicting locations. Exercise untuned units, separate grids, duplicate numbers across forces and surfaces, third-member interference, retuning, removal, replacement, force changes and surface deletion. Verify no stale job can deliver to a different partner.
- [ ] 2.3 Carry settings through blueprint, paste and robot creation, not live state. Verify in the client that ghosts do not count, a robot-built third member interferes, a pasted frequency leaves the former group, and no new chamber inherits cargo, charge or a pending trip. Document pairing and recovery in `README.md`.

## 3. Fund and control a complete trip

- [ ] 3.1 Implement independent electric buffers, local quality bonuses, distance, combined mass and resonance pricing. Reconcile actual grid draw, buffers and paid excess on balanced, padded, long-distance and mixed-quality runs. Verify blackouts, cheaper and costlier changed loads, retuning and partner replacement cannot create energy or charge twice.
- [ ] 3.2 Implement built-in thresholds, optional circuit conditions, unmet-condition feedback and separate rearm latches. Verify a no-wire exchange, AND logic, a continuously asserted request, staggered resets and an interruption with held requests; require exactly one delivery per mutual rearm.
- [ ] 3.3 Integrate synchronization, final live checks, reversible transfer, payment and completion. Change cargo via player and inserter, let goods spoil, drop a condition, interrupt the partner and force a late refusal. Verify valid changes travel at the new price; all failed attempts retain local cargo and eligible funding without a debit, pulse or stale retry.
- [ ] 3.4 Expose the status signals and opt-in partner contents on distinct output paths. Wire a real circuit in each edition and verify discrepancy sign, equilibrium, funding, both readiness flags, interference, quality-separated counts, one-tick completion, no input relay and stale-value clearing. Document signal units, sampling, output selection and a permanent-ballast reset example.
- [ ] 3.5 Add a reproducible README walkthrough with exact loads, frequency, power, readiness thresholds, unloading and rearming. Follow it in both editions for two successive exchanges and a blocked attempt; compare the delivered stacks and charges with the instructions.

## 4. Keep saved factories safe

- [ ] 4.1 Persist pair identity, paid credit, deadlines and rearm state. Cold-reload in separate processes during excess funding, synchronization, completion and a held request. Compare against uninterrupted controls for delivery tick, ownership, energy and pulse count. Verify multiplayer late join does not restart the cycle.
- [ ] 4.2 Handle deconstruction marking and cancellation, mining by hand and robot, destruction and helper cleanup. Exercise each during synchronization; reconcile recovered stacks with normal game behavior and verify no orphan draw, signals or delivery to a replacement.
- [ ] 4.3 Implement recoverable disablement and describe the procedure in the README. Toggle the startup switch on copies of populated saves in both editions. Confirm existing cargo and ballast can be removed, pending trips and outputs stop, unrelated transport still runs, and re-enabling requires fresh readiness without replay.

## 5. Show and measure the result

- [ ] 5.1 Create editable original gyroscopic resonator, counterweight and icon sources outside the package. Integrate rendered assets, charge indicator, frequency digits, cargo cues, accelerating rings, success flash and cancellation wind-down. Inspect both editions in the graphical client at factory scale, including readable non-color status cues, wire positions and a cancelled cycle without a flash.
- [ ] 5.2 Calibrate the worked 40-tile bidirectional route against a dedicated robot installation. Record construction inputs, active robot count, actual deliveries and steady-state electricity including returns and port demand. Repeat with ballast and a heavy shipment, tune provisional values and update the worked example with measured trade-offs.
- [ ] 5.3 Benchmark the same factory and engine in each edition with interleaved baselines without the method, enabled but unbuilt, all idle including wired pairs, and a small active installation. Report engine, unit counts, repetitions, median and tail update times, baseline spread, script time and verified deliveries. Confirm no empty recurring work or idle regression beyond repeat noise and that work retires after delivery.
- [ ] 5.4 Rebuild the versioned ZIP, verify its contents and rerun the complete isolated matrix against the final package. Record a short client demonstration showing pairing, charging, a successful reciprocal exchange and blocked delivery. Attach it and the test and benchmark results to the single implementation PR on this branch.
