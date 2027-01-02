# Design

## Context

The new decision is how far to let a productive district spread (see proposal.md). Factorio Mod Portal comparisons: Automatic Logistic Chests (`automatic-logistic-chests`) configures requests and inserter conditions; Auto Feeder (Lazy Logistics, `ore-feeder`) distributes from specialized feeders. Here the player's ordinary buildings are the network, and a working production line can support a second one. No imported assets or runtime dependency.

`transportation-galore/control.lua` composes methods and dispatches blueprint serialization. `item-contact.lua` distinguishes public ports from aliased inventory numbers. `item-demand.lua` answers a yes/no question before a whole brigade or flume load; it does not calculate this method's batch. `mechanical-bucket-brigade/contact.lua` distinguishes tanks, inputs, outputs and temperature bounds. Neither a whole bucket nor an unprimed furnace is a valid organism demand rule.

## Goals / Non-Goals

**Goals:** Make the ordinary loop run on placement. Fund expansion through useful deliveries, without tracking craft progress or changing recipe prototypes. Keep handoffs synchronous and cargo out of the core through wiring, recipe, ownership and save changes.

**Non-Goals:** No production planner, automatic recipe selection, recall of a furnace's previous recipe, fuel service, storage balancing, final-output collection, configurable routes, immunity tool, extra power source or player transport. No changes to other methods' batch rules or existing vanilla buildings.

## Decisions

### One owner, two kinds of connection

Register one `tg-` core and group its method under `transportation-galore/factory-organism/`. Existing equipment cannot hold a territory, account for metabolism or expose its controls. Do not add a player-built relay, feeder, receiver or vessel. Compose existing filtered events and lifecycle/blueprint callbacks without displacing another method's handlers or silently broadening their filters. Check method inventories in settings, data, locale, mod description, research fixtures and `tests/transport-benchmark.lua`.

Maintain a core-local set and a reverse owner index keyed by live identity, partitioned by surface and force. Discover real public storage and crafting buildings independently of current stock or recipe. Use capability checks, not arbitrary inventories or every building with fluid. Index nearby opportunities at placement, frontier changes and local build/removal events. Track live invalidation, movement, force changes, clones, ghost revival and surface removal. Reconcile only the affected neighborhood; do not rediscover a factory every second.

At each new choice rank reachable unowned targets by storage before machines, then shortest straight center distance from any member or the core, then stable target and origin IDs. Measure inclusive Euclidean reach before rounding. Design convention: pay one point per tile begun (round up the final fraction), advance at the researched rate along the straight measure, and preserve partially paid progress through stops. Do not prepay the link. A new candidate does not displace a valid growing tip. No ownership until arrival; process simultaneous arrivals by stable core ID. Losing a race, origin or target cancels that growth without refund, inherited progress or permanent claim. Wake the next choice on release. No passive rescue: planting among storage alone can be fatal.

All owned neighbors within reach are implicitly adjacent, independent of how they joined. A deletion triggers a reachability check from the core before another transfer, reward or claim. Release the unreachable component in full, even during dormancy. A replacement is a new identity. A construction mark suspends affected contacts and new claims; actual loss cuts territory. Cancellation restores eligible contacts without replay. A marked core suspends service until cancellation or removal.

Keep rendered links separate. During spare growth time, draw redundant links between already adjacent members, one at a time, favoring useful alternate paths rather than painting a complete graph. Yield to actual expansion. These visuals cost no points, grant no performance bonus, do not claim new members and never gate reachability. This avoids making survival depend on render timing.

### Two balances and one shared rate

Use the quantity accepted at a single handoff, never a recipe price, output count change or completion event. One unit of traffic is one item or 100 fluid units. Every delivery consumes its full traffic from the shared rate. Chest and tank deliveries also require and consume that much reserve. They earn nothing. For a finished machine output entering another machine’s current input, settle cost and reward together: pay 4.4 transfer points gross and one growth point per eligible traffic unit. This keeps the science cell’s original surplus. Scale fluid amounts proportionally. Preserve fractions, cap the final balances at 10,000 transfer and 200 growth and discard overflow immediately.

Determine the eligible share at handoff. For the matching product and ingredient, take the smaller share counted by statistics: `max(0, 1 − ignored_by_stats / amount)`. A missing exclusion counts in full. Apply this proportion to the accepted quantity, not once per stack or pass. For variable yields use the guaranteed minimum; for indistinguishable duplicate product entries use the least eligible share. Only matching lines apply: ordinary byproducts remain eligible. Old output with no matching live product keeps its output role and the receiving ingredient restriction. Do not retain recipe history or alter vanilla statistics.

A direct output handoff can fund itself at zero reserve only if its own gross reward covers its cost. Otherwise require the shortfall from reserves before moving anything. A water barrel round trip costs 2.5 transfer points (two items and 50 water) and earns nothing. Limit it by demand, available product, capacity and remaining rate, never by projected future production. Apply credit only after native acceptance, including return of refused fluid. No provisional points, negative balance or bandwidth refund. A later storage handoff may spend settled income. A core with only storage traffic starves; connect a producer and consumer, then supply the producer conventionally if needed. Letting a belt take all its output defeats recovery.

Source role is decisive. A bonus product, old output or product made with external inputs earns exactly like any other when delivered, not when produced. Recheck the live output inventory or unambiguous output fluid port, not the current source recipe’s price. Crossing a chest or tank breaks the reward path. Never pay for input stock, ejected items, an inserter pickup, a cosmetic pulse or an attempted transfer. No machine production polling. Count distinct receiving machines with accepted cargo during the last completed pass; replace the count even on an empty pass, clear on suspension and preserve it on cold reload.

**Feasibility gate.** Exercise actual storage and machine sources with independent before/after ledgers in both editions. Check gross rate, net reserves, caps, partial acceptance, refusal, zero-reserve recovery and cold retry. See `probes.md` for the superseded observation experiment. Do not revive production sampling to calculate income or circuit output.

Run dispatch on a runtime-global simulation-time interval (default one second). Integrate researched points/second over enabled time only. Expire unused rate at a pass, not saved points. No extra per-cycle cap, dormant catch-up, instant pass on a settings change or retroactive research. Preserve the elapsed enabled share when changing interval; respect minimum spacing. Longer intervals reduce visits but native input buffers can still cause starvation. Tip motion and permission changes must not wait for a delivery pass.

Use the same 32-machine factory in each edition at both delivery intervals. Idle means the method is enabled but no core is placed. Run no recurring organism simulation in that state, including after the last core is removed. Allow at most 0.01 ms/tick additional mean whole-update time over startup-disabled. Report the cost of a placed, settled core without stock, blocked inputs and active deliveries separately, including baseline variation and peaks.

### Demand and handoff

Keep a persistent consumer turn and separate source turns per ingredient identity and priority class. Visit each eligible consumer once before repeating, resume after the last served consumer across passes, and rotate the starting ingredient when a budget cuts a turn short. No advance for an entirely refused transfer. Skip blocked candidates within the scan; stop after a whole round with no progress. If a fraction cannot buy an item, try eligible fluid without letting cheap traffic permanently bypass an affordable item. Maintain fair order across removals and joins.

For each current ingredient, offer at most one craft's quantity across all sources this turn, bounded by live shortfall, available stock, capacity, shared rate and the reserve needed for any net cost. Use inserter-like demand, including quality, speed, output backpressure and existing stock. For fluids target one craft of buffered input subject to native port capacity and temperature; do not fill a whole connected pipe system. Partial ingredients are useful. Try compatible finished outputs before storage even when the nearest chest is full. A finished item remains a source without a selected input recipe. Do not use the same physical inventory or fluid segment as both ends. Linked storage counts as one actual stock, not independent copies; ownership is of buildings, not a way to lock out vanilla access.

Revalidate both identities, membership, automation permissions, selected recipe, quality, slot restrictions, fluid direction and room at commit. A source owns everything until a synchronous native handoff; after it, only the receiver owns the accepted amount. No trips, persistent reservations, overflow, or visual replay. Favor bounded native stack-to-stack transfers after verifying the exact input slot; never recreate a stack from its name. For fluids, prove a bounded, indexed withdrawal and addition with immediate return of every unaccepted unit to the same source, preserving heat. Reject ambiguous/shared paths before mutation. Verify partial acceptance and rollback on 2.1.25 before relying on them; if the native path cannot conserve every remainder, stop rather than ship a lossy fallback. Share only proven common predicates, retaining existing public helper contracts and testing their brigade and flume callers.

### Controls, scheduling and recovery

Use the core's entity window, not a new shortcut. Selecting recipes stays in the original machine window. Show live status, balances, counts and the current target without switches. The unwired core runs and grows automatically. Native hover status explains starvation, lost authorization or suspension; normal congestion waits quietly. Show reach on placement and membership on selection, not permanent world text. Warn that ordinary chests are eligible and that mining kills the organism. Use native deconstruction and salvage, not a new reset action.

Follow `docs/transport-controls.md`: compare the wired roboport panel, inserter gate and arithmetic right operand. Only the circuit panel offers Enable if and Grow if. A failed enable condition stops both activities. A failed growth condition alone preserves service and income. Disconnecting the last external wire immediately bypasses both conditions but retains their configuration. Start wired with gates and reporting opt-in. Use five distinct, named readings with whole points rounded down for integer signals only. Count storage buildings once, not ports; report distinct machines served last pass, not machines making progress. Distinguish real external wiring from any internal helper. Keep output from driving input inadvertently. Verify actual red/green delivery and disconnection, not just GUI state. Prefer native circuit support; justify any invisible interface only if required for a working input/output pair.

| Wait | What wakes it |
| --- | --- |
| No candidate or severed frontier | Nearby build, revival, movement, territory release or force change |
| Growth or transfer exhaustion | A net-positive machine-output delivery replenishes both balances. Keep checking for such demand at dispatch even with empty reserves. |
| No legal ingredient or no capacity | Bounded local endpoint observation at service time, including equal-count quality, recipe, filter, temperature and power changes |
| Circuit or deconstruction hold | Condition edit, live network/connection change or cancellation; check safety before resuming |
| Research or interval change | Recalculate future pace and deadlines without resetting the cursor or the active tip |

Stagger independent cores. Retire empty work queues and tick handlers; use narrow observation where native events cannot signal a change. Do not scan unrelated or dormant territory for cargo. Keep authoritative counters, turns, deadlines and tip state in synchronized storage. Restore subscriptions on load without mutating saved state there. Reconstruct only disposable visuals. Test a real cold restart and late join against uninterrupted play.

### Tested tuning and comparison

The tested 3×3 core costs 10 raw fish, 20 wood, 10 electronic circuits and 5 gears in 15 seconds. Mining returns only the 5 gears. No power, food port or ongoing organic upkeep. See `docs/transport-balance.md` for measured startup, production, energy and shared capacity. Later bots can stock a boundary chest or remove products; use them instead for explicit isolation and long jumps.

| Force research | Tested progression | Science |
| --- | --- | --- |
| Factory organism | 30 points/s, 1 tile/s | automation + logistic |
| Accelerated metabolism | 60, 120, 240 points/s | same, then add chemical, then production |
| Accelerated growth | 2, 4 tiles/s | automation + logistic, then add chemical |

**Matched science cell.** Relative tile centers: iron chest (0,0), gear assembler (10,0), automation science assembler (14,0), copper chest (17,0). Both use two powered assembling machine 1s, an output inserter (14,2), output chest (14,3), the same three ordinary chests total and an existing grid covering all arms. No path blockers, modules, extra supply, carriers or return trips. Keep endpoints and demand fixed. Compare the following additions using base 2.1.25 `prototypes/recipe.lua` and `entity/entities.lua`, before productivity:

| | Conventional line | Organism |
| --- | --- | --- |
| Distribution | Yellow inserters at x=1,8,12,16 on y=0; yellow belts x=2 through 7; direct gear and copper insertion | One core at (4,3); no transport tiles or wires |
| Extra occupied tiles | 10 | 9, but needs a single clear square |
| Incremental materials | 25 iron, 6 copper plates | 20 iron, 15 copper plates plus fish and wood |
| Incremental electricity | At least 1.6 kW drain plus arm movement, at least 16 kJ/pack at target | 0 kW and 0 kJ/pack; crafting and final extraction still draw power |
| Start | First inserter swings and belt transit; measure first craft | Storage spans cost 5, 10, 5 then machine spans 3, 4: 27 growth points. The diagonal costs five but takes 255 ticks. At one tile/s the full chain takes 26.25 s plus dispatch and crafting. |

One science craft takes 5 / 0.5 = 10 seconds. Target six packs/minute after warm-up. Two iron, one gear and one copper moved per pack require 0.4 points/s and earn 4.4 transfer points and one growth point solely from the accepted gear. The initial and final bandwidth ceilings for pure item traffic are 30 and 240 items/s, not the throughput of this demand-limited cell. For fluids the equivalent ceilings are 3,000 and 24,000 units/s before demand and capacity.

**Matched battery cell.** Align one tank outlet and one plant acid inlet across seven free tiles. Use the same powered plant, full acid tank, iron and copper supplied by conventional inserters and ordinary output extraction. Keep the solid supply chests outside the territory using existing belts; count those common feeds equally. At unit crafting speed, one battery every four seconds needs 20 acid per craft (5 units/s). Seven pipes cost seven iron, occupy seven tiles and draw no power. A dedicated core costs the full bill above and spends 0.05 points/s on acid on average, also at zero transport watts. If the tank and plant join an existing territory instead, incremental hardware is zero. Compare first arrival after filling the pipe with growth plus the next dispatch; a dedicated pipe wins when the aisle is available and the organism is busy. Tank acid earns nothing. Replace the tank with an acid plant to test direct supply: 20 units earn 0.88 transfer and 0.2 growth, at a cost of 0.2 rate and transfer points.

Measure first useful delivery, sustained completed packs and batteries, backlog, actual grid deltas and kJ/useful item over equal steady windows. Report common equipment separately. Compare against a compact direct-insertion layout when free to move endpoints. Add a competing recipe until the shared rate binds; pause growth or split ahead of time to contain demand. At fixed reach longer chains cost establishment time but no extra charge per handoff.

### Visible behavior

Create original editable Blender sources outside the package. A pulsing organ strains against an open steel incubation frame. Vary neighboring tendrils automatically with different silhouettes, forks and subsidiary veins. Keep the chosen shape stable across activity changes and reload. Branching contact marks spread around the corners of a building’s foundation, with thinner rootlets beneath the hardware. Preserve vanilla animation, orientation and character visibility. No text, permanent arrows, collision or pathfinding.

Show activity, not individual shipments. After a successful pass the participating branches pulse in place at a steady cadence, independent of cargo, volume and dispatch interval. The whole branch swells and relaxes together. Do not restart the beat per delivery, move a highlight along a link, draw item icons or distinguish item and fluid traffic. Use the existing dispatch result rather than observing production.

Leave idle branches still and red, including when a receiver is full. When depleted reserves prevent otherwise possible service, stop the pulse on affected branches and slowly turn the red tissue rotten black. Preserve opacity, fibers and contact marks. Restore the healthy color and pulse when service resumes. A zero balance alone is not starvation: a self-funding handoff can still work. Keep dormancy, the single growing tip and severance distinct. Review the normal-zoom idle, working and starving states separately from UI and research art before integration.

## Risks / Trade-offs

- **Territorial surprise or starvation** → Show reach and cost before planting. Six 16-tile storage spans leave four growth points. With no connected producer the next tip can stall indefinitely. Do not grant a hidden reserve or protected chest.
- **False credit from redirected goods** → Test same-count substitutions, recipe changes, partial rollback, a bypass inserter and a full receiver. Compare source and receiver deltas with the actual charge.
- **Large networks or synchronized spikes** → Compare no-core, settled idle, blocked and active cases with a disabled baseline, including peak work at longer intervals. Index dirty neighborhoods and group cosmetic pulses, never drop deliveries for appearance.
- **Removal exploits** → Test mining, robot removal, undo, ghosts, cloning and startup disablement. A blueprint cannot restore a paid tip, old territory or a free core.

## Migration Plan

Add the method independently; do not convert old machines or plans. On existing forces reconcile research and unlocks without seeding territory. Before changing versions back up the save and matching ZIP. To retire a living installation, disable the core, let conventional logistics drain the buildings if desired, then mine for partial salvage. Startup disablement suspends existing cores without removing vanilla stock; revalidate before resuming, without retrospective credit. To roll back, restore the original save and ZIP together, not a downgraded populated save.
