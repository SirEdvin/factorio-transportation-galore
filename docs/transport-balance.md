# Transport measurements

Back up the world and its matching ZIP together. Restore both to roll back;
never downgrade a world saved with the new build in place.

## Five processing units for Vulcanus

`python3 -B tools/smoke.py tests/quantum-factory.lua --direct-ticks 46000`
compares two powered speed module 2 assemblers on Space Age 2.1.25. Each had
12 speed modules, 15 advanced circuits, no processing units, a filtered fast
inserter and an output arm and chest. Both finished three modules. Times end
when the assembler **starts consuming** each batch, not at orbital arrival or
when the finished module leaves. The base profile has no planetary route.

| Order on Nauvis | Request tick | Chamber: craft tick / elapsed | Platform: craft tick / elapsed |
| --- | ---: | ---: | ---: |
| Five chips, rocket ready | 892 | 1,198 / 5.10 s | 9,366 / 141.23 s |
| Ten more just as the ship leaves: first five | 2,996 | 19,378 / 273.03 s | 23,065 / 334.48 s |
| Same order: last five | 2,996 | 37,558 / 576.03 s | 25,465 / 374.48 s |

**Chambers.** Two powered 3×3 chambers, 40 reusable weights and frequency
0427. Together these cost 130 steel, 200 copper cable, ten electric engine
units, six accumulators and eight processing units, excluding grid and shared
factory equipment. Each end holds one 200 kg stack of weights. The sender
adds one stack of five chips (16.67 kg); ten at once would miss the 90%
threshold. The panels use two slots versus one of eight, 92.31% equilibrium.
The fixture inserts each batch, lets the sender run out, and removes one
weight at the receiving end five seconds after delivery for one second to
reset the 200 kg minimum. It queues the final five until ten seconds after
the second exchange. The threshold is inclusive; leaving all the weights
in place at the receiver would stall the route indefinitely.

Success ticks were 1,090, 19,270 and 37,450. Both repeat intervals were
18,180 ticks: 300 simulation seconds of recharge plus 3 seconds of spin.
That is **0.0165 useful chips/s** (3.30 kg/min) on this load. Normal tariff:
8,307,693 J per end, 3,323 kJ per useful chip or 54.84 kW per pair at that
cadence. Powered capacitors showed a smaller net decrease of 24,873,079 J
per end across three receipts because refill had already begun. This is not
a whole-factory electricity meter. Separate isolated `quantum-rate` debits
in both editions still span 4–12 MJ per end (8–24 MJ per local pair).

**Established platform.** One silo, a starter hub on a 10×17 foundation
patch with one thruster, and a landing pad. The schedule waits 30 seconds
at each planet. Two real launches used prebuilt rockets (50 parts each),
carrying one stack each of five then ten chips. The fixture loads and launches
the rockets, transfers the hub contents to outgoing pods in Vulcanus orbit
and supplies electricity, fuel and oxidizer; the hub and thruster are protected.
The ship actually flies both ways. It returned at ticks 14,792 and 28,464;
thruster fuel supplied after initial fill reached 19,992 and 39,528 units
respectively. Rocket production, defenses, fluid production and their power
costs are not measured. This is scheduled service, not a fastest possible ship.

The ready pair wins on urgency, even for the first half of the missed order.
The ship batches the rest in one rocket and one drop; the second craft from
that drop waits only for the assembler. For steady demand, fill spare capacity
on an existing platform first. Parallel pairs scale independently but each
needs another installation, frequency and two reset conditions.

## Three-turret ammunition round

`python3 -B tools/smoke.py tests/courier-defense.lua --direct-ticks 45500`
produced the same results in base and Space Age 2.1.25. All lines start at tick
2,500 with 800 firearm magazines in a steel chest, one yellow inserter feeding
the line and one at each gun (24, 48 and 80 tiles). The guns start empty.
The fixture supplies identical electric grids at the four inserters. A burner
precharged from ten hand-fed coal winds the one starter beetle. No robot,
extra feed arm, paving, automatic fuel supply or circuit is in the line bill.

| Line | First magazine in each gun, seconds from start | Intermittent damage | Five minutes sustained damage |
| --- | --- | ---: | ---: |
| 164-tile courier round | 22.20 / 29.20 / 38.20 | 360 / 360 / 360 | 1,990 / 1,790 / 1,790 |
| Yellow belt | 13.65 / 38.12 / 66.85 | 360 / 360 / 360 | 13,270 / 1,990 / 8,440 |
| One worker, 120 kg | 21.33 / 57.43 / 72.13 | 360 / 360 / 360 | 790 / 1,140 / 1,485 |
| One worker, 240 kg | 20.43 / 53.63 / 68.33 | 360 / 360 / 360 | 990 / 1,440 / 1,990 |

These are turret damage counters, not magazines moved. After warm-up each
gun faced a stationary small biter with health restored every tick, first
for four two-second bursts 50 seconds apart, then continuously over ticks
20,000–38,000. The belt won sustained fire (23,700 vs 5,570 total), unevenly:
the one feed arm and pickups matter. All source chests still held 292;
material in transit or buffered isn't damage. The courier stocked the far gun
sooner and matched the bursts using seven fixed tiles and one moving beetle
(48 iron equivalent), but needs two clear lanes. The belt spans 80 tiles
between endpoints: **81** pieces including both pickup and drop tiles,
123 iron for 41 crafts with one spare. It needs no line fuel or return path.

One worker can cover intermittent attacks without a continuous strip of
belt, but this is not a cheap replacement for a straight belt. Under sustained
fire the starter delivered 3,415 damage (11.38/s), reinforced 4,420 (14.73/s)
and the belt 23,700 (79/s). Each colony uses one red provider and three blue
requesters (targets 4, 6, 8). Two overlapping 65×65 nest squares cover the
80-tile span. The second nest extends coverage only. The first gets one
reusable saddle and six pellets (two for birth, four for travel). The worker
can go straight back to the provider between jobs. After requests stop at
tick 38,000, both workers return with their saddle by 45,000, leaving 61,840
and 64,460 kJ respectively from 128,000. No refill or second worker.

That's 34 occupied tiles plus walkable approaches. The colony costs 826.8
iron, 489.5 copper, 93 coal, 1,920 petroleum gas, 140 water and four eggs
before food. A fish makes ten pellets. Every line adds the same steel chest
and four inserters (56 iron, six copper); identical guns and fixture grids
are excluded. The tests use stone paths under all lanes, not a paving bill.
The 2×2 bays put each arm one tile farther out than on the belt.

`tests/biter-matched.lua --direct-ticks 55000` also feeds a gear assembler
through one requester. Disabling its section after the first receipt left
six gears at ticks 2,600 and 3,600 with twelve plates still at the provider.
Re-enabling the section at 3,600 produced twelve gears in total by 5,900,
with the provider empty and the saddle back, in both editions.

At full courier demand, budget 41 s walking, 2 s winding and four 1 s services:
12 magazines per 47 s (15.32/min). The 82-tile return costs 410 kJ of
820 kJ per lap (17.45 kW fuel, 68.33 kJ per magazine when full). A separate
control checks consecutive satisfied returns 43 s apart, both at 156 tiles
remaining, then 4+4 delivered, four returned and eight loaded. The optional
junction adds four iron plus the signal source and wiring. With the other three
exits filtered to coal, **E = 1024** alone left no matching cargo. The beetle
waited ten seconds with 12 magazines and 275 tiles of charge. Adding
**firearm magazine = 1024** released it. Disconnecting the wire restored the
blank east exit for the following round.

## Automatic colony in the mixed factory

`TG_WINDOW_BENCH=1 python3 -B tools/smoke.py tests/transport-benchmark.lua`
on headless Factorio 2.1.25, seed 1, package `9c737a58eb6b`. Each value is the
mean whole-game update time for ticks 3,001–9,000 of a separate run,
including the test companion. No GUI was open. An earlier Space Age active
run overlapped client startup and ranged from 0.575 to 1.606 ms/tick;
the repeat below ran without graphical clients.

| Setup | Base ms/tick | Space Age ms/tick |
| --- | --- | --- |
| All methods off | 0.1213 / 0.1254 / 0.1225 | 0.1169 / 0.1295 / 0.1208 |
| Enabled, unbuilt | 0.1116 / 0.1185 / 0.1088 | 0.1204 / 0.1179 / 0.1206 |
| Built, dormant | 0.1627 / 0.1618 / 0.1653 | 0.1567 / 0.1603 / 0.1765 |
| Active, one sealed requester | 0.3916 / 0.3784 / 0.3803 | 0.3647 / 0.3805 / 0.3697 |

Both built cases use one nest with 50 residents, two saddles and 100 pellets,
one provider and two requesters. Walls seal the copper requester. The other
lines use seven cranes, a 20-tile flume loop, two courier docks, two turns,
a burner, one postal station, one magnetic station and one untuned chamber.
The active run adds five crates and one beetle. In every timed active window
the open requester received 120 iron plates in batches of 12. The two working
crane lines each moved 1,500 plates, the flume 2,976 and the beetle 72.
These are recycled receipts, not net factory output.

### Does editing the pickup affect delivery?

Four additional `--test-save` replays used the same active save, player
position and interval. The open case kept the iron plate channel selected
with its filter visible. All four replays in each edition produced the
same receipts as above. The picker only handles input while editing; it
registers no tick handler. The machine window still refreshes while open.

| Elapsed ms/tick | Closed | Open | Open | Closed |
| --- | ---: | ---: | ---: | ---: |
| Base | 0.4396 | 0.4488 | 0.4202 | 0.4017 |
| Space Age | 0.4402 | 0.4507 | 0.4528 | 0.4491 |

These are elapsed times with a player, not the playerless update samples
above or a measure of rendering cost. Both open means were slightly higher;
the base runs varied more than the difference. Don't use these timings to
predict a per-window cost.

Separate diagnostic runs in both editions counted 100 aggregate inventory
checks in 100 dormant seconds, no resident searches and no dispatch attempts.
The active control exercised both paths. A moving worker retains its command:
`advance` diverts an existing leg to the watchdog rather than sending it again.
At tick 15,000 the sealed approach had exhausted three retries with no pending
trial. All 12 copper plates were still at the provider.

## Courier and exchange update times (before 0.1.4)

Factorio 2.1.25 headless, seed 1. Compare `f86e780` with `a509455` before
the chamber sampling fix. Both test ZIPs say 0.1.3; their SHA-256 prefixes are
`b9aa91b1d1c5` (control) and `fb25a907e6d5` (candidate). Each cell lists
three whole-game update means in **ms/tick**, ticks 3,001–9,000 of 9,001.
These include vanilla and the companion, not just transport scripts.

| Setup | Base control | Base candidate | Space Age control | Space Age candidate |
| --- | --- | --- | --- | --- |
| All seven off | .1093 / .1105 / .1195 | .1438 / .1089 / .1166 | .1125 / .1297 / .1260 | .1122 / .1141 / .1148 |
| Enabled, unbuilt | .1021 / .1131 / .1054 | .1257 / .1156 / .1178 | .1265 / .1270 / .1408 | .1099 / .1175 / .1197 |
| Mixed, dry idle | .1360 / .1416 / .1559 | .1550 / .1626 / .1524 | .1560 / .1741 / .1666 | .1707 / .1563 / .1573 |
| Mixed, active | .3427 / .3262 / .3345 | .3137 / .3438 / .3429 | .3519 / .3739 / .3795 | .3812 / .3684 / .3602 |
| Local pair, idle | .1161 / .1191 / .1331 | .1313 / .1275 / .1345 | .1313 / .1314 / .1236 | .1448 / .1640 / .1506 |
| Local pair, active | .1333 / .1365 / .1401 | .1225 / .1269 / .1360 | .1544 / .1423 / .1368 | .1520 / .1741 / .1729 |

`python3 -B tools/smoke.py tests/transport-benchmark.lua` builds two
three-crane rows, a seventh crane feeding a paused assembler, a 20-tile
flume loop, two courier docks, two turns and a burner. One postal station,
biter loader, magnetic station and **untuned** chamber stay idle. Active
adds one beetle, water and five crates, and blocks the second crane row.
Each build delivered 1,500 plates on the open row, 1,500 directly and
2,976 by flume. The beetle delivered **72 instead of 60** in both editions.
The untimed replay saw 12 plates arrive at ticks 3,032, 4,052, 5,072, 6,092,
7,112 and 8,132. The unchanged 120-tick collector counted them at 3,120,
4,080, 5,160, 6,120, 7,200 and 8,160. This short window is not a steady rate.

`python3 -B tools/smoke.py tests/transport-routes.lua` separately times two
powered, wired chambers 40 tiles apart. Each active window moved 2,000
plates (25 local swaps of 40 each way), idle zero. This does not measure
planetary throughput. Separate untimed replays verified that the fast
handlers stopped after work ended.

**Idle regression flag: base.** The mixed median rose by 0.0134 ms/tick
and the local pair by 0.0122. Reversing the order on identical idle saves
and extending the window to ticks 3,001–30,000 gave 0.1447 → 0.1565 mixed
and 0.1165 → 0.1538 paired (medians of three). The latter candidate ranged
from 0.1209 to 0.2045. Even the unbuilt base comparison rose by 0.0124 in
the first pass, so these results do not isolate a cause. Space Age reversed
direction on both extended checks: 0.1535 → 0.1636 mixed and 0.1384 → 0.1317
paired. No consistent Space Age idle change was established.

## Explicit links and demand-aware delivery (before 0.1.4)

Factorio 2.1.25, build 88022, seed 1. Each value is the median of three
whole-game update means in **ms/tick** (ticks 3,001–9,000 of 9,001). These
include the test companion and vanilla simulation, not just this mod's Lua.
The comparison uses the released **0.1.2** ZIP, not 0.1.3.
The timed candidate's SHA-256 was
`dc4cca36a96e18346125c673b2f1ca48f36794fe7f63a100acfa34e93e423cc7`.
The subsequent build changed only the pump's narrow layout and exchange
window centering. No windows were open in these runs; the timings below
are from the earlier build, not a second benchmark of the UI fixes.

| Factory | Base 0.1.2 | Base candidate | Space Age 0.1.2 | Space Age candidate |
|---|---:|---:|---:|---:|
| All methods off | 0.1201 | 0.1118 | 0.1214 | 0.1237 |
| Enabled, unbuilt | 0.1136 | 0.1239 | 0.1298 | 0.1230 |
| Built, dry idle | 0.1394 | 0.1640 | 0.1399 | 0.1617 |
| Circulating water, no crates | 0.1373 | 0.1633 | 0.1464 | 0.1703 |
| Active with blocked line | 0.2970 | 0.3318 | 0.3088 | 0.3738 |

At the same useful output, active updates took **11.7% longer in base** and
**21.0% longer in Space Age**. These are small-factory comparisons, not a
measurement of the cost of any single change.

`transport-benchmark` uses two three-crane rows at x = 0, 6 and 12 with
equally offset steel chests. A seventh crane feeds a paused gear assembler.
Only the old package uses automatic stations. The active trial recycles 600
plates on the first row and keeps 120 behind a full chest on the second.
Five physical crates carry 500 plates around a 20-tile loop supplied with
water. One beetle serves two docks via a burner and two turns. A postal
station, biter loader, magnetic station and exchange chamber stay idle.

Each measured window delivered **1,500 relay plates, 2,976 flume plates and
60 courier plates** in both editions. The direct crane separately delivered
30 plates every 120 ticks. No iron entered the blocked chest. Plate totals
included the buckets and floats; water remained at the end of the run.

`transport-routes` starts each pair from the same save. Idle delivered
nothing. Counts below are active receipts per measured window, not fleet
limits; the companion drives the train and replenishes stock.

| Installation | Base idle | Base active | Space Age idle | Space Age active | Items |
|---|---:|---:|---:|---:|---:|
| Two posts, one locomotive and one rack wagon | 0.1281 | 0.1648 | 0.1524 | 0.1821 | 56 |
| One nest, trough, loader, unloader and worker | 0.1150 | 0.1290 | 0.1345 | 0.1340 | 300 |
| Two magnetic stations and one shell | 0.1199 | 0.1573 | 0.1315 | 0.1675 | 350 |
| Two exchange chambers, both directions combined | 0.1234 | 0.1510 | 0.1273 | 0.1326 | 2,000 |

Separate, untimed replays verified that the four routes retired their fast
handlers after supply stopped and work settled. For the mixed factory the
replay removed the cranes, loop and courier equipment before checking the
handlers: circulating water and an empty returning beetle are still work.

## Automation: 0.1.1 → 0.1.2

Factorio 2.1.25 (build 88022), seed 1, normal quality. Use
`python3 -B tools/smoke.py tests/transport-benchmark.lua --legacy DIR` with
the [preserved smoke directory](../README.md#local-testing). SHA-256:

- 0.1.1: `6761e9fdb6cfb4c1036c01b990401c407c9a2ffb9886802567ff1cab9e7c41e6`
- 0.1.2: `a2752b5e831d8b5534202c99fba7dad8cdd7d8cdf72a516204607ad4bd952aff`

Each cell is **whole-game ms/tick**, median (min–max) of three run means.
Each run starts from the same seed-1 scene for that profile, version and
switch setting. Sample `wholeUpdate` rows 3001–9000 inclusive, excluding
setup and priming. The companion and vanilla simulation are included.
Individual switch rows use the unbuilt map with just the named method off.

| State | Base 0.1.1 | Base 0.1.2 | Space Age 0.1.1 | Space Age 0.1.2 |
|---|---:|---:|---:|---:|
| All off | 0.1071 (0.1048–0.1105) | 0.1097 (0.1052–0.1251) | 0.1233 (0.1198–0.1283) | 0.1168 (0.1122–0.1181) |
| Unbuilt | 0.1072 (0.1051–0.1191) | 0.1112 (0.1053–0.1124) | 0.1226 (0.1224–0.1283) | 0.1196 (0.1170–0.1240) |
| Idle | 0.1273 (0.1266–0.1273) | 0.1318 (0.1297–0.1352) | 0.1507 (0.1460–0.1545) | 0.1519 (0.1486–0.1546) |
| Active + blocked | 0.1896 (0.1797–0.1979) | 0.2519 (0.2504–0.2588) | 0.2153 (0.2153–0.2263) | 0.2928 (0.2853–0.2960) |
| Brigade off | 0.1158 (0.1097–0.1339) | 0.1113 (0.1083–0.1117) | 0.1219 (0.1217–0.1235) | 0.1274 (0.1188–0.1393) |
| Postal off | 0.1158 (0.1123–0.1164) | 0.1100 (0.1055–0.1185) | 0.1549 (0.1241–0.1778) | 0.1175 (0.1171–0.1274) |
| Couriers off | 0.1190 (0.1101–0.1204) | 0.1118 (0.1089–0.1162) | 0.1200 (0.1163–0.1318) | 0.1222 (0.1177–0.1268) |
| Biters off | 0.1140 (0.1070–0.1144) | 0.1228 (0.1100–0.1316) | 0.1265 (0.1241–0.1332) | 0.1285 (0.1224–0.1420) |
| Flumes off | 0.1132 (0.1130–0.1201) | 0.1064 (0.1034–0.1089) | 0.1221 (0.1213–0.1282) | 0.1213 (0.1170–0.1222) |
| Magnetic off | 0.1074 (0.1045–0.1178) | 0.1100 (0.1034–0.1142) | 0.1243 (0.1186–0.1277) | 0.1284 (0.1202–0.1320) |
| Quantum off | 0.1128 (0.1117–0.1145) | 0.1124 (0.1057–0.1202) | 0.1253 (0.1222–0.1260) | 0.1149 (0.1130–0.1302) |

The built factory has two three-pedestal brigade lines, a 20-tile water
loop including its pump, a 52-tile courier lap (burner, two docks and two
turns), one postal station, one biter loader, one magnetic station and one
exchange chamber. Idle has no cargo or carriers in circulation. The pump
still circulates water. The active run adds five crates and one beetle.
It recycles receipts every 120 ticks and fills the second brigade receiver
with copper to block iron. The other four methods stay idle.

In each 100-second window, both editions delivered **1,500 brigade plates**,
**60 courier plates** and **zero** on the blocked line. The flume delivered
3,024 plates before and 2,976 after: one 48-plate batch separates these
windows. The old stops held inventory; the new channels use adjacent chests.
See [the longer runs](#what-arrived) for sustained rates, energy and returns.
The active median rose by 0.0623 ms/tick in base and 0.0774 in Space Age.
This comparison measures the combined change, not a per-machine tariff.

### Did idle cost increase?

A short repeat with the new build first showed a larger Space Age gap.
We repeated the comparison in alternating order (old/new, new/old, twice),
then ran old/new/new/old with 36,000 measured ticks per run instead of
6,000. Each launch ran three times after the same 3,000-tick warm-up.
The last row is `scriptUpdate`, **part of** `wholeUpdate`, including the
companion. All figures are ms/tick; ranges include the slowest run.

| Idle | Base 0.1.1 | Base 0.1.2 | Space Age 0.1.1 | Space Age 0.1.2 |
|---|---:|---:|---:|---:|
| Reverse order, 3 runs | 0.1258 (0.1215–0.1273) | 0.1257 (0.1229–0.1300) | 0.1421 (0.1377–0.1522) | 0.1625 (0.1597–0.1767) |
| Alternating, 12 runs | 0.1336 (0.1268–0.1443) | 0.1400 (0.1313–0.1519) | 0.1488 (0.1385–0.1565) | 0.1496 (0.1327–0.1610) |
| Long, 6 runs | 0.1374 (0.1324–0.1414) | 0.1364 (0.1342–0.1406) | 0.1505 (0.1489–0.2073) | 0.1514 (0.1426–0.1576) |
| Long, script only | 0.0136 (0.0130–0.0139) | 0.0138 (0.0133–0.0141) | 0.0152 (0.0148–0.0192) | 0.0155 (0.0146–0.0159) |

The larger gap did not repeat. Long-run medians differed by about
0.001 ms/tick in opposite directions, within the variation between runs.
This does not rule out smaller costs or predict performance at larger scale.

In a separate diagnostic copy, we sampled every 97 ticks after warm-up.
In all 186 idle samples per edition the shared `on_tick` handler was absent,
the courier active, dirty and due sets were empty, and there were no moving
boats or arms. The active control saw couriers and boats in every sample
and moving arms in 126. These instrumented runs are not in the timing tables.

Idle does not mean every service stops. The flume pump still checks power,
fluid and fleet demand. Its two-tick callback visits pumps, expiring entries
and moving crates, not all channels. On a pulse the route processes ready
seats and changed lifts. The old station ghost search runs on conversion,
not on a timer. The other methods retain their local service checks; no new
recurring world search is needed.

### Upgrade and multiplayer checks

We ran 42 fixtures in both editions against this candidate, including seven
0.1.1 upgrades. All 122 engine phases per edition passed. The postal
and fluid-changeover warm setups use disposable instrumented copies; the
cold loads use the unmodified ZIP. A separate populated save was loaded
with one method off at a time. Recovering one of seven stock units left
six in the affected device and seven in each of the others. A brigade and
a flume kept moving unless individually disabled. After reactivation the
lines reconciled to 180 and 288 plates, with both crates accounted for.

In each edition two graphical clients joined a loopback server. Entity
updates paused during the second join with three loaded couriers disputing
or crossing landing space. At fixture tick 380 the server and both clients
wrote identical positions and cargo: 12 plates delivered once, 12 in each
remaining basket. Simultaneous pump edits kept the first applied target;
the stale second draft could not overwrite it. Separate graphical checks
covered revoked access, leaving reach, cancelling and confirming a flush,
reloading the loaded crate, and rotated and reflected robot builds.

## Earlier 0.1.0 builds

Factorio 2.1.25, build 88022, normal quality, base and Space Age. The player ZIP is
`transportation-galore_0.1.0.zip` in both cases. Identify the build by SHA-256, not filename:

- Before (`b7f51e9`): `92c8ff81989d20bed7ec9229d603dfa9cc6392e2a521ae4e700095216c19a6f1`
- Rebalanced (original measurements): `f25d6a78b0d64161826b99da913f9ed89f2636b2f79a09d870c2fb432dd2c6a7`
- Before smooth motion (`dd72dd2`): `c450f906effbacd127b80c004f356719dafca126f8e45d3d7047a8d015b531ec`
- Smooth magnetic motion: `5c262cd9cd5cf774d79c42bba376768541cdef1494e27a7b9809fe6b9725c64a`

## Explicit brigade arms (design budget, not measured throughput)

For the same 48-tile crossing, use five powered pivots at 12-tile intervals
and two ordinary chests. Excluding common chests and external handling, five
arms cost 410 iron (38 plates and 22 gears each), versus 552 for 48 red belts.
Each load costs 100 kJ: two direct strokes and four two-ended exchanges.
With a full bucket every three beats, the nominal limits are 15 plates/s
at 40 ticks and 30 plates/s at 20 ticks. Belts need no power or overhead
clearance. The station-line measurements elsewhere in this report are legacy.

A full 75-unit direct liquid trip costs 20 kJ. At three beats per trip the
nominal rates are 37.5 and 75 units/s. The older companion below used 50;
its measurements do not establish production performance for this arm.

## Liquid brigade feasibility (0.1.2 companion, not production throughput)

Run `python3 -B tools/smoke.py tests/brigade-fluid.lua`. In both 2.1.25 profiles
this test drives real tank ports and the arm's electric buffer on a three-beat
schedule (scoop, pour, reset). The companion owns the liquid and schedules the
contacts. Two identical tank pairs are 13 tiles apart, centre to centre. Exclude
the common tanks and existing grid. Ten pipes cost 10 iron and no electricity;
one ordinary arm costs 82 iron. Both paths served the same demand for 3,600 ticks
per tier. These are not pipe capacity limits.

| Beat | Delivered by each | Rate | Arm energy | Mean power |
| --- | ---: | ---: | ---: | ---: |
| 40 ticks | 1,500 | 25/s | 600 kJ | 10 kW |
| 20 ticks | 3,000 | 50/s | 1,200 kJ | 20 kW |

This comparison used **50 units** per bucket: 0.4 kJ/unit for a full direct delivery. The arm
buys an overhead crossing and a choice of machine port, not cheaper plumbing.

The chemical plant took 40 partial pours of 421.25 °C steam. The largest
requested-versus-removed difference was under 0.00000006 units; the largest
mixing error was below 0.000026 °C. Debit actual acceptance, not requested
volume. The measured balance reconciled within 1e-10 units, including a full
reclaim tank, a crowded site without power, a second partial recovery while
disabled, and a cold restart with the method either off or on. The test marker
and recovery action are companion-driven, not a player control test.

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
| Save and reload | brigade, brigade-conflict, brigade-midpoint, flumes, flume-changeover, magnetic, couriers, courier-power, courier-service, courier-jump, courier-recovery, biters, biter-returns, quantum, quantum-planets, postal |
| 96000 / 56000 / 50000 / 264000 | brigade-rate / flume-rate / magnetic-rate / courier-rate respectively |
| 2000 | flume-port, quantum-copy |
| 2600 / 6500 / 10000 / 330 | magnetic-safety / courier-basket / flume-cargo / quantum-rate respectively |
| 26500 / 550 | courier-range / courier-rules respectively |
| 6000 | flume-upgrade, biter-rounds, biter-dispatch, biter-stamp |

The current `biter-saddle` test uses a server save and reload, not the old
6,000-tick deadline. `biter-return-feed --direct-ticks 79000` checks that a
worker refuels for the loaded trip back to its supplying station after demand disappears.
`quantum-planets` checks both wired endpoints on the first sample after
planetary research is revoked. `biter-editor --demo` and `--demo-space-age`
exercise a shared four-magazine group alongside a wired iron request
that feeds a gun turret. The worker and saddle must both return.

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

The flume bills and four water/lubricant rows below were remeasured on
0.1.2 (`bb96ef42f2efd8bc79c4612d54e59c48cdbd698f040d84c39468974354b4242c`)
in both editions. Earlier compatibility and update-time tables above describe
their original builds, not the new fleet controls.

The colony bills, 32-tile deliveries and mixed rounds below use the
separate provider and requester design on Factorio 2.1.25, base and Space Age. Earlier
rows mentioning troughs or dedicated biter loaders are historical.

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
| Nest, saddle, 1 provider and 1 requester | 436.8 | 260.5 | 49 | 1,040 | 140 | 0 | 0 |
| Same colony with 1 provider and 3 requesters | 554.8 | 309.5 | 57 | 1,200 | 140 | 0 | 0 |
| Two chambers, no ballast | 806.8 | 480 | 16 | 1,280 | 2,240 | 150 | 0 |
| 1 robot, 1 port, 2 chests | 520.8 | 263.5 | 49 | 1,040 | 140 | 15 | 0 |
| 10 robots, 1 port, 4 chests | 843 | 458 | 69 | 1,980 | 1,400 | 150 | 0 |
| 44 robots, 2 ports, 2 chests | 2,035.2 | 1,327 | 180 | 6,240 | 6,160 | 660 | 0 |

- Each nest also needs two slightly damaged biter eggs, excluded from the
  material columns. Allow two pellets per hatch and four for a full meal.
- An unstacked red belt moves 30/s without power. One gear and one plate
  yield two yellow belts; five more gears upgrade one yellow to red. At
  11.5 iron/tile the 48-tile line costs 552 versus 414 for the researched
  brigade (75%). The 24-tile courier comparison costs 276. At 60 tiles
  one belt costs 690 and covers the average rate of all the smooth-motion
  shuttles, including the 200-ore run at 25.97/s. Opposing 40-tile belts cost
  920 and carry the two flows independently, but cannot cross planets.
- Both flumes include five pipes, an offshore pump, 207 channels
  (104 crafts of two, one spare) and 52 crates (26 crafts of two).
  The standard pump costs 203 iron. At 100 tiles, 30/s needs
  1,150 belt iron; the standard water loop uses 30% of that. At 45 or 60/s
  use two belts (2,300). Prime with 832 water or lubricant and replenish
  one unit per second per circulating pump, even without crates. For a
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
| Standard water | 800→3267 | 11619–51555 | 19,968 | 30 | 60 | 2 |
| Advanced water | 800→2435 | 11651–48259 | 27,456 | 45 | 90 | 2 |
| Standard lubricant | 800→2435 | 11651–48259 | 27,456 | 45 | 90 | 2 |
| Advanced lubricant | 800→2031 | 11631–49071 | 37,440 | 60 | 120 | 2 |
| 60 tiles, 50 ore every 750 ticks | 1200→1442 | 12450–48450 | 2,400 | 4 | 410 | 102.50 |
| 60 tiles, 44 robots | 1200→2580 | 12480–48480 | 2,400 | 4 | 856.88 | 214.22 |
| 8 coils, 50 ore queued on return | 1200→1442 | 12002–48302 | 5,500 | 9.09 | 931.82 | 102.50 |
| 4 coils, 12 tiles/s, 50 ore | 1200→1673 | 12761–49193 | 2,300 | 3.79 | 39.17 | 10.34 |
| 4 coils, 18 tiles/s, 200 ore | 1200→1442 | 12068–48104 | 15,600 | 25.97 | 182.47 | 7.025 |
| 52-tile lap, 12 plates | 2500→3310 | 4540–208540 | 2,400 | 0.706 | 0 | 21.67 fuel |
| Same lap, all level 1, 24 plates | 2500→3060 | 4600–144600 | 4,800 | 2.057 | 0 | 10.83 fuel |
| Same lap, all level 2, 48 plates | 2500→2935 | 4120–112120 | 9,600 | 5.333 | 0 | 5.42 fuel |
| 32 tiles, 8 magazines every 80 s | 1200→2575 | 15600–54000 | 64 | 0.1 | 0 | 373.33 travel credit |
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
  over 200 laps between equivalent empty returns (260 kJ/lap). Both 2.1.25
  profiles measured 1,020/700/540 ticks per lap at 4/6/8 tiles/s, matching
  the projections (15.29/22.29/28.89 kW of fuel, not grid electricity).
  The 36-iron loop includes the 14-tile empty return to the winder;
  the test feeds and empties the docks directly, without inserter delays.
- Run `tests/biter-matched.lua --direct-ticks 55000` via the smoke runner for
  the 32- and 40-tile rows. Use separate grids and four items per robot.
  The 32- and 60-tile networks use base speed; at 40 tiles research speed
  through level 5 and withdraw two plates each way per second. These are
  dedicated networks. With already-paid ports the corresponding **estimated**
  marginal costs are 98.96, 189.22 and 95.24 kJ/item at 32, 60 and 40 tiles.
- The 32-tile test starts with one empty nest, one saddle and six pellets
  supplied with the first order. First receipt includes hatching and eating.
  The worker walks 3.5 tiles to pickup and returns 28.5 empty. At each
  boundary the worker and saddle were back in the nest. The worker's saved
  reserve fell from 119,040 to 95,146.67 kJ over eight rounds with no refill
  (23,893.33 kJ for 64 magazines). This is travel credit, not grid electricity.
  One coal, 20 gas and 40 water make five pellets at 32,000 kJ each. In
  `biter-rounds`, feed at tick 2. Automatic drops of 4/6/8 occurred at
  673/853/1021, asleep by 1435. Mixed drops of 8/20/10 occurred at
  673/841/1009, asleep by 1423. Each used four pellets through its first
  return, excluding the two hatch pellets. These are not steady rates.
- The chambers spent 1,024 MJ on 128 swaps in either window. Their 4/s
  run is metered below the old 5/s reference, not a maximum. An 8 MJ pair
  price makes 40 useful plates each way cost 100 kJ/item. In both local
  clients and the Space Age planetary client, sync at 334 led to one such
  exchange at 514 and 6 MJ remaining per end. In the 90% planetary case
  the cold save resumed at 331 and traded at 442: 24 MJ for ten useful
  plates, **2,400 kJ/plate**, not counting the 18 counterweights. The three
  seconds of synchronization exclude charging and waiting for rearm.

## Factory organism: development benchmark

**Idle means enabled with no core placed.** Factorio 2.1.25 build 88022, Linux headless,
`python3 -B tools/smoke.py tests/organism-benchmark.lua`, player ZIP
`387ed9a9af97527bb6a6433383efec6da5974bd63591cd451ffbea7a4f5501e1`.
Each state uses the same seed, 32 unpowered tier-two assemblers set to gears
and one steel chest. Disabled and idle have no core. The other
cases add one core and let all 33 claims and spare veins finish. Instead of
crafting, the active case recirculates six iron plates through each of four
machine inputs per pass. The other 28 are full.
The blocked case has plates but no available input. Settled has no stock.

Mean / peak **whole-update ms per tick**, three runs of ticks 6,001–12,000
after a 6,000-tick warm-up. The range is for the three disabled run means.
Only **idle − disabled** is limited to **+0.010000** for each row. The last
two columns show components of settled time, not deductions. Negative
differences reflect timing variation, not a speedup from enabling the method.

| Edition | Seconds | Disabled | Idle | Settled | Blocked | Active | Idle − disabled | Settled − disabled | Disabled range | Native control | Script |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| base | 1 | 0.123778 / 3.934 | 0.122297 / 4.575 | 0.158284 / 1.973 | 0.290499 / 13.243 | 0.407529 / 30.855 | −0.001481 | +0.034507 | 0.118639–0.132499 | 0.030776 | 0.011155 |
| base | 5 | 0.127106 / 7.679 | 0.125253 / 6.109 | 0.179217 / 3.011 | 0.186329 / 6.252 | 0.217086 / 8.764 | −0.001852 | +0.052111 | 0.126985–0.127269 | 0.033709 | 0.012272 |
| Space Age | 1 | 0.119150 / 1.803 | 0.125824 / 2.913 | 0.164049 / 2.492 | 0.216266 / 5.010 | 0.357333 / 12.101 | +0.006674 | +0.044899 | 0.114857–0.124756 | 0.031009 | 0.011944 |
| Space Age | 5 | 0.123297 / 13.972 | 0.117145 / 2.431 | 0.163978 / 2.705 | 0.182759 / 2.432 | 0.219786 / 11.127 | −0.006152 | +0.040681 | 0.111095–0.131173 | 0.030278 | 0.011066 |

The active cases received 2,400 and 480 plates per run respectively. This
measures fixed demand **per pass**, not a fivefold change in maximum rate.
Separate untimed replays verified settlement, no registered tick handler
before first placement or after last removal, no dispatch while asleep and
resumption. All four no-core comparisons in this run were within the limit.
The original harness called these cases `empty` and applied its threshold to
the placed `idle` core instead. Those four placed comparisons exceeded it.

The renamed benchmark on the same ZIP passed three comparisons but failed
Space Age at five seconds (+0.082950 ms/tick) while other clients were running.
Repeating that pair alone in both orders gave −0.002103 and −0.004349 ms/tick.
These are separate repeats, not corrections to the table above.

**Isolated repeat.** Another unpinned run failed base at one second
(+0.018363; see the change's `probes.md` for all outcomes). For a full
repeat we pinned every state, including disabled, to the same CPU with
`taskset -c 3 python3 -B tools/smoke.py tests/organism-benchmark.lua`.
No additional Factorio process was detected at half-second checks. Same
ZIP, scenarios, warm-up, sample sizes and hard limit. The command exited 0.
These are separate whole-update means / peaks in ms, not pooled timings.

| Edition | Seconds | Disabled | Idle | Settled | Blocked | Active | Idle − disabled | Settled − disabled | Disabled range |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Base | 1 | 0.077491 / 3.088 | 0.083486 / 3.040 | 0.110392 / 3.172 | 0.155491 / 3.669 | 0.264378 / 14.552 | +0.005995 | +0.032901 | 0.076098–0.079291 |
| Base | 5 | 0.080346 / 3.191 | 0.080793 / 2.589 | 0.112273 / 2.924 | 0.120069 / 3.128 | 0.155814 / 8.973 | +0.000447 | +0.031927 | 0.078659–0.082473 |
| Space Age | 1 | 0.090219 / 3.075 | 0.083870 / 3.165 | 0.116116 / 3.432 | 0.165466 / 4.527 | 0.285626 / 11.270 | −0.006349 | +0.025897 | 0.087340–0.095697 |
| Space Age | 5 | 0.083315 / 3.142 | 0.081494 / 3.242 | 0.113520 / 3.215 | 0.125224 / 4.619 | 0.167964 / 11.045 | −0.001821 | +0.030205 | 0.081366–0.084596 |

All eight untimed checks passed again. A separate mixed test counted ten
cargo passes in ten seconds, then two at the longer interval. Two sleeping
territories saw no cargo passes. Removing the stop wire woke just one of them.
These counts exclude local safety checks, which continue for placed cores.

**First circuit device control.** Replayed the base one-second enabled-unbuilt
save with no core, adding only one unwired vanilla arithmetic combinator at
the reserved core position in the middle trial. Whole-update means were
0.123953, 0.145320 and 0.117383 ms/tick without, with and without that
combinator. The native `controlBehaviorUpdate` component went from zero to
0.030639 and back to zero. This isolates a cost of introducing the first
circuit device on this host. It does not measure the cost of each additional
core or imply that an already-wired factory would pass.

A shorter diagnostic sampled 6,000 settled ticks per variant. An unwired
decider or selector also started native control updates (0.031920 and
0.029585 ms/tick respectively). A constant combinator did not, but has
only one pair of red/green connectors. Substituting it would join the
separate input and output terminals used by existing circuit plans. These
are engine controls, not passing organism measurements.

## Factory organism: production comparisons

**Use a core to avoid routing more ingredients through a crowded district.**
It won't make the machines faster. A clear aisle favors pipes and a compact
line favors direct insertion. A core wins back space when it can reuse an
existing territory instead of adding another line for every recipe.

`python3 -B tools/smoke.py tests/organism-factory.lua` on the ZIP above gave
identical results in base and Space Age. Each cell has its own grid. We saved
70 seconds after placement, cold-loaded and measured seconds 100–160. The
first two times below run from placement to the first observed gear or acid
at the final machine (or the craft starting), then to the first product in
its output chest. Power includes production and all arms. It is the energy
lost from the finite supply and device buffers divided by 60 seconds. Energy
per product uses actual chest deliveries. No modules or growth/rate upgrades.

| Supply | Input (s) | Chest (s) | Products/min | Grid kW | kJ/product |
| --- | ---: | ---: | ---: | ---: | ---: |
| Science, core | 28.00 | 38.60 | 6 | 88.590 | 885.90 |
| Science, belt | 6.58 | 17.17 | 6 | 94.424 | 944.24 |
| Science, compact insertion | 3.63 | 14.22 | 6 | 92.550 | 925.50 |
| Battery, tank and core | 18.00 | 22.62 | 15 | 230.918 | 923.67 |
| Battery, tank and pipes | 0.02 | 15.37 | 15 | 231.355 | 925.42 |

**Science.** Both fixed layouts use three steel chests (iron at 0,0; copper
at 17,0; output at 14,3), two assembling machine 1s (gears at 10,0 and packs
at 14,0) and one output arm at 14,2. The core at 4,3 costs 10 fish, 20 wood,
10 circuits and five gears (20 iron and 15 copper plates before productivity,
plus the organics). The alternative is six yellow belts at x=2…7 and four
yellow arms at x=1,8,12,16 on y=0: 25 iron and six copper. The compact line
moves iron to x=7 and keeps just the last three arms (12 iron, 4.5 copper
amortized). The belt and compact cells drew 5.834 and 3.960 kW more than
the core cell, or 58.34 and 39.60 kJ more per pack. The core itself uses no
electricity. The smaller mixed-chest README example delivered its first pack
at 27.60 s and exactly five from ten iron and five copper, then stopped.

**Batteries.** A full tank at 0,0 serves a chemical plant at 2,10 through
seven pipes (x=1, y=2…8; seven iron) or a core at 0,5. Both use two remote
plate chests, two 19-belt feeds, four feed arms, an output arm and a chest.
Neither pipes nor roots draw transport power. The 0.437 kW difference in
whole-cell load includes arm timing and is not a pipe power cost. A new
core costs the full bill above. An existing territory needs no new hardware
but spends 0.2 points per battery from tank stock. In the separate README
layout, supplying the acid producer at 100 s let ten more batteries finish
from 120–160 s while the tank stayed at 24,540. Direct acid earned credit;
the tank did not.

**Interruption.** All continuous cells finished the minute with no backlog.
At 160 s we removed the source copper from science or marked the battery
plant's copper arm for deconstruction. Each line delivered three more products
from its buffers. Neither crafts nor receipts advanced between 220 and 250 s.
Restoring the copper or cancelling the order produced three more packs or
nine more batteries in the following 40 seconds without resetting a route.

**Contention.** Six tier-one assemblers making steel chests can demand 48
plates/s. Each had its own fast output arm and chest. With 4,320 steel on each
side, one core and one supply chest moved 1,800 plates in the measured minute
and delivered **225 chests** (334.951 kW, 89.32 kJ/chest). Three fast input
arms and three supply chests per assembler moved 2,700 plates and delivered
**336 chests** (930.248 kW, 166.12 kJ/chest). These totals count actual
extraction, not theoretical output or unfinished work. Both still had steel.
The shared core hit 30 points/s. Give a busy recipe a dedicated lane or
research metabolism; accelerating growth won't raise that limit.

## Cargo Mimics: when the aisle matters more than throughput

One chest can serve several destinations without a permanent line across the floor. For continuous gears, build the yellow belt. It cost less and fed almost three times as many plates to the assembler. For a small intermittent order, leave room to unload: the assembler can keep a half-empty Mimic away from its next pickup.

`python3 -B tools/smoke.py tests/mimic-rate.lua --direct-ticks 121000` gave identical results in Factorio 2.1.25 base and Space Age. The two transfer tiles are 90 tiles apart. Each setup starts with 20 plates in an iron chest and two yellow inserters limited to one plate per hand. At 1,600 ticks the source gets another 2,000 plates. No upgrades or productivity. Time starts when the first stock becomes available, not when the Mimic sets off. First receipt is at the gear assembler; return is the first empty docking at Plates.

| Installation | Fixed tiles | Iron / copper / plastic | First plate (s) | First return (s), clear / paced |
| --- | ---: | ---: | ---: | ---: |
| Two bays and a Mimic | 5 | 484 / 453 / 108 | 33.98–34.00 | 66.18 / 84.80 |
| Same, receiving chest and third arm | 7 | 496 / 454.5 / 108 | 34.60 | 66.20 / 66.22 |
| 91 yellow belts | 94 | 154 / 3 / 0 | 48.88 | — |
| 91 fast belts | 94 | 1,064 / 3 / 0 | 25.03 | — |

Plate equivalents include the source and both arms (16 iron, 3 copper); steel costs five iron, plastic stops at the bar. The extra iron chest costs eight iron and the extra arm four iron and 1.5 copper. Yellow belts require 46 crafts with one spare; fast belts upgrade 91 pieces with five gears each. The walking aisle must stay passable but isn't dedicated infrastructure. Both ends have existing power coverage. Exclude the common assembler, power supply and output drain. There is no separate power or fuel charge for walking.

After 24,000 warm-up ticks, count finished gears for 96,000 ticks (1,600 seconds). Useful plates are twice that output, not plates picked from the source. The paced assembler is allowed one craft every eight seconds. Energy is the decrease in isolated, non-generating supplies plus inserter buffers over the same window, including idle draw. The fixture powers the assembler separately and removes its products. A filling belt or chest can draw more stock than the assembler consumes: these are window costs, not ideal marginal prices.

| Demand | Route | Gears | Plates/s | Arm kW | kJ/useful plate | Longest gear gap (s) |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| Continuous | Mimic | 240 | 0.300 | 4.98 | 16.61 | 45.18 |
| Continuous | Buffered Mimic | 240 | 0.300 | 7.45 | 24.84 | 45.18 |
| Continuous | Yellow belt | 685 | 0.856 | 13.18 | 15.39 | 2.33 |
| Continuous | Fast belt | 686 | 0.858 | 12.45 | 14.52 | 2.33 |
| Paced | Mimic | 182 | 0.228 | 3.92 | 17.24 | 15.93 |
| Paced | Buffered Mimic | 200 | 0.250 | 7.05 | 28.22 | 8.00 |
| Paced | Yellow belt | 200 | 0.250 | 4.88 | 19.53 | 8.00 |
| Paced | Fast belt | 200 | 0.250 | 4.91 | 19.63 | 8.00 |

The direct Mimic missed 18 paced crafts. Its lower power is not a saving at equal service. One open slot in a receiving chest let the Mimic leave while the assembler worked. It restored the requested pace, not the continuous belt rate. This comparison uses ordinary building choices, not a balance change or an upgrade tier.

### Mixed delivery and interruption

`python3 -B tools/smoke.py tests/mimic-factory.lua` runs a separate, shorter demonstration. In both editions the server saved at tick 9,731 between Cable and Circuits carrying 100 plates and 300 freshly wound cable. The cold process unloaded iron first on the first visit and cable first on the second. The other ingredient remained aboard until its filtered arm started. With Circuits renamed, the next full load waited at Cable. Output stayed at 100 circuits for 900 ticks while the belt-fed gear line advanced. Restoring the name released the order without a mode change. The third load used both unloaders together. At tick 57,086 the output chest held 300 circuits; the two 24-tile gear lines had made 180 gears by Mimic and 401 by belt. These counts include startup and are not the 90-tile rates above.
