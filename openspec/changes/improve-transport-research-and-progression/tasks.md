# Tasks

Use isolated saves in Factorio 2.1 base and Space Age. For the named headless fixtures use `python3 -B tools/smoke.py tests/<fixture>.lua` with the fixture's documented mode. Use the graphical client for handcrafting, native text and visual approval. For each visual design, preview in isolation, show the user uncaptioned native views beside vanilla equipment, including idle and working routes at normal zoom with Alt-mode off, check routing aids separately and obtain approval before integrating or moving to the next design. Keep editable Blender sources outside the mod.

## 1. [7] Clockwork couriers

- [x] 1.1 Prove the native trigger on a fresh force in each edition before wiring progression. Receiving gears must not count; craft three, save and reopen, craft the fourth and observe automatic completion without a lab or extra gear debit. Check a second untouched force. Stop for review if the engine cannot meet those conditions.
- [x] 1.2 Register the root, starter effects and first-level prerequisites. Reconcile startup, creation and merge in `clockwork-couriers/control.lua`. Update `couriers` to replace the old immediate-unlock assertions and `courier-basket`, `courier-power` and `courier-range` setups to respect progression. Verify all six starter crafts, all three independent paths, Electronics and Circuit network. Update and play the README burner loop through a blocked delivery and second trip before electricity.
- [x] 1.3 Add the versioned upgrade path and test from a copied pre-root save with earned upgrades and a winding beetle. Confirm starter rights, goods, charge and remaining service through a second configuration pass, toggle and cold reload. New forces and robot-built blueprint copies must not inherit research.

## 2. [2] Steel flume crates

- [x] 2.1 Preview the ribbed steel item and hull alongside wood, loaded and empty on bends. After approval register the non-placeable item, metal recipe, English text and separate research. Extend `flume-upgrade` to verify automated crafting after both prerequisites and the new research, no pump or lubricant dependency, no grant on old saves and no recipe bypass by toggles or copied settings.
- [x] 2.2 Resolve both loading limits and the displayed hull from the actual crate. Extend `flume-cargo` for both inventory orders, returning priority, hull-only stock, 48/96 plates, 50 ore, partial batches, compatible top-up, incompatible quality and unsafe spoilage. Verify a refusal keeps the crate available and the next safe dispatch works.
- [x] 2.3 Exercise `flumes`, `flume-corners` and `flume-changeover` with mixed fleets, bot-built routes, wired sluices and crossings. Block a collector halfway through a steel load, cut power and cold-reload; reconcile each hull, quality and item after release and separately after occupied-section removal. Preserve the wooden timing assertions.
- [x] 2.4 Extend `transport-bills` and `flume-rate` and update the README with the verified price and rates. Retain the wooden 345 versus 1,150 iron comparison and 30/45/45/60 ore/s. Compare steel with wood and red belts at matched 100-tile demand, then saturated ore and plates over complete laps. Report inputs, first receipt, useful items/s, kW and kJ/item; investigate deviations from the design estimates.

## 3. [6b] Fish pellets

- [x] 3.1 Add the localized alternate recipe, fish cue, domestication effect and existing-force reconciliation. Extend `biters` and the README feeding example. Verify locked before domestication and available afterward, including upgrades with domestication already earned. Handcraft and assemble separately: one raw fish yields ten existing stable pellets without bonuses; check no reverse recycling.
- [x] 3.2 Use the resulting pellets in a hatch and a trough on a real delivery. Verify unchanged travel credit and return in `biter-return-feed`, no direct fish substitution, successful fish-free synthetic production in both editions and nutrient fermentation only after its Space Age gate.

## 4. [1] Research localization

- [x] 4.1 Fix the courier family keys and descriptions without renaming technologies. Check the entire enabled technology inventory against English names, descriptions, recipe labels and custom effects. Search and inspect every node in the client, including each level and the new unlocks; fail on unknown keys, duplicate level numbers, missing benefits or expansion leakage.

## 5. [3] Research artwork

- [x] 5.1 Render and review each root and upgrade in the design table using the approval procedure above. Inspect tree, details and queue at ordinary size; confirm native markers remain clear. Register approved 256×256 transparent renders with their owning prototypes and check the packaged art against the complete technology inventory, including distinct level renders and expansion-only upgrades.
- [x] 5.2 **[4] Brigade icons:** Replace the common cropped frame with three fitted inventory poses. Check arm, station and junction in inventory, crafting and tooltips; compare placed and robot-built machines and run `brigade` to confirm unchanged handoffs and wired routing.
- [x] 5.3 **[5] Railway postal service:** For the postal entry in 5.1, verify wagon, wheels, fitted rack and mailbag read together, the rack kit remains separate and `postal` still uses existing rolling stock without a custom wagon.
- [x] 5.4 **[6a] Domesticated cargo biters:** For the domestication entry in 5.1, verify visible mandibles, legs and loaded panniers at tree size; compare the unchanged walking worker and confirm capacity and fermentation art cannot be mistaken for the root.

## 6. Integrated compatibility and performance

- [x] 6.1 Build the versioned ZIP from `info.json` with the root LICENSE inside the mod directory. Load the packaged candidate in both editions, each method alone and all together. Disable each on a populated copy and restore it; verify research visibility, recipe locks, safe recovery, no repeated delivery or free research and uninterrupted unrelated routes.
- [x] 6.2 On the same factory compare disabled baseline, enabled but unbuilt, built idle and a small active installation. Report engine version, counts and update time with baseline variation. Check for no reproducible idle regression, no recurring research work and unchanged service schedules under load. Run strict OpenSpec validation against the final planning artifacts.
