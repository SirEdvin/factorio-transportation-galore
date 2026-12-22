# Proposal

## Why

Today, adding mail to a train means replacing a cargo wagon, which rules out an oil shuttle with no cargo wagon. Let players fit a rack to the train already passing the wall: even at equal cost to logistic robots, choosing which vehicle will catch a sack from a moving line is the fun part.

## What Changes

- **BREAKING** Replace the craftable postal wagon with a reusable Postal Rack under the same research. Hold one and click a stopped locomotive, cargo wagon or fluid wagon. No vehicle replacement, equipment grid or artillery support.
- Give each equipped vehicle one shared route and up to two independently paid side racks. Each carries two hanging mail pouches. Only the facing side can exchange. Retrieve mail and remove an empty side through the vehicle panel.
- **BREAKING** Blueprints and construction robots neither fit racks nor restore vehicle route assignments. Preserve station blueprints, wires and settings. Ignore old vehicle tags rather than creating free racks.
- No migration of unpublished wagon saves or items. Replace powered arms with unpowered, spring-return trackside hooks. Keep optional circuit gates, missed catches, warnings and manual recovery; do not touch train schedules.
- Keep the incremental cost low because the railway and traffic already exist. An oil train can carry ammunition without a new stop; vanilla robots win for urgent requests that cannot wait for the next pass.

## Capabilities

### New Capabilities

- `railway-postal-service`: Manually fitted postal racks, passing exchanges, independent cargo custody and recovery. This is the existing draft's capability path; no canonical spec has been published yet.

### Modified Capabilities

None in the canonical inventory.

## Impact

This change supersedes the powered-station, special-wagon and vehicle-blueprint rules in the open `railway-postal-service` draft. Reconcile the two drafts before syncing; do not publish both contracts. The original change stays untouched here.

Affected areas: `transportation-galore/railway-postal-service/`, English locale, shared event registration, `art/postal/`, `tests/postal.lua`, the README and gameplay demonstration. No new dependency, startup switch or vanilla prototype changes.
