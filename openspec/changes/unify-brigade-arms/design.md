# Design

## Context

At `edfeb5f` (mod 0.1.2), `data.lua` gives only junctions a wire connector and only stations a public inventory. `ports.lua` infers direction from facing and treats multiple inputs as a fault. `settings.lua` keeps a single offset per end. `motion.lua` already separates payment, contact and reset and schedules only due nodes. Keep that separation. The shared `item-contact.lua` still selects by type here; the pending contact change is a prerequisite, not evidence that broader ports already work.

## Goals / Non-Goals

**Goals:** make one arm serve a machine row, a relay or both. Preserve the visible bucket exchange, bounded local work, normal item state and safe interruption. Make the same connection intelligible from either end.

**Non-goals:** no second inventory, destination reservations across a network, branch policy on new arms, full inserter simulation, hand readout, stack-size signals, collision simulation between moving booms, or changes to other methods. Do not replace the brigade with native inserters: they do not own the paid two-party exchange or fluid custody.

## Decisions

### One directed connection, two views

Use the existing arm body, private bucket and electric drive. Keep the red/green science unlock and equal-cost speed research: crossing an early bus is the use case, speed changes the clock, not the equipment. New placement starts disconnected even when facing a neighbor. Keep ordered relative pickup and delivery positions in versioned settings. Store the selected building tile center or exact peer pivot and role, not the selected entity as durable intent. Reuse local-axis transforms with separate validation for integer peer and half-tile building offsets. Range is Euclidean, not the current cardinal spacing or display distance.

A delivery A to B and pickup B from A are two views of one directed edge, not permission for a return load. Add or remove both in one validated edit. Check both owners, permission, current revisions, surface and force; reject stale edits without half-links. Deduplicate repeated selection of the same endpoint, including different tiles of one live machine, without weighting its turn. Preserve insertion order across saves. Distinguish deletion from absence: mining leaves the surviving position pending; rebuilding or reviving resolves it afresh. Removing the pending connection is final. Resolve ghost tags and surviving links on either build order, idempotently; undo, paste, rotate, mirror, repair and clone must not leave reverse links on old partners. Never mutate the source of a blueprint. A stale paid booking is tied to the old identity even if the position resolves again.

### World targeting and controls

Replace only the new-arm grid in `gui.lua`. From the normal empty-cursor action, show connections, status and manual allow/deny filters beside a separate circuit panel. Add pickup / Add delivery hides the window, shows distinct 6/12 boundaries, eligible targets, broken spans and blocker footprints, and toggles multiple positions in the chosen role. Escape returns to the same window and draft. Keep Apply and Cancel for the whole edit. Make absent targets removable. Clean up on invalidation, revoked access, death, disconnect, force or surface change. Preserve normal remote-view limits, other mods' cursors and native station access.

First prove the world input on the pinned client: try the existing linked open action with a scoped targeting state and native cancel handling; if it steals normal clicks or fails on ghosts, test a temporary selection tool instead. Only one approach ships. Require the same focus, ghost, permission and cursor restoration checks before proceeding. Compose handlers with the other methods, including the biter cursor handler and shared blueprint dispatch. Use per-player placement guides for nearby arms when holding other placeables, including ghosts; refresh on relevant cursor, movement, view and topology changes. Never draw the whole registry or permanent text.

Give `tg-brigade-arm` red and green wire points. Keep the scripted panel because the carrier is a container, not an inserter. Follow the vanilla inserter and the preceding flume controls for layout and comparisons. Manual filtering off means unrestricted. Set filters substitutes a positive net item/fluid allowlist (red plus green per identity), independent of the gate; never overwrite manual settings or fall back on wire loss. Filters control acquisition, including peer receipt. A change does not trap a load already acquired. Gate both participants before new work; a false gate holds existing cargo but does not revoke a paid stroke. Recheck the booked cargo identity and live port, not a newly selected circuit rule, at contact. Keep L/R solely for legacy splitters.

### Local scheduling, not pathfinding

Extend the existing due queue. At a service boundary finish contacts and resets before making offers. An empty arm examines sources cyclically, including incoming peer offers; skip unusable candidates within mixed inventories, not just empty buildings. Use the same capability checks for the picker, planning and contact. For external pickup require a compatible direct sink with capacity or an eligible immediate empty peer, not proof of a final consumer. Consider a peer completing its paid reset by the next sending opportunity; otherwise a saturated line can lose a beat each cycle. Do not recursively require a peer's own exit. A loaded sender checks the receiving arm's gate, filter and free bucket, not its downstream factory. A full closed loop can still stall.

Keep separate persistent pickup and delivery turns. Give eligible senders their cyclic output preference and receivers their cyclic input preference, including direct alternatives. Resolve contention in stable order with rejected senders trying remaining choices once per boundary. Only disjoint winners pay. Verify contested input and output progress, not just a balanced total. Advance each affected turn only on actual transfer, including a positive partial acceptance. Preserve item/fluid alternation per dual-product source. A pickup creates no permanent destination assignment: choose again for the actual load. A failed contact never redirects in flight. Retry the remainder before picking up again.

Use the existing 10 kJ per participating arm; no cost for a failed offer. Each stroke is 40 ticks or 20 after research regardless of distance, with contact at halfway and sender reset after delivery. Snapshot cadence and permissions on booking. Keep the single native stack and measured fluid amount/temperature. Share the 75-unit limit between pickup and the fill ratio in `reach.lua`; never scale an existing batch. Orient exchange tracks perpendicular to the actual span rather than the current vertical/horizontal special case. Review original articulated machinery and visible cargo beside vanilla equipment before integration.

### Clearance, alerts and work bounds

Test the open segment from pivot to selected tile center or peer pivot against the interior of each intervening big electric pole, substation or third brigade arm footprint. Use the same rule for preview, booking and contact; no extra boom-width margin. Exclude endpoints, ghosts, wires and other trajectories. A real blocker still counts until physically gone. Do not reject construction. Re-evaluate only local candidate links on relevant builds, removals, moves and repairs. Any point of a span is within 12 tiles of an endpoint; bound searches by the changed footprint plus reach, not map size. Recheck live clearance before movement and transfer.

Preserve the obstructed link and skip it. Interrupt before contact without refund or transfer; after contact never undo ownership or reset. Extend `display.lua`'s indexed conflict alerts, with a separate localized cause, one warning per affected arm, map focus and an Alt triangle. Inspection identifies the link and obstruction. Clear after the last blockage, including manual unlink. Renew only active alerts. Reschedule only relevant external contacts, gate/power retries, spoilage and recovery; wake adjacent contenders when capacity returns. Stop idle scheduling. Do not poll every wired or built arm.

### Comparable workloads and predicted costs

Use five pivots at x = 0, 12, 24, 36, 48 on y = 0. Explicitly connect them; use ordinary iron chests at (0.5, 2.5) and (48.5, 2.5). Both chest centers and end pivots span 48 tiles. Compare the same stocked/drained endpoints; exclude common chests and external feed, extraction and grid on both sides. Check actual recipes in both editions. Five arms cost 5 × (38 plates + 22 gears × 2) = 410 iron, zero copper, versus 48 × 11.5 = 552 iron in red belts (about 74.3%). Including two 8-iron chests gives 426 versus 568 before external handling. The former 414 iron + 3 copper and exact 75% rule included stations, not this build. Do not reprice arms to match a retired recipe.

Two direct strokes plus four paired exchanges cost 2 × 10 + 4 × 20 = 100 kJ per load, not 80. The pipeline advances one full load per three beats after warm-up. In each 36,000-tick window expect 9,000 then 18,000 plates (15/30 per second), 30/60 MJ (50/100 kW). Keep 10,800 ticks warm-up per tier, align windows to deliveries and verify complete cycles. Six strokes to first delivery plus alignment and window slack fit the existing 96,000-tick run: 2 × (10,800 + 36,000 + 240) + 280 = 94,360 ticks, leaving room for setup. Measure robot copy in parallel with its own force and five arms plus two chests. Count only delivered cargo.

For a direct tank crossing keep the documented 13-tile center spacing and in-range near-edge tiles. One 75-unit batch uses one bucket cycle, 20 kJ, about 0.267 kJ/unit. Over 3,600 steady ticks target 2,250/4,500 units (37.5/75 per second), against ten pipes costing ten iron at matched demand. Pipes need no swing power. Retain the former 50-unit demand as a partial-load control. `brigade-fluid.lua` simulates the schedule in a companion: measure production separately. These figures are predictions, not runs.

## Risks / Trade-offs

- **Older plans have no explicit edges.** Preserve their directed behavior in a compatibility path; never infer links for unrelated fresh arms. Validate the distinction between untagged old plans and fresh construction before retiring recipes.
- **Lookahead races.** A factory can change during travel. No reservation survives contact; refuse stale targets and retry from actual ownership. Congestion is not an obstruction alert.
- **Many candidates.** Bound work to the selected endpoints of due arms and local losers. Measure mixed fan-in/out and stuck lines alongside the straight reference. A passing rate does not prove idle cost.

## Migration Plan

1. Implement and sync `improve-flumes-and-transfer-compatibility` first. Compare its final brigade delta with `Independent direct crane contacts` and `Universal item and liquid buckets` here. Keep its extra port scenarios and `Capability checks across the brigade lifecycle` intact. Its wired splitter scenario is an upgrade case. Reconcile before sync if it changes; never apply the older single-end text last.
2. Back up populated saves. Retain old prototype IDs, stock, recipes disabled for new crafting, old icons, public station buffers, Ctrl+B modes, junction filters/turns, L/R wiring and repair tags. Preserve old direct offsets and live legacy topology including conflict handling. Use versioned tags even on disconnected new plans. Isolate old layout inference to existing or positively identified old plans; old ghost construction can use retained stock, never manufacture free equipment. Prove a safe old-plan path before rollout.
3. Migrate once on configuration change, including disabled saves. Keep paid pairs, reset deadlines, cargo, energy, salvage and fluid recovery. Preserve the old booking's capacity until it settles. Restore listeners without mutating ownership on load. Check repeated upgrades and disabled recovery on copies. Roll back with the matching pre-upgrade save and mod set, not by opening new state in an older build.
