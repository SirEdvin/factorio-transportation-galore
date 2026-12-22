# Proposal

## Why

Quantum Exchange Chambers turn the return trip into a production constraint: a remote workshop can send parts back for its next batch of material, but only if both factories can balance their loads. At comparable cost to a dedicated logistic robot route, the reward is crossing a gap between independent power grids without building a corridor; robots still win for irregular, one-way deliveries to many consumers.

## What Changes

- Unlock a pairable chamber and reusable counterweights at chemical science. Tune exactly two chambers on one surface and force to the same frequency. A third causes interference, not automatic routing.
- Swap both entire inventories in one operation only when both sides are ready and the lighter load weighs at least 90% of the heavier. Keep cargo accessible until commit. Ballast is real cargo, including when both ends keep matching weights.
- Charge each end independently. Price distance, both loads and imbalance; allow any same-surface distance. Better building quality reduces the local energy bill and increases charging power, not capacity.
- Show the approaching exchange with spinning rings. Offer built-in conditions, circuit control, status and optional partner inventory readout. Require both sides to rearm before another exchange.
- Keep existing cargo recoverable across interruptions, reload and feature disablement. Verify the exchange and its idle cost in both game modes before shipping.

## Capabilities

### New Capabilities

- `quantum-exchange-chambers`: Frequency-paired, powered, reciprocal item transport, including controls, cargo integrity and lifecycle behavior.

### Modified Capabilities

None.

## Impact

This adds the first playable method to the Factorio 2.1 base-only manifest. The implementation will introduce startup, prototype and runtime entry points under `transportation-galore/`, localized controls, original art and saved chamber state. No expansion dependency, vanilla recipe edits, cross-surface transfers or general wireless circuit bridge. The change also needs isolated packaging and verification tools, editable art sources outside the mod, a README example and a recorded demonstration.
