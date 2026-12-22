# Rebalance transportation methods

## Why

A 48-tile brigade costs 44 iron for half a red belt’s throughput, while a 100-tile flume already matches a red belt for 277 iron. Give players meaningful choices about where to invest in equipment, research and return trips instead of simply making every carrier faster.

## What Changes

- **1. Bucket brigade:** Price one overhead line at 75% of the reference red belt for its final capacity. Research raises 15 to 30 items/s in place. Cross a congested bus without digging; belts still win on continuous unpowered movement.
- **2. Flumes:** Spend 30% of the reference belt’s iron mainly at pumps and stations. Float larger batches more slowly. Independently upgrade the pump or flush and change fluid for 45 items/s; combine both for 60. A shared loop rewards reuse, unlike an isolated short span.
- **3. Magnetic rails:** Halve electrical charges and recovery together, not physical stopping distances. Keep the two-lane material premium over belts and reward players who plan braking; robots still need no guideways.
- **4. Couriers:** Improve basket size, winding and range through separate research. Keep the programmable, fuel-driven starting loop rather than trying to match a bulk belt with one beetle.
- **5. Cargo biters:** Raise count and mass limits. Combine mixed orders on automatic rounds or program ordered stops. **BREAKING**: instead of waiting indefinitely at a full receiver, skip the missing portion and bring leftovers back after other stops. Supply several walls without roboports; robots still cross obstacles freely.
- **6. Postal service:** No change to racks, routes, costs, controls or behavior.
- **7. Quantum exchange:** **BREAKING** for energy budgets: replace distance and absolute mass pricing with a fixed base plus imbalance. Unlock explicit planet-to-planet pairing after Fulgora at the same price. Reward matched return loads; robots remain better for one-way requests.

## Capabilities

### New Capabilities

None. All changes extend existing methods.

### Modified Capabilities

- `mechanical-bucket-brigade`: Installed price and research-dependent handoff rhythm.
- `hydraulic-flumes`: Independent pump and fluid tiers, manual flush, batch cadence and installation price.
- `magnetic-freight-rails`: Electrical conversion, braking credit and comparison criteria.
- `clockwork-couriers`: Research-dependent baskets, range, stored energy and winding service.
- `domesticated-cargo-biters`: Mixed, multi-stop dispatch, player routes, failed drops and recovery.
- `quantum-exchange-chambers`: Resonance bill and opt-in Space Age planetary frequency scope.

## Impact

Six method directories under `transportation-galore/`, their locale and graphics, research, upgrade handling, examples, fixtures and measurement tools. Preserve existing player builds and settings, account for in-flight work, and migrate old chambers as local. Keep independent startup switches and base-only play. No required expansion, new external dependency, vanilla recipe modification, postal delta or general transport framework. The red-belt discounts compensate for power, endpoint handling and return paths; dedicated robot comparisons remain evidence, not a requirement to reproduce their electricity bill.
