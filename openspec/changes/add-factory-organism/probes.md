# Factory Organism feasibility checks

## 1.1–1.2 — handoff accounting and custody

Factorio 2.1.25 build 88022, headless base and Space Age. The player ZIP with the ledger module had SHA256 `e04f1c2e5b3319960d22ee25eed8b05e42d7c68564e651c42f4500daef3e688e`. The companion creates test recipes, seeds stock and calls the packaged ledger. These are isolated native transfers, not the full dispatch or timing benchmark.

- `python3 -B tools/smoke.py tests/organism-handoff.lua --direct-ticks 60`
- `python3 -B tools/smoke.py tests/organism-handoff.lua`

In each edition the uninterrupted ledger matched the server run through tick 10 plus the cold retry on tick 11. At zero reserve a storage attempt failed. One gear from the actual output paid for itself and subsequent withdrawals of two iron and one copper. Four traffic points were consumed, two distinct receivers served and 0.4 transfer and one growth point remained. A second gear could not exceed the rate. A separate cap check discarded overflow.

`transfer_stack` returned false even when two of five plates fit. Use the actual stack deltas, not its boolean. The input held 104 plates in base and 120 in Space Age. A full input refused, then took three after clearance on reload. A normal recipe rejected rare nutrients in Space Age; changing to rare admitted three of nine. Both stacks retained the original spoil tick 600. Base used normal iron with no spoilage.

An indexed tank connected to a pipe rejected a same-segment transfer. A changed recipe filter and 165 °C steam were ineligible. A 300 °C tank offered 10 units and recovered 7.5: 2.5 entered the plant, with cost 0.025 and no income. A full plant returned all nine units to a second plant's output. After reload 3.75 at 400 °C were accepted and 5.25 returned, leaving 26.25 at 400 °C. Segment volumes and weighted temperatures reconciled. The repeated refusal changed neither balance. Final transfer and growth balances were 0.5025 and 1.0375.

## 1.3 — controls and connector constraints

`python3 -B tools/smoke.py tests/organism-wires.lua --direct-ticks 60` passed in both editions. A blank arithmetic combinator supplies separate input and output terminals. A constant combinator on the output terminals supplies the five arbitrary readings an arithmetic operation cannot publish. A real pole received both sets of readings on both colors. Positive G and T reports did not satisfy silent G and T inputs. The fixture toggled each restriction, cleared the bus, removed external wires one at a time and reconnected. Ignore the reporter when counting external connections. Keep the two terminals separate: deliberately bridging the player's input and output networks is not electrical isolation.

`python3 -B tools/smoke.py tests/organism-wires.lua --demo` used the graphical base client at 1280×720 and 100%. The wired roboport keeps its five signal slots in a side panel, leaving the inventory visible. The fast inserter separates Input and Output color selectors and puts Enable if above its operands. On the arithmetic right operand the signal browser shares a window with the constant slider and field. Typing 42 then Escape left zero; reopening and confirming −17 with Enter changed the native parameter. These are vanilla references, not approval of organism artwork or UI.

## 2.1 — core and research

`python3 -B tools/smoke.py tests/organism-unlock.lua` passed in both editions on `fb614bd6850730d06e35e36719818ed27066a548cb46bf13496e01b869cb35f6`. Fresh disabled startup left no placement or unlock. With the method enabled, a second force stayed at 30 points/s and 2 tiles/s through all five upgrades on the first. The populated save retained those upgrades through a disabled server restart and restoration. Fish are mineable in both editions. A fish deliberately near expiry became spoilage in Space Age. The finished core does not spoil and has no recycling recipe. A character crafted it in 900 ticks, placed it and recovered only five gears by mining. Robot removal and undo are later checks.

`python3 -B tools/smoke.py tests/research.lua` with `--demo` and `--demo-space-age` verified resolved English names, descriptions and benefits (24 technologies / 110 strings and 26 / 115 respectively). The temporary native chassis and icons are not the proposed visual design.

## 2.2–2.4 — membership and paid growth

`python3 -B tools/smoke.py tests/organism-territory.lua --direct-ticks 3500` passed in both editions. The harness appended an observer and setting controls to a disposable extraction of `7492e4e22a08033f9f45b4083b9f6b26fa2f02b5731fc8f486616700aaa10456`. Claims, growth and cargo used the mod's real event handlers. A simultaneous arrival went to the lower core ID and the other grew afresh after release. Checked clone, teleport, changed force, a deleted surface, a ghost and a colony nest. The exact diagonal (9.6, 12.8) was checked numerically because native positions are multiples of 1/256 tile. Real entities passed at (2457, 3277)/256 and failed at (2458, 3277)/256. The 16-tile straight span joined on schedule, ahead of a closer assembler.

A pause preserved the two paid tiles and mid-span research accelerated only future ticks. Six 16-tile chests left four tiles of progress and no income. Marking and canceling a bridge did not remove it. Losing one bridge let another six plates through on the next pass at no growth cost. After the last bridge was destroyed during dormancy, seven plates remained at the released branch. Rejoining via the replacement cost 26 new growth points.

## 3.1–3.4 — live dispatch

On the same candidate as the territory tests, `python3 -B tools/smoke.py tests/organism-dispatch.lua --direct-ticks 2000` and `python3 -B tools/smoke.py tests/organism-rate.lua --direct-ticks 2050` passed in both editions. The disposable observer read real balances, seeded edge cases and changed permissions and the runtime interval. In the zero-reserve science case the last pass served two machines and left 0.4 transfer and one growth point. In a separate powered cell an inserter extracted three packs. A productivity module produced two gears from two plates, without credit before handoff. Plant acid supplied 20 units for a net +0.68 transfer and +0.2 growth. Tank acid and a single iron plate exhausted 1.2 transfer points with no growth. A 165 °C source was rejected; at 300 °C the matching plant accepted 40 and stopped. No production counters or progress reads in the method.

The 100-plate recipe took turns with a battery plant missing copper. Removal marks, cancellation, a refused round, two gear producers ahead of two closer chests, a barred chest, forbidden automation, linked stock, a same-count substitution, changing speed, a primed and emptied furnace and rare perishable ingredients were exercised. Five one-second passes and one five-second pass each moved 150 items. Half a second at 30 and half at 240 gave 135. Six seconds asleep added no allowance. A five-second window at 240 moved 1,200 items. Shortening a window after 90 enabled ticks dispatched on tick 91 and not again for another 60 ticks.

Sibling checks passed in both editions with `python3 -B tools/smoke.py` and `tests/item-contacts.lua --direct-ticks 150`, `tests/brigade-direct.lua` and `tests/flume-fleet.lua`. `tests/organism-handoff.lua` also passed a fresh server save and cold retry on this ZIP. None of these checks covers the future cosmetic pulse or constitutes visual approval.

## 3.6 — closed packaging loop

`python3 -B tools/smoke.py tests/organism-loop.lua --direct-ticks 1550` reproduced the same result in base and Space Age on the live-dispatch candidate. After real growth, set both balances to zero, supply electricity to two assembling machine 2s and place one full water barrel in the emptying machine. No chest, tank, pipe, inserter or further material input. After 1,200 ticks both machines had completed ten crafts, with exactly one full barrel back in the same input, no loose water or other stock, **85 transfer points and 25 growth points**. Each round trip moves a full barrel, an empty barrel and 50 water. All three are direct deliveries. Vanilla `data/base/data-updates.lua` marks these recipe quantities as ignored by statistics; the original ledger paid for them. The updated regression failed against that ledger at tick 362 with 1.5 growth instead of zero.

On `932586b0bb8fa220c9ac081738a8fdcf698ac5a29ee9b0b814bbb446647472bf`, rerun the loop command above, both dispatch and rate commands from §3.1–3.4 and the server-save handoff command from §1.1–1.2. All passed in base and Space Age. With no reserve, the empty barrel and 50 water stayed in the output. Granting 22.5 points allowed exactly nine round trips. Both balances reached zero at relative tick 1,440. The next emptying left the same recoverable contents at 1,500 without another transfer.

In the separate dispatch fixture two single-gear handoffs from a half-counted output left 2.4 transfer and one growth point. For 40 steam, a half-counted input limited a three-quarter-counted product to 0.2 growth and 0.48 net transfer. After changing the receiving recipe, the last 20 steam raised totals to 0.35 and 0.94. Ordinary production still delivered three science packs. No production observer was added.

## 5.1–5.3 — superseded three-tendril study

`Tendrils-source.zip` (SHA-256 `02872066ddaf111f6714b91c3fa7fdb017a7c53d767fe274608fc51fe5b65559`) replaces the moving cargo study. The Blender source, sprites and preview companion are outside the mod. Run its `preview.py` from the project root with `CHECK=1` for headless tests or without it for the graphical base client. The companion instruments accepted endpoints on a disposable extraction of the §3.6 build. The three connections, their geometry and the iron starvation check are specific to this layout.

The base and Space Age tests and base client agreed through the recording: five gears and two science packs. The split arch and braid pulsed in place once per second; the chest fan stopped when the assemblers alone exchanged gears. At relative tick 600 the fixture had six iron plates and no transfer reserve. Only the arch and fan faded over four seconds; the idle braid held its appearance. Restoring reserve enabled service at tick 960. Compared branch pixels across idle, peak, fade and recovery and inspected the 495-frame recording at 30 fps. This does not verify general placement, fluid service, reload, other intervals or visual approval.

## 5.3 — approved tissue designs

The user approved all nine revision 3 tissue designs: Split arch, Twist, Fan, Mycelium, Galls, Gills, Carapace, Lace and Corm. The reviewed `Tissue-source.zip` has SHA-256 `d447dc94e257d3f56fc62ee649659220a522ae9384b8bb88fe330b6ec753b181`.

The user also approved the revised starvation and recovery sequence in `starvation.mp4` (SHA-256 `671896e1f74ab302a7cf94de2d926248a4d57830ca8ed5accf1eaa67ffba2e2f`). Affected branches stop pulsing and turn from red to rotten black over 240 ticks at unchanged opacity. Renewed service restores red over 32 ticks. The idle branch stays red. This supersedes transparency, not the healthy artwork. All nine idle and working sprites matched the earlier review in the graphical base client. Base and Space Age headless runs matched the recorded dispatches. The preview used a layout-specific starvation check, not a general runtime detector. Approval does not extend to other model elements, icons or the interface.

## 3.5 — accepted endpoints and live tissue

Factorio 2.1.25, player ZIP SHA-256 `dd8d6a8114b547f5c26e25103dcf3eb657afc8e0590ea781adec9f04ed1503c6`. Both editions passed `python3 -B tools/smoke.py tests/organism-pulse.lua` with a server save halfway through darkening and again with `--direct-ticks 1010` for uninterrupted play. The same build passed `organism-handoff.lua` (server save and cold retry), `organism-dispatch.lua --direct-ticks 2000`, `organism-territory.lua --direct-ticks 3500`, `organism-rate.lua --direct-ticks 2050` and `organism-loop.lua --direct-ticks 1550` under the same harness. The observer is only in disposable extractions.

A full gear input, incompatible acid and 165 °C steam stayed idle at zero reserve. A matching unfunded input darkened. After funding, six plates cost six points and 40 steam at 300 °C cost 0.4, leaving 60 at the same temperature. During the pulse the fixture changed a recipe, withdrew accepted stock before destroying another target, and changed the tank temperature. No charge or refund repeated. Recovery required fresh growth for the replacement. Item and fluid branches kept a one-second beat at one- and five-second dispatch intervals. The README documents both cell layouts.

Compared all 117 packed RGBA frames with the approved originals. Replayed the three six-tile cells with real branches, not the study's scripted starvation signal. Across 588 base-client captures the tissue regions matched; small differences were confined to the inserter side of the right-hand assembler. The core in `core.mp4` (SHA-256 `6c40b240ca841091a477faa91eaa29505ae9a7b97d72000ecc65a9cb939fb2d9`) is still a companion-only preview. These checks do not approve that model or cover arbitrary-span appearance, tip motion, redundancy, dormancy, severance, controls or icons.

## 5.3 — approved core model and heartbeat

The user approved the heart, weathered steel restraint frame and working beat in the idle, working, detail and `core.mp4` views above. This approval covers the placed core, not the inventory or research icons, routing views or windows.

On Factorio 2.1.25, player ZIP SHA-256 `0665150b83de9d22543312e755d6994c932531e573dd7e75b0d37b00205b99c4`, all four heart poses matched `Core-preview.zip` (SHA-256 `834988afac348e73e230b87812e46782cd74efc9365347385c409865827e1593`) and all 117 tissue frames matched the original RGBA pixels. The core region matched in all 588 base-client captures with the companion's artwork and animation removed. Both headless editions matched the original dispatch trace. The three-cell replay still uses the disposable observer to seed balances and read results.

Ran `python3 -B tools/smoke.py` with `tests/organism-pulse.lua` both uninterrupted (`--direct-ticks 1010`) and across a server save, `tests/organism-territory.lua --direct-ticks 3500` and `tests/organism-unlock.lua` in both editions. Verified the synchronized peak on item and fluid service, the idle and disabled pose, startup suspension and reactivation, crafting, placement and mining. These are focused checks, not the full integrated benchmark or release suite.

## 5.3 — approved inventory and recipe icon

The user approved the angled heart and steel frame shown in `detail.png`, `slots.png` and `recipe.png` at the inventory review. The item, its placement target and the recipe product share this icon. The root technology, upgrade artwork and controls have separate reviews.

The Blender 4.0.2 scene and generator live in `art/organism/`. Regenerating from `Tissue.blend` with `icon.py` and `art/brigade/pack-icons.py` reproduced the approved 64×64 PNG byte for byte (SHA-256 `b4f3960cb571e81429fcb4bee1493a3b47764fd2b16c4015aa2e4c28c920c1bb`). Player ZIP SHA-256 `87125df78c7e85ca322eb6b83c50736d8a28885bdd0e7baa9e0689759b45c542` differs from the heart build only in `factory-organism/data.lua` and `factory-organism/art/core-icon.png`. On Factorio 2.1.25, `python3 -B tools/smoke.py tests/organism-unlock.lua` passed disabled, enabled, suspended and restored states, crafting, placement and five-gear salvage in both editions.

Compared the 100%-scale inventory slot and full chest stack against the approved preview in both graphical clients: both crops matched exactly. The quickbar differed by one gray level at one transparent background pixel. Hovering the research unlock showed the correct recipe, heart product and mining warning. The base control and both technology previews used the same player ZIP; only the preview companion supplied the proposed root research graphic (`organism.png`, SHA-256 `262b5507be3a6fb52e3427bb98f13c2ce53ff303818e23bdbcde0421fcfa1730`). The initial benchmark capture did not advance to its post-research marker. The interactive repeats checked the queue before capture, validated 110 English strings in base and 115 in Space Age, and exited cleanly. The research graphic is not integrated or approved by this inventory check.

## 5.3 — approved root research icon

The user approved the restrained heart reaching around a steel chest as the Factory organism technology icon. The approval covers the root only, not Accelerated metabolism, Accelerated growth or the interface. Regenerated the 256×256 `organism.png` above byte for byte with Blender 4.0.2, `art/organism/research.py` and `art/pack-research.py`. The editable scene is `art/organism/Organism.blend`.

Player ZIP SHA-256 `a186df33e9d4729ebe067cc773bda61ca4f1fa75a77811cb84e57adc99be4c5d` changes only `factory-organism/data.lua` and `factory-organism/art/organism.png` from the inventory build. Repeated `python3 -B tools/smoke.py tests/organism-unlock.lua` on Factorio 2.1.25 in both editions: disabled, enabled, suspended and restored fixtures all passed, including upgrade rates, crafting and salvage.

At 100% in both graphical clients, the packaged root matched the approved queue, detail and selected-tree crops exactly. The separate recipe slot matched in base; 24 pixels in the Space Age slot varied by one RGB step, with an identical product row on hover. The disposable upgrade preview supplied only the three metabolism graphics. Queued the root and all three levels, searched for metabolism, selected each result and hovered its effect. Both editions showed 60, 120 and 240 transfer points/s; the English checks resolved 110 strings in base and 115 in Space Age. These checks do not approve or ship the upgrade graphics.

## 5.3 — approved Accelerated metabolism research

The user approved the three pump arrangements shown in `chambers.png`, the before/after queue and the selected technology views. This covers metabolism levels 1–3 only. Compared the three packaged PNGs against `Accelerated-metabolism.zip` (SHA-256 `d61f02ae8e74658c4fb64031b1de91f77221eef2a655e07702410b2a6e54964f`). Fresh Blender 4.0.2 renders using `art/organism/metabolism.py` followed by `art/pack-research.py` reproduced each approved PNG byte for byte.

Player ZIP SHA-256 `7999b0470d642151a7537f9b8b3a1d2dbe20063da5a4c505de65fba5dd57be72` changes only `factory-organism/data.lua` and the three new `factory-organism/art/metabolism-*.png` files from the root build. `python3 -B tools/smoke.py tests/organism-unlock.lua` passed disabled, enabled, suspended and restored states, upgrade rates, crafting and five-gear salvage in both editions of Factorio 2.1.25.

At 100% UI scale the packaged metabolism artwork matched the approved queue and detail crops exactly in both editions. The selected tree crops matched exactly in a base run without any artwork overrides and in Space Age with only growth overridden. A second base capture with the growth preview differed by at most two RGB steps in the level 1 tree crop and one step in level 2. Hovering the three effects showed 60, 120 and 240 transfer points/s.

The separate Accelerated growth preview overrides only the two growth icons. Both graphical clients queued the root, three pump levels and two growth levels, searched for each family and showed the expected 4 and 8 tiles/s. The two queue comparison sheets were byte-identical across editions. Both 256×256 growth sprites reproduced byte for byte from the Blender generator. They are not in this player ZIP.

## 5.3 — approved Accelerated growth research

The user approved both one-tip accelerator designs in `tips.png` and their native queue, detail and tree views. Compared both packaged PNGs and editable scenes with `Accelerated-growth.zip` (SHA-256 `d49e856a6c270954446d450ffe77f8a8170c60d2e6983f8d459458222fdcef44`). The player ZIP `dae60fd449577119fe0ecb205332de79130ca04519b89e591caf1edd8cd1677a` differs from the metabolism build only in the two new images and the shared family icon path in `factory-organism/data.lua`. No Blender files or scripts are packaged.

Factorio 2.1.25, base and Space Age: `tests/organism-unlock.lua` passed disabled, enabled, suspended and restored phases. At 100% scale with no companion artwork overrides, both growth levels matched the reviewed queue, detail and selected-tree crops pixel for pixel before and during effect hover. Checked 4 and 8 tiles/s and the 110/115 translated strings. This completes research artwork approval, not control or remaining world-view approval.

## 4.1, 4.2 and 5.4 — integrated circuit-only window

**Interface decision:** The player approved the revised wired and unwired windows with both manual switches removed. Only the wired **Enable if** and **Grow if** conditions may restrict operation. This supersedes the manual controls in the original comparison below. It does not sign off on the world views or multiplayer tests.

**Verification:** Factorio 2.1.25, player ZIP SHA-256 `2c49d5031c9a259724bb1e8fab56cfe96a2847ea4db7d3b16245d751c5f56875`. At 1280×720, base at 100% and 75% and Space Age at 100% showed the same open window unwired, wired, growth paused, asleep, disconnected and recovered. The circuit pane disappeared on the last external disconnect. The two manual switches were absent throughout. At 100% in both editions, Escape discarded 42 and Enter stored −17; the settled condition rows differed only at that operand. The first base frame after Enter still showed the picker, so the comparison uses the settled window and the reopened field. Settings paste changed the operand without replacing reserves or tip progress. A disposable headless translation check resolved all 30 panel strings in each edition. The original graphical research fixture does not finish a headless test; the translation-only copy explicitly finished after its assertions.

Run `python3 -B tools/smoke.py tests/organism-circuit.lua --direct-ticks 960` and repeat without `--direct-ticks 960` for a server save during sleep and cold resume. Both modes passed in both editions. A revived core ignored obsolete off flags. Both wire colors reported 87 growth, 4,998 transfer, two machines, two stores and two receivers. A growth hold preserved the tip while deliveries continued. Full sleep froze the balances, elapsed service time and budget. Removing all external wires restored automatic work despite the private reporting links; reconnecting a silent bus restored the stop. Live signals resumed both activities. The extended fixture below also checks that two gears and one copper plate delivered to one machine count as one receiver, not three deliveries or two endpoints. Both wires reported 5,001 transfer points and one receiver, then zero receivers after the empty pass. Destruction left no meter entities.

### Earlier comparison — manual switches superseded

Factorio 2.1.25, 1280×720. The disposable study adds a panel, signal reporters and control hooks to an extracted copy of `dae60fd449577119fe0ecb205332de79130ca04519b89e591caf1edd8cd1677a`. There is no panel in the player ZIP. The base client showed the same open window unwired, wired, with growth paused, with the whole core disabled, after disconnect and after recovery at 100% and 75%. Compared the native fast inserter, roboport and arithmetic picker at 100%. The scene supplies gears and empties inputs to exercise the controls, not to demonstrate a self-sustaining factory.

At 100%, typed 42 in the right operand and cancelled with Escape (stored 0), confirmed −17 with Enter, manually disabled and re-enabled the core against a true condition, then reopened the picker (still −17). The independent growth condition stayed at zero. Removing external wires hid the circuit panel and resumed growth; reconnecting a silent network stopped it again. With growth alone paused, the tip stayed at 300 sixtieths of a tile, two receivers were served and the reserves rose from 92 to 94 and 5,014 to 5,016.8. The next full stop held both reserves and reported zero receivers. This is not integrated control, multiplayer or lifecycle acceptance.

The original meter test compared the pole to the floor of the same ledger. The panel showed 5,014 while the pole saw 5,013 because the balance was 5013.9999999999964. A smaller regression against the same ZIP (five gears and fifteen plates, starting at 5,000) failed at tick 10 with 5001.9999999999982. Carrying the summation error between handoffs fixes this without rounding genuinely short balances up. Rechecked the same panel code headlessly against an independent first-report expectation of 5,014 on **both** colors in both editions. The graphical captures precede this accounting change.

Player ZIP `e14f90817e11fde770fd3d3bfe363bfbc9890eadbaea41b138813cf10d2d2336` differs only in `factory-organism/ledger.lua`. Both editions passed `python3 -B tools/smoke.py` with `tests/organism-handoff.lua` (direct 60 ticks and cold retry), `organism-dispatch.lua --direct-ticks 2000`, `organism-loop.lua --direct-ticks 1550`, `organism-rate.lua --direct-ticks 2050`, `organism-pulse.lua` (direct 1010 ticks and cold retry) and `organism-territory.lua --direct-ticks 3500`. The handoff regression also checks a tiny real debit below the whole-point threshold and 100 single-unit fluid credits.

The Space Age graphical study at 100% also recorded the open-window disconnect/reconnect, Escape at 0, Enter at −17, manual off/on and Escape at −17 after reopening. Inspected the populated window and quality-aware picker. `Core-interface.zip` contains the review captures; `Study-source.zip` retains the separate preview and test drivers, including the strengthened post-fix wire expectation. Neither archive is a playable mod.

## 4.2–4.4 — copying, rebuilding and restart

Factorio 2.1.25, base and Space Age. The player archive `290d1b77b72e38d78588e3400b6105e7b62e562a011a8dc492a5b3dea228999d` differs from the window build only in the handling of sparse signal rows in `factory-organism/circuit.lua`. Run the following fixtures with `python3 -B tools/smoke.py tests/` followed immediately by the filename and options. The harness adds inspection hooks to disposable copies, not the player archive.

- `organism-plan.lua --direct-ticks 5200`: marking halted a paid tip and cancellation resumed it. Scripted capture called the actual blueprint writers, then exported and imported the item. Factorio serialized non-contiguous signal slots as string keys. Reading only numeric keys lost the choices. Both the rotated (core first) and reflected (wire endpoints first) robot builds now retain G and Z in positions one and five with the middle slots blank. Each used one fresh core. Pasting a different threshold stopped a populated copy without resetting it. Destruction released stock, and player mining returned five gears without touching 31 plates or 800 water. The sibling `transport-plans.lua --direct-ticks 5000` also passed.
- `organism-undo.lua --demo` and `--demo-space-age` used the preceding window build, before the sparse-signal fix. In each graphical client a construction robot returned five gears. One native Ctrl+Z after `TG_UNDO_READY` fired `on_undo_applied`. A ghost waited 90 ticks without a core. Supplying exactly one core produced fresh reserves, no inherited territory or turn, then new growth. All 27 plates and 613 water stayed in their buildings. This unwired undo does not exercise sparse blueprint settings.
- `organism-suspension.lua`: on a populated save the disabled core stopped reporting. A cut bridge released the tank with all 713 water. A conventional assembler made three gears and a brigade delivered 30 plates. After restoration the assembler's full output correctly blocked the first pass at +41 ticks. Draining the gears allowed six plates at +101 ticks, leaving 39.25 transfer points. The existing paid tip reached a second chest in the meantime, so the pole correctly reported two stores, not one. No disabled time was credited.
- `organism-resume.lua`: a pair of territories each had a partial delivery, a paid tip, two alternating stock sources and a gear ready for direct delivery. One slept on a silent circuit. The uninterrupted trace covered relative ticks 650–760. Reopening snapshots at 659 and 661 reproduced the exact 101- and 99-row suffixes, including source, consumer and ingredient turns, budget, tip, payments, stock and actual receiver signal. At 660 the first organism moved one gear, funded three more plates and retained 0.9 points. The other stayed at 23 ticks of earned service even after removing its input wire. Removing its last external wire (the output) at 680 restored automatic service; it made the same delivery at 717.

- `organism-join.lua`: use the same test extraction and companion as `organism-resume.lua`, keeping that file alongside the join entry point as a module. Start a private loopback server without auto-pause, connect a full client, wait for `TG_WAIT_JOIN` at relative tick 659 and connect a second full client. The synchronized join resumes simulation. In both editions the server and both clients each wrote all 101 rows (660–760) to `script-output/resume.txt`, identical to the uninterrupted run's corresponding `TG_TRACE` payloads. All six files had SHA-256 `355146bb2a52d72ef398c4442e6353b0efcf154f0ff9a195c9ca5325210b099c`. All processes exited cleanly without a desync.
- After the base-game join, a disposable observer checked two native editors on the same core. Drafts 42 and 73 left the threshold at zero. Confirming 42 dismissed both pickers; a stale Enter did not overwrite it. Revoking paste permission during a fresh draft of 88 closed the window. Reopening after restoration still showed 42 and allowed 19. The first player picked up and returned all 13 plates through the window. Moving the second player out of reach and pressing Escape on the first closed both views. The extra editor sequence was not repeated in Space Age.

## Growth and reinforcement preview (5.1–5.2, not integrated)

Factorio 2.1.25, disposable copies of `290d1b77b72e38d78588e3400b6105e7b62e562a011a8dc492a5b3dea228999d`. The preview adds a forked tip, thin alternate vein, resting tint, cursor radius and selection corners. `Growth-and-reinforcement.zip` (SHA-256 `5e9d43d85569ef088d4e6016135796b3e78104717e3676c2121588ab08a9bfb9`) includes the editable Runner and Seeker collections, render scripts and three exports. The review harness and candidate `sprout.lua` are preserved with the film outside the repo. No approval inferred from these checks.

- The base client and both headless editions agreed on all 98 ordered state and branch observations. The first tip targeted storage. A second chest interrupted the thin diagonal vein without advancing it; the vein finished after expansion. Four claims took growth from 100 to 76; reinforcement cost nothing. The territory, pulse (including cold restart) and walking fixtures passed in both editions with the preview installed. The alternate path did not depend on reinforcement. Item and fluid branches kept the same beat at both intervals and the saved shape survived reload.
- After actual gear and science production the fixture emptied the reserves with iron still available. Two affected branches reached full blackening at tick 1080; the idle science branch stayed red. Restored funding resumed service at 1200. The circuit stopped the core, then released it; destroying the core left no render objects. The first attempt had surplus ingredients and earned its way out of starvation; the final scene explicitly asserts the affected and unaffected states.
- Walking across bare ground and across tissue ended at the same relative position (5.34765625, 4.5). Placing a belt from the cursor succeeded on both paths without losing the claim. In a separate graphical run the placement ring cleared, hover showed four sets of corners and moving away removed all 32 guide segments.
- `Factory-organism.mp4` (SHA-256 `e5427b3ad2f29d375f50a936477c44ae306c9427f9d108fb1a585589eee16bb3`) uses every other simulation tick at 30 fps. Compared all 740 decoded frames to their native captures, inspected consecutive tip frames and checked the idle south span over 20 source frames. The engineer's moving shadow crossed that span; excluding its footprint measured after severance left identical idle crops. The separate download contains the identical MP4.

## Approved in-place growth (5.3) and integrated safety checks

The earlier placement, selection, resting and working views were followed by a slower comparison and a revision to the motion. The user rejected the sliding tip. `Root-comparison.mp4` compares the old and new motions at the same one tile/s. `Root-growth.mp4` shows the revised plant at normal zoom with Alt off through dependent gear and science production. The user approved this revision and explicitly chose **1, 2, 4 tiles/s** for base growth and its two technologies. This replaces the earlier timing, not the approved icon designs, reach, charges or transfer rates. The nine approved resting textures and the thinner spare vein now emerge progressively. No Seeker is shipped. Review archive SHA-256: `8621ff641e75b7386ee7a6de5e808f6099a69c35b36fe72c0f8a4b037e2f9980` (videos), `f9175c86d6f78da40c57cc54f7390e1244b2b1b96c9f1f24bf8d583a4cb33518` (source).

Reopened `art/organism/Runner.blend` in Blender and regenerated the vein, reach ring, ten growth sheets and layer table with `runner.py` and `germinate.py`. Compared them byte for byte with the review. The generator reconstructs each original RGBA pose from its 16 disjoint layers. Use `no-crop` throughout: a cropped mature pose shifted on contact in the first study. The final comparison measured zero translation at all four contacts.

Factorio 2.1.25, base and Space Age, player ZIP SHA-256 `9c761d0ee5047df033fe0a322e56fa9baa3d4c04cd4a1e3b68a5694710da7228`. `python3 -B tools/build.py` verified the archive against the source tree. Checked the internal license, all 29 organism PNGs and absence of preview and inspection interfaces. Run `python3 -B tools/smoke.py tests/organism-NAME.lua` with the following names and options. Both editions passed:

- `growth --direct-ticks 1150` and `growth` with a cold save. Half of the first four-tile span was visible at tick 120. An interrupted spare vein and paid five-tile span held their exact stages through circuit sleep and a server restart. Contact at 891 retained the original shape. The three claims cost 12 points, reinforcement cost nothing, six plates arrived and mining the endpoints left two plates in stock.
- `territory --direct-ticks 3500`, `rate --direct-ticks 2100`, `dispatch --direct-ticks 1940`, `loop --direct-ticks 1600`, `plan --direct-ticks 5200`. Research changed an in-flight span from 31 to 33 to 37 sixtieths of a tile. The ten-tile claim arrived at tick 233, not 232, costing ten points. Fixtures that need the former two-tile pace now research level one explicitly.
- `handoff`, `pulse`, `circuit`, `resume`, `unlock` and `suspension`. The two restart checkpoints matched uninterrupted delivery traces. Both startup sequences passed through disabled, enabled, suspended and restored states. The pulse case retained the same one-second cadence and four-second starvation duration.

- Shared checks: `python3 -B tools/smoke.py` with no arguments, `tests/transport-bills.lua --direct-ticks 60`, `tests/item-contacts.lua --direct-ticks 150` and `tests/transport-plans.lua --direct-ticks 5000` passed in both editions. A disposable direct-test variant of `tests/research.lua` with the panel keys resolved 140 English strings in base and 145 in Space Age. Growth effects read two and four tiles per second.
- Compared all 1,320 captures from the unmodified player ZIP in the base graphical client against the approved study. 1,282 PNGs matched byte for byte, including the two frames before and after each of the four contacts and the contact itself. The early placement dust differed. The real machines completed eight gears and one science pack. No observer was added to the mod for this run.

## Integrated idle-work revision (6.1–6.2)

Factorio 2.1.25 build 88022, Linux. `python3 -B tools/build.py` produced
`transportation-galore_0.2.0.zip`, SHA-256
`387ed9a9af97527bb6a6433383efec6da5974bd63591cd451ffbea7a4f5501e1`.
Verified all 347 entries against source, including the root license inside
the package, the English locale and 29 organism PNGs. Only circuit, control,
dispatch, panel and territory Lua changed from the full growth capture above.
The engine's `--dump-data` with only the ZIP and bundled mods in both editions
resolved 1,920 sprout sprites, six distinct single-image 256px technologies,
the 64px core item and matching entity icon. The recipe inherits its single
product's icon. No icon array overrides the approved art.

The base client repeated the one-tile/s study on this ZIP. All five sampled
transition windows matched the approved study exactly, including three frames
on either side. Of 75 samples, 73 were byte-identical. Differences were at
placement (frame 0) and within the new chest area (frame 660, x 590–625,
y 447–476). The run finished with eight gears and one science pack.

Headless commands below use `python3 -B tools/smoke.py tests/NAME.lua` in
both profiles. The harness injects observation and blueprint bridges only
in disposable copies, never the player archive. Checked the ZIP hash, native
markers, exits and actual test completion, not just map creation.

- `organism-growth` (also `--direct-ticks 1150`), `organism-resume`,
  `organism-pulse`, `organism-handoff`, `organism-unlock` and
  `organism-suspension` passed. This includes cold recovery of a partially
  paid root and paused reinforcement, and the two startup transitions.
- `organism-rate --direct-ticks 2150`, `organism-territory --direct-ticks 3500`,
  `organism-dispatch --direct-ticks 1940`, `organism-loop --direct-ticks 1600`
  and `organism-plan --direct-ticks 5200` passed. Reversing metabolism halfway
  through the last test window delivered 135 plates, then the remaining 15.
- `organism-circuit` and `organism-circuit --direct-ticks 1100` passed,
  including the open-window wire attachment in the direct run. A separate
  60-tick companion also checked live disconnection and reopening while wired.
  The direct research translation probe (`--direct-ticks 1000`) verified 140
  strings in base and 145 in Space Age, including the 2 and 4 tiles/s upgrades.
- `brigade`, `transport-bills --direct-ticks 60`, `transport-plans --direct-ticks 5000`,
  `item-contacts --direct-ticks 150` and `transport-suspension` passed.
- `transport-routes` initially failed at the base idle biter population check.
  Replaying the same save showed one saddle and three workers: without a trip,
  all six pellets went to breeding. The matched benchmark now starts both
  runs with one fed worker and one saddle. Suspension retains its real hatch.
  All 40 phases passed on retry. Both editions received 0 in all idle runs,
  then 56 postal, 140 biter, 350 magnetic and 2,000 quantum items per active
  run. Each method retired its listener after the separate drain.
- `transport-benchmark` passed all 20 phases, including both dormant and
  drained factories. Each of three active runs per edition recorded the same
  brigade/flume/courier totals (1,500 / 2,976 / 72) and direct deliveries of
  30 plates per 120 ticks. This is a shared-system regression, not the idle
  acceptance benchmark below.

A clean `git checkout-index` export using a temporary index with the proposed
files rebuilt the identical ZIP. This was not a checkout of a published commit.

The original `organism-benchmark` **failed** all four comparisons of a placed
core without stock against disabled. The user clarified that the +0.01 ms/tick
limit applies to the enabled method **without a core placed**. The original
`empty` cases (now `idle`) measured −0.001481 and −0.001852 ms/tick in base,
+0.006674 and −0.006152 in Space Age at one and five seconds respectively.
The original `idle` cases (now `settled`) remain separate measurements.
The never-built and sleep/wake/removal checks passed. See
`docs/transport-balance.md` for the raw comparisons and vanilla controls.
No native or Lua timings are deducted. The threshold is still enforced at
each interval in each edition. A partial rerun overlapped other graphical
clients (+0.073696 ms/tick, base one second) and was stopped, not pooled.

With the renamed cases on the identical ZIP, the full rerun passed the eight
untimed checks and the active receipt assertions. Idle minus disabled was
+0.002852 and −0.018038 ms/tick in base, −0.001374 and +0.082950 in Space Age.
The command exited 1. Two graphical clients ran concurrently during the last
comparison. Its idle run means ranged from 0.145833 to 0.494358 ms/tick.
This is a failed timing run, not evidence that the five-second setting starts
an organism handler with no core.

After the graphical clients exited, replayed the same Space Age five-second
saves in fresh directories in both orders: idle, disabled, disabled, idle.
Each group used the same ZIP, 6,000 warm-up ticks and three 6,000-tick
measurement windows. Both idle-minus-disabled comparisons were within the
limit (−0.002103 and −0.004349 ms/tick; combined −0.003226). This focused
repeat does not change the failed full command's exit status.

`python3 -B tools/smoke.py tests/organism-colors.lua --direct-ticks 310`
passed in both editions on the integrated ZIP. Red alone, green alone and
both inputs together controlled a condition on G while the chosen output
wires reported 100 G. Each negative input still stopped the core. Removing
all wires restored automatic operation and removed both private transmitters;
reconnecting green restored control. No color has a fixed role.

## Local dispatch and production

On the same integrated ZIP, `python3 -B tools/smoke.py tests/organism-locality.lua --direct-ticks 2200`
passed in both editions. A counter wrapped dispatch in the disposable copy
only. In successive ten-second windows one mixed territory entered dispatch
ten times, then twice at the five-second setting. Each window transferred
one gear and 20 acid directly, netting 4.08 transfer and 1.2 growth points.
Two stocked sleeping territories had zero visits in both windows. Disconnecting
one silent bus gave exactly one visit there and none at the other sleeper.
This checks cargo work, not the separate membership and circuit safety checks.

`python3 -B tools/smoke.py tests/organism-factory.lua` passed creation,
server snapshot and cold replay in both editions on the unchanged archive.
Both cold logs matched on all production markers. See the production tables
in `docs/transport-balance.md`. The gear arm sits at x=12, not inside the
gear machine at x=11. The first fixture drafts exceeded the sulfur slot and
water input capacities and attempted to write read-only `LuaEntity.active`.
The passing run uses bounded water feeds and a native deconstruction mark.
The unlock fixture checks all levels, the other branch and an untrained force;
the rate fixture checks the live change and reversal without repricing a pass.

An additional unpinned full timing run exited 1: base idle deltas +0.018363
and +0.001784, Space Age +0.009889 and −0.166006 ms/tick. Other Factorio
processes overlapped portions of the run. The failed base comparison is
retained; the large negative difference is not a speedup. All eight untimed
checks and all active receipts passed.

The isolated full run (`taskset -c 3 python3 -B tools/smoke.py tests/organism-benchmark.lua`)
exited 0 with no other Factorio process observed at 0.5 s intervals. All
four idle deltas passed: +0.005995, +0.000447, −0.006349 and −0.001821 ms/tick.
All 20 state logs contained three receipts apiece (2,400 or 480 plates per
active run and zero otherwise); all eight independent retirement and wake
checks passed. The complete comparison is in `docs/transport-balance.md`.

## Standalone workshop saves

Exported separate base and Space Age saves in 2.1.25. One tier-three gear
assembler supplies three tier-three automation science assemblers through
the core alone. Only finished packs have an outbound belt. The green wire
connects the constant combinator below the core to **Enable if A > 0**.
Switching it off halts deliveries while the powered machines drain. Enabling
it again restores the route. No signal color has a fixed role.

After the warm save, both maps were saved again at normal speed on loopback
without the scene mod. A read-only observer on disposable copies confirmed
that the setup mod was absent. At 0, 3,600 and 7,200 elapsed ticks both
editions had 27/72/117 finished packs, 41/85/129 finished gears and 24/69/114
packs extracted. Neither the builder nor the observer is required to play.
The stocked inputs are finite; the demonstration uses an electric energy
interface for power. Save SHA-256:

- Base: `184921ee3d329fcfa3b0c3fd310f5447accb2a1eff549ebe0eb739cf207447b3`
- Space Age: `1cc681d4aece2dee2f306f84b6701b530157a622b65231ef70ebbca7730cb69b`

`docs/factory-organism.mp4` is a continuous base-client capture at normal
simulation speed. Signal A went off at 7 seconds (32 packs finished). Nine
more finished from buffers. Both production and chest count held at 41
through seconds 23–28; after restoring A the final frame had 47 finished,
43 extracted. Both headless editions reproduced the milestone counts. All
nine pilot frames matched the full capture. All 1,140 source frames were
two ticks apart and all 1,140 encoded frames decoded at 30 fps over 38 s.
Inspected the decoded transitions, belt, idle hold, recovery and captions.
Video SHA-256: `a442260123f789f12e51506407d3e011cbedde85ff2f7dfad50e37e79ce5c9d7`.

## Superseded experiment

Polling machine progress every five ticks added 0.005761 ms/tick in base and 0.005063 in Space Age for 32 idle assemblers. Ten-tick sampling could miss a complete eight-tick gear craft followed by a recipe change. Neither sampling scheme is part of the current design. These measurements do not represent the integrated method.
