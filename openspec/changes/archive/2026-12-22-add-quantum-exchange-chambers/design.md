# Design

## Context

At `9404205` the mod has `info.json` and a manual load check, not a transfer engine or test suite. Keep new `settings.lua`, `data.lua` and `control.lua` thin; group this method under `transportation-galore/quantum-exchange/`. Use `tg-` names and no mandatory dependencies beyond `base`.

The Factorio Mod Portal descriptions for Telogistics (inventory exchange) and Teleportation Redux (powered transfers) suggest useful comparisons. Telogistics' changelog calls out excluded slots, quality and mining mid-cycle. Use those as regression cases, not a source of assets or code. Unlike shared chests or a selected one-way destination, these are independent inventories whose owners must both consent.

The API references below are from both installed 2.1.25 editions' `doc-html/{runtime,prototype}-api.json`. They establish available interfaces, not successful gameplay tests. Numeric tuning below is a starting point for measurement; the 90% gate is a gameplay rule.

## Goals / Non-Goals

**Goals:** Keep actual cargo in the world until one reversible commit. Make blocked exchanges diagnosable without circuits. Let independent grids fund the same trip without double-paying after reload.

**Non-Goals:** No cross-surface links, passengers, direct fluid transfer, routing groups, generic signal relay, new transport framework or vanilla rebalance.

## Decisions

### Use equal-sized, independent containers

Start with a 3x3 `tg-quantum-exchange-chamber` container, eight slots, `with_weight_limit` at 1,000 kg and `quality_affects_inventory_size` off. No bars, filters or shared linked-container inventory. Read `LuaInventory.weight` in native units, convert for presentation and pricing only. Prove native mass and insertion limits in base as well as Space Age before relying on them. Reject invalid or zero totals rather than treating missing weight as free transport.

Compare `10 * lighter >= 9 * heavier` before rounding. A 100 kg shipment against 50 kg of products plus five proposed 10 kg `tg-counterweight` blocks balances exactly. A 100 kg shipment including 90 kg of ballast against 90 kg of ballast is legal too: price all 190 kg. Ballast can stay in circulation, but readiness must still reset. Ordinary cargo works identically.

### Resolve membership before scheduling

Index built entities by unit number and by force, surface and integer frequency (0000 untuned; 0001–9999 usable). Maintain membership on filtered placement, revival, clone, removal, retune, force and surface changes. Ghosts never count. Show conflicting locations to the owning force. Two members create one job keyed by their ordered identities; a third suspends all. Invalidate old deadlines on every membership change. A replacement at the same coordinates is not the previous partner.

Persist configuration, independent rearm latches, paid energy, the exact pair and synchronization deadline in `storage`. Never persist cargo copies. Blueprints and settings paste carry validated configuration only. Save/load restores the same schedule and latches, not a fresh attempt. Reattach handlers without mutating saved state in `on_load`.

### Separate intent from feasibility

```
waiting --> funding --> synchronizing --> commit --> waiting for reset
   ^                        |                              |
   +----- failed checks ----+----- each side rearmed ------+
```

AND the enabled local item threshold, minimum mass and optional circuit condition. With no checks selected use nonempty cargo. Show unmet checks and current versus requested values. Only successful exchange disarms both sides. Each must independently observe its own request false after delivery, then true; loss of power, partner or equilibrium is not a reset. For permanent ballast, use an item-specific condition or a circuit low phase, not total mass alone.

Keep inventories live. Synchronize for a proposed 180 ticks once both sides qualify and can pay. Recheck exact identities, membership, deconstruction, current requests, masses, capacity, price and funding immediately before commit. If no longer eligible, cancel the sequence, keep paid charge for the same pair and resume when eligible. A valid changed load travels at its new price. No snapshot lock, guaranteed stale shipment or extra cooldown.

### Prove atomicity before building the rest

`LuaItemStack.swap_stack` can refuse; there is no documented whole-inventory transaction. A direct slot loop can temporarily overload a legal destination. Instead, in one non-yielding handler, stage A into an empty, equal-length unrestricted `game.create_inventory`, move B into empty A, then staged A into empty B. Use only checked native swaps into empty slots, tracking the completed operations. This bounds each destination by its final mass and avoids merging or reconstructing metadata from counts.

Preflight both inventories and all temporary resources before mutation. On refusal reverse completed swaps in reverse order and verify restoration. Only destroy empty staging. No callbacks to other mods, pulses or irreversible trip debits during the transfer. Commit the exact energy debit and latches with the successful swap before publishing completion. Prove every interrupted prefix, including both full inventories with opposite weight distributions. A failed reverse swap, observable partial state or metadata drift blocks implementation; do not ship a best-effort fallback or discard staged items.

### Price the live loads, not the useful difference

Use a private, input-only electric energy interface per chamber. Set a finite local buffer (initially 10 MJ) and 1 MW normal input, converting power to the runtime `input_flow_limit` per tick. No generation or grid output. Native charging continues independently. When demand exceeds capacity, move only actually withdrawn joules to saved, endpoint-specific credit up to the outstanding price. Never infer payment from elapsed ticks. Spend credit first; retain unspent credit for this pair only, not for new partners. Interference pauses credit for the same identities; retuning or losing either endpoint voids pair credit, not remaining physical charge. Stored energy can operate through a blackout; a deficit waits.

Proposed normal pair price: **10 kJ per kg per tile** times center distance times combined kg times a resonance multiplier. Interpolate linearly between (equilibrium %, multiplier) points (90, 3), (92.5, 2), (95, 1.5), (97.5, 1.25), (100, 1). Each end pays half before its own quality discount. Apply the native quality default multiplier to charging power once; try 5% less energy per level capped at 25% off. Verify actual flow and mixed pairs; never scale slots, mass allowance or synchronization speed with quality. Use consistent rounding up per endpoint, not displayed percentages.

### Calibrate against an actual return shipment

Worked estimate, not a benchmark: 10 iron plates east and 10 copper plates west every 60 seconds, 40 tiles between loads, normal quality, no productivity or robot upgrades. Assume 1 kg per plate; confirm runtime weights. Count both legs. Compare a dedicated network with a centered roboport, two passive providers, two requesters and ten robots. This is a later-game automated reference, not a claim that requester chests unlock at chemical science. Exclude identical feeding equipment and production.

- Base `prototypes/entity/flying-robots.lua` and `entities.lua`: one item per robot, 0.05 tiles/tick, 5 kJ/tile plus 0.05 kJ/tick. A direct round trip takes about 26.7 s in flight. Twenty loaded legs cost 4.8 MJ; the port adds 50 kW for 60 s = 3 MJ. **7.8 MJ** before empty travel, docking and detours. Measure actual dispatch, charger losses and delivered rate rather than assuming perfect backhauls.
- Chambers: 10 kJ × 40 × 20 × 1 = **8 MJ** per exchange, 4 MJ per end. At full nominal supply that takes four seconds from empty plus three seconds to synchronize, within the same one-minute demand window. Compare steady-state refills, not a free first charge. Robots benefit from existing coverage and cargo upgrades; heavy items and padded loads are intentionally expensive here.

Start `tg-quantum-exchange` after logistic robotics, processing units and accumulators with red, green and blue science. This is when isolated powered outposts become practical. Per chamber try 45 steel plates for shielding, 100 copper cable for coils, five electric engines for rings, three accumulators and four processing units for power and control. Try one steel plate per reusable block. Using base `prototypes/recipe.lua`, expand gears, chests, frames, accumulators, processing units and advanced circuits to common inputs (stop at electric engines, batteries and green circuits):

| Installation | Steel | Iron plates | Green circuits | Copper cable | Plastic | Engines (electric) | Batteries | Acid |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Port, four chests, ten robots | 87 | 90 | 180 | 276 | 138 | 10 | 20 | 0 |
| Two chambers | 90 | 12 | 192 | 264 | 32 | 10 | 30 | 40 |

Steel, coils and motors are comparable, but the pair saves iron and plastic. Reconcile this gap, actual robot count needed, throughput and power in both modes before freezing recipes and constants. Do not claim parity from the table alone.

### Keep observation bounded and signals separate

Keep ordinary local contents distinct from opt-in partner counts by item and quality. Provide separate selectable output paths; validate actual wire behavior, since `LuaControlBehavior.output_networks` can be unavailable. Use a private combinator output if needed; never forward a partner's wire input. Report local/remote mass, signed local minus remote, equilibrium, local funding %, both ready flags, interference and a one-tick success pulse. Clear stale values on disconnect. `get_contents` is for reporting only.

Use filtered events and an indexed set of due pairs, not world scans. Stagger readiness and subscribed status observations (initially every 15 ticks per pair); document that circuit inputs must be held through a sample. Read remote contents only for subscribers. Update changed outputs only. Schedule exact completion and pulse clearing separately. Unregister periodic handlers with no work. Measure against interleaved baseline runs: target idle median update delta within baseline repeat noise; report spread, tails, script time and active deliveries. Investigate repeatable idle increases before release.

### Make synchronization readable

Model original concentric steel rings on heavy bearing supports, exposed copper windings, capacitor banks and amber frequency digits. A charge gauge fills independently. Show representative cargo icons on the platform, accelerate opposing rings, flash at commit only, then brake. A cancelled cycle winds down without a flash. Use distinct shapes and localized status text for waiting, interference and faults; don't rely on color. Prefer native animation or retained rendering over per-tick redraws. Keep Blender sources outside the shipped directory.

## Risks / Trade-offs

- Native weight limits or reversible swaps behave differently across editions → require the dual-engine proof first; stop for review if either fails.
- Readout or power helpers outlive the chamber → give each helper one owner; verify cloning, removal, reload, blueprint exclusion and stale output clearing.
- Full electrical buffers can hide energy errors → reconcile measured grid draw, remaining buffers and credit across success, refusal and reload.

## Migration Plan

Default the independent startup switch on. Initialize empty state for existing saves. On disable, retain compatible hidden prototypes for placed chambers, items and ballast; stop exchanges and power draw, clear outputs and pending work, hide unlocks and recipes, and leave inventories accessible for removal. Re-enable by reconciling surviving entities once, requiring fresh readiness rather than replaying pending swaps. Test on copies; for rollback to a version without these prototypes, restore the pre-upgrade save rather than removing the mod from a live factory.
