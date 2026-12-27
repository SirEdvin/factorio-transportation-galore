# Proposal

## Why

A flume can keep unloading copper plates into a cable assembler long after an inserter would stop. Across the seven methods, similar actions also require different buttons, and disconnected circuit settings can silently stop work.

## What Changes

- Use vanilla ingredient demand to decide **whether** a crate or bucket can unload, not how many items to trim from it. One accepted load can overshoot; recheck every later contact. A circulating crate can supply a row of machines, but a belt and small inserters distribute scarce plates more evenly.
- Give both pumps a roboport-style view with a real crate inventory, configurable target signal and independently selectable fleet statistics and cargo reports.
- Show and honor circuit options only with a real external connection. Keep saved choices when unwired. Use native public inventories and immediate valid edits across all methods; keep explicit actions and destructive confirmations.
- **BREAKING**: enlarge the unified arm to 4×4 without extending reach. Retire the automatic arm, station, junction, flume loader and collector, including compatibility-only code and assets. Affected factories and plans require rebuilding.

## Capabilities

### New Capabilities

None. This changes existing transport, not its research tiers or number of methods.

### Modified Capabilities

- `hydraulic-flumes`: demand-aware Put, connected controls, pump stock, telemetry and station removal.
- `mechanical-bucket-brigade`: one 4×4 arm, immediate world links, demand-aware delivery and legacy removal.
- `clockwork-couriers`: wired station, winder and junction settings distinct from research.
- `domesticated-cargo-biters`: immediate colony and route editing with conditional gates.
- `quantum-exchange-chambers`: safe frequency edits and connected-only signals.
- `railway-postal-service`: post, vehicle and shared route editing without batch commits.
- `magnetic-freight-rails`: live station, switch and coil controls with busy-state protection.

## Impact

Touches the shared item contact path, each method’s controls, prototypes and assets where needed, configuration persistence, localization, README, test scenes and benchmark bills. No new dependency or change to vanilla entities. Back up saves and the matching mod before upgrading; drain and dismantle affected layouts first. This exception does not waive recovery for supported machines.

Based on main at `1b1136d`. The open `improve-flumes-and-transfer-compatibility` and `unify-brigade-arms` changes overlap the canonical specs. This change supersedes physical-space-only admission, unconditional circuit UI, arm drafts and legacy retention, not capability checks or cargo safety. Reconcile those drafts before sync; do not replay older deltas over these rules.
