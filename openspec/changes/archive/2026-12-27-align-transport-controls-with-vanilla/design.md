# Design

## Context

In 0.1.3, `item-contact.lua` resolves a live public port. Both `hydraulic-flumes/cargo.lua` and `mechanical-bucket-brigade/contact.lua` can transfer into the ingredient inventory until physically full. On 2.1.25 a direct transfer probe with copper cable stopped at 104 plates in base and 120 in Space Age. These are capacity observations, **not** demand thresholds. The other five methods exchange cargo through their own stations or vehicles.

The pump body is a storage tank. `cargo.reserve` already provides a separate four-slot filtered container for inserters, but `gui.lua` closes the native view and searches for the first stack to move. The brigade has two control paths: `window.lua` edits the current crane; `gui.lua` also serves obsolete machinery.

## Goals / Non-Goals

Keep one owner for every stack and one meaning for each setting whether or not a player is looking. Use Factorio's inventory operations and familiar entity windows. Do not invent a general GUI framework, change recipes, simulate a logistics network, expose private holds, add adjustable hand sizes or reroute deliveries in progress. This is not a new transport tier.

## Decisions

### Demand admits one physical load

Keep role/permission checks in the shared contact path. Separate a selectable port from one ready to accept the current ingredient. Prefer an engine check only if it matches an actual vanilla inserter deciding to start work on an equivalent machine. Otherwise test a local calculation using the selected recipe, ingredient amount and quality, overload settings and effective crafting speed. Do not equate `can_insert`, stack size, maximum hand capacity or spare space with demand. Before adopting either approach, bracket the last accepting and first refusing amounts with a real, powered, empty-hand inserter and a controlled machine snapshot in both editions. Compare decisions, not final overshoot. Include fast machines, different recipes, output blockage and automatic furnace startup. Stop for review if neither approach matches.

Check on the channel's existing arrival event. For arms check during one-hop destination choice (including before external pickup), booking and again at actual contact. If another carrier satisfied demand during a paid swing, finish the motion without a second debit, delivery or turn advance. Observe earlier writes within the same tick, never cache a tick-wide permission. With demand, issue one native transfer of the actual remaining stack. A steel crate can put 96 plates into a nearly supplied machine, not just the shortfall. This favors bulk throughput over fair sharing. Refusal leaves the load available downstream or on a later pass. Storage, finished outputs, fluids and peer exchanges have no new demand cap.

### Native stock first

Try opening the existing reserve as the native inventory with the pump's relative controls, mapping the window back to its owning pump. Preserve the tank, both lateral inlets, reach checks, manual targeting, drainage, fluid selection, status, preview and explicit flush confirmation. Test ordinary click, split, drag, shift transfers, inserter access, full inventory and fast replacement. Confirm a player cannot use the helper to escape reach. If the private container cannot support that view, test a public filtered container as the pump face with private fluid hardware; require the same placement, plumbing, upgrade, wire, blueprint, recovery and inventory checks. Stop if neither works. Do not ship a mirrored inventory, fake slots or two ways to deposit.

Treat the two wood and two steel filters as editable defaults. Use the existing crate capacity table to recognize stock by item name, not slot or filter. Count only crates and launch the first one in slot order. Leave other stacks in place for retrieval and include them in normal recovery. If no slot can accept a returning crate, keep it afloat.

### Wires change behavior, not just layout

Use one external-connection decision for GUI and simulation. Inspect real red and green links separately, exclude owned script outputs and ghosts, retain research gates. `quantum-exchange/io.lua` already distinguishes its output helper. Do not infer connection from a nonzero signal, an allocated connector or research alone. Verify the last wire cut, including by another player with the window open. On disconnect suspend circuit options, restore manual values and clear output; on reconnect use current signals. Preserve saved choices separately, including on copy and robot placement. Do not expose a second native control that competes with the custom one. Prefer existing event handlers, open-window refresh and scheduled endpoint checks over polling all buildings. Verify wake-up on connection changes even when nobody has the GUI open.

Start pumps with manual target and the familiar T input and C/E/L outputs. Preserve existing reports by default. Allow independent target override, Read fleet statistics and Read cargo contents. Reuse the settled fleet ledger and per-color outputs. Reject ambiguous active mappings visibly before commit, including a target or statistic overlapping enabled item reports; leave the last valid mapping intact. Do not forward input between colors. Changes to mappings or connectivity must refresh even with no crate movement.

### Commit complete edits, not keystrokes

Use the existing per-method validation and dispatch. Commit toggles, choices, completed selections and valid row operations directly. Commit typed values on completion (Enter or focus transfer), not each numeric prefix. Preserve the last valid setting on incomplete/invalid input and explain rejection beside the field. Keep focus during unrelated refreshes. Validate the specific window, actor, scope, revision and target again at commit; resync stale views rather than writing their entire forms. Keep explicit actions such as Create, Retrieve, Retry, Predict and confirmed Flush; none is a settings commit.

| Method | Window and behavior to preserve |
| --- | --- |
| Flumes | Pump reserve with player inventory, channel Pass/Take/Put and five manual slots, separate connected side panel. Sluice routing stays automatic without S. |
| Brigade | Each world click commits both ends or neither. Escape returns to the same arm, not an unsaved draft. Preserve selection guides and cursor restoration. |
| Couriers | Native station stocks; Ctrl+Shift+G and ordinary open agree. Split local winder choice from circuit command override. Do not count helper wires as research-qualified connections. |
| Cargo biters | Keep the link tool. Assemble incomplete stops locally until a valid ordered route exists; a partial row must not erase a working round. Keep manual disable outside the circuit group. |
| Postal | Post stock is public; rack slots are retrieval-only. Keep the fluid-wagon companion, vehicle route, shortcut manager, surface context and address identity. Toggle one route member rather than saving a stale list. |
| Magnetic | Ctrl+Shift+M still reaches coils, switches and recovery. Reject unsafe station edits while docked or locked; predictor inputs remain hypothetical. Keep native station readings. |
| Quantum | Complete the frequency before pairing; preserve leading zeroes, planetary locks, consent, readiness and rearm. Keep local/partner output selection separate from local thresholds. |

### One larger arm, same economics

Keep `tg-brigade-crane`. Resize its physical footprint, selection, original Blender base, wire points, shadows, clearance and guides together. Measure building tile centers and peer pivots from the unchanged pivot, not the edge. Refit the moving boom and bucket for short and diagonal contacts. Use ordinary chests and explicit links, not hidden equivalents of removed stations or junctions. Preserve on-demand scheduling, obstruction alerts, paid work, item and liquid recovery.

A 48-tile line at 0/12/24/36/48 costs 5 × (38 plates + 22 gears × 2) = 410 iron versus 552 for 48 red belts before productivity. Place the two shared chests equally offset sideways from the end pivots, outside the new bases, so their separation stays 48. Report storage, external inserters and grid separately. A load costs (1 pickup + 4 × 2 peer strokes + 1 delivery) × 10 = 100 kJ. At 30 items every 120/60 ticks that is 15/30 items per second and 50/100 kW; a 75-unit fluid load at the same cadence gives 37.5/75 units per second. These are targets, not new measurements. The red/green unlock and speed research still buy a way across a busy corridor, now at a higher space cost. A belt wins on narrow ground. No pump pricing change: keep the complete 100-tile wooden water loop comparison of 345 versus 1,150 iron, including the return path and reporting water separately.

## Risks / Trade-offs

- [Invisible automation or accidental dispatch] → distinguish wired silence from disconnect, test actual output networks, and retain manual restrictions. Document that removing the last wire can resume service.
- [Moving cargo during an edit] → revalidate ownership at contact, preserve reservations and successful turns, and check reload either side of payment and transfer.
- [Misleading benchmarks] → replace obsolete endpoints in candidate fixtures, not the workloads. Measure actual deliveries, power and update costs against matched controls; never use historical station measurements as crane results.

## Migration Plan

Warn before installation: back up the map and matching ZIP, drain and reclaim freight, dismantle affected arms and retired devices, and rebuild plans with current parts. No automatic conversion, legacy routing or repair path for removed IDs or guarantee that a crowded 2×2 site can expand. Do not bulldoze neighbors. Keep unrelated upgrades and supported channel, crate, payment and salvage state intact. Load a copy first; rollback restores both old ZIP and untouched backup, not a resaved downgraded map. Reconcile the older open deltas against current canonical headings before syncing this change; their old station and Apply scenarios are not acceptance criteria for this release.
