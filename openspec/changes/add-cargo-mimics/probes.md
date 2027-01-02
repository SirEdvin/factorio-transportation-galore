# One-tile feasibility checks

These are companion-only engine tests, **not** tests of a shipping method or approval of its appearance. The companion uses temporary vanilla graphics. The player ZIP underneath was Transportation Galore 0.2.0, SHA-256 `c0be817d361e346c4725982c74014e5b6dba0012f9f750e77e21ad7b9b6bb3a7`. Factorio 2.1.25 build 88022, seed 1, base and Space Age, isolated by `tools/smoke.py`.

## A stationary terminal and a removable chest

`python3 -B tools/smoke.py tests/mimic-probe.lua --direct-ticks 1600`

The bay has zero slots, forbids automatic insertion and removal, and collides with objects, loose items and water, not the walking unit. The visitor is a separate, unwired container with a player collision layer, 48 ordinary slots and a native bar. Each departure swaps real occupied slots into a non-interactive private container that follows a native unit. After the unit enters the destination tile the probe replaces it with a new chest at the exact bay center and restores the slots and bar.

Both editions finished at tick 937. Four independent arms (N/E/S/W) first faced a vacant site. Each retained its iron during two absences, including a departure 25 ticks into the second swing. Absences lasted 258–325 ticks. The same arm delivered after each return without reset. Only then was it turned around to unload both plates through a filter. Seven copper plates stayed behind the bar in slot 48. Both colors remained connected at both stops; no loose stacks remained. The source, hand and carrier ledger was checked on every tick.

`python3 -B tools/smoke.py tests/mimic-probe.lua --demo` (replace `--demo` with `--demo-space-age` for the expansion). Click the left chest, Shift-click the copper, change the red bar, close, open and close the empty bay on the right, then use the supplied wire from the pole to the **right edge** of the occupied tile. Reopen the chest at its center.

A full-width high-priority chest intercepts the wire even without a connector: the client says it cannot connect. The proof leaves the right 0.32 tile exposed, with the connector at +0.34. In both graphical clients the center opened the chest, the transfer and bar edit persisted, the empty bay opened, and the exposed edge accepted the wire without blocking the next center click. The model needs a visible terminal there. The collision layers alone do **not** enforce bay-only construction; the production placement guard, visitor removal, invalidation and live approach checks still need their own tests.

## Staging orders and preserving custody

`python3 -B tools/smoke.py tests/mimic-custody.lua`

Keep the pending visitor order in the bay ghost's tags. Only on the real host build does the companion issue a visitor ghost. In two separate networks, four construction robots per network received only bays or only visitors first. Cancel one visitor request after host placement and one host before placement. Reload the partial build before supplying the missing parts. In each edition three bays and two visitors were paid for by five native builds, the cancelled spare visitor remained in supply and no loose items or ghosts remained. This tests the dependency, not blueprint capture or stamping.

An occupied slot 48 interrupted both handoff directions after one successful slot swap. The successful prefix returned to its original owner. Two loaded walkers departed; one died, leaving all 18 items in a local salvage chest. A separate process loaded the other while its path command was active, with the companion startup switch off. It stayed stopped for 100 ticks of observation, 11 plates were drained and after re-enabling only seven remained for return. No live pack or walker remained after docking. All three server snapshots and the final replay passed in both editions.

The probe uses a clear recovery location and a scripted native drain. It does not establish a production recovery interaction, blocked salvage, special-stack behavior, full blueprint handling or the cost of following a moving unit.

## Native interaction references

Run `python3 -B tools/smoke.py tests/mimic-references.lua --demo` at 1280×720, then repeat with `TG_COMPACT=1`. At each `TG_VIEW`, click the entity four tiles north of the character, leave it open for the screenshot, then close with Escape. The fixture moves the player between nine views. The observed scales were 100% and 75%. Retain the settled client frames as well as the game screenshots: an opened entity can precede its rendered window.

- Shift-click the first stack in the unwired steel chest. At both scales the character gained 20 iron. The chest showed the restriction bar and 85 cable. The wired chest and roboport added a right-hand circuit panel without replacing inventory access. Robot statistics had their own checkbox and signal slots.
- The wired train stop split input (including Enable if) from output (including separate contents and stopped-train controls). The unwired stop had neither section. The wired decider showed 35 iron, both conditions green and A = 1. In the unwired decider click the first constant, type 99 and press Escape. The picker closed, the parent stayed open and the stored value remained 20.
- In the locomotive, click the pencil beside Plates, press Ctrl+F and type `gear`. Only Gears remained. Escape exited search, a second Escape dismissed the picker without replacing Plates, and the schedule stayed open. Switch Manual → Automatic → Manual. The stops are off the rail: the status changed from Normal to No path and back, independently of the schedule. These views test controls, not train delivery.

## Production logic, before model and control integration

Factorio 2.1.25 build 88022, seed 1, both base and Space Age. Run each row with `python3 -B tools/smoke.py tests/` followed immediately by the listed filename and options. The unlock check uses the player ZIP with the other methods off. The remaining Mimic fixtures append `tests/mimic-driver.lua` to the extracted copy only. It invokes the real route and blueprint functions, inspects identity and subscriptions and can inject transfer refusals or stale results. These are not player GUI interactions or final-package acceptance. Hashes identify the underlying development ZIPs, not the instrumented copies.

| Fixture | Observed in both editions | ZIP SHA-256 prefix |
| --- | --- | --- |
| `mimic-unlock.lua --direct-ticks 3000` | Locked versus researched force, exact hand crafts, other methods off. | `ab6811fbb58b` |
| `mimic-route.lua --direct-ticks 3000` | Native paid placement, four arm directions, two visits and retained wires. 90 tiles in 613 ticks empty, 614 loaded with a refused handoff, 695 around a wall. Real slot 48, bar, tagged worker, partly used magazine, equipped armor; uncommon quality and spoilage in the expansion. | `257ad04e28bf` |
| `mimic-fleets.lua` | Both active on tick 287 after reload. Worker first: 1075 then 2644. Mimic first: 425 then 1075. One receipt of 20 iron and 17 copper respectively; both listeners detached. | `5f81d6965931` |
| `mimic-logic.lua --direct-ticks 14500` | Priority, modes, equal-total changes, reservations, scope, contention and a spare bay. Two rounds produced 20 gears from 40 plates. The fixture supplies machine energy. | `6d84e5a0b496` |
| `mimic-wires.lua --direct-ticks 750` | 200 → 0 → 150 → 0 → 200; feedback with 30 external and 200 local read 230, not 430. A one-tick opening admitted one visitor without recall. | `6d84e5a0b496` |
| `mimic-path.lua` | Seven loaded routes including a character at the destination, a sealed nearer stop, rename, destruction, transfer and replacement. The last walker remained still while blocked; one refreshed alert after cold load, none after recovery. Receipt at tick 3161. | `257ad04e28bf` |
| `mimic-plans.lua` | Capture while walking, two native robot networks with opposite supply orders and cancellations. Six paid bays, two empty Manual visitors and one spare carrier. Stock, mode and destination bar survived settings paste. `transport-plans.lua --direct-ticks 5000` also passed its 14 sibling placements. | `4d40aa65e50f` |
| `mimic-recovery.lua --direct-ticks 700` | Player mining and `LuaEntity.mine` against a full construction robot cargo inventory refused. Forced loss and field mining recovered remaining equipment. Crowded death retained 29 plates and a tagged worker, then spilled only those items after clearance. | `257ad04e28bf` |
| `mimic-resume.lua` | Independent cold replays of waiting, blocked, recovery, partial unload and claimed matched 47, 41, 31, 25 and 19 once-per-second samples of the continuous run. In a separate disabled copy, the colony delivered 20 iron, the parked load fell from 15 to 9, a mined walker stayed gone and only the survivor resumed with 20 of its original 31 plates. | `5f81d6965931` |

Two engine details matter: native fallback wandering after a failed command is not progress, and a server save includes the movement phase after the initiating `on_tick`. Compare the frozen walker and physical inventory with the saved position at configuration change, not the preceding script sample. The live paste event also copies a vanilla bar before the post-paste callback; restore the destination bar before evaluating a program that could depart immediately.

## Model preview, not integration or approval

Regenerate outside the mod with `blender -b -t 3 --python-exit-code 1 -P art/mimics/shell.py -- FRAMES` (Blender 4.0.2), then `python3 -B art/mimics/pack.py FRAMES DESTINATION` (Pillow). The separate model archive includes editable scenes and the review-only motion adapter and fixture. Base Factorio 2.1.25 loaded preview ZIP SHA-256 `a1b9fae25c6da72a4eb0e4469737f7f3beaaee3b37fa38e343a5a5e771c0bf49` built over `5f81d6965931`. All staged images matched the archive. This is not the shipping ZIP.

At zoom 1, Alt off, the loaded walker passed the outbound checkpoint at tick 172, docked at 328, passed the empty return checkpoint at 398 and parked at 554. Both plates became four cables. The 303-frame capture spans ticks 30–634 at two ticks per frame (30 fps at normal game speed), including the stationary hold. Checked the wall detour, character crossing, inserter handoffs and both folds. The bay now draws below the parked chest. The preview eases the shell, shadow and load from the native stopping position to the tile centre during folding instead of snapping at chest creation.

Another 90 captures covered north/south contention for the same bay and both returns. The matching Alt-on view changed only the vanilla assembler recipe; no world text or route markings. Checked both inventory icons, the research queue, technology artwork and unlocks at UI scale 1. Recheck the integrated animation, interactions and resolved icons after model approval; the diagnostic holds are not production scheduling.

### Steel chest revision (superseded)

The first shell failed visual review: it read as a machine rather than an ordinary steel chest. The replacement uses the same ribbed steel body and recessed pull for the parked, unfolding, walking, inventory and research poses. The legs tuck inside the skirt. The bay, its shadow and its icon are unchanged. Compare the parked visitor directly against a steel chest and an empty bay, not just against the earlier model.

Base 2.1.25 graphical preview `8d63c1529d2bf7cc519f756db73a5c6eaed1c27a53f1804404b1cecbb9a3fe2b` repeated the trip, timings, four cables and both additional approaches above. Checked the handoffs, turns, character pass, Alt-mode, inventory and research views. Matching idle and loaded stills differed from the first preview only around the carrier. All six saved Blender scenes reopened and rendered pixel-identically to their corresponding source frames. This supersedes the first preview for model review only.

### Native chest appearance (four-leg gait superseded)

The second preview still differed in finish and proportions. Preserve the parked visitor's native steel chest picture. Reference the same game-provided body layer above original Blender legs during lift, travel and landing. Do not bundle the game sprites. Use a translucent projected shadow during movement: drawing the native shadow mask as a normal sprite produced an opaque patch. Keep the angled Blender chest for the two illustrations only.

Base 2.1.25 graphical preview `79dc5f2f7930614b2d630f76debcbc4bc7a8df273c6eb1d2e505ce44e77bd6b3`: replacing an ordinary steel chest with a docked Mimic on the same tile changed no pixels in the central 28 × 32 area at zoom 1 or 56 × 64 at zoom 2. The outer edges differ slightly with the platform underneath. Verified the same delivery, return and north/south approaches, and identical inventory and research crops to the prior review. This visual fixture does not establish discoverability of the occupied bay's wire target; check that separately with the interface.

### Many-legged gait (approved with the simplified icon below)

The Luggage reference suggested a ripple of small feet instead of four outriggers. The original mechanism has three banks of six telescoping legs. The 16 poses per heading advance by distance, one cycle per 0.96 tiles, with 5–9 feet planted in each pose. Carry phase across turns, settle on all feet when stopped and walk to the bay centre before folding. The world chest, bay and parked scene are unchanged. The angled icons now show the same rows of feet.

Base 2.1.25 preview `ae6f751682b06ebe53ed9cae25021dc20ec5e4a1ee018104d4c6454cbc8a5d5c` and the payload-identical headless fixture completed six trips across eight headings. A 12-tick hold at the north approach left the feet planted before travel resumed. The main trip delivered two copper plates for four cables and returned empty on tick 554. Checked 605 consecutive ticks at normal zoom, 457 close-ups and 90 approach samples. Reopened all seven Blender scenes and compared the renders to their source frames. The review adapter is still outside the player package; repeat the stop, turn and docking checks after integration.

### Three parallel deliveries and simplified research icon

Model approval covers the native steel chest, 18-legged gait, bay, item icons and simplified research illustration shown in the final batch. It does not cover the configuration windows.

Base 2.1.25 graphical preview `cd2f3e90561d485a133dafd7c74bcdd2a976050547aafb94b1267c031a6ff7f5` differs from the preceding preview only in `cargo-mimics/art/research.png`. The illustration shows the walking chest without the copper stack or bay. The three visitors walked east together on ticks 107–309 and docked separately on ticks 321, 330 and 339. Copper plate, iron plates and a gear fed separate assemblers, yielding two cables, one gear and two belts. The belt assembler already held its iron plate. The 60 fps film uses one continuous camera and all 418 ticks from 41 to 458, with Alt-mode off.

## Integrated model, before window integration

Development ZIP `4fe3e123eec0ab3bab4accb193156b7a300d852a9e346e1c4610c424d9082084` includes the 287 reviewed sprites and runs the gait as part of the trip, not a review adapter. With only the diagnostic control interface appended, all 418 base-client PNGs from the three parallel deliveries matched the approved captures byte for byte. The research window matched as well.

Repeated all nine Mimic commands in the production logic table against this build on both editions of 2.1.25. Including unfolding and folding, the 90-tile run took 637 ticks empty, 638 loaded with a refused handoff, and 719 on the detour. The mixed fleet snapshot now waits for real displacement beyond the first tile rather than sampling during unfolding. The obstruction test compares every blocked sample against the position saved before shutdown, not a presumed first replay tick. Both fleet completion orders, cold-path recovery, five continuous-versus-reload comparisons and the startup suspension branch passed in both editions.

## Interface review 1 — isolated preview

The user approved this interface batch separately after seeing the empty, occupied, wired, waiting, travelling and compact client views. This approval covers the controls shown, not the remaining integration or performance checks.

Compared every packed art file with model review 5: 287 names and contents matched. The interface was staged over the development ZIP above, not added to the player package. The retained `interface-review-1/harness` includes the GUI, event wiring, locale, scenario and private driver. From the repository root run `python3 -B "$REVIEW/harness/run.py" base test` and repeat with `space-age test`. The two preview ZIPs (`58fecc8f4275` and `c53af6a5ef89`) had identical extracted files. Both cold runs passed at tick 661 on Factorio 2.1.25. These tests invoke handlers with actual GUI elements, not physical mouse clicks.

- Tested signed input down to −2147483648, name search, reordering, deletion, loss of a wire, a busy first match, mode changes and a visitor departing during an edit. A confirmation after permission revocation left the old number intact. A stale edit after a replacement docked did not change the replacement's threshold of 20.
- A two-condition client test exposed `A OR B` becoming `B AND A` after moving the second test up. The new assertion failed at tick 10 on the preceding GUI. Keep AND/OR between positions when moving a predicate. Both headless runs above check the move in both directions.
- Replayed the corrected editor in the base client. Selected iron plate, moved the slider, typed 20, added a station test, inverted it, changed AND to OR and moved the station test up. Both the displayed and stored rule read `Not at Plates OR iron plate ≥ 20`. Confirmed removal of that instruction. A Manual order to occupied Cable showed the wait and **Cancel order**; cancelling restored **At Plates** with the same 105 items and two original rules.
- In the graphical base client a native transfer moved 20 iron plates to the character, left 85 cable in the chest and changed the winning row from Gears to Plates. Confirming 35 then typing 99 and pressing Escape restored the same panel pixels, with 35 still committed. Searching `mill` and pressing Enter dispatched the visitor. A separate selected-entity witness confirmed the moving chest opened under the cursor. Manual → Automatic → Manual kept Mill booked and all 105 items arrived there in Manual. This run preceded only the predicate swap correction.
- Compared populated vanilla chest, train stop, train and decider references to normal 1280×720 views. The wired visitor folds the circuit panel below the list at 100%; at 75% in Space Age the panels fit side by side, including the minimum signed constant and rightmost output selector. Checked the English `mimic` research search, description, science cost and both recipe tooltips in both clients. Earlier base shortcut preview passed loader, coil, switch, recovery and postal open/cancel checks. These captures and preview tests do not replace integrated checks in both editions.

## Integrated package: update cost and retirement

Factorio 2.1.25, seed 1, player ZIP SHA-256 `ad5a0209da828ec3e728a3677ffc7b0e0445a1e72d8242db2a4a8ccfe094a666`. Run `python3 -B tools/smoke.py tests/transport-benchmark.lua` and `python3 -B tools/smoke.py tests/mimic-benchmark.lua`. The former times the unchanged ZIP; the companion appends the same test-only setup and observation interface to each extracted copy. Neither the driver nor the scene ships. Each column below is the median and range of three whole-update means in ms/tick, samples 3001–9000. Other local tests were running; the two disabled controls show the noise floor, not a pure estimate of script time.

| Four 24-tile gear lines | Base | Space Age |
| --- | --- | --- |
| Disabled, no Mimics | 0.137 (0.131–0.174) | 0.110 (0.108–0.150) |
| Enabled, none built | 0.107 (0.104–0.121) | 0.108 (0.099–0.131) |
| Manual, four parked | 0.141 (0.121–0.156) | 0.201 (0.152–0.242) |
| Automatic, unchanged | 0.286 (0.263–0.292) | 0.252 (0.236–0.258) |
| Four walled in | 0.137 (0.123–0.142) | 0.128 (0.119–0.137) |
| Four active | 0.273 (0.257–0.299) | 0.282 (0.276–0.286) |
| Disabled again | 0.096 (0.096–0.124) | 0.125 (0.124–0.174) |

Each built case adds eight bays and four programmed visitors. Active runs made 76 gears per measured window in both editions; the rest made none. Each blocked carrier retained ten plates. Automatic visitors still check the occupied bay every tick to observe native transfers and single-tick signals. Their cost overlaps active service; do not extrapolate this to a large fleet. Disabled, absent and Manual controls asserted no work at ticks 3000 and 9000. Separate untimed Manual, blocked and active runs removed all visitors and bays at 9000. At 9240 the observation, moving, view, reporting and recovery sets were empty, the Mimic command listener was off and the global tick handler was absent.

The sibling factory benchmark (no Mimics) passed both dormant and drain checks. Disabled / empty / built idle / active medians were **0.134 / 0.124 / 0.181 / 0.389** in base and **0.114 / 0.232 / 0.234 / 0.895** in Space Age. The latter active runs ranged from 0.747 to 1.189; don't compare editions as if the host were idle. Active checks include the brigade, flume, courier and colony workloads, not a second measurement of walking chests.

## Integrated checks, not visual approvals

Use `python3 -B tools/smoke.py` with each argument list below separately. Same 2.1.25 build and ZIP hash as the update tests. The selected runs cover 24 fixtures and 256 engine phases (130 base, 126 Space Age), counting creation, benchmarks and reloads separately, not 256 independent tests. Checked the staged companion entry points, phase markers, clean shutdown and test-pass receipts. Superseded attempts are excluded.

| Arguments | Result in both editions unless stated |
| --- | --- |
| `tests/mimic-unlock.lua --direct-ticks 3000` | Other methods disabled. Only the researched force unlocked the two recipes. Checked prerequisites, costs, results, no extra tiers and hand-crafted two bays and a visitor. The method copies rather than edits vanilla pictures; no vanilla prototype is registered or modified. |
| `tests/mimic-probe.lua --direct-ticks 1600`, `tests/mimic-custody.lua` | Isolated representation, four-sided inserter and interrupted construction controls passed. |
| `tests/mimic-route.lua --direct-ticks 3000`, `tests/mimic-logic.lua --direct-ticks 14500`, `tests/mimic-wires.lua --direct-ticks 750`, `tests/mimic-recovery.lua --direct-ticks 700`, `tests/mimic-windows.lua --direct-ticks 1200` | Production placement and handoffs, ordered decisions, real wires, recovery and editor assertions passed. |
| `tests/mimic-plans.lua`, `tests/mimic-path.lua`, `tests/mimic-fleets.lua`, `tests/mimic-resume.lua` | Robot builds, reopening a sealed route, both fleet completion orders, waiting, blocked, recovery, partial unloading, claimed, disabled and resumed snapshots passed. |
| No arguments, `tests/biters.lua`, `tests/transport-plans.lua --direct-ticks 5000`, `tests/transport-routes.lua`, `tests/transport-suspension.lua` | Brigade, biter refusal and return, shared plans, route drain and startup transitions passed. Active postal / biter / magnetic / quantum receipts: 56 / 140 / 350 / 2,000. The old one-worker control fed an unwired breeding nest six meals and failed its idle count. Seed one worker and gate breeding on a silent wire, preserving four travel meals and the original assertions. `transport-drain.lua` is an injected helper, not a standalone fixture. |
| `tests/transport-benchmark.lua`, `tests/mimic-benchmark.lua`, `tests/mimic-rate.lua --direct-ticks 121000`, `tests/mimic-factory.lua` | See timings above and `docs/transport-balance.md`. The factory cold runs both completed at tick 57,086. |
| `tests/transport-windows.lua`, `tests/transport-shortcuts.lua`, `tests/research.lua` each with `--demo` and `--demo-space-age` | Opened and closed 13 windows, selected, cancelled and cleared the postal filter, and checked five shortcut contexts. English research: 19 technologies / 94 strings in base and 21 / 99 in Space Age. Searched for `mimic` in both. A second base `tests/research.lua --demo` opened the result and showed the simplified research icon, bay and visitor effects. |
| `tests/mimic-factory.lua --demo` (base only) | Recorded the operating workshop, missing destination, repair and parallel gear lines. |

The standalone unlock, research, shared windows and shortcuts use the player ZIP. Where the runner needs to perform player actions or inspect internal claims, it extracts the same archive and appends the test driver to the disposable control script. Timed sibling routes use the ZIP after fitting the postal rack. The companion scripts and injected interfaces are not part of the player download.

## Factory film and player build

The seven shots in `docs/cargo-mimics.mp4` use every second simulation tick within each shot, played at 30 fps. Cuts skip long waits. The 1,140 source samples matched the shot windows; the encoded 1280×720 film decoded without errors or timestamp gaps. Checked the caption band, the loaded crossing and consecutive landing frames: the legs retract under the shell and the cargo cue gives way to real inserter pickups. The closing totals cover the full factory run, not the last displayed tick.

The separate base save starts near the third mixed departure. Re-saved at normal speed on an isolated server with only base and the player ZIP. A read-only observer on a fresh load found five bays and 200 circuits, then 400 circuits at tick 74,280, without the smoke companion or loose items. The save, test logs and source frames are not shipped.

`python3 -B tools/build.py` reproduced the tested archive from a clean index export based on remote main. Verified the single `transportation-galore_0.2.0/` root, LICENSE, both English Mimic files and all 601 entries. All 287 Mimic PNGs matched the approved batch byte for byte. Checked the resolved research illustration and both recipe icons in the client. This is a development package, not a replacement release.
