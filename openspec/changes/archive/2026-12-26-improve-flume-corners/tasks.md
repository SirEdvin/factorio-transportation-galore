# Tasks

## 1. Prove the bend before integrating it

- [x] 1.1 In an isolated Factorio 2.1.25 preview, use the existing crate and cargo at the two-tick cadence on left, right, hairpin and alternating bends. Check adjacent occupied positions through movement, a full collector and release. Adjust the curve and wall clearance together; stop for review if hulls overlap or cut through walls without changing timing or capacity.
- [x] 1.2 Produce original rounded steel walls and bed with Blender and pack directional current frames using the existing flume art pipeline in the preview. Check every orientation dry, with water and with lubricant; verify seams, light, tint, flow direction, flowing water under a queue and still fluid without power.
- [x] 1.3 Show uncaptioned idle and working routes beside vanilla equipment at normal zoom with Alt-mode off, including loaded and returning crates. Check Alt routing separately. Obtain explicit visual approval before integrating the design.

## 2. Connect artwork and crate travel

- [x] 2.1 Integrate approved sources in `art/flumes/` and generated assets in `transportation-galore/hydraulic-flumes/`. Register in `data.lua` and derive the shape during existing link refresh for drawing and motion. In a corner fixture check rotations, both sluice outlets, adding and removing a merge input and robot blueprint reconstruction in reverse order. Verify no copied stock, stale rims or changes to straight runs, stations, crossings, merge order or circuit overrides. Document automatic bends in the README loop example.
- [x] 2.2 In `traffic.lua`, sample curved halves at the existing beat and move the native cargo box with its attached hull and item. Trace positions every simulation tick on equal-step straight and bent trips, loaded and empty. Check progressive turns, shared seams, unchanged straight positions, no movement between beats and equal arrival ticks at 24/16/16/12 ticks per step. Leave the shared tick dispatcher unchanged.
- [x] 2.3 Back a queue into consecutive turns in the fixture, then clear the collector. Check one seat per tile, order, no early exit, overlap or duplicate transfer, and reconcile every crate and load. Update the exact corner-center witness in `tests/flumes.lua` to prove the same empty passes the bend, pump and loader in order; run `python3 -B tools/smoke.py tests/flumes.lua` with its existing cold and full-collector checks intact.

## 3. Preserve trips and validate the package

- [x] 3.1 Preserve admitted geometry, resting positions and old in-flight segments through configuration refresh. Compare cold saves on both halves of a bend and while queued to uninterrupted traces. Upgrade a populated pre-change copy and verify refreshed artwork, no jump or replay, preserved paid progress and curved subsequent trips. Cut and repair the route, flush and refill, and remove an occupied elbow; check resume or exactly one recovery, never both.
- [x] 3.2 Build the versioned ZIP with `tools/build.py`, check its license and assets, and exercise the corner fixture and existing flume cases in isolated base and Space Age installations. Run `python3 -B tools/smoke.py tests/flume-changeover.lua` and `python3 -B tools/smoke.py tests/flume-cargo.lua --direct-ticks 10000`; require delivery markers and clean exits. Disable flumes on a populated copy, verify frozen freight and continued operation of another transport method, mine one occupied section and re-enable to verify only surviving crates resume.
- [x] 3.3 Run `python3 -B tools/smoke.py tests/flume-rate.lua --direct-ticks 56000` in both editions. Confirm the 100-step launch-to-receipt times, four-step load spacing, 48-ore batches, 30/45/45/60 ore/s and 2 kJ/ore over whole laps. Compare the packaged client's turns with the approved views and record a short in-game trip through the bends.
- [x] 3.4 Benchmark the same factory with flumes disabled, unbuilt, built idle and active on a small loop with a blocked branch. Compare with the pre-change version in both editions. Record engine, counts, deliveries and update times; verify no recurring work over idle channels or stationary followers and no reproducible idle regression beyond run variation.

## Verification

Factorio 2.1.25 build 88022, base and Space Age. `06cc58c` (0.1.0) versus 0.1.1, player ZIP SHA-256 `6761e9fdb6cfb4c1036c01b990401c407c9a2ffb9886802567ff1cab9e7c41e6`. The new version triggers the configuration refresh on upgrade.

- The nine-step straight and bent trips took 216/144/144/108 ticks. Cold starts entering, leaving and waiting matched the continuous trace. All six queued crates unloaded in order. The 100-step run took 2400/1600/1600/1200 ticks from launch, with 48 ore every 96/64/64/48 ticks at 2 kJ/ore. Both editions matched.
- The graphical base client matched the approved idle, working and queue views. No opaque hull overlap in 886 samples per edition on the ten-crate hairpin. The full collector released all 480 ore. With both branches open, 37 merge arrivals matched the old order and ticks per edition.
- Upgrading at tick 261 preserved the paid straight approach and delivered at 387. Repair and flush/refill resumed in the bend; the separate flush probe invoked the pump handler in a disposable copy. On disabled saves the brigade delivered 30 plates. Mining recovered one crate and 48 ore; only the survivor resumed. Destruction was checked separately.

Same seed and 25 belts per edition. Built cases: 26-tile loop plus a six-tile branch, one standard pump, one loader, one sluice, two collectors, 128 water. Idle has zero crates; active has ten and a full branch collector. Median of five run means, whole-update ms/tick over 4,800 ticks after 1,800 warmup ticks. Every active run delivered 1,824 ore; other cases delivered zero.

| State | Base before | Base after | Space Age before | Space Age after |
|---|---:|---:|---:|---:|
| Disabled | 0.11196 | 0.11735 | 0.12545 | 0.12773 |
| Unbuilt | 0.11234 | 0.12028 | 0.12807 | 0.12553 |
| Idle | 0.12549 | 0.12237 | 0.13366 | 0.14672 |
| Active | 0.14062 | 0.13660 | 0.14948 | 0.15949 |

Run ranges overlapped in all cases. Space Age idle varied from 0.12275 to 0.14904 before and 0.10994 to 0.16367 after. The measurements do not establish a speedup or a consistent slowdown. Separate instrumented runs saw zero steady-state section redraws, zero idle crate service and three parked followers outside the active ready set.
