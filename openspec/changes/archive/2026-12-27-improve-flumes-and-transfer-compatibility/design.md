# Design

## Context

`item-contact.lua` filters by entity type twice. The flume service uses it on arrival; the brigade uses it to mark selectable buildings and to resolve a swing twice. Brigade fluid direction and recovery have separate tank checks. In flumes, `network.lua` currently looks for supply only while a section needs fill. `control.lua` already listens for player rotation; `tests/flume-shapes.lua` substitutes a scripted rotation and deconstruction event. That does not demonstrate a working R key.

## Goals / Non-Goals

**Goals:** Make the selected tile, visible controls and actual transfer agree. Separate initial fill from operating cost. Preserve native stack identity, queues, timing and player authority across edits and interruptions.

**Non-Goals:** No arbitrary access to every inventory, new logistics network, belt pickup, replacement of internal peer or train-host registration, new prototype dependency, new research tier or change to character collision. Player-selected filters are policy, not endpoint type lists.

## Decisions

### Resolve a role, not just a slot

Keep one exact-position, same-force resolver. Discover eligible external buildings before testing uniqueness; an overlapping character or unrelated helper must not shadow a real port. Reject ghosts, marked or inoperable buildings, our own transport internals and ambiguous contacts. Check the automation flag for the actual operation. A missing or full target never selects another tile.

Factorio 2.1.25 documents that numeric inventory indices alias across entity classes. Validate the returned role with `get_inventory_name` before opening storage or crafter input/output; cross-check `get_output_inventory` where applicable. Only call recipe-specific methods with evidence of a crafting capability. Respect furnace ingredient selection before an active recipe and require a configured recipe where applicable. Never probe by inserting, or search for the first nonempty inventory. Prove role discovery with real chests, a linked pair, modded storage and misleading slots before relying on it. If necessary use a documented native role accessor with the same tests, not an expanded type table.

For brigade liquids, separate positively identified bulk storage from directional production ports. Check all constituents of merged ports, filters, free capacity, active recipe, allowed temperature and direction as applicable. A bidirectional pipe alone does not establish storage. Use the same storage check for manual recovery, retaining player reach and permission checks. Revalidate the exact booking, including port identity, recipe, grade and item or fluid, at contact. Keep slot transfer and partial-pour accounting with their current owners. Do not treat the `ports.lua` pedestal search as external transfer eligibility.

### One channel, two independent circuit controls

Use the vanilla inserter as the layout reference in the pinned client: status and live preview, Pass / Take / Put, cardinal neighbor and a five-slot filter row on the left; network state, Enable/disable and Set filters on the right. Use native pickers, switches and comparison controls where available. Mirror the hierarchy for the pump, not the channel actions. Show actual, requested and maximum fleet, reserve operations, fluid status and rate. Preserve explicit flush confirmation. No extra Apply step. A valid edit commits once; incomplete numeric input or an unfinished condition remains local and visibly pending. Do not close or rebuild the whole panel on every edit. Recheck identity, access, permission, orientation and stale settings on each commit; close stale views. Refresh only open views, not installed channels.

Keep the service identifiers for saves and change player-facing strings. Separate manual slots and their enabled flag from circuit filter source and gate. At the existing once-per-arrival boundary evaluate the gate and effective filter against the same connected networks. Proposed deterministic overflow rule: combine red and green by item and quality, discard nonpositive totals and non-items, order by item name then quality name, use the first five. Display the effective slots read-only when wired control is on; keep manual slots untouched. Treat an empty allowlist as matching nothing, an empty denylist as excluding nothing. A missing wire never activates a saved manual fallback. With both controls off, do not read networks for service. No per-channel polling for closed views. Preserve sluice S and isolated pump reporting.

### Keep the current supplied, not the channel inventory expendable

Expose left and right connections perpendicular to flow on each pump tier. Prefer isolated input ports so a new connection cannot silently join two existing pipe systems. First verify real connection, rotation, mirroring, mixed supplies and upgrade behavior, including the pump circuit behavior currently tied to a single fluid box. If needed, use equivalent isolated native inlets; do not ship a through-pipe or remove a neighboring fluid. Draw only the selected fluid, using a stable side order when both qualify. New fill stays four units per section including covered seats; keep the existing fill budget separate. Give circulation on a complete path priority over filling extensions.

Meter **one unit per 60 running ticks per pump**, not per crate, tile or pulse. Use the existing scheduled work interval (24, 16 or 12 ticks): authorize the next running interval against matching supply and electricity, charging its duration divided by 60. Carry rounding residuals on the physical pump, not the transient component. Reconcile actual removed amounts, preserve any partial payment and prevent repeated payment during rebuild or reload. If native precision requires it, use an equivalent bounded fixed-point balance, tested over complete windows and interruptions. Never charge idle wall time, pay out of retained fill, or give free circulation on a restart. No valid return, no power, disabled, conflicted, locked or flushing means no new upkeep. A blocked crate or empty fleet does not stop water movement.

On insufficient supply, use the existing pause path for moving crates and stop launch, service and retirement. Show starvation separately from a power fault, partial fill or wrong supply. Keep an eligible pump scheduled to notice restored fluid; refresh the component only on state changes. A previously funded movement finishes its paid interval; no unpaid next step. Preserve the existing two-tick motion cadence. Do not rescan all channels to meter a pump.

### Make direction and depth visible

Test the native rotate and reverse-rotate bindings in hand and on built parts before changing dispatch. Prefer native orientation and one rebuild; if a prototype suppresses the event, use the bound action only for that missing case, never a second turn. Recheck the reflected-pump transformation now that the inlets are symmetric. Keep contact sides relative and the two physical fittings aligned. Bake an original yellow belt-style arrow into the exposed bed, pointing downstream on straights, bends and merges and toward both sluice outlets. Match the silhouette, scale and contrast of a nearby vanilla belt at normal zoom with Alt off. Shallow fluid leaves the paint readable; full sections use an unmarked bed even when stalled. No floating arrows, permanent trails or world text. Move the bed, current, rims, fittings, moving crate and goods together into ordered layers below the character, preserving internal occlusion at covered ends. The present `cargo-hatch` through `air-object` stack cannot be fixed by moving only the water. Compare player overlap in the graphical client before integrating artwork.

### Cost and verification workload

No recipe or research change: direct contacts and controls solve problems at first placement; lubricant and the advanced motor remain separate investments. The documented 100-tile trip still uses 207 channels plus one pump, 52 wooden crates, five pipes and an offshore pump. Whole crafts cost 345 iron (203 for the pump), 18 copper and 26 wood, versus 1,150 iron for 100 red belts: 30% of the iron for 30 ore/s. At 60 kW that is 2 kJ/ore plus 1/30 water/ore at saturation. Initial fill is 208 × 4 = 832; one minute of current adds 60, totaling 892 even with no crates. Lubricant production is external; report it as an ongoing input, not a free speed bonus. The brigade still spends 20 kJ for a two-contact trip of up to 30 items or 50 fluid.

Keep the rate fixture's two 416-unit prime charges, attach measured replenishment before the first charged step, leave the pipes connected and feed cargo at tick 800. At 24/16/12 ticks per tile, 208-tile laps take 4,992/3,328/2,496 ticks. Rounding the 36,000-tick measurement up to full laps gives 39,936/36,608/37,440 ticks respectively. Starting at the first receipt from tick 11,600, even the slow case ends by 51,632, inside 56,000. Reconcile supplied minus remaining against fill plus metered time (including boundary credit); retain cargo, energy, gap and belt controls.

## Risks / Trade-offs

- Newly recognized neighbors can start working → disclose this on upgrade; refuse uncertain roles, stale bookings and malformed restrictions rather than guessing.
- A second inlet may touch an unrelated pipe in an old factory → require isolation and a populated-save check before accepting the port design.
- Different motor periods and frequent reconnects can bias charging → compare identical elapsed operating time across tiers, stalls, partial supply and cold reload, including repeated short runs.
- Native controls and drawing order cannot be proved headlessly → require live input and uncaptioned visual review, not just fixture assertions.

## Migration Plan

Upgrade a copy of a populated 0.1.2 save, including disabled-first load. Normalize legacy single filters into slot one (blank means filtering off), preserve quality, side, service, threshold, manual fleet target and wiring. Default Set filters off. Validate tags on import, paste and robot construction; never copy live signals, payment, stock or freight. Keep existing fill and paid progress; introduce no retroactive fluid bill. Warn that a disconnected pump needs replenishment. On failure restore the backup with the previous mod, not an older reader against a newly saved factory.
