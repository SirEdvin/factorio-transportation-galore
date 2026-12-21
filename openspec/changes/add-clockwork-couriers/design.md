# Design

## Context

`transportation-galore/info.json` targets Factorio 2.1 with only `base`. This checkout has no Lua entry points, automated harness or playable transport. The other proposals concern bucket transfers, passing wagons and paired chambers; none supplies a courier network. See `proposal.md` for the use case and `specs/clockwork-couriers/spec.md` for the contract.

Logistic Carts (Mod Portal `logicarts` and `logicarts3`) demonstrates painted instructions and physical carts. Transport Drones (`Klonan/Transport_Drones`, `script/transport_drone.lua`) illustrates the alternative of commanding a vehicle toward a depot. Borrow the legibility of the former, not code, assets or destination selection. Here the empty return lane, winding range and traffic are part of the factory.

## Goals / Non-Goals

**Goals:** Make each next move explainable from the current heading, tile, cargo and immediate traffic. Let a player see why a beetle stopped. Keep one physical owner for each stack and make interrupted trips recoverable. Prefer native movement and inventories, with work proportional to actual activity.

**Non-goals:** No path requests, inferred routes, fleet identifiers, radio dispatch, player transport, mixed baskets, remote item teleportation or dependency on another method. No new research tree, mechanical bridges, wreck entities or per-beetle schedule editor.

## Decisions

### 1. Prove the carrier before building the fleet

The Factorio 2.1.28 prototype and runtime API descriptions are evidence of interfaces, not of vehicle behavior. First try a small non-rideable `car` with belt immunity, no remote driving, no automatic item insertion/removal, no logistics requests and a protected one-slot trunk. Use `LuaEntity.speed` and `orientation`, not `go_to_location`: a preferred straight path still permits detours. Keep train impacts possible; blanket impact immunity is wrong. Avoid editing vanilla collision masks. Start with a narrow footprint and test collision layers against players, cliffs, water, solid machinery, other couriers, belts and rolling stock. Native legs on a spider vehicle do not justify its steering or footprint.

**Go/no-go gate:** On both game configurations, measure successive tile centers, pivot alignment, dwell and energy over repeated rectangular loops. At normal simulation speed a tile takes 20 ticks. Prove mid-leg save/reload, small and large obstacles added during travel, queue stops without impact damage, a protected crossing, belt immunity, train death and exactly one cargo spill. Show the carrier can be selected, animated and put to sleep without drifting. Check real sprites and timing in a client. Friction or quantization may invalidate constant native velocity. If so, try checked same-surface substeps for moving couriers only, retaining the physical inventory, collision checks and train exposure; never jump past an obstacle. Benchmark this alternative against the same gate. If neither passes, stop for design review rather than silently relaxing behavior or investing in final art.

### 2. Map tiles to actions, not to destinations

Use `tg-` prototypes and a feature-local module and graphics directory. Integrate with the mod's entry points; do not replace handlers another change installs. Keep route markers as rotatable, blueprintable floor entities, not terrain replacements. Use one addressable service tile per station with visible exit arrow, a side-mounted storage or drive housing and a clear path through the dock. Start with a one-tile lane and an adjacent housing; test all cardinal approaches, including turns and U-turns. Prefer a walkable dock footprint with the housing drawn above the edges if a side housing obstructs a legal exit. Selection and inserter targeting belong to the station, not the visitor.

Index instruction and occupancy by surface and tile, checking force ownership separately from physical occupancy. Use filtered build, removal, rotation, cloning and settings events plus narrow local checks for newly built obstructions. Keep stable identity, heading, current leg, remaining range, pending service and alert cause in saved state. Reserve the next tile before entry, charge one unit on completion, and interpret its instruction once. A blocked move costs nothing. At zero allow arrival at a winder before exhaustion; no further movement without charge. A removed station cancels service, not cargo. A missing marker is ordinary ground; do not invent a vanished destination or search for a replacement.

Distinguish a head-on pair from followers in a queue. Only the pair collapses; stationary followers wait. A hard obstruction, exhausted spring or routing fault disengages the clutch until explicit winding. Manual rotation changes the next heading without replaying the current tile's instruction. A corrected junction ahead is evaluated afresh. Show a cause-specific, map-visible `LuaPlayer.add_custom_alert` for the owning force, renewing outstanding alerts in batches only as needed and clearing stale ones on recovery/removal. Manual wind is a deliberate full reset even with energy remaining; allow it and rotation in authorized remote view, not remote cargo extraction. A longer hand-crank animation than automatic service is a tuning default.

### 3. Separate right of way from cargo distribution

Default to a protected straight crossing. In routing mode, inspect each exit's item and quality predicate using native `ItemFilter` semantics. Keep the ungated matches to distinguish an actual routing fault from a temporary circuit wait. Remove disabled exits before ranking exact item and quality, item with comparison, item with any quality, any cargo/empty, then `Otherwise`. Without quality use ordinary item identity. Comparisons at the same rank compete equally. No implicit straight-through in routing mode.

Use a deterministic cardinal order. Keep an arrival cursor per junction and a separate last-successful-exit cursor per equal-best candidate group. A compact direction mask can identify the group without a per-item history. Re-evaluate enabled candidates before admission. Do not remove physically occupied exits from the group: if the designated exit is occupied, skip that approach, not the exit. Reserve the intersection and departure tile together, latch the decision through traversal and advance both cursors only on successful clearance. Release reservations on interruption. Recheck changes before the next admission, not halfway through a turn. Save cursors across reload, never in blueprints. No promises to solve cycles of mutually blocked traffic.

### 4. Keep service and custody together

Use inserter-accessible station inventories; do not search adjacent machines. Show stop/pass-through, departure, optional single filter and applicable threshold in the station UI. Default to full load and unrestricted stock. For an empty beetle, consider actual eligible stacks in stable slot order; choose the first compatible batch able to satisfy a stop, not an insufficient first slot blocking other goods. An unfiltered destination's target applies to the arriving commodity, not unrelated contents. Match actual item and quality on top-up; only merge natively compatible stacks. Bound the minimum by what fits, including items stacking below 12. Re-evaluate live inventory and spoilage before transfer. A now-incompatible visitor keeps its cargo and takes the indicated exit.

A stop loader holds cargo in station stock until enough is available, then makes one timed transfer up to capacity. A stop unloader engages once, filling the remaining deficit and feeding subsequent openings without another full startup delay. Winding works similarly. Allow one second for a cargo operation and two for automated winding when supplied, plus waits for shortages. Pass-through commits at most one available batch, skips empty operations and never waits for the next replenishment. No transfer or animation solely because a station was visited. Exit congestion never repeats a completed service.

Prefer bounded `LuaItemStack.transfer_stack` operations between real slots. Verify actual deltas, not just boolean completion. Keep timers and reservations, never a second serialized cargo manifest. Test quality, age, durability, tags and stack limits; only native transformations such as spoilage change the goods. Protect the basket from direct insertion bypasses. On mining or robot removal use native returns where possible; prevent or defer unsafe removal rather than discarding overflow. On death establish which drops the engine already owns before scripting any `spill_item_stack` fallback. Avoid belts where possible, reconcile actual ground stacks and retain a recoverable fallback for any remainder on crowded terrain. Never pay out both a native drop and a scripted copy.

### 5. Buffer energy and automate deployment locally

Use an independent chemical burner or electric intake, metering actual supplied energy to a bounded flywheel. Prefer native energy buffers and fuel handling; probe residual fuel, burnt results, electricity loss and a full idle buffer. No idle burn at capacity, no charge from elapsed time alone, no fuel drawn from the courier's load. Account for energy only once between input, buffer and spring. Stop service waits through a shortage. A pass-through with no usable charge remaining cannot leave on credit: apply normal exhaustion rather than moving for free.

Separate fuel, reserve beetle items and visiting cargo. Use mutually exclusive Wind, Deploy and Collect modes, selected locally or by circuit. Default to Wind on absent or conflicting commands. Give visiting couriers priority. Deploy requires a reserve item, energy for a full start and a free exit; never consume the item on failed placement. In Collect, accept empty beetles only when the reserve can receive the actual item; otherwise wait without destroying one. Loaded visitors receive ordinary winding. No invented stored charge on collection. Physical placement at a working winder starts a new beetle; a collapsed one cannot be revived by ordinary station automation.

### 6. Report only what players request

Use native wire connectors and signal reads with independent exit conditions. Prefer a native control behavior for outputs where viable; if it cannot combine the required signals, test a tightly owned output companion removed with the station and excluded from blueprints. Do not expose a second machine to players. Like `LuaRoboportControlBehavior`, separate content reporting from statistics. Offer independent contents, local service and fleet switches; fleet off by default. Allow selectable count signals and document ordinary additive wire behavior. No network graph. Group fleet totals by force and surface, not by player, wire or route. Count each deployed beetle once as moving, working, waiting, parked or collapsed. A dock waiting for stock is waiting; stored items are not deployed. Maintain counts at state transitions and publish changed values to opted-in readers; initialize late subscribers from current state. Never poll all beetles per reader.

### 7. Make idle work measurable

Schedule only movers, active service and charge, and due actions. Wake a follower on tile release, a collapsed courier on intervention and a parked one on activation. For changes without native notifications (for example an inserter adding stock), stagger bounded checks of only waiting docks, relevant circuit readers or blocked services. `get_signals_changed` can avoid redundant work but is not an event. Register no courier tick callback with no due work. Stop scanning dormant units; a warning refresh must not re-run collision checks. Use stable ordering and offsets in simulation ticks, not wall time or iteration accidents.

Use the same copied factory, generation seed, engine build, warm-up, sample duration and mods except the feature toggle in each comparison. Proposed fixture: baseline disabled, enabled but empty, eight parked couriers with inactive stations, then eight running couriers on independent reference loops. Add a blocked-queue/exhaustion stress case and a wired reader case separately. Repeat interleaved baseline samples to establish noise; report whole-update time, repeat spread, exact counts, deliveries and visits. A reproducible unused/idle penalty above baseline run-to-run variation or recurring full-fleet work fails the idle goal. Report active cost separately and reduce unnecessary work before claiming success.

### 8. Balance the complete trip, not the outbound distance

The following recipes and power values are **starting estimates**, not fixed requirements. Use starting iron plates and gears (two plates per gear), no steel, pipes, science or circuits for mechanical routing. Gate the electric drive at `electronics` using a burner winder and electronic circuits, and wire functions at `circuit-network`; keep manual mode selection independent. Confirm actual fresh-force availability and already-researched saves in both variants. Basis: Wube `factorio-data` 2.1.28, `base/prototypes/recipe.lua`, `technology.lua`, `item.lua` and `entity/mining-drill.lua`.

| Proposed craft | Ingredients | Iron plates equivalent |
| --- | --- | ---: |
| Beetle | 4 plates + 4 gears | 12 |
| Loader or unloader | 2 plates + 2 gears | 6 each |
| Burner winder | 2 plates + 4 gears | 10 |
| Direction arrow | 1 plate | 1 |
| Optional junction | 2 plates + 1 gear | 4 |

Use station service centers as coordinates. Loader (0,0) sends east, unloader (24,0) sends south, arrows at (24,2) and (0,2) turn west and north. Place the westbound burner winder at (12,2). Keep clear housing and inserter space outside the loop. This uses two arrows because both cargo stations turn the beetle. Travel is 24 + 2 + 24 + 2 = 52 tiles, leaving 12 tiles of reserve between windings. One beetle, both cargo stations, the winder and two arrows cost 12 + 12 + 10 + 2 = 36 iron. A 24-segment yellow belt costs 12 crafts of one plate and one gear = 36 iron. Compare the same buffered supply and sink at 0.5 item/s (two ordinary burner drills' worth of ore), not a saturated belt. A pair of shared burner inserters adds six iron to each setup, for 42 each. Include any extra feeders, crossings or changed geometry in the measured bill; the example assumes hand-supplied winder fuel.

With full batches, no queues and one service of each kind, the loop takes 52/3 + 1 + 1 + 2 = 21.33 seconds (1,280 ticks), or 0.5625 item/s maximum. There is about 2.67 s slack per 12 items at the target. Belts have ample spare capacity, require no winding and win at sustained bulk flow. Couriers can cross occupied belts and share routes with little extra fixed cost, but need return space. Sparse long runs save materials only until extra winders or beetles are needed.

Try 5 kJ/tile, 640 kJ storage and 80 kW charge for each drive. Full wind: 320 kJ, replenished in four seconds; a buffered chuck can deliver it in two. The loop replaces 260 kJ, about 12.19 kW at maximum ideal cadence or 0.065 of a 4 MJ coal per lap before losses. Check real burner efficiency, power consumption, station timing and achieved delivery before adjusting provisional values. Do not silently tune away the chosen capacity, range, speed or service times.

### 9. Show mechanics at factory zoom

Create original editable Blender models outside the mod. Render a roughly tile-sized, worn steel scarab with six articulated legs, feelers, an exposed brass key and a basket whose item is legible in transit. Sync gait and key motion to distance; pivot sharply. Keep waiting beetles upright. For breakdown, probe with the front legs, fold them, settle the chassis with a clunk and stop the key. Reverse the pose on recovery. Use an attached rotated animation for state-specific motion if the carrier's normal movement animation cannot express it. Avoid per-tick decorative Lua drawing.

Distinguish a painted crossing from a rotating sorter with Alt-mode filters, a loading scoop from a tipping receiver, solid stop markings from dashed pass-through markings and show departure arrows. Contrast the burner's smoking boiler and pistons with the electric motor's copper coils. Show flywheel reserve through speed and a chuck engaging the winding key. Include text status, remaining tiles, cargo and alert causes; never depend on color alone.

## Risks / Trade-offs

- Vehicle physics, dismounts or train interactions violate tile guarantees → run the carrier gate first; neither rider access nor visual-only train crossings are acceptable substitutes.
- Strict exits and opposing traffic can deadlock → expose the blocked cause and preserve manual recovery; do not silently take a different route.
- Timing, rewiring or spoilage changes a pending transaction → recheck before commit, preserve already transferred portions and never replay a completed handoff.
- Energy and circuit helpers can keep idle factories awake → measure real native and script cost, including helpers and subscribed stations. Remove helpers on every teardown path.
- A small adjacent inventory or immediate train drop can invalidate assumed capacity → verify actual engine transfer and spill behavior before relying on it.

## Migration Plan

Add a default-on, method-specific startup switch. Version courier storage separately. On existing saves initialize only missing state, recognize force research and avoid unrelated scans. Rebuild local indexes and reservations deterministically after configuration changes, force merges or surface changes; restore event subscriptions without mutating simulation state during load. Keep other methods' state intact.

When disabled, retain the prototypes needed to deserialize existing entities and item stacks, hide new production/placement and suspend motion, service, charging, deployment and outputs. Preserve real inventories, fuel, configuration, spring and flywheel state for safe extraction or mining. Release transient locks, clear alerts and block new automated input. On re-enable rebuild from surviving entities and current inventories, validate partial service and resume without replay or free energy. Test on a copy; restore the pre-change backup before reverting to a package without the prototypes. Disabling a method is not uninstalling the mod.
