# Proposal

## Why

Players can see upgrades without finding the transport system they belong to, and several research icons show a small component rather than the machine or animal doing the work. Flume builders still need wood for every new crate, and colonies cannot turn a local catch into feed.

## What Changes

- **[1] Research localization:** Supply readable English names, descriptions and effect text throughout the mod's technology tree, including both levels of each courier upgrade.
- **[2] Steel flume crates:** Research an all-metal alternative after hydraulic flumes and steel processing. Mix reusable 96-item steel and 48-item wooden crates on the same loop, each limited to one native stack.
- **[3] Research artwork:** Give every root and upgrade its own 256×256 industrial Blender composition, including expansion-only research.
- **[4] Brigade icons:** Distinguish the arm, station and junction in inventory and crafting without changing the placed machines.
- **[5] Railway postal service:** Show a wagon carrying the fitted postal rack, not the attachment alone.
- **[6a] Domesticated cargo biters:** Show the animal wearing loaded panniers, not just its equipment.
- **[6b] Fish pellets:** At domestication, allow hand and machine crafting of ten existing feed pellets from one raw fish in either edition. Retain all other sources.
- **[7] Clockwork couriers:** **BREAKING** for fresh forces: replace immediate starter recipes with a visible root completed by crafting four iron gear wheels. Keep the first loop pre-electric and preserve access on upgrade.

## Capabilities

### New Capabilities

- `transport-research-presentation`: English research text, subject recognition and upgrade differentiation across all seven methods.

### Modified Capabilities

- `clockwork-couriers`: Replace the ungated start, connect the three upgrade paths and protect established forces.
- `hydraulic-flumes`: Add steel crafting and per-crate capacity, preserving the wooden reference circuit and recovery rules.
- `domesticated-cargo-biters`: Add an optional fish source for the same stable feed.
- `mechanical-bucket-brigade`: Make the three equipment roles identifiable before placement.

## Impact

Update method prototypes, English locales, editable art and packaged sprites, force unlocks, flume loading and display, upgrade handling, tests and README examples. The shared presentation contract covers postal, magnetic and quantum research without changing their transport rules. The separate `improve-flume-corners` draft still governs bend motion; its reference rates describe the original wooden fleet.

The new choice is which physical carriers to put into circulation, not a faster current or an eighth transport method. A mixed loop can carry larger plate batches without rebuilding stations; a fast belt still wins for a short one-way feed without power or a return path. Fish can sustain a remote nest temporarily without replacing continuous synthetic production. No new dependency or runtime research manager.
