# Proposal

## Why

Today, adding mail to a train means replacing a cargo wagon, which rules out an oil shuttle with no cargo wagon. Let players fit a rack to the train already passing the wall: even at equal cost to logistic robots, choosing which vehicle will catch a sack from a moving line is the fun part.

## What Changes

- **BREAKING** Replace the craftable postal wagon with a reusable Postal Rack under the same research. Hold one and click a stopped locomotive, cargo wagon or fluid wagon. No vehicle replacement, equipment grid or artillery support.
- Give each equipped vehicle one visible rack with four mail-only slots and an independent route. Inspect and retrieve mail through the vehicle panel; remove the empty rack there for reuse.
- **BREAKING** Blueprints and construction robots neither fit racks nor restore vehicle route assignments. Preserve station blueprints, wires and settings. Ignore old vehicle tags rather than creating free racks.
- Keep existing saves playable: preserve installed mail, routes, freight and old wagon investments. Keep the powered arms, missed catches, warnings and manual recovery; do not touch train schedules.
- Keep the incremental cost low because the railway and traffic already exist. An oil train can carry ammunition without a new stop; vanilla robots win for urgent requests that cannot wait for the next pass.

## Capabilities

### New Capabilities

- `railway-postal-service`: Manually fitted postal racks, passing exchanges, independent cargo custody and recovery. This is the existing draft's capability path; no canonical spec has been published yet.

### Modified Capabilities

None in the canonical inventory.

## Impact

This change supersedes the special-wagon and vehicle-blueprint rules in the open `railway-postal-service` draft. Reconcile the two drafts before syncing; do not publish both contracts. The original change stays untouched here.

Affected areas: `transportation-galore/railway-postal-service/`, English locale, shared event registration, save compatibility, `art/postal/`, `tests/postal.lua`, the README and gameplay demonstration. No new dependency, startup switch or vanilla prototype changes.
