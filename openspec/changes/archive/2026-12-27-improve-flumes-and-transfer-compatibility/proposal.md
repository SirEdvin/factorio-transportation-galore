# Proposal

## Why

A west-facing copper transfer can silently skip an infinity chest because the mod checks the building type before it checks the port. Players also struggle to read dry channels and operate filters, while the current fill-once loop gives them no reason to keep the pump plumbed.

## What Changes

- Replace external transfer type lists in flumes and bucket brigades with checks for the actual storage, product, ingredient or fluid port at the chosen tile. Cover selection, booking, transfer and fluid recovery, not just infinity chests.
- Label flume channel actions **Pass / Take / Put**. Use an inserter-style panel with preview, status, side selection, five quality-aware filters, allow/deny mode, independent circuit **Set filters** and **Enable/disable**, and immediate valid edits. Give pumps the same visual treatment without losing fleet or flush controls.
- Support normal and reverse rotation before and after placement. Paint a simple yellow belt-style arrow on the exposed bed at each outlet. Full water hides it. Draw moving cargo and machinery behind the character where they overlap.
- Accept the selected fluid from either lateral side of either pump. **BREAKING**: in addition to initial fill, each pump maintaining a powered current consumes **1 unit per game second**, even without crates. An exhausted supply pauses the loop without emptying it. Existing disconnected installations need a feed to keep running.
- Keep research, recipes, capacity and timing. A single returning crate can serve changing circuit-selected demands along a machine row; a red belt still wins on a short one-way run without power or plumbing. The long water loop retains its lower iron bill in exchange for the return path, power and now a continuing water cost.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `hydraulic-flumes`: safe direct inventory access, operator controls, filters and gates, rotation, visual ordering, dual-side supply and metered circulation, including old saves and plans.
- `mechanical-bucket-brigade`: capability-based item and fluid contacts, selection and recovery with live revalidation.

## Impact

The shared `item-contact.lua` resolver serves both methods. Update brigade contact and picker behavior, flume prototypes, settings, circuit sampling, service, network accounting, GUI, rendering, art, localization, README examples, migration and regression fixtures. Document that previously ignored eligible neighbors can begin transferring after upgrade. Preserve private cargo, station buffers, postal host rules and unrelated methods. No new dependency or public integration API. This change proposes behavior; it does not mark the existing fill-once release as upgraded.
