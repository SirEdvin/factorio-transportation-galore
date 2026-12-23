# Proposal

## Why

Magnetic shells hold still for three ticks and then jump four ticks of travel. At each end they also snap between the raised deck and the track, making it hard to follow the freight or see when unloading is safe.

## What Changes

- Advance each moving shell and its visible load every simulation tick. Keep the existing speeds, braking limits, collisions and energy prices.
- Make station transfer part of the trip. Accelerate from the deck through the sending fork; after a valid catch, roll onto the deck and settle before unloading. The same shell makes both transitions again on its empty return.
- Keep the berth occupied during transfer. Preserve cargo and progress through saves, and keep interrupted freight recoverable. Stop per-tick work when the last shell stops.
- Measure the extra service time and active update cost. A fixed ore shuttle lets players tune the approach and watch a loaded shell brake at a comparable build cost to dedicated robots. The existing energy advantage stays; vanilla robots still suit scattered requests without fixed lanes.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `magnetic-freight-rails`: Require tick-by-tick travel and timed physical handoffs at both ends, including custody, safe interruption and idle behavior.

## Impact

Affects `transportation-galore/magnetic-freight-rails/`, the shared `on-tick.lua` dispatcher, magnetic fixtures, demonstration and published trip measurements. First receipt and sustained throughput can change; the paced 60-tile service remains a regression check. No new settings, assets, dependencies, research, recipes or layout changes. Existing saves must resume without repeating a launch or transfer.
