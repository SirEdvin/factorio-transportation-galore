# Proposal

## Why

A flume crate can sail past a hungry assembler but cannot feed it, and a crane can cross a factory without touching the machines below. Let players build mixed production routes around the machines they already have, and reach outposts without an obstacle or a short fuel budget dictating every stop.

## What Changes

- **BREAKING** Replace flume loaders and collectors with filtered pickup or delivery on ordinary channels. A full destination takes what fits and lets the remainder pass. Preserve existing cargo, crates, paid motion and a safe conversion path for old layouts.
- Give the pump a real crate reserve and a circulating target. Report afloat cargo by quality and total, empty and loaded crates. Optionally drive the target and individual transfers by circuit. Keep unwired operation and sluice control.
- Let ordinary cranes reach chosen building tiles within six tiles, diagonals included. Mix direct ends and relay links; pass item stacks and temperature-preserving fluid batches in the same line, with strict per-output filters and existing circuit gates. Keep buffered item stations.
- Give couriers fivefold spring capacity and automatic straight jumps over buildings for twice the walking cost per tile. Make four pellets cover a rated biter delivery 40 chunks away and its empty return.
- Remove built flume arrows and redundant floating status text across the mod. Keep placement help, meaningful identifiers, cargo, fault icons and inspection details.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `hydraulic-flumes`: Replace station service, manage a finite fleet, expose circuit state, migrate old stock and simplify route graphics.
- `mechanical-bucket-brigade`: Select machine endpoints, carry fluids or items, filter branches and retain useful span cues.
- `clockwork-couriers`: Expand winding capacity, reserve automatic jumps and simplify status display.
- `domesticated-cargo-biters`: Extend funded rounds while retaining weight costs and on-demand link inspection.
- `railway-postal-service`: Distinguish post roles without repeated status captions.
- `magnetic-freight-rails`: Show direction through physical outlets. Keep settings and speed forecasts in machine panels or tooltips, with no text drawn over the route.
- `quantum-exchange-chambers`: Keep the charge bar in Alt-mode, the four-digit frequency in the panel and status in the tooltip.

## Impact

A single flume loop can feed several furnaces without a collector blocking the rest. Compare it with an unstacked red belt at equal span and throughput; keep the installation budget by moving handling cost to the pump. A belt still wins for a short one-way feed, pipes for continuous bulk fluid. A crane can instead alternate liquid and solids over a rail line. Compared with dedicated robots, couriers pay extra only while jumping; cheaper long-haul biter feeding is intentional, trading food infrastructure for travel time and exposed workers.

Affects method-local Lua, prototypes, assets, translations, shared blueprint/event dispatch where necessary, save upgrades, fixtures, cost comparisons and README examples. No new dependency or change to vanilla logistics. The completed but unsynced `improve-flume-corners` delta still expects Alt outlet identification and collector queues. Reconcile those examples before sync: use inspection and a gated queue, preserving the curved path, timings, custody and other guarantees. Do not edit that draft in this change.
