# Design

## Context

See `proposal.md` for the balance goals. These are **before** measurements from `b7f51e9`, mod 0.1.0, Factorio 2.1.25 build 88022, base only. The comparison bundle `transport-benchmarks.zip` contains the companion, `transport-costs.csv`, methodology and selected logs. The values below stand on their own; implementation must not depend on a private artifact path.

| Dedicated installation (one-way tiles) | Iron / copper plates | Useful items/s | Grid kW | kJ/useful item or other input |
|---|---:|---:|---:|---:|
| Brigade, 3 arms + 2 stations (48) | 44 / 3 | 15 | 40 | 2.667 |
| Flume, 52 crates on 208 sections (100) | 277 / 9 | 30 | 60 | 2; 832 water once, 26 wood to build |
| Rail, one shell, 8 coils, paced 50 ore (60) | 1,998.2 / 1,327 | 4.000 | 819.946 | 205.003 |
| Same rail, continuous supply (60) | 1,998.2 / 1,327 | 10.332 | 1,735.294 | 167.946 |
| Rail, 4 coils, 12 tiles/s, 50 ore (60) | 1,567.4 / 959 | 4.132 | 85.455 | 20.680 |
| Same hardware, 18 tiles/s, 200 ore (60) | 1,567.4 / 959 | 30.303 | 425.758 | 14.050 |
| 44 four-item robots, base speed, two ports (60) | 2,035.2 / 1,327 | 4.065 | 846.315 | 208.197 |
| Burner courier, 52-tile lap (24) | 36 / 0 | 0.5625 | 0 | 260 kJ fuel per 12 plates, calculated |
| One saddled biter, nest, trough, two stops (32) | 479.8 / 281.5 | 0.1255 | 0 | 20 pellets per 76 magazines |
| One four-item robot, base speed, one port (32) | 520.8 / 263.5 | 0.1656 | 68.154 | 411.514 |
| Two chambers, 10 plates each way (40) | 806.8 / 480 | 5 combined | 2,000 | 400 |
| 10 four-item robots, speed research 5, one port, four chests (40) | 843 / 458 | 6.019 combined | 544.221 | 90.411 |

Normal quality, direct feed/drain, no stacking or productivity. Count receipts over roughly ten minutes after three minutes of warm-up, not departures; include empty returns and idle port consumption. Grid numbers are net withdrawals over the window, not calorific inputs or exact per-stroke debits. Robot networks are dedicated; an existing port removes 405 iron, 225 copper and 50 kW of idle overhead from marginal cost. Price equipment, not research, fuel stocks, power distribution or external inserters. Report non-plate inputs separately rather than assigning an exchange rate. The measured robot rates bracket demand, not exact matches; meter both sides at equal useful demand for acceptance.

## Goals / Non-Goals

**Goals:** Make the cost of a complete route reproducible. Upgrade existing machines in place where possible. Maintain a single physical owner for freight, and charge for actual work even across outages, upgrades and reloads.

**Non-Goals:** A common transport scheduler, universal price parity at every length, automatic fluid disposal, arbitrary surface links, new postal behavior, or a vanilla rebalance. Unchanged requirements in each canonical spec still apply. The deltas set acceptance targets; recipe splits, new research prices, batch timing, basket and saddle tiers and the absolute chamber bill below are **provisional tuning**, not additional approved limits or measured outcomes.

## Decisions

### 1. Bucket brigade — `mechanical-bucket-brigade`

Price the four 12-tile spans as one researched line. Red belts use 11.5 iron/tile at 30 items/s with no power. The target is 48 × 11.5 × 75% = **414 iron**, not two lines at that price. Example recipes: one arm from 38 iron plates and 22 gears (82 iron); one station from 39 plates, 22 gears and one circuit (84 iron). Three arms and two stations cost 414 iron and 3 copper. Keep the junction based on the arm so it cannot undercut a relay. These parts need no new steel prerequisite.

Retain the existing red/green unlock and follow it with another 50 units of the same packs at 20 s each. In `motion.lua` keep one due queue, but distinguish contact from completion by the booked pair's deadline rather than a global tick modulus. A 10-tick wake covers both 40/20 and 20/10 beat/half-beat timings. Use the same booked duration for animation, contact, reset and recovery. Finish old work before applying the new force cadence. Larger buckets would change partial loads and gates. Four exchanges × two ends × 10 kJ = 80 kJ per 30 plates; the three-beat cycle goes from 2 s to 1 s, projecting 40 → 80 kW with unchanged energy per item.

### 2. Flumes — `hydraulic-flumes`

Keep logistics and fluid handling as entry points. Price the whole 100-tile circuit at 100 × 11.5 × 30% = **345 iron**. One possible whole-craft bill:

| Part | Proposed ingredients | Iron |
|---|---|---:|
| 205 channels | 1 plate makes 2; 103 crafts leave one spare | 103 |
| 52 crates | Existing 26 crafts; also 26 wood | 26 |
| Standard pump | 4 pipes, 20 plates, 38 gears, 4 circuits | 104 |
| Loader and collector | Each 18 plates, 14 gears, 4 circuits | 100 |
| Hookup | 5 pipes and one offshore pump | 12 |

The 12 circuits add 18 copper. Stations and pump account for 204 iron. This intentionally penalizes short loops; long loops amortize the machinery. Charge the water hookup even though the old fixture supplied a pipe directly. Keep each section's four-unit prime, including covered length. Price lubricant separately as a one-time fill, not fuel.

Two sibling technologies after flumes: pump engineering after electric engines (e.g. 100 red/green/chemical units, 30 s; upgrade one standard pump with two electric engine units and four advanced circuits), and lubricant operation after lubricant production (e.g. 100 red/green units, 30 s). Verify the actual prerequisite and science closure in both editions. Making electric engines can require lubricant production, **not** the flume lubricant research, or vice versa.

| Pump / fill | Ticks per tile | Tiles/s | Ticks per full dispatch | Ore/s | Projected kW |
|---|---:|---:|---:|---:|---:|
| Standard / water | 24 | 2.5 | 96 | 30 | 60 |
| Advanced / water | 16 | 3.75 | 64 | 45 | 90 |
| Standard / lubricant | 16 | 3.75 | 64 | 45 | 90 |
| Advanced / lubricant | 12 | 5 | 48 | 60 | 120 |

Use a 48-item ceiling, never beyond one native stack or the existing spoil-safety rules. 208 / 52 = four tiles between crates. At full flow, 48 × 60 / (4 × ticks per tile) gives the table. Do not let a leftover two ore from a 50-stack force repeated tiny dispatches: fill from compatible native stacks in one service where safe, otherwise send the actual partial batch. Use the same dispatch deadline for `cargo.load` on returning boats and fresh launches, without trapping unrelated through traffic. Backed-up empties must not defeat the cadence. Price one paid step at 24 kJ; size motor input for its fastest supported fill. This keeps full-load energy at 2 kJ/item, but the basic trip takes longer.

Replace the fixed 15-tick pulse, interpolation divisor, expiry and 60-tick launch delay together. Track due pumps and moving crates, not all channels. Reuse the flume-owned two-tick wake for even periods; handle old odd deadlines explicitly. Persist the paid edge duration and fraction; never bill twice after a pause. Keep occupancy and covered-path length authoritative.

Remove the pump's water-only port assumption. Validate selected supply before removing actual fluid from the connected pipe segment. Persist species on each paid section, not just the pump, so splitting, merging and pump replacement preserve fill. Reject mixed components. A local pump confirmation rechecks player, pump and current component before discarding **only** section fill, including partially paid and covered sections. Freeze cargo and prevent immediate refill from the old pipe while changing selection; never clear external pipes. No automatic conversion, pumping back or free refill. Preserve intact paths when only a new branch is dry.

### 3. Magnetic rails — `magnetic-freight-rails`

Leave the physical energy unit, 2.4 MJ pulse, 32 kJ catch, masses, limits, kit and unlock intact. Change the electricity conversion in `energy.lua`: cap added motion by floor(8 × available joules / 5), debit ceil(5 × actual addition / 8), offer floor(actual removal / 8) subject to storage. Preserve physical braking even if no credit fits. This is a gameplay price, not a thermodynamic efficiency. Use the same conversion for launch admission, restarts near a catch, and the `gui.lua` route preview. Limit a full pulse to 1.5 MJ drawn and 300 kJ returned. Keep existing buffers in joules, including any previously recovered balance; do not halve old stored charge or overwrite it with a smaller cap. Do not halve acceleration, or cut charges while retaining old regeneration.

Two 57-piece lanes, 106 rails, eight coils, two stations, one shell: four full boosts and four accepted brakes per 50 ore cost (4 × 1,500 + 2 × 162.5 − 4 × 300) / 50 = **102.5 kJ/ore**. Compare to the paced and robot rows. The cheaper 110-rail, four-coil route could approach 10.34 kJ/ore at 12 tiles/s for identical work and exports. Recycling capacity and recharge timing can change actual grid use, so verify individual debits separately. The discount over robots is deliberate; a single 60-tile red belt costs only 690 iron for demand up to 30/s.

### 4. Couriers — `clockwork-couriers`

One burner, beetle, two arrows and two docks cost 36 iron versus 276 for 24 red belts. Keep this early off-grid loop and electronics for the electric winder. Offer three parallel chains: basket 12 → 24 → 48, supplied winding 120 → 60 → 30 ticks with refill 80 → 160 → 320 kW, and range 64 → 128 → 256 tiles. Try 25 automation packs at 15 s for each first tier, then 50 automation/logistic units at 20 s for its successor. Separate paths let early players fix a bottleneck without paying for longer routes.

At 5 kJ/tile, springs store 320/640/1,280 kJ. Preserve the two-spring flywheel ratio, not a fixed 640 kJ ceiling. Apply rate and capacity to the electric helper and burner intake, reserve checks, sleeping threshold, visitor, pass-through, deployment, manual refill, displays and circuit values. At 15-tick burner polls the intake is 20/40/80 kJ. Keep actual fuel and burnt results. Use native per-helper limits if verified; otherwise use predeclared tier-specific private helpers with exact charge transfer. A shorter animation alone cannot increase replenishment. Keep manual timing separate. Snapshot service terms at start, never grant free range on research.

Store full-basket policy separately from a number in settings, GUI, plans and loading. Interpret legacy 12 (indistinguishable from the default) as full and smaller values as explicit. New explicit 12 stays 12. On the example lap, 260 kJ / 48 ≈ 5.42 kJ per plate instead of 21.67; 48 / (52/3 + 2 + 0.5) ≈ 2.42/s with full reserve and no queues. This is a projection, not belt throughput.

### 5. Cargo biters — `domesticated-cargo-biters`

Keep the original oil-era nest and chemical-science saddle upgrade. Try 24 items/120 kg then 48/240 kg, retaining 12 native slots as an independent limit. This fits the reinforced example: 18 magazines × 10 kg + 20 plates × 1 kg = 200 kg in 38 items. No research gate on mixing. Apply count, actual bag weight and available slots together, keeping the solitary overweight exception. Compare the 32-tile service to the one-robot row, not free energy: hatching, feed supply, extra receivers and stock cost resources. Measure pellets through the return, not just the first stop.

Replace the single `w.job` and `w.source` assumption with one ordered round and a cursor. In `market.lua` extend the existing fair first choice at one loader with reachable outstanding demands, bounded by remaining capacity and feeding/return budget. Prefer another eligible stop on the current route over a fresh departure; break ties deterministically. Do not wait for a perfect packing or run a traveling-salesman search. Use cached links and the existing colony-wide backoff. Emergency bypasses batching only.

For explicit service, keep a repeating ordered list at the nest, not individual worker programs. Let the player select linked loaders, receivers and troughs, order stops, and set item, quality and amounts for transfers. Validate assignments and quantities on save and dispatch. Allocate matching prior pickups in pickup order, bounded by actual targets. A named drop is not a standing order to overfill. Keep other nests automatic. Active rounds retain their instructions through edits; subsequent rounds see the new configuration. Copy only internal references through `plans.lua` stamp mapping, leaving incomplete copies visibly inactive.

Reserve supply and demand once per allocation. Recheck at pickup, track actual transferred stack slots and their source, requested destination and remaining quantity. Separate origins even for identical goods; never reconstruct stacks from item names. Reconcile spoilage and release only unrealizable commitments. Preserve existing unsafe-cargo refusals. In `workers.lua` validate the live stop and physical arrival, transfer only its share, update remaining weight and food budget, and advance the cursor once. Skip unavailable drops after crediting any partial delivery, suppress repeated dispatch into the same obstruction, finish other reachable stops, then return by origin. If one return fails, attempt other reachable returns before retaining the unresolved stacks with a map alert. Keep local recovery, death and salvage single-owner. This replaces waiting forever at a full receiver, not normal queue handling.

### 6. Postal service — regression control only

Do not change its files, prices, commissioning, schedules or benchmark. The existing `on-tick.lua` dispatch shares one slot between postal and quantum; removing quantum work must leave postal active. Avoid overwriting other methods' `on_nth_tick` periods or registering a second owner for shared blueprint and lifecycle events.

### 7. Quantum exchange — `quantum-exchange-chambers`

Keep the local mid-game unlock. In `quantum-exchange/exchange.lua` replace only the distance × sum-of-masses base with half a constant pair price. Keep the unrounded equilibrium test, piecewise factor, endpoint quality discount and rounding, independent funding, excess credit, 180-tick synchronization, rearm and live atomic transfer. Equal coordinates on different planets must work. Try **8 MJ total** at balance: 4 MJ per end, 12 MJ per end at 90%. With 1 MW inputs from empty, ideal first trades take 7 or 15 s including synchronization, not the steady cycle time. The latter requires credit above the 10 MJ capacitor. At 20 useful plates per balanced trade the trial bill is 400 kJ/plate; exclude ballast from deliveries. Opposing 40-tile red belts cost 920 iron total, need no reciprocal load or electricity, and cannot span planets.

Add a Space Age-only child of quantum exchange and electromagnetic science (try 200 × 30 s, local packs plus space and electromagnetic science). No new chamber or interplanetary premium. Key local groups by force, surface and frequency; planetary groups by force and frequency in a distinct namespace. Require explicit selection, research and two distinct real planets, not coordinates, surface names or platforms. Revalidate mode, force, eligibility and entity identity at commit. A third member interferes within scope. Treat mode changes as retunes; isolate locked copied settings until explicitly eligible, never silently reinterpret them as local. Keep GUI authority local to the operated endpoint; partner data only through the existing outputs. On loss, clear stale readings at the next sample, invalidate attempts and keep physical cargo and charge local.

## Risks / Trade-offs

- **Fast motion can conceal a missed transfer** → synchronize bucket contact, flume load and returning empties to actual custody. Distinguish the advanced pump by a visible drive mechanism, not recoloring. Keep route tiles quiet; show mixed loads on the saddle and details on inspection. Retain rail flashes, winding motion and chamber synchronization. Check uncaptioned idle and working routes beside vanilla equipment at normal zoom with Alt off, then routing cues separately. Obtain visual approval before integrating each changed design.
- **Native fluid ports, electric helpers and cross-surface stack movement need runtime proof** → gate dependent work on the focused tests in `tasks.md`. Do not fake transfers, discard stored energy or weaken the tests to proceed.
- **More stops and faster callbacks can scale poorly** → wake due work only, share route failures, rebuild affected topology on edits, and retire unused handlers. Compare each method absent, enabled but unbuilt, idle and active on the same factory. Investigate reproducible idle increases beyond baseline variation.
- **Flat chamber cost rewards large balanced shipments; rails reward slow heavy shuttles** → publish measured light, bulk and metered outcomes beside the representative cases, without silently adding a mass or planet surcharge.

## Migration Plan

1. Preserve a populated pre-change save and its exact mod ZIP per edition. Use the existing configuration-change path for idempotent conversion, including disabled methods; `on_load` only restores runtime bindings. Retain prototype identities and startup switches. Existing research stays earned; new unlocks are not free.
2. Preserve booked brigade timings, mark existing positive flume fills as water and existing pumps as standard, retain old 15-tick paid edges and carried batches, and keep rail motion and stored joules. Preserve courier charge, old in-progress timers and loader semantics described above. Convert a live biter job to one allocation backed by the actual bag and old reservations; no new pickup. Leave old chambers local; recompute pending bills on the next live check with the same pair's genuine funds, never replay a completed transfer.
3. Test migration separately from ordinary cold reload, disable/re-enable and recovery. Never copy live freight, payment, research or reservations through a blueprint. If conversion or verification fails, stop and restore the matching pre-upgrade save and ZIP together; do not downgrade a newly saved world in place.
