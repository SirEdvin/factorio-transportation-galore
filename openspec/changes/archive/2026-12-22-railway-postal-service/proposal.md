# Proposal

## Why

An ore train already passes the perimeter twice a trip: let it deliver ammunition without a new stop, a longer train or a change to its freight schedule. Even at equal cost to logistic robots, timing a row of mechanical arms to snatch canvas bags from a moving train makes the railway itself part of the puzzle; robots still win for urgent requests away from the tracks.

## What Changes

- Unlock Railway Postal Service after automated rail transportation with red and green science. Keep both construction and electricity cheap by design: the railway is already paid for, and delivery depends on passing traffic rather than demand. This deliberately undercuts a dedicated robot corridor.
- Craft a cargo wagon variant with four independent single-stack postal slots on top of normal freight. Bags are visual, not packaging items. Inspect and retrieve mail, but dispatch only through a station.
- Give one electric station Send and Receive modes. Inserters feed or drain it. A moving wagon can exchange one stack per arm crossing in either direction on cardinal straight track, including elevated track where available. Recovery time limits successive catches.
- Manage shared addresses and reusable wagon routes per force and surface. Copy configuration through blueprints without copying cargo or overwriting conflicting routes. Route membership, not train path prediction, authorizes pickup.
- Dispatch even to absent receivers. Keep mail aboard and warn the player when its destination is missing or removed from the route. Wait silently for a matching, enabled receiver with space and an accepting filter.
- Keep cargo recoverable across reversals, train changes, removal, reload and independent startup disablement. Check crossings locally, without polling every train.

## Capabilities

### New Capabilities

- `railway-postal-service`: Addressed, schedule-independent item delivery on passing freight trains, including configuration, rail-side transfer, custody and recovery.

### Modified Capabilities

None.

## Impact

The Factorio 2.1 package currently contains only `info.json`. Add method-local settings, prototypes, runtime state, localized controls and original art under `transportation-galore/`. Integrate with shared entry points if present at implementation time. Keep the base-only dependency, ordinary wagons and other transport methods intact. No external dispatcher or expansion is required. Supply a README route, isolated engine checks and benchmarks, editable art outside the package and an in-game demonstration for the implementation PR.
