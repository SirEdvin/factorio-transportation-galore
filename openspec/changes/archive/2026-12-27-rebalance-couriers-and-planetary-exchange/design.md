# Design

## Context

`clockwork-couriers/traffic.lua` assumes 20 ticks per walking tile in both `step` and hand-wind retracing, and ten per flight tile in `admit`. `depart` checks placement, but a failed check does not tell it whether a character or a cliff is in the way. A failed swept check during walking currently folds the beetle too. These paths share occupancy, reservations, animation and cargo accounting.

`quantum-exchange/control.lua` rebuilds groups on retuning. `exchange.lua` already separates observed requests, charge, the pair's 180-tick deadline and the final inventory swap. `io.lua` emits the success pulse; `gui.lua` refreshes open panels. See proposal.md for the two gameplay problems.

## Goals / Non-Goals

**Goals:** Change travel without changing route decisions or granting energy. Limit repeated interplanetary deliveries without delaying the first or locking the inventory. Keep all time in simulation ticks and all cargo in its existing owner.

**Non-Goals:** No new technology, faster service, larger basket, automatic demand routing, idle parking, global planetary quota, extra energy tariff, new circuit signals, legacy conversion or general performance work. Do not edit the five unrelated methods.

## Decisions

### Use the existing springs, not another upgrade path

Map the force's existing range tiers to 4/6/8 walking and 8/12/16 jumping tiles/s. Basket and winding upgrades remain independent. Sample the tier when admitting a leg; finish that tile or whole jump at the booked speed. Keep current charge and the existing 5 kJ completed walk / 10 kJ per jump tile prepaid rules. This preserves range, not fuel consumption per minute.

Track elapsed motion in integer quarter-ticks: walking durations 60/40/30 units per tile, flight 30/20/15. Allocate whole ticks from cumulative movement time, carrying the fractional remainder between legs, not rounding every tile up. No credit for waiting or service. Clamp interpolation at each tile center; never skip a plate or check. Save the booked duration, progress and fraction with the beetle. Apply the same geometry to retracing a partial tile, sprite motion, basket position and flight shadow. Commit fractional progress only once; a cancelled leg cannot grant a free step. This avoids turning 8 tiles/s into 7.5 through repeated rounding.

### Yield to traffic without solving the route

Keep grid ownership and fair junction arbitration first. At departure, a prospective landing, the required exit and during swept walking, distinguish a live character, road vehicle or ground rolling stock from static obstructions. Inspect the actual blocking area on failure, not a radius around every beetle. A stopped car is still temporary. A permanent obstruction still needs a legal jump or causes breakdown; do not jump over traffic or bypass a route instruction. Retain the existing safe abort/recovery for an already airborne beetle whose landing becomes unsafe. Do not suspend a beetle in midair or make it immune to trains.

Reuse the slow waiting queue and normal wake path. Before admission, hold no new reservation or charge. Mid-step, retain the exact position, current and destination claims, accepted turn and basket. Guard rotation and hand winding against redirecting a committed partial leg. Revalidate on wake, restore moving state, and release claims through the usual arrival, removal and cancellation paths. Followers keep queue order. Never turn a temporary wait into a fault just because time passes. A route with no demand still runs; use existing stock readout, decider and gated junction to hold departures deliberately.

### Keep the recharge deadline on the installed chamber

After `cargo.exchange` succeeds and the pair is debited, record the same absolute expiry on both participating nodes: success tick + 18,000. Only planetary swaps write it. A frequency timer could be bypassed by retuning and would penalize unrelated machines. A longer spin would delay urgent first deliveries. The deadline is distinct from charge, the synchronization deadline and the request latch.

Continue observing each request, including false samples during recharge. Preserve the existing A/B request-readiness meaning and F electrical funding report; neither means that synchronization has begun. Allow normal precharging, inventory changes and spoilage. Gate **starting** a planetary spin on both expiries, not just committing it. Revalidate the live pair as usual. On the same uninterrupted frequency the 18-tick sampling period divides 18,000 exactly. If success was at T, the earliest new spin is T+18,000 and the earliest new swap T+18,180. A different sampling phase waits until the first eligible sample. Never infer a pulse from expiry.

Assumptions: elapsed simulation time counts while unpowered, unpaired, in local mode or disabled; pausing the simulation does not. Re-enable still requires fresh readiness. Settings paste, wiring, quality, research changes, re-pairing and local trades never change the timestamp. A newly built chamber starts fresh; mining ends that installed endpoint's lifetime, not its partner's. No identity tracking through item stacks or blueprints.

Show a localized remaining minutes:seconds value, rounded up, in the existing planetary panel during the wait. Distinguish own wait from a valid partner's wait and show which one limits the next swap. Preserve unavailable/invalid status and never show stale partner information. Refresh in place without touching text input, focus or the native stock pane. Keep the existing energy bar, hover status, wire visibility and success animation. No world text, extra shortcut or countdown handler.

### Compare useful routes, not just top speed

Planning estimates below assume 60 ticks/s, normal quality, no congestion and ready supplies. They are not engine measurements.

- **Early defense:** one loader at x=0, three pass-through stops at x=24, 48, 80 targeting four magazines each. Turn south at the last stop, return west two tiles below via two arrows and a burner, then north to the loader. A 164-tile lap fits the starter spring. One beetle, four docks, one burner and two arrows cost 48 iron equivalent versus 120 for 80 yellow belts alone. Use the same ammo source, three operating turrets and four transfer inserters on both sides; count actual fuel supply, stock buffers, feeds and any extra handling in the measured bill. Courier hardware occupies seven fixed tiles plus the carrier and needs two traversable lanes, not a paved strip. Loaded from the ready loader, the third drop finishes in 24 s; refill all three every 47 s at 820 kJ/lap (15.32 magazines/min, 17.45 kW, 68.33 kJ/useful magazine). Satisfied stops save service time, not walking fuel. The belt costs more line material but has no return trip or line fuel and handles sustained heavy fire better. Later robots remove the need to lay out turns and crossings.
- **Repeatable rate check:** keep `courier-rate`'s 24-tile separation, 52-tile lap, two turns, return winder, 36 iron, 200 measured laps and 13 coal. With all paths at equal tiers, lap ticks are 52 × 60 / speed + 120 dock ticks + 120/60/30 winding ticks respectively: 1,020 / 700 / 540. At 12/24/48 plates that predicts 0.706/2.057/5.333 plates/s, 15.29/22.29/28.89 kW and 21.67/10.83/5.42 kJ per plate. Direct feed is a timing control, not the defense comparison.
- **Established planets:** compare sending the same batch of valuable components to a consuming factory with the next available scheduled platform. Two powered 3×3 chambers require 90 steel, 200 cable, 10 electric engines, six accumulators and eight processing units, plus handling and optional rearm circuits. Ninety 10 kg counterweights per side add 180 steel but let 100 kg go one way at the 90% threshold. For that full payload, 24 MJ per 303 s gives at most 19.8 useful kg/min at about 79.2 kW average before handling. Balanced useful return cargo costs 8 MJ per pair instead. Measure actual batch weight, slot limits, recharge, grid draw and reset time. Compare against marginal dispatch on an existing route, not a fictitious dedicated platform for each order: count silo, rocket parts, platform capacity and fuel, landing pad, buffering, inserters, return schedule and shared costs separately. A ready chamber can answer a missed departure in three seconds; a platform already en route or consolidating bulk can win the next order. The electromagnetic science prerequisite keeps this a choice after space logistics exists.

## Risks / Trade-offs

- Fractional steps and faster arrivals can miss old fixed-tick witnesses → compare complete trips, snapshots, charge and reservations, not just final item counts. Recheck mixed-factory output rather than changing the workload.
- A parked car can hold a queue indefinitely → show a waiting reason and let the player clear the road. Keep permanent fault alerts distinct.
- Parallel chambers or rebuilding both ends can increase throughput → document the installed-endpoint limit and setup cost; do not introduce a force-wide lock.
- A second timer can look like missing electrical charge → show time separately from MJ and from request reset, including at narrow UI scale.

## Migration Plan

No old-layout or save conversion. Document the changed travel and dispatch cadence, advise draining and rebuilding incompatible setups and retiming player circuits. Test current-version reload and startup switches on copies. Roll back with an untouched save and its matching package.
