# Design

## Context

The existing couriers own single-item baskets and follow floor instructions. Colony workers walk to stations, but their jobs reserve stock and demand. Neither owns an ordinary chest that must disappear from under a working inserter and reappear intact on a different tile. The new method reserves **a place to stand**, never an item count.

Keep the method in `transportation-galore/cargo-mimics/` with `tg-` prototypes. Follow the method registration pattern in `settings.lua`, `data.lua` and `control.lua` (including the shared blueprint mapping at lines 22–40). Reuse `circuit-selector.lua` comparisons and the existing picker/window helpers where compatible. Follow `clockwork-couriers/gui.lua:175` for a native container with an adjacent panel, `clockwork-couriers/network.lua:35` for external wiring versus output helpers, and `domesticated-cargo-biters/workers.lua:124` for path orders and independent arrival checks. Do not couple simulation state or require those systems to be enabled.

Factorio provides one `on_ai_command_completed` handler per mod. Share that registration, not the fleets: each method subscribes while moving, restores its own subscription on load and ignores unrelated unit numbers. Stop the engine handler only after the last subscriber retires. Do not chain a captured previous handler: a later change in colony activity would replace the chain. Check both drain orders and a cold reload with both methods in flight.

## Goals / Non-Goals

**Goals:** Make the same inventory useful as a buffer at several machines. Make a route predictable from the displayed inputs, first winning row and reserved name. Let a player recover the actual chest and goods after interruption.

**Non-goals:** No roads, arbitrary waypoints, remote stock search, direct machine transfer, custom slot filters, item requests, timetable, arithmetic language, special inventory predicates, power system, passengers or cross-surface transport. Unlike AAI Programmable Vehicles' waypoint orders or Transport Drones' road-connected depots, instruction evaluation lives on the chest and handoff stays with ordinary inserters. No code, assets or dependencies from those mods.

## Decisions

### Price a complete route before tuning

Start with one technology after Steel processing, Advanced circuit and Circuit network. Proposed tuning: 100 red/green pairs at 30 s each. Those inputs allow steel chests, complex electronics and network controls before a full requester network. Both recipes unlock together. No speed, capacity or instruction tiers. A costly carrier instead of a per-trip charge makes occasional, reprogrammable service attractive; later bots can supply many independent requests without waiting for one whole chest to return.

| Proposed craft | Ingredients | Time | Iron / copper plates / plastic bars |
| --- | --- | ---: | ---: |
| Cargo Mimic | 5 steel chests, 100 electronic circuits, 50 advanced circuits | 30 s | 400 / 400 / 100 |
| Resting bay | 4 steel plates, 10 electronic circuits, 2 advanced circuits | 5 s | 34 / 25 / 4 |

**Planning calculation, not benchmark results.** Use the 2.1.25 base recipes, no productivity; price plastic at the bar, steel at five iron plates. Feed a gear assembler from an iron chest with one yellow inserter at each end, one plate per hand. Measure between drop and pickup tile centers 90 tiles apart on clear ground. Both arms have existing grid coverage. The same stocked source, arms and grid serve all cases; no poles along the route, auxiliary loaders or return belt. Include the chest and both arms (16 iron, 3 copper, three tiles); exclude the identical production machine, power generation and output drain. Start empty at Plates with 20 plates available. Run consecutive batches with a clear sink, then pace demand to one plate per four seconds, counting consumed plates and gears, not receipts alone.

| Installation | Transport and endpoints | Fixed tiles incl. arms and source | Iron / copper / plastic | First plate to machine | Ideal sustained ceiling |
| --- | --- | ---: | ---: | ---: | ---: |
| One Mimic | Two bays, one visitor, empty return | 5 plus walkable aisle | 484 / 453 / 108 | 35.2 s | 0.294 plates/s |
| Yellow belt | 91 pieces, 46 crafts, one spare | 94 | 154 / 3 / 0 | 50.4 s | 0.833 plates/s |
| Fast belt if researched | Upgrade 91 yellow pieces with five gears each | 94 | 1,064 / 3 / 0 | 26.4 s | 0.833 plates/s |

Model one swing as two half-turns at 0.014 turns/tick rounded up independently (1.2 s), ignoring hand positioning, belt pickup phase, docking and detours. For batch B and walking distance D each way, first receipt is `(B+1) × 1.2 + D/9` seconds; cycle is `2 × B × 1.2 + 2 × D/9`, here 68 s including return. The low-demand budget is 80 s per batch; backpressure during unloading can consume that margin. Belts overlap the arms; first receipt is `2 × 1.2 + D / belt speed` at 1.875 or 3.75 tiles/s. A fast belt wins latency, a yellow belt wins sustained service per iron. None of these ceilings guarantees steady production: check gaps and any buffer actually required, and count any extra equipment in the measured bill. No upgraded Mimic rate.

Transport itself draws 0 kW on every line. The two arms drain 0.8 kW together. A simple rotation-only estimate at 0.25 useful plates/s adds two full turns per plate at 5 kJ/turn: 3.3 kW or 13.2 kJ/useful plate before extension, idle swings or stock left in transit. Meter the actual arm networks over settled cycles and divide by useful output; do not report the estimate as measured or omit a stalled return. Compare a continuous-demand run as well as intermittent service. For a second destination a belt needs a branch and distribution policy; another same-name bay needs a free approach and its own receiving inserter, and nearest-first can starve the farther one. A disabled-by-stock near bay makes demand visible without a new dispatch policy.

### One user-visible chest, two physical states

Maintain a stable positive circuit-safe Mimic ID independent of changing physical entity numbers. Persist the program, mode, bar, current owner and at most one leg per ID. A stationary bay owns its name, wire connections and settings, plus either an occupant or an incoming claim. It never owns transferable stock. Keep the public inventory on the **visitor**, not a permanent relay chest: empty bays must not take items, dispense them or invite inserters to drop to ground. Separate wire and container targets even on the same tile.

Before building the feature, prove a wireable low platform and co-located native chest with a native walking unit and private trip inventory. Probe placement, selection, wiring, genuine inserter swings across departure, exact docking, staged ghosts, cancelled builds, destruction and disabled-save recovery in both editions. If co-location fails, test a composite dock representation with the same externally visible ownership, wire continuity and separate paid items. It is an alternative implementation, not a second mode. Stop for review if neither meets all checks; do not add a buffer, require a wired interlock or relax bay-only placement.

| Boundary | Authoritative cargo | Claim and recovery |
| --- | --- | --- |
| Docked, including waiting | Real 48-slot container and native bar | Source occupied. Inserter hands are outside the chest. Re-read conditions and destination immediately before committing. |
| Departing | Move actual stacks, preserving slot positions and all metadata, into a prepared private native inventory | Claim destination before releasing source. No simulation gap with two live endpoints. On failure roll back moved slots, cancel the claim and retain the original visitor. |
| Walking or stranded | Same single private inventory attached to the visible recoverable walker | Source now free. No external exchanges. Spoilage continues; no reconstructing a manifest from counts. |
| Docking | Move stacks to a verified empty public container before retiring the trip owner | Check live bay, name, force, surface, exact tile, occupancy and claim generation. Convert claim to occupancy once. On refusal retain cargo on walker and retry. |

Keep a recoverable physical owner through any unsuccessful rollback; never destroy a nonempty inventory. Use one retirement path for removal, death, invalidation and cancellation. Release stale claims only if still owned by that leg. Defer ordinary bay removal while occupied or booked; handle forced loss separately. A surviving visitor without a bay needs local recovery, not an operational ground chest. Reject unsafe mining, expose a stopped unit for collection, and on destruction recover remaining stacks locally once without also awarding a second chest. Keep blocked recovery visible and actionable.

### Decisions belong to the resting Mimic

In Manual, an explicit station order uses the same reservation and movement checks as Automatic. Manual after departure takes effect at arrival. In Automatic, read a consistent local snapshot and evaluate rows from the top, AND groups before OR. Compare concrete signals to signals or signed constants using the usual six operators; station predicates compare names, not coordinates. Evaluate on arrival, confirmed edits, mode change and live input changes. Do not require a transition from false to true. A winning current name means stay; no match is ordinary rest. A busy winner remains first unless input changes before departure. Use one editable list, not a second schedule or a cap on rows.

For an unwired three-stop loop use `At Iron AND iron >= 100 → Cable`, `At Cable AND copper cable >= 300 → Circuits`, `iron = 0 AND copper cable = 0 → Iron`. Start at Iron. Use separate supplying inserters and filtered unloading arms into production buffers. Removing either ingredient first at Circuits cannot trigger a premature trip. Use single hands for an exact 100:300 demonstration. In general the threshold is not a pickup limit: accepted native hand loads can cross it, and while waiting to reserve a destination the source remains a normal chest. Players use the bar, inserter filters and external controls for composition, not reserved slots.

A live external wire replaces the inventory snapshot with real combined network values. Publish opted-in contents and stopped ID only while docked; read the resulting network, never add a private inventory copy again. Count actual red/green contributions as connected, including any feedback; show the source and values. Avoid evaluating a previous visitor's stale outputs or an intermediate empty snapshot at arrival. Silent wires remain connected. Exclude helper wires and ghosts. On last disconnect restore inventory comparison and open admission; remember reporting and gate settings for reconnection. Gate only new claims. The ID is stable across legs and reload, never copied with settings.

### A reservation is a promise to one visitor

Index bays by force, surface and exact name; index waits by the same key. Choose minimum squared center distance among eligible candidates, breaking ties by stable bay identity. This is proximity, not a shortest-path computation for every candidate. Serialize simultaneous claims deterministically. Keep occupancy until committed departure. A fleet with no free destination cannot swap in place; show waiting and let players add a bay or manually free a visitor. No overflow or fairness rotation between near and far destinations.

Use native ground pathfinding with non-destructive orders and nominal speed 0.15 tile/tick. Do not infer arrival solely from pathfinder success. Short queues and a busy pathfinder are not failed paths. Repath to the booked tile first. If inaccessible, release it and try other eligible bays under the locked name in proximity order, excluding failed candidates for that pass. A renamed, destroyed or foreign bay invalidates the old booking; a closed admission gate alone does not. After exhaustion retain cargo and name, alert once for No path, and retry automatically with bounded backoff that never permanently expires. Clear failed candidates on a new pass so a repaired nearer bay can win. Recheck actual authority before entering.

| Wait | What wakes it |
| --- | --- |
| Manual, no instructions | Manual dispatch, mode or valid edit; no route polling. |
| Automatic at rest or waiting to book | Observe only relevant occupied inventories or connected signals, including equal-total replacements; also react to reservation release, rename, build, wiring, admission or mode edits. Missing names stay visible until repaired. |
| Admission closed or visitor readout enabled | External topology/signal changes, visitor and inventory changes; observe only necessary gates and reporters, not all bays. |
| Walking, stalled, recovery | Native command completion plus a moving-only watchdog, affected topology changes and due retries. A stale completion cannot retire a different leg. |
| Window open | Refresh only live viewers; close or retarget safely on departure, replacement, permission loss and disconnect. |

Use filtered events and existing lifecycle dispatch. Persist due work and ownership, not callbacks. Restore subscriptions on load without mutating saved state there. Where native events miss inserter, wire or signal changes, budget narrow observations of relevant live endpoints, including with windows closed. Do not delay a decision to batch items, miss one-tick control inputs or scan every surface. Unregister work with no consumers. Benchmark subscribed but unchanged routes separately from dormant Manual units.

### Controls, construction and appearance

An ordinary click on the occupied tile opens the visitor's real inventory and adjacent controls with access to the bay; an empty tile opens bay settings. Follow the train's mode and named destination choices, decider rows, combinator operand popup and roboport-style reporting controls. No extra shortcut, fleet browser or global point editor. A searchable name selection stores the name even if the last bay goes away. Keep committed order, evaluated values and next action visually distinct. A player must choose priorities, lot size, station names, manual dispatch and optional routing inputs: none follows from geometry. Show current name, winning row, blocked reason and destination. Escape dismisses the active picker first. Recheck viewer, identity and permissions on confirmation, including after a visitor changes.

Blueprint the bay and a docked chest separately as one placement relationship. Use the existing blueprint mapping to save names and instructions, not runtime pointers. Preserve a pending visitor order if parts arrive in reverse order; wait for its host and consume each real item exactly once. Never take over an occupied replacement bay. Manual start avoids an accidental launch into the original factory because copied names intentionally share the same namespace. Test real construction robots rather than treating scripted ghost revival as proof.

Build an original worn steel shell with a distinctive hinged skirt and folded legs, low docking guides and an exposed wire terminal. Let the body rise before the legs stride, keep the shadow grounded, show a glimpse of actual load where legible and fold into the exact tile. An empty platform must read differently from a full dock without overlays. Compare against vanilla steel chests and inserters; keep names, counts and IDs in UI only. Review models and windows independently before integration.

## Risks / Trade-offs

- A moving chest may leak inventory access or lose special stack data → prove native stack ownership, barred contents, spoilage, item tags, equipment and failed handoffs before building the full editor.
- A copied bay may redirect live traffic → names intentionally pool; show shared names and document renaming before enabling a copied route. Never silently rewrite other programs.
- A full destination or a dispatch condition that stops matching can hold the only chest → show occupancy and evaluated inputs; retain direct stock access. This is not a path fault.
- A silent connected wire can mean zero while a physically full chest is present → show the actual source and test unplug/replug with equal counts.
- Extra polling could erase the benefit of small installations → measure idle, subscribed and active work on the same factory and review regressions before acceptance.

## Migration Plan

Add an independent default-on startup setting. Keep recovery prototypes available when disabled. Freeze motion, new claims, recipes and outputs; retire active path orders and release claims without deleting owners. Allow safe draining. On re-enable rebuild only surviving associations and reacquire by locked name for surviving trips. Never recreate recovered stock. No historical conversions. For rollback, back up first, switch to Manual, let trips settle or collect stranded units, empty and remove visitors before bays, remove pending ghosts and store a clean save. Restore the pre-change backup if safe draining is impossible; disabling the method is not equivalent to removing its prototypes.
