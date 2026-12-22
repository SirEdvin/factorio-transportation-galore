# Proposal

## Why

When a rail line or tight pipe corridor cuts through a factory, a mechanical bucket brigade can carry batches overhead without rerouting what runs underneath. Six-tile spans aim for the material cost and flow of a yellow belt. Twelve-tile spans need fewer powered pedestals. The traveling wave of bucket exchanges shows where congestion starts; belts still win on compact, continuous runs that need no electricity.

## What Changes

- Unlock three powered machines at red and green science: an articulated arm for straight runs and corners, a junction for splits and merges, and a reversible loading/unloading station served by ordinary inserters.
- Give each machine one integral detachable bucket. Neighbors exchange a load for an empty bucket on a shared beat, then the sender resets. No separate bucket production or return lane.
- Connect at fixed cardinal intervals. Preview connections, preserve layout in blueprints and show suspended buckets changing hands with a timed mechanical clank.
- Alternate between available branches, with simple circuit gates. A stopped branch backs up locally; there is no item sorting, destination selection or network-wide pause.
- Keep real cargo recoverable through interrupted exchanges, removal, reload and independent startup disablement. Let idle and backed-up lines sleep.

## Capabilities

### New Capabilities

- `mechanical-bucket-brigade`: Same-surface item delivery through reciprocal bucket handoffs, including layout, junction control, timing, cargo safety and idle behavior.

### Modified Capabilities

None.

## Impact

The Factorio 2.1 package currently contains only its manifest. Add method-local prototypes, controls, saved state, original art, sound and locale under `transportation-galore/`, using the mod's entry points without requiring Space Age or altering vanilla logistics. Provide a reproducible example, isolated base and Space Age checks, matched timing measurements and a short in-game demonstration for the implementation PR. Keep editable art and verification tools outside the player package.
