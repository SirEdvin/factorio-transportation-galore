# Design

## Context

Each method registers its own prototypes. The top-level `control.lua` runs the same configuration pass on initialization and configuration changes. Courier recipes currently bypass research in both stages, and the flume and biter passes enumerate recipes explicitly. Changing prototypes alone would let a later configuration change undo the intended unlocks.

## Goals / Non-Goals

Keep progression native and let the item already in a flume determine capacity. Keep method settings independent, even when upgrading a populated save. No new transport method, custom research GUI, alternate fuel inventory, global speed bonus, altered vanilla prerequisites or new polling. English is the shipped locale. Do not remake placed brigade machines or introduce a postal wagon item.

## Decisions

### [7] Clockwork couriers

Use a native `craft-item` trigger for four `iron-gear-wheel` items on `tg-clockwork-couriers`, with no prerequisite or science unit. Those gears can go straight into the first beetle; a red-science gate would defeat the burner start. Move the six starting crafts into its effects and keep their IDs. Add the root alongside the existing red science prerequisite for each first level; leave the second levels and costs alone. Keep the electric winder on Electronics (its recipe already consumes a burner winder) and wire control on Circuit network. Do not gate vanilla technologies on the mod.

Make `clockwork-couriers/control.lua` respect the actual force research on configuration, creation and merge. Use native unlock effects for ordinary completion rather than a second counter. First prove real crafting, including save/reload after three, in the target engine: a fixture that only sets `researched` cannot establish this behavior.

### [2] Steel flume crates

Give `tg-flume-steel-crate` a separate non-placeable item and recipe unlocked by `tg-steel-flume-crates` after flumes and steel processing. Keep `tg-flume-crate` as wood. In `hydraulic-flumes/data.lua` separate crate registration from the assumption that every role except `crate` is placeable and every part except the advanced pump unlocks at the root. Reconcile the new recipe against its own force technology. Proposed tuning: one steel plate makes two crates, 50 red/green science units, no pump or lubricant upgrade needed.

In `cargo.lua` choose the returning empty first, otherwise the first available crate by inventory slot. Exclude both hulls from freight even if they precede the cargo. Resolve the limit before validating the batch (a second bounded pass over the eight slots is sufficient). Apply the same limit to spoil-chain safety, first transfer and compatible top-up. Never combine unlike quality or aging deadlines. The actual hull stays in native slot 1 and cargo in slot 2. Derive the new ribbed metal sprite and capacity from that hull rather than a saved tier flag or the force's research. Keep transfer rollback and salvage intact. No changes to the movement clock, queue, crossing or collector protocol.

**Worked comparison, not measurements.** The README's 100-tile standard water loop uses 52 wooden crates, 345 iron, 18 copper, 26 wood and 832 water versus 1,150 iron for 100 fast belts at 30 items/s. At the proposed price, replace 26 iron and 26 wood with 26 steel: 345 - 26 + 26 × 5 = 449 iron equivalents, unchanged copper and fill, no wood, before productivity. At matched 30/s demand steel saves no pump power. Saturated, one dispatch per four tiles at 2.5 tiles/s predicts 30/s for 48, 31.25/s for a 50-stack of ore and 60/s for 96 plates. Measure collected items, not nominal capacity. Keep the original bill and all four reference rates explicitly wooden, including the independent bend checks.

### [6b] Fish pellets

Add `tg-biter-fish-feed` to the existing domestication unlocks and force recipe list. Use the ordinary crafting category and the same `tg-biter-feed` product as synthetic feed and fermentation. One raw fish yields ten; no additional ingredient, quality or productivity bonus, reverse recycling or fresh food state. Give the recipe its own localized name and fish cue so players can select the right input. No change to hatching, trough filters, energy credit or the nutrient gate. Unlike replacing petroleum, this leaves a repeatable option on maps with no fish.

### [1] Research localization

Keep the numbered courier prototype IDs. Use unsuffixed `tg-beetle-basket`, `tg-beetle-winding` and `tg-beetle-range` in both English technology sections, letting Factorio display level numbers. Keep the existing level-specific effect keys for exact values. Check actual resolved strings including unlock recipes, not just file keys. See Factorio 2.1 TechnologyPrototype.name and CraftItemTechnologyTrigger in the prototype documentation.

### [3] Research artwork

Render original transparent 256×256 images from editable Blender sources in the existing `art/` families; ship only packed assets with the owning method. Prefer a single scene over enlarging an item or piling on badges. Keep a strong silhouette and one supporting cue; reserve room for native level labels. Review each design in the client before integration or starting the next. Inspect the tree, selected details and queue beside vanilla research, plus the corresponding idle and working routes. Check routing overlays separately. A dedicated render for each level must still read as the same family.

| Method | Root subject | Upgrade cue |
| --- | --- | --- |
| Clockwork | Loaded brass beetle and key | Basket, winding drive or spring; distinguish both steps by form |
| Flumes | Crate riding a curved channel | Ribbed steel hull, twin pistons or lubricant droplet |
| Brigade | Articulated arms exchanging a bucket | Exposed high-speed drive |
| Magnetic | Capsule inside copper coils | None |
| Quantum | Two chambers exchanging freight | Separate planets behind the chambers |
| Postal | Fitted wagon | None |
| Biters | Saddled animal | Reinforced panniers or nutrients and pellets |

- **[4] Brigade icons:** Replace `art/brigade/pack.py`'s common offset animation crop with fitted poses: diagonal arm and hanging bucket, hopper and folded arm, branching junction. Reuse those three inventory renders across their item, recipe and entity views, not as research art.
- **[5] Railway postal service:** Show the wagon body and wheels with a side rack and mailbag. Keep the kit's separate attachment icon.
- **[6a] Domesticated cargo biters:** Frame the head, mandibles and legs around the loaded harness. Leave the existing worker animation alone.

## Risks / Trade-offs

- A larger load can spoil into a smaller stack → reject unsafe batches before taking the empty; verify the next safe cargo still ships.
- Another mod or a startup toggle can change available prototypes → test each method alone and on populated saves in both editions, including the expansion-only nodes. Avoid repeated world or inventory scans outside existing service work.
- More detail can obscure the subject at tree size → require user approval of uncaptioned native views, not just high-resolution renders.

## Migration Plan

Use a versioned upgrade from the pre-root mod, not an unconditional grant in shared initialization. Mark the root researched for pre-existing forces that had the old starter entitlement, retaining it through temporary disablement. Never grant the root to new forces on reload, reconfiguration or a fresh install. Preserve upgrades, in-flight service, stock and energy. Reconcile fish feed for already domesticated forces; do not grant steel research or convert old hulls. Test a second configuration pass and cold reload. Back up before upgrading; rollback restores the original package and matching pre-upgrade save rather than opening new steel inventory with old prototypes.
