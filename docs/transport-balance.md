# Transport measurements

Factorio 2.1.25, build 88022, normal quality, base and Space Age. The player ZIP is
`transportation-galore_0.1.0.zip` in both cases. Identify the build by SHA-256, not filename:

- Before (`b7f51e9`): `92c8ff81989d20bed7ec9229d603dfa9cc6392e2a521ae4e700095216c19a6f1`
- Rebalanced (original measurements): `f25d6a78b0d64161826b99da913f9ed89f2636b2f79a09d870c2fb432dd2c6a7`
- Before smooth motion (`dd72dd2`): `c450f906effbacd127b80c004f356719dafca126f8e45d3d7047a8d015b531ec`
- Smooth magnetic motion: `5c262cd9cd5cf774d79c42bba376768541cdef1494e27a7b9809fe6b9725c64a`

Back up the world and its matching ZIP together. Restore both to roll back;
never downgrade a world saved with the new build in place.

## Magnetic motion checks

The smooth-motion ZIP includes the root `LICENSE`. Both 2.1.25 profiles
passed the following in isolated directories with clean engine exits:

- `magnetic`: the same shell departed, braked, waited with all 50 ore,
  unloaded and returned empty. Reloads during sending, coasting and
  catching matched the uninterrupted tick trace. Local multiplayer clients
  received the map at ticks 203 and 280 and reproduced all 295 and 218
  remaining samples respectively (position, heading, inventory and energy).
- `magnetic-safety` (2,600 tick limit): ordered impacts, denied stop and
  paid restart, queue at a full receiver, partial receipt, inserter-fed
  reuse and overrun. `magnetic-recovery` (2,000): player mining, robot
  deconstruction and damage at both ends plus a broken outgoing coil.
  All seven holds retained their shell and 50 ore at the interruption point.
- A `dd72dd2` save resumed docked, stopped and moving shells together;
  the moving one advanced from x=18 to 18.19921875 without a second debit.
  Disabling on separate departure and arrival saves kept the loads still
  while postal, quantum and courier routes finished. Re-enabling for 1,200
  ticks did not replay a trip. Separate disposable setup and inspection
  hooks exercised stale clicks, single recovery, lock release, an impact
  during transfer and robot construction of a rotated blueprint.
- Visual review was separate: the approved base and quarter-turned Space
  Age recordings each contained 578 consecutive ticks, including the stop
  back at the loader. Playback at 60 fps is not a GPU performance test.

## Compatibility checks (earlier rebalance)

The 30 core scenarios below ran in both editions on isolated seed-1 worlds. Use
`python3 -B tools/smoke.py tests/NAME.lua` for a server save and separate
cold process, or append `--direct-ticks N` for an uninterrupted run.
A tick limit is a deadline, not a pass. Require the fixture assertions,
`TG_DELIVERED`, native pass and clean exit. Postal and flume changeover use
disposable warm setup hooks only; cold checks use the unmodified ZIP.

| Mode / N | NAME |
|---|---|
| Save and reload | brigade, brigade-conflict, brigade-midpoint, flumes, flume-changeover, magnetic, couriers, courier-power, courier-service, biters, biter-returns, quantum, quantum-planets, postal |
| 96000 / 56000 / 50000 / 260000 | brigade-rate / flume-rate / magnetic-rate / courier-rate respectively |
| 2000 | flume-port, quantum-copy |
| 2600 / 5000 / 10000 / 330 | magnetic-safety / courier-basket / flume-cargo / quantum-rate respectively |
| 6000 | flume-upgrade, courier-range, biter-rounds, biter-dispatch, biter-stamp, biter-saddle |

Review regressions: `biter-return-feed --direct-ticks 13500` checks that a
worker refuels for the loaded trip back to its loader after the receiver fills.
`quantum-planets` checks both wired endpoints on the first sample after
planetary research is revoked. In the base client, `biter-editor --demo`
temporarily marks a stop for deconstruction during the second pickup. Turning
off repeat must retain all six rows and let the accepted round finish once.

Additional shared-handler check: start the 40/40 exchange at tick 100 in
the postal fixture. Both poles reported one success at 298; the pulse was
gone by 340. At 399 all three trains received eight magazines each. No
postal code, postal fixture, startup setting or vanilla recipe was changed.

### Old worlds and switches

For each row, load a copy of the old mid-trip save with the player ZIP,
save immediately after configuration, then open that result in another
process. Both editions resumed on the next tick and completed. A separate
diagnostic copy compared the following fields immediately before and
after configuration, without advancing simulation time.

| Saved operation | Retained state |
|---|---|
| Brigade | 30 plates, 40-tick stroke due to finish at 120, 15,500 J per drive |
| Flume | Standard pump, 124 water, 18,000 J, 30 ore on the 15-tick edge starting at 135 |
| Rail | One shell with 50 ore, step 5, 288,000 motion units, feed and bank balances unchanged |
| Courier | 12 plates, progress 11, 280,000 J, legacy default loader follows full basket |
| Biter | One loaded job becomes one allocation; four magazines in the original bag, four incoming and no further pickup promised |
| Exchange | Local 0427, 40 kg each, 8.65 MJ each, no excess credit, original deadline 621 |

Separately, switch each method off mid-trip, save with it off and re-enable
for 1,200 ticks. Brigade, flume and courier cargo arrived after clearing the
receiver. The blocked rail hold retained the shell and load. The biter left
one recoverable worker and four magazines, not a second bag. The exchange
kept both original loads without a replay pulse. Each edition also passed
seven isolated services and the six remaining services with each of the six
changed methods disabled, including postal every time.

## Magnetic update time after smooth motion

Factorio 2.1.25, whole-game ms/tick, median (min–max) of run means. The
same seed-1 factory with 25 belts ran for 9,000 ticks each time. Average
`wholeUpdate` samples 3000–8999, excluding construction and warm-up.
Each built case had two 60-tile routes, four stations, 220 straights and
eight coils set for 12 tiles/s or braking to zero. Idle routes had no
shells. Under load each route had one shell; one receiver stayed full and
the other was drained every 30 ticks. The blocked route delivered nothing.

| State | Runs per edition | Base | Space Age |
|---|---:|---:|---:|
| Disabled, before and after | 6 | 0.1184 (0.1120–0.1324) | 0.1457 (0.1265–0.2243) |
| Enabled, unbuilt | 3 | 0.1090 (0.1083–0.1149) | 0.1264 (0.1195–0.1281) |
| Idle, `dd72dd2` | 6 | 0.1121 (0.1110–0.1202) | 0.1298 (0.1280–0.1342) |
| Idle, smooth | 6 | 0.1190 (0.1155–0.1254) | 0.1203 (0.1143–0.1421) |
| Active, `dd72dd2` | 6 | 0.1394 (0.1322–0.1442) | 0.1539 (0.1379–0.1783) |
| Active, smooth | 9 | 0.1681 (0.1602–0.1789) | 0.1830 (0.1694–0.1958) |
| Idle, smooth + 1,024 dormant rails | 3 | 0.1253 (0.1199–0.1277) | 0.1281 (0.1239–0.2107) |
| Active, smooth + 1,024 dormant rails | 6 | 0.1958 (0.1846–0.2232) | 0.2076 (0.1813–0.2296) |

Unbuilt and idle ranges overlapped disabled. Idle also overlapped the old
build in an old → new → old repeat. Active medians rose by 0.0287 and
0.0291 ms/tick. This is the same hardware, not matched throughput: the
working route delivered 1,600 rather than 1,800 ore in the sample window.

**Dormant rails:** building the extra rails after the stations to keep
their service slots fixed still raised active medians from 0.1630 to
0.1714 in base and 0.1680 to 0.1929 in Space Age (six runs per case).
Movement does not visit the extra rails, but elapsed time isn't constant.
On separate instrumented copies, both layouts had 5,110 motion calls,
9,865 support checks and 5,127 placements, with no dormant support checked.
The old build had 1,309 motion calls. In the mixed-service reload test,
calls stopped while the receiver was full, resumed for the empty return
and stopped again at tick 497 through the end of the test at 1100.

Timing the inventory's `teleport` separately localized most of the extra
cost there. Median cumulative time over three profiled runs per case was
39/43 ms (base/Space Age), 125/135 ms with extra rails, and 120/122 ms
with 1,024 inert Lua records instead of extra rails. That control reproduced
the slowdown without more track. It doesn't establish the engine's internal
cause. These diagnostic timers are excluded from the table above.

## Update time (earlier rebalance)

These are **whole game** update times, not mod-only CPU costs. Each edition
used the same seed-1 `flume-rate` scene for every run, with 25 vanilla belts
and the same companion. For each method run disabled → enabled/unbuilt →
idle → working → disabled. Use `--benchmark-ticks 9000 --benchmark-runs 3
--benchmark-verbose wholeUpdate`. Average samples 3000–8999 in each run
(ns divided by 1,000,000). Below: median (min–max) of those means in ms/tick.
Pool the two disabled groups. Receipts = useful items since the tick-3000
snapshot / total through tick 8999. No receipts in the other states.

Each built case has two routes. In working runs one route delivers while its
neighbor is full (for quantum, missing the reverse load). The blocked route
must deliver zero. The test driver replenishes and drains working routes;
its work is included. Per route:

- Brigade: two stations and three arms, 48 tiles, initial speed.
- Flumes: 205 channels, loader, collector, standard water pump and five pipes;
  52 crates supplied only under load. A primed pump keeps circulating when idle.
- Rail: two stations, 110 straights, four coils, 12 tiles/s; one shell under load.
- Courier: one beetle, two arrows, two docks and one burner. Park the idle beetle off the loop.
- Biters: one nest, trough, loader, three unloaders and one worker.
- Exchange: two wired chambers 40 tiles apart; 10 plates each way per trade.

| Profile / method | Disabled | Unbuilt | Idle | Working | Receipts |
|---|---:|---:|---:|---:|---:|
| base brigade | 0.1126 (0.1077–0.1308) | 0.1199 (0.1126–0.1407) | 0.1064 (0.1057–0.1329) | 0.1303 (0.1209–0.1409) | 1500/2190 |
| base flumes | 0.1093 (0.1031–0.1192) | 0.1095 (0.1005–0.1137) | 0.1306 (0.1230–0.1384) | 0.2367 (0.2349–0.2461) | 2880/2880 |
| base magnetic | 0.1145 (0.1073–0.1405) | 0.1069 (0.1052–0.1089) | 0.1250 (0.1241–0.1259) | 0.1380 (0.1349–0.1416) | 1800/2600 |
| base couriers | 0.1128 (0.1002–0.1529) | 0.1067 (0.1063–0.1184) | 0.1217 (0.1153–0.1545) | 0.1757 (0.1598–0.2025) | 48/72 |
| base biters | 0.1212 (0.1140–0.1263) | 0.1239 (0.1099–0.1287) | 0.1228 (0.1215–0.1246) | 0.1332 (0.1321–0.1341) | 70/94 |
| base quantum | 0.1210 (0.1100–0.1501) | 0.1160 (0.1126–0.1183) | 0.1344 (0.1293–0.1457) | 0.1483 (0.1329–0.1494) | 400/600 |
| space-age brigade | 0.1245 (0.1182–0.1337) | 0.1306 (0.1291–0.1323) | 0.1284 (0.1264–0.1383) | 0.1367 (0.1313–0.1531) | 1500/2190 |
| space-age flumes | 0.1217 (0.1148–0.1264) | 0.1150 (0.1092–0.1174) | 0.1473 (0.1376–0.1486) | 0.2533 (0.2426–0.2539) | 2880/2880 |
| space-age magnetic | 0.1195 (0.1156–0.1246) | 0.1220 (0.1145–0.1292) | 0.1284 (0.1214–0.1370) | 0.1459 (0.1410–0.1506) | 1800/2600 |
| space-age couriers | 0.1253 (0.1191–0.1272) | 0.1302 (0.1130–0.1393) | 0.1205 (0.1174–0.1288) | 0.1704 (0.1621–0.1833) | 48/72 |
| space-age biters | 0.1207 (0.1171–0.1395) | 0.1240 (0.1208–0.1280) | 0.1349 (0.1228–0.1426) | 0.1378 (0.1378–0.1442) | 70/94 |
| space-age quantum | 0.1242 (0.1145–0.1264) | 0.1247 (0.1174–0.1280) | 0.1359 (0.1336–0.1387) | 0.1461 (0.1444–0.1522) | 400/600 |

Idle is not the same as disabled. In particular the water loops and wired
chambers sometimes cost more than an empty map. To distinguish ordinary
entity simulation from a change in cost, repeat idle on **identical built
routes** in old → new → old order, three runs each. Pool the old runs.

| Profile / method | Old idle | New idle |
|---|---:|---:|
| base brigade | 0.1224 (0.1126–0.1359) | 0.1364 (0.1295–0.1374) |
| base flumes | 0.1375 (0.1265–0.1676) | 0.1373 (0.1327–0.1572) |
| base magnetic | 0.1244 (0.1163–0.2243) | 0.1333 (0.1240–0.1354) |
| base couriers | 0.1160 (0.1121–0.1226) | 0.1242 (0.1132–0.1294) |
| base biters | 0.1252 (0.1155–0.1357) | 0.1251 (0.1200–0.1283) |
| base quantum | 0.1318 (0.1199–0.1510) | 0.1345 (0.1327–0.1349) |
| space-age brigade | 0.1381 (0.1214–0.1445) | 0.1438 (0.1386–0.2248) |
| space-age flumes | 0.1516 (0.1436–0.2226) | 0.1467 (0.1436–0.2076) |
| space-age magnetic | 0.1271 (0.1229–0.1429) | 0.1417 (0.1280–0.1438) |
| space-age couriers | 0.1309 (0.1177–0.1838) | 0.1283 (0.1240–0.1357) |
| space-age biters | 0.1386 (0.1306–0.1553) | 0.1320 (0.1317–0.1369) |
| space-age quantum | 0.1492 (0.1356–0.1631) | 0.1322 (0.1305–0.1420) |

All idle ranges overlapped the matched old runs, as did the unbuilt and
disabled ranges. This did not isolate a repeatable regression; the spread
and occasional slow runs preclude a claim of zero cost or a speedup.
The brigade handles due strokes, flumes service pumps and moving or ready
crates, rails and couriers service carriers and station queues, and colonies
stagger endpoint checks and dispatch dirty groups. The chambers sample
frequency groups on staggered ticks. These paths do not rebuild or traverse
all route tiles every tick. Topology edits and priming are not idle work.

## What to build

Run `python3 -B tools/smoke.py tests/transport-bills.lua --direct-ticks 60`.
The creation log gives the parts, recipe yields and expanded ingredients.
These are recipe shares without productivity, not shopping lists rounded
up at every intermediate. No research, power poles, factory inputs or
external inserters. Both editions gave the same bills.

| Installation | Iron | Copper | Coal | Petroleum gas | Water | Lubricant | Wood |
|---|---:|---:|---:|---:|---:|---:|---:|
| Brigade, 3 arms and 2 stations | 414 | 3 | 0 | 0 | 0 | 0 | 0 |
| Flume, standard, water hookup | 345 | 18 | 0 | 0 | 0 | 0 | 26 |
| Flume, advanced, water hookup | 375 | 44 | 4 | 80 | 0 | 30 | 26 |
| Rail, 8 coils, 106 rails, 2 stations, shell | 1,998.2 | 1,327 | 180 | 6,240 | 6,160 | 660 | 0 |
| Rail, 4 coils, 110 rails, 2 stations, shell | 1,567.4 | 959 | 132 | 4,320 | 3,920 | 420 | 0 |
| Burner, beetle, 2 docks and 2 arrows | 36 | 0 | 0 | 0 | 0 | 0 | 0 |
| Nest, trough, loader, saddle and 1 unloader | 479.8 | 281.5 | 52 | 1,100 | 140 | 0 | 0 |
| Same colony with 3 unloaders | 597.8 | 330.5 | 60 | 1,260 | 140 | 0 | 0 |
| Two chambers, no ballast | 806.8 | 480 | 16 | 1,280 | 2,240 | 150 | 0 |
| 1 robot, 1 port, 2 chests | 520.8 | 263.5 | 49 | 1,040 | 140 | 15 | 0 |
| 10 robots, 1 port, 4 chests | 843 | 458 | 69 | 1,980 | 1,400 | 150 | 0 |
| 44 robots, 2 ports, 2 chests | 2,035.2 | 1,327 | 180 | 6,240 | 6,160 | 660 | 0 |

- An unstacked red belt moves 30/s without power. One gear and one plate
  yield two yellow belts; five more gears upgrade one yellow to red. At
  11.5 iron/tile the 48-tile line costs 552 versus 414 for the researched
  brigade (75%). The 24-tile courier comparison costs 276. At 60 tiles
  one belt costs 690 and covers the average rate of all the smooth-motion
  shuttles, including the 200-ore run at 25.97/s. Opposing 40-tile belts cost
  920 and carry the two flows independently, but cannot cross planets.
- Both flumes include five pipes, an offshore pump, two stations, 205
  channels (103 crafts of two, one spare) and 52 crates (26 crafts of two).
  The standard pump and stations cost 204 iron. At 100 tiles, 30/s needs
  1,150 belt iron; the standard water loop uses 30% of that. At 45 or 60/s
  use two belts (2,300). Prime once with 832 water or lubricant. For a
  lubricant line fed from an existing supply, omit the 7-iron offshore pump.
- Four rails take two steel and two gears. Whole rail crafts add two spare
  rails (7 iron) to either bill. On a working robot grid with spare capacity,
  subtract 405 iron, 225 copper, 45 coal, 900 gas and 50 kW idle per existing
  port. Do not subtract the charging energy for the new trips.

## What arrived

Normal stacks, direct supply and drain. First = feed tick → first useful
withdrawal tick, not travel time alone. Window = two snapshots of cumulative
receipts. Divide the difference in ticks by 60 for seconds. Divide the fall
in source **plus buffer** energy in kJ by seconds for kW or by receipts for
kJ/item. Rail readings include station, boost and recovery stores. Robot
readings include ports, not a reconstruction of individual flying batteries;
they are window averages, not an exact flight tariff. Empty returns are
part of the run. Both editions produced identical receipt and energy logs.

| Route | First | Window | Useful items | Items/s | Grid kW | kJ/item or feed |
|---|---|---|---:|---:|---:|---:|
| Brigade, initial | 2→241 | 10921–46921 | 9,000 | 15 | 40 | 2.667 |
| Same line upgraded in motion | already running | 57761–93761 | 18,000 | 30 | 80 | 2.667 |
| Standard water | 800→3219 | 11667–51603 | 19,968 | 30 | 60 | 2 |
| Advanced water | 800→2403 | 11619–48227 | 27,456 | 45 | 90 | 2 |
| Standard lubricant | 800→2403 | 11619–48227 | 27,456 | 45 | 90 | 2 |
| Advanced lubricant | 800→2007 | 11607–49047 | 37,440 | 60 | 120 | 2 |
| 60 tiles, 50 ore every 750 ticks | 1200→1442 | 12450–48450 | 2,400 | 4 | 410 | 102.50 |
| 60 tiles, 44 robots | 1200→2580 | 12480–48480 | 2,400 | 4 | 856.88 | 214.22 |
| 8 coils, 50 ore queued on return | 1200→1442 | 12002–48302 | 5,500 | 9.09 | 931.82 | 102.50 |
| 4 coils, 12 tiles/s, 50 ore | 1200→1673 | 12761–49193 | 2,300 | 3.79 | 39.17 | 10.34 |
| 4 coils, 18 tiles/s, 200 ore | 1200→1442 | 12068–48104 | 15,600 | 25.97 | 182.47 | 7.025 |
| 52-tile lap, 12 plates | 540→1540 | 1820–257820 | 2,400 | 0.5625 | 0 | 21.67 fuel |
| Same lap, all level 2, 48 plates | 540→1450 | 1730–239730 | 9,600 | 2.42 | 0 | 5.42 fuel |
| 32 tiles, 8 magazines every 80 s | 1200→2719 | 15600–54000 | 64 | 0.1 | 0 | 8 pellets total |
| 32 tiles, 1 robot | 1200→2187 | 15600–54000 | 64 | 0.1 | 59.90 | 598.96 |
| 40 tiles, 10 plates each way every 5 s | 1200→1396 | 15600–54000 | 2,560 | 4 | 1,600 | 400 |
| 40 tiles, 10 robots, two flows | 1200→1620 | 15600–54000 | 2,560 | 4 | 430.96 | 107.74 |
| Same chambers, 100 plates each way | 1200→1396 | 15600–54000 | 25,600 | 40 | 1,600 | 40 |

### Repeating the comparisons

- Use the four `-rate` fixtures for the brigade, flume, rail and courier
  rows above. For the additional bulk rail case run the economy lane alone
  with speed 18 on both boosts, 200 ore per dispatch and receipt, one lane
  completion instead of four. The extra fixture is in the evidence bundle.
  The five 60-tile rail and robot rows were rerun with smooth motion.
  Compared with the earlier rebalance, first paced receipt took 242 rather
  than 209 ticks. Four 12-tick handoffs per round trip plus service timing
  reduced continuous rates from 11.36, 4.13 and 30.30 ore/s respectively.
  The paced run still delivered 2,400 ore in 600 seconds at 102.5 kJ/ore;
  only this run is demand-matched to the 44 robots.
- A brigade load still costs 80 kJ. Flumes run 48 ore per crate, one every
  four steps, at 2.5/3.75/3.75/5 tiles/s. Each burner trial used 13 coal
  over 200 laps between equivalent empty returns (260 kJ/lap), matching
  the level-2 projection. Coal is not grid electricity.
- Run `tests/biter-matched.lua --direct-ticks 55000` via the smoke runner for
  the 32- and 40-tile rows. Use separate grids and four items per robot.
  The 32- and 60-tile networks use base speed; at 40 tiles research speed
  through level 5 and withdraw two plates each way per second. These are
  dedicated networks. With already-paid ports the corresponding **estimated**
  marginal costs are 98.96, 189.22 and 95.24 kJ/item at 32, 60 and 40 tiles.
- The 32-tile worker returned empty before every subsequent batch. Trough
  stock fell from 72 to 64; a craft of five pellets takes one coal, 20 gas
  and 40 water. Count pellets, not an assumed electricity equivalent. In
  `biter-rounds`, feed at tick 2. Automatic drops of 4/6/8 occurred at
  919/1093/1261, asleep by 1681. Ordered drops of 8/20/10 occurred at
  931/1099/1267, asleep by 1777. Each used four pellets through its first
  return, excluding the two hatch pellets. These are not steady rates.
- The chambers spent 1,024 MJ on 128 swaps in either window. Their 4/s
  run is metered below the old 5/s reference, not a maximum. An 8 MJ pair
  price makes 40 useful plates each way cost 100 kJ/item. In both local
  clients and the Space Age planetary client, sync at 334 led to one such
  exchange at 514 and 6 MJ remaining per end. In the 90% planetary case
  the cold save resumed at 331 and traded at 442: 24 MJ for ten useful
  plates, **2,400 kJ/plate**, not counting the 18 counterweights. The three
  seconds of synchronization exclude charging and waiting for rearm.
