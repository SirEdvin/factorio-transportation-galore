# Design

## Context

Baseline: `9e6c6c2`, mod 0.1.1. See proposal.md for player goals. The brigade offers one real item slot to a peer; flumes create boats only with cargo in a loader and park them against a full collector. The pump is a storage tank, not a chest. Courier traffic reserves a walking tile and sometimes a junction exit. Biter dispatch forecasts a whole round, including its trip home. Changing only what the player sees or only the movement debit would break those promises.

## Goals / Non-Goals

**Goals:** Make a stationless delivery repeat without manual resets. Keep the physical carrier responsible for rejected cargo. Preserve existing relay lines, finite seats, quality, temperature, independent startup switches and low idle cost.

**Non-goals:** No dedicated fluid crane, barrels, jump pads, autonomous pathfinding for beetles, fluid freight in flumes, automatic interaction by every channel, or new universal logistics scheduler. No change to other methods' routing, progression, train behavior or quantum pairing.

## Decisions

### Building contacts

Use one narrow set of item transfer rules for the two real consumers. Resolve the configured local tile, not a nearby building search. Only live same-force, same-surface chests and compatible production machines qualify. Pick finished output, deliver to recipe input; ordinary storage works both ways. Respect slot filters, bars, item/quality constraints and native stack state. Never raid fuel, modules, ingredients, private helpers or another carrier. Use actual transferred quantity, not a preflight capacity estimate. Keep method-specific scheduling and limits. Recheck identity, access, current recipe and port at contact; a replacement can participate only on a fresh attempt.

Open settings from the selected device using the existing interaction conventions. Keep Ctrl+B for brigade role changes, pump mode and confirmed flush separate from fleet edits, and native station chest access. Show the selected tile relative to its owner; rotate and mirror offsets, filters and sides with their physical ports. Apply validates again; Cancel, closing, moving away or losing authority ends targeting without mutation or stale focus. Persist settings, not live entity references, in blueprint tags. Use the existing method dispatch and filtered lifecycle events, not competing registrations.

### Flume cycle and circuits

    pump reserve --> empty on loop --> pickup --> delivery --> pump
                         ^                         |           |
                         +------ next lap <--------+-----------+

Use a real crate-only inventory associated with the pump, not a synthetic crate counter. Prove player and inserter access plus replacement safety before choosing the host/helper arrangement. Keep the pump's current pipe port and wet path. Count afloat boats, not reserve items, against the target. Start with a manual target of zero on a new pump; show actual, requested and capacity separately. Launch only on funded pulses with the existing clearance and last-free-seat guard, initially spaced four pulses apart. Retire only passing empties when above target and with reserve room. A lower target is not an eject command: suppress new pickups while draining so repeated service cannot keep refilling the last empty. Delivery stays enabled subject to its own gate. Loaded or unreachable excess can persist; explain why rather than deleting it.

Use the existing ready-seat service before a grant, at most once per arrival, not on every retry of a blocked exit. Plain channels pass through; configured channels select one orthogonal neighbor. An empty takes one compatible batch (48 or native limit, retain spoil-safe batching and four-pulse pickup cooldown per tile). A loaded crate never tops up. A delivery gives what fits and continues. A full input is not a traffic obstruction. Keep the same boat through bends, covered seats and the pump. Reject carrier items as channel freight. No loading from a former station or a pump reserve masquerading as a warehouse.

Publish one component's item/quality totals plus virtual C (afloat), E (empty), L (loaded); C = E + L. Propose T as a distinct target input, summed across wires and clamped at zero. Opt-in reads zero on missing signal; turning control off restores the manual value. Use the prior settled circuit sample for a service decision. Per-channel conditions gate the transfer, never the current. A threshold enables a batch, it is not a reservation or a hard network-wide quota. Never loop an output into its own target or use sluice S. Keep wiring optional.

Update counts at launch, transfer, expiry, retirement and salvage, not at every tile crossing. Recompute from seats once on topology changes; a stopped but connected boat still counts. Clear stale outputs on split, conflicting pumps, removal and disable; refresh stopped spoilage through the existing expiry queue. Only the authoritative pump publishes; no repeated channel scans, even when wired. Test actual signal width, quality, latency and isolation on the pinned engine before depending on an output helper.

### Mechanical bucket brigade

Keep default peer detection at 6/12 tiles. A player can replace either end of an ordinary arm with a selected building tile within Euclidean radius six of the pivot, including diagonals. Disable the corresponding peer port until cleared. No auto-discovery of building targets. One-sided configurations can feed or drain a relay; two direct ends make a standalone crane. Empty and full states drive paid pickup and delivery strokes. Use the existing per-participant stroke charge, beat and reset for direct work, charging only the arm. Poll only configured external endpoints at bounded service opportunities where no inventory event exists; keep blocked intermediate arms asleep.

Treat the intrinsic bucket as either empty, a real stack or one fluid batch (identity, measured amount, temperature). Reuse peer contact and reset scheduling. A liquid never shares the slot with a solid. Choose a compatible output or tank and a compatible input or tank, not a whole machine's arbitrary fluid network. For multiple ports select by intended fluid and direction, in stable order; refuse ambiguity rather than draw an ingredient. Alternate available kinds on a dual-output source after successful pickups. Preserve temperature through travel and native mixing on acceptance. Book only feasible work; validate again at contact. A partial pour keeps the balance; recover stranded liquid through a marked, force-owned reclaim point that can drain into compatible storage even when disabled. Prove this with no room at the site; a failed reclaim retains custody. No inventory surrogate with a guessed default temperature.

Per-side allowlists match the actual item or fluid. Blank means unrestricted; set both sides for exclusive sorting. Intersect eligibility with L/R and capacity before applying the existing successful-turn rule. A settings change cannot redirect a booked stroke. If the cargo itself changes identity before contact, revalidate against the booked filters; never silently send spoilage down the wrong branch. Keep merger fairness. Show blocked reasons in inspection.

### Courier movement

Use one fivefold spring calculation for new hand winds, deployment, charging, research and displays. Both flywheels store two full charges; preserve actual joules, winding times and recharge power, not the old percentage. The longer range takes longer to replenish from empty. Complete old paid or timed work on its old terms. Preserve the legacy fallback only for old saves missing the original quote.

On an otherwise blocked straight departure, examine a bounded line of contiguous building tiles and the first legal landing. Prototype a six-tile total span, not a new promised research limit. Do not treat water, cliffs, trains, traffic or a missing exit as buildings. Do not hop over the first free floor instruction. Reserve before launch, including a junction's legal exit when landing on a junction, using the existing fair admission rather than bypassing it. No jump from an uncompleted step. A busy landing waits; an impossible path or insufficient spring uses existing breakdown and manual recovery.

Keep one physical courier and basket. Save launch, destination, progress, reservation and payment together. Hold the source until landing as a recovery location, pay 10 kJ per tile from center to center once at launch, then skip the walking debit. A four-tile jump costs 40 kJ including landing. Dock before testing exhaustion. If invalidated in flight, recover at the origin or locally as a single recoverable courier and load, never force a landing or refund completed work. No global obstacle scans or new idle tick loop.

### Colony range

Use 32,000 kJ per pellet and 128,000 kJ for a four-pellet meal from empty. Keep the current whole-pellet top-up convention, including bounded carryover, consistent in prediction, hunger, actual consumption and recovered worker tags. A rated outbound leg costs 1,280 × 60 = 76,800 kJ and the empty return costs 1,280 × 40 = 51,200 kJ. Measure the sum of linked service-point distances, not walking animation or arbitrary building centers. Extra approaches and side trips cost extra; the range reference begins at pickup with full reserve and ends at the same origin. Separately test a real nest/trough layout with the approach budgeted. Pay for unsuccessful partial legs as today. No changes to breeding, saddle, speed, link selection, trough stock accounting or tired recovery.

### Presentation and economics

Keep existing unlocks: direct arms when the brigade is available, fleet control with flumes, jumps from the first beetle, range from the first fed worker. Leave separate research for faster strokes, winding, range, pump tier and lubricant. Do not gate unwired use behind circuits. No new transport items. Keep existing industrial Blender sources outside the ZIP; articulate the arm and wrist to reach arbitrary angles instead of snapping fixed clips. Show liquid level and pour, crate cargo, an airborne beetle and moving ground shadow. Use current and outlet shapes on built flumes; retain placement preview and selection details. Keep cargo, alerts, postal role cues and selected colony link failures. For quantum chambers, keep only the charge bar in Alt-mode. Show the zero-padded frequency in the settings panel and state in the native tooltip. Taper magnetic outlets in the model. Put addresses and route predictions in the station panel and show headings and coil settings on hover. Draw no magnetic text in the world, even in Alt-mode or previews. Clear saved obsolete render objects, not just future draws.

- Preserve the 100-tile benchmark: replace two stations with two channels. 207 channels take 104 whole crafts instead of 103. The two retired recipes each cost 18 + 14 × 2 + 4 = 50 iron. Move 99 iron-equivalent and the eight circuits' copper to the pump (proposed totals: 55 plate, 66 gears, 12 circuits and four pipes). Net 345 − 100 + 1 + 99 = 345 iron, 18 copper, 26 wood vs 1,150 iron for 100 fast belts. The pump takes 203 iron; the advanced tier still builds on it. Use identical external source/sink boundaries. 208 seats, 832 initial water and 52 crates; 48 ore every four 24-tick pulses gives 30/s at 60 kW, or 2 kJ/ore. Recheck 45/45/60 and delivery latency, not just counts.
- Existing 48-tile brigade: 414 iron vs 552 for belts at 30 plates/s researched; four paired exchanges cost 80 kJ per 30 plates. Prototype a 50-unit liquid batch as one bucket-equivalent, not a barrel requirement. A standalone scoop and pour at 10 kJ each would cost 0.4 kJ/unit at that size. Compare sustained units/s, fixed cost and energy against pipes at the same span before locking capacity.
- A 52-tile walking lap still takes 260 kJ; replacing four walking tiles with a jump brings it to 280 kJ. Compare matched useful loads and return legs with dedicated robots. The colony's tenfold range gain is deliberate, not a speedup or a claim that feed credit is grid energy. Report ingredients and production energy separately.

## Risks / Trade-offs

- Retiring stations can orphan native contents or blueprint references. → Keep conversion-only identities until old saves and external blueprint imports have been tested. Never guess which adjacent machine should receive cargo.
- A loop with no accepting machine can circulate forever. → Report actual loaded counts and retain manual recovery. Never destroy cargo to reach zero.
- Port writes, precision, helper targeting and flight collisions are not proven by a Lua signature. → Gate each on isolated engine probes before dependent work. If an alternative cannot meet the same observable checks, pause that milestone for review.
- Longer legs can expose timeout or path limits. → Check real progress and distinguish path failure from time spent walking. Never synthesize arrival.

## Migration Plan

1. Back up the old mod and save together. Capture populated 0.1.1 saves and old blueprints before removing recipes. Reconcile the unsynced corner draft's outlet and queue assumptions before merging specifications, not by altering that draft here.
2. Trigger a versioned configuration migration. While legacy inventories still exist, stage their exact contents for local recovery before replacing stations with oriented passive channels. Preserve seat ownership, fill, paid travel and bent paths. Transfer reserved crate items to a unique pump only if safe; otherwise recover locally. Initialize an old pump's target from existing afloat stock without spawning replacements. Flag former stops for setup. Translate old items, ghosts and blueprints to channel equivalents with no free contents. Preserve valid wires; explain obsolete chest links. Do not keep a working legacy service path. If safe staging fails, retain the original stock intact and stop conversion for review.
3. Keep existing arm links unrestricted by default; convert no target by proximity. Keep paid courier terms, actual stored joules and existing worker credit in absolute units, including sleepers and tagged recoveries. Refresh visuals and derived bindings once. Cold reload must not repeat conversion. Check disable-first upgrades and re-enable after partial recovery.
4. Roll back by restoring the matching save and mod together. Downgrading a converted live save is not a recovery strategy.
