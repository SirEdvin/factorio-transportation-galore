# Transportation Galore

A Factorio 2.1 mod exploring new ways to move items, fluids and players.

Install **0.1.4** from the [Mod Portal](https://mods.factorio.com/mod/transportation-galore)
or put [transportation-galore_0.1.4.zip](https://github.com/SirEdvin/factorio-transportation-galore/releases/download/0.1.4/transportation-galore_0.1.4.zip)
in your `mods` folder without extracting it.

**Breaking update.** Back up your save and matching mods together. Old saves
and blueprints are not converted. While still on the old version, stop inputs,
empty exchange chambers and collect all courier beetles. A beetle saved in
motion can prevent the map from loading. Drain and dismantle [brigade lines](#upgrading-an-automatic-line)
and [dedicated flume stations](#before-upgrading-a-flume-loop) before updating.
Open a copy first. Rebuild with linked 4×4 arms and Take or Put channels.
Check circuit timing and [pump supplies](#upgrading-from-012) before restarting.
To roll back, restore the original save **and** its mods together.

See [route costs and measured delivery rates](docs/transport-balance.md) for
the complete builds, matched robot and belt comparisons, and save checks.

## Mechanical bucket brigade

Research **Mechanical bucket brigade** with red and green science. Craft a
**Brigade arm**, put its 4×4 base on a powered grid and connect it to ordinary
storage or machines. New arms start disconnected. They reach building tiles
within **6 tiles** and other arm centers within **12**, including diagonals.
Only the feet need ground. Swing over belts, pipes, ground rails or water.

### Connect buildings directly

Click the arm with an empty cursor. Choose **Add pickup** (circle), click
one or more targets in the world and press **Esc**. Repeat with **Add delivery**
(square). Click a target again to deselect it. Each click takes effect immediately.
**Esc** returns to the same window. A delivery to another arm appears as a pickup there,
not a return route. Remove it from either end. A ghost or missing endpoint
holds its place until rebuilt or removed from the list with the trash button.

Try two arms at (−5, −1) and (+5, +2), measured east and south. Give the first
a pickup at an iron chest at (−9.5, −1.5) and a delivery to the second arm.
Give the second a delivery to a chest at (+9.5, +2.5). No wires are needed.
Bar the last chest, then put 30 iron plates in the first. The second arm
will hold the plates until you open a slot. The first arm only needs an
available, compatible neighbor, not a complete route.


Hold a building to see nearby working radii. Select an arm to see both ranges.
A big electric pole, substation or third arm crossing a span raises an alert;
inspect the arm or use **Alt** to find the obstruction. Other spans keep
working. Clear the path to restart. Empty, missing and full targets just wait.

* **Items:** Put a steel chest at (−4.5, +3.5) and a second at (+4.5, −3.5)
  relative to the arm center (east and south are positive). Select those two
  chests and put 45 iron plates in the first. The arm moves 30, then 15.
  You can also take a machine's output or feed its current recipe.
* **Liquid:** Put a water tank at (−5.5, +0.5) and a chemical plant at
  (+5.5, −0.5). Set the plant to sulfur. Select the tank for pickup and a
  tile on the plant for delivery. Supply petroleum gas separately to keep
  the plant running. The arm carries up to 75 water at a time, without barrels.

Dots mark a unique usable port, even when the building is empty or full.
Arms and flumes can use ordinary, logistic, infinity, linked and modded public
chests. Linked chests share one stock. **Check existing neighbors on upgrade:**
a previously ignored building can now start transferring. Neither method reaches
past a bar or automation ban, takes ingredients, or uses fuel, module, personal
or private slots. A replacement doesn't inherit a swing already in progress.

Arms can also draw from a recipe's fluid outputs and fill its inputs within
their temperature limits. Only bulk storage works both ways or accepts
recovery. Pipes, ambiguous ports and buildings marked for removal don't count.

A direct pickup or delivery costs 10 kJ. That's 20 kJ for a one-arm trip,
plus 20 kJ for each peer handoff. A full input costs nothing while waiting;
a paid swing can't be refunded. Any remainder stays in the bucket. A shared
line can carry items and fluids in turn. Use a chest for items and a tank
for liquids. The suspended bucket isn't a public inventory.
If you remove a loaded arm, hover over a compatible storage tank within six
tiles of the marked spill and press **Ctrl+Shift+U**. Make room and repeat
if necessary. Recovery works without power, even with the method disabled.

### Sort a mixed chest

Pick up from one chest of iron and copper plates. Select both a gear assembler
and a cable assembler for delivery. If an inserter would stop feeding the gear
assembler, the arm skips iron and takes copper instead. One wanted delivery
can move all 30 plates. If another arm gets there first, the paid swing
finishes with its load and keeps its turn. Pickups and deliveries take turns independently after
successful transfers. A partly emptied bucket finishes before the next pickup.

**Use filters** applies one allowlist or denylist to all incoming cargo, not
to deliveries already in hand. For a wired sorter, connect a constant
combinator and turn on **Set filters**. Send copper plate = 1 to accept only
copper. Red and green add together; only positive item and fluid totals count.
No positive signal means no pickup. Turn **Set filters** off to restore the
manual list. Disconnecting the last wire also restores the manual list and
suspends the gate. Reconnect to use the saved controls with the new signals.
Independently, set **Enable/disable** to **A > 0** and send virtual A = 1 to
run. Remove A to pause after the paid stroke. Neither option sets bucket size.

### Upgrading an automatic line

Before installing the update, keep a backup of the map and its matching mod
ZIP. Stop feeding each old line, let the buckets empty, reclaim any stranded
liquid and empty the stations. Dismantle the affected machines while the old
version is still installed. Old automatic arms, stations, junctions and spare
parts disappear. Their contents and blueprint entries won't be converted.
Allow room for a 4×4 base even where a smaller arm used to fit.

Load a copy first. Keep your research, but rebuild the route with ordinary
chests and **Brigade arms**. Connect each delivery explicitly: even perfectly
aligned arms don't join by themselves. To split a line, give one arm two
deliveries and set filters on the receivers. To merge, give one arm two
pickups. The arm alternates between ready inputs. Save a new blueprint; it
copies connections, settings and included wires, never cargo or power.
If something is missing, restore the untouched backup with its original ZIP.
Don't downgrade a map you've already saved with the update.

Disabling the brigade in startup settings freezes current work. Mine an arm
to recover its load, or re-enable the method to continue. If a wreck has
nowhere safe to drop cargo, clear ground near the reported location.

### A straight 48-tile line

Place five new arms 12 tiles apart. Connect each to the next, then select
chests at (+0.5, +2.5) and (+48.5, +2.5) relative to the first arm for pickup
and final delivery. Five arms cost 410 iron versus 552 for 48 fast belts.
Count shared equipment separately: two steel chests cost another 80 iron.
The comparison excludes grid infrastructure and feeding or emptying the chests.

In Factorio 2.1.25, base and Space Age gave the same results. After a
10,800-tick warm-up at each speed, we counted full 30-plate loads over
36,000 ticks. Both speeds used 100 kJ per load, including the chest contacts.

| Drives | Ticks per load | Plates delivered | Plates/s | Power |
| --- | ---: | ---: | ---: | ---: |
| Standard | 120 | 9,000 | 15 | 50 kW |
| High-speed | 60 | 18,000 | 30 | 100 kW |

A robot-built copy on a separate force without the upgrade delivered ten
loads 120 ticks apart. Research **High-speed bucket drives** to double the
pace without replacing anything. Both technologies
cost 50 red and 50 green packs each at 20 seconds per unit. A paid stroke
and its reset keep their old timing.

## Railway postal service

[Watch the mail catch, missed delivery and return trip](docs/postal.gif)

Supply a wall without adding a stop to your ore shuttle. Research **Railway
postal service** after automated rail transportation (50 red and green packs).
Craft a **Postal rack** from two steel plates and two electronic circuits.
Each rack fits **two hooks on one side**. Fit a second rack on the other
side for up to four canvas mailbags. Freight, fuel, fluid capacity and train
wait conditions are independent of the mail. Look at the base of each post:
raised rollers send mail, and an open hopper receives it. Hover over the
post to check its role, spring reset or missing rail.

1. Use the **Postal routes and addresses** shortcut. On the shuttle's surface,
   type `Wall` and click **Add address**. Type `Perimeter`, click **Add route**,
   tick **Serve** beside Wall. Use **Edit stops** to
   change coverage for every rack assigned to a route. This never edits a
   train schedule. Names and assignments belong to your force and surface.
2. Stop the train. Hold a rack and click the **south half** of a nearby
   **locomotive, cargo wagon or fluid wagon** for this example. Avoid the
   center line. Keep the vehicle loaded and coupled. With an empty cursor,
   open that vehicle and select Perimeter. Both sides share the
   vehicle's route. A route permits pickup; it doesn't check that the train
   will visit the wall.
3. Place two **Postal stations** beside a straight east–west railway. For
   example, with rail centers at `(-5,1)` and `(5,1)`, put both stations south
   of the track at `(-5,4)` and `(5,4)`. Rotate **before** placing so the
   turquoise marker points north onto the rail center, three tiles away.
   Only one post can claim a point per layer. For overlapping tracks, choose
   elevated placement in the manager first, or switch layers at the station.
4. Open the first station, choose **Send → Wall**. Set the other
   to **Receive → Wall** and optionally filter for firearm magazines.
   Feed eight magazines to the sender with an inserter before the train
   passes. Put a copper plate in the receiver to block the first pass. Take
   it out after the wagon clears the post. The stack comes back on the next
   pass. Drain the receiver with an inserter to keep the service running.

The passing train slips the bag from one hook to the other. The post needs
**no electricity**. Its spring resets one second after a catch. Each post
exchanges **one whole stack per moving passage**, using the first eligible
hook on the facing side, even in reverse. A missing or full rack on that
side means a missed pickup, regardless of space on the far side.

A positive virtual red signal on the two wires
combined blocks a catch; optionally require positive green as well. These
checks only run while wired. Disconnect to use local settings; a silent
reconnection blocks catches again if green is required. A miss
is final until the wagon clears the post and passes again. A receiver must
be empty, even if it holds the right item. Multiple receivers can share Wall.

Missing receivers or lost coverage raise a map warning. Mail stays aboard
and continues to spoil. Restore coverage or open the vehicle within reach,
**Refresh** and **Retrieve** into a free inventory slot. Press Enter to finish renaming. Renaming an address
keeps its mail; changing one station's address doesn't redirect existing mail.
Stop the train, empty both hooks on the side you want to remove, then click
**Remove rack** on that side with a free inventory slot. The kit keeps its
quality. The other rack keeps its mail and route. Removing the last rack
clears the route. Mining returns all fitted kits and mail. If a wreck can't
spill, clear ground near the reported position for an automatic retry.

Blueprints keep station settings and wires, not mail, racks or postal routes.
Fit each copied vehicle by hand and select its route.

Turn off **Railway postal service** in startup settings to stop crafting,
fitting, catches and alerts. Freight, retrieval, removal and mining still work.
Re-enable to resume service. Back up the save before removing the mod itself.

## Clockwork couriers

**Jumping.** Leave a clear tile immediately beyond a building. The beetle
automatically jumps straight over up to five contiguous building tiles, at
most six tiles center to center. No pad needed. Crossing a three-tile assembler
costs 40 kJ: 10 kJ per tile including landing, paid once at takeoff. Put a
stop winder on the landing to recharge even if the jump used the last joule.

The first landing is the only one considered. A reserved landing, closed
junction gate or busy exit makes the beetle wait. It won't jump a queue,
water, cliffs, vehicles or route instructions. If the landing is lost in
flight, look for the folded beetle at takeoff, or for local salvage if both
ends were blocked. The spent charge isn't refunded.

[Watch the winder, loading scoop and receiving crane in action](docs/couriers.gif)

Craft **four iron gear wheels** to unlock **Clockwork couriers** without a
lab or electricity. The gears are yours to use in the beetle. Forces
upgrading from the old starter recipes keep them automatically.

Handcraft a beetle, a burner winder, a loader, an
unloader, two arrows and a junction. The beetle walks straight until it
hits an instruction. You only need to mark the turns. The tapered rollers
on each station point toward the exit, even with **Alt** off. Press **Alt**
to check turn arrows and filters. Hover over a beetle for its status, cargo
and range. Open a station to check **Pass through without waiting**.
Try this loop (coordinates in tiles, east is right, south is down):

```text
(-7,-2) →            Loader →   Crossing +     Belt ↓    (7,-2) ↓
                     (-4,-2)     (-2,-2)         x=3

Winder ↑                                                 (7,2) ← Unloader
(-7,2)
```

1. Rotate each piece before placement. Leave the junction in **Protected
   crossing** mode. Keep both lanes clear except for the belt. Stay out of
   the beetle's way: you count as an obstacle too.
2. Set **Minimum load** to 3 and put three iron plates in the loader, as in
   the clip, or leave the default and supply 12. Place the beetle **on**
   the winder and feed it one coal. The beetle walks north, turns east and
   takes the plates across the belt. The crane lifts them out of the basket.
   The beetle returns to wind again and waits at the empty loader.
3. For a jam, use the 12-plate batch and fill the unloader with eight stacks
   of copper before arrival. Leave the output inserter off for this test.
   The beetle waits upright with all 12 plates. Take out one stack. The iron
   goes into that slot and the beetle heads west to wind again. Add 12 more
   plates to the loader; the next trip brings the total to 24. Use inserters
   at the chests for repeat trips. The basket isn't an inserter target.

**Controls.** Open a station or hover over it or a junction and press
**Ctrl+Shift+G**. Both open the same controls. Choices take effect immediately.
Finish an amount with Enter or select another setting. A stop loader
takes one item type and quality up to the smaller of one stack and one
basket. Leave **Minimum load** blank to wait for a full basket as research
improves it. Enter 1–48 for a fixed minimum, capped by what fits. Older
saves and plans treat 12 as full; enter 12 again to fix it at 12. An unloader feeds openings until empty;
its stock target is unlimited at zero. Pass-through takes or gives what fits
once, then leaves with the balance. Incompatible loads follow the exit without
service. A supplied load or unload takes one second.

**Research.** Choose any of the three upgrade paths independently. The first
level costs 25 red science packs and the second costs 50 red and green pairs.

| Upgrade | Starting | Level 1 | Level 2 |
| --- | ---: | ---: | ---: |
| Basket (items) | 12 | 24 | 48 |
| Automatic winding (supplied time / recharge) | 2 s / 80 kW | 1 s / 160 kW | 0.5 s / 320 kW |
| Spring (walking tiles / charge) | 320 / 1,600 kJ | 640 / 3,200 kJ | 1,280 / 6,400 kJ |
| Spring (walking / jumping tiles per second) | 4 / 8 | 6 / 12 | 8 / 16 |
| Flywheel capacity | 3,200 kJ | 6,400 kJ | 12,800 kJ |

Service time assumes a charged flywheel. From empty, an 80 kW burner or
electric winder needs 20, 40 or 80 seconds to bank **one** full spring.
Winding upgrades halve and then quarter those times. A returning visitor
only draws the missing energy. Research and save upgrades preserve actual
joules and fuel; an existing booking finishes at its original price and speed.

**Recovery.** Away from a winder a new beetle is parked. Hover over it and
use **Ctrl+Shift+R** to turn clockwise and **Ctrl+Shift+W** to wind by hand.
These also work in remote view, without moving any cargo remotely. Hand winding takes three seconds.
Walking still costs 5 kJ per tile. Retiming may be needed for circuits built
around the old 3 tiles/s speed. A character, car or passing train holds up
traffic without draining the spring. Move the obstruction and the upright
beetle continues on its own. An impassable obstacle, empty spring, head-on pair or missing
sort rule folds the affected beetles and raises a map alert. Fix the route,
turn if needed, then wind each fallen beetle. Followers wait on their own.
Trains can destroy beetles; look for the spilled cargo, not a wreck. Clear
space at the marked location if a spill has to retry.

**Sorting.** Crossings reserve the exit before entry and take turns between
clear approaches. Tick **Route by cargo** to sort instead. Try east = **Match
item** (iron plate), south = **Otherwise**, with a second unloader to the
south. After circuit network research, wire a positive **A** to the plate
and check **Gate** on east with A and **> 0** unticked. Iron now goes south
while A is positive. Gates read red plus green before ranking: exact quality,
quality comparison, any quality of that item, any load or empty, then Otherwise.
Equal choices alternate strictly. A blocked winner waits, as do closed gates;
neither is a reason to take a detour.

**Fleet.** Each flywheel stores two full spring charges from chemical
fuel or, after electronics, the grid. The first slot is for spare beetles.
Wind services visitors; Deploy spends a spare and a full spring charge at a clear exit;
Collect stores empty visitors only. Research circuit networks and connect a
red or green wire for gates, reports and **Circuit commands**. Your manual
choice stays separate: removing the last wire restores it, ignores gates and
stops reporting. With **Circuit commands** checked, positive D deploys,
positive C collects, both or neither wind. Visitors get priority. Station
outputs are optional. Use the chest’s own **Read contents** for inventory.
The courier panel reports the visitor basket, occupancy O, tiles left S,
stored kJ J and spares R. Fleet totals cover this force and surface: T =
moving M (walking or jumping) + working W + waiting Q + parked P + collapsed C. Letters are
configurable. Signals add on a wire; remap C if using C for collection.
Blueprints copy the floor plan and settings, not beetles, energy or stock.

**One ammunition run for three turrets.** Put a loader facing east at
(0,0). At (24,0), (48,0) and (80,0) set unloaders to pass through with a
stock target of **4 firearm magazines** each. Face the first two east and
the last south. Put west and north arrows at (80,2) and (0,2) respectively,
and a westbound burner winder at (40,2). Feed the loader from a chest,
point an inserter from each stop into a gun turret, bank coal in the winder
and place one beetle on it. Leave the two lanes clear. The target counts
stock **in that unloader**, not ammunition in the gun.

The 164-tile round costs 820 kJ even with all stops full. The beetle keeps
circulating with its 12 magazines. Empty only the last two stops and it
leaves four at each, returns with four and picks up eight. To hold it after
loading, add an east-facing junction at (4,0). Select **Route by cargo**,
make east the only matching exit (**Any cargo**), wire it and set **Gate**
to **A > 0**. Send A to release, or disconnect the last wire for ordinary
routing. It doesn't burn range while waiting. This is cheaper to build than
a long belt for occasional attacks; use a belt for sustained fire. See the
[measured comparison](docs/transport-balance.md#three-turret-ammunition-round).

**Cost example.** For a longer run use a loader facing east at (0,0), an
unloader facing south at (24,0), arrows west at (24,2) and north at (0,2),
and a westbound burner winder at (12,2). That costs 36 iron including the
beetle, like 24 yellow belts, before shared feeders. Feed coal, wait for a
full flywheel, place the beetle on the winder and keep the loader stocked
and unloader clear. Leave the minimum blank.

In both editions, each 200-lap run used 13 coal, including the empty return:
260 kJ per 52-tile lap. With all paths at the same tier, the starter,
level 1 and level 2 setups delivered 2,400, 4,800 and 9,600 plates at
0.706, 2.057 and 5.333 plates/s respectively. Direct feed excludes inserters.
Belts still win on bulk throughput.
The shorter clip adds a junction, for 40 iron in courier equipment.

Back up your save before changing startup settings. Turning off **Clockwork
couriers** stops the fleet and its drives. Empty the chests and mine equipment
to recover the beetles and baskets. Re-enable to resume with what remains.
Restore the backup before switching to a package without courier prototypes.

## Domesticated cargo biters

Research **Domesticated cargo biters** with red and green science after oil
processing, batteries, steel and advanced circuits. No wild nest or robot
research is needed. For a quick start, select **Make colony pellets from fish**
by hand or in an assembler. One raw fish makes ten stable pellets. Put two
in the nest with a saddle and the other eight in the trough. Raw fish itself
won’t feed a worker. For a steady supply without fishing, a chemical plant
turns one coal, 20 petroleum gas and 40 water into five of the same pellets.
Space Age adds **Pellet fermentation** after agriculture: five nutrients
make five pellets.

### Supply a wall without wires

1. Place these buildings in a row, with the **south edges aligned**. Leave a
   tile between each pair and keep the path immediately south of them clear.
   The dispenser is optional; use it to guide traffic around obstacles.

   ```text
   Culture nest → Feeding trough → Colony loader → Dispenser → Colony unloader
       3×3             2×2             2×2           1×1             2×2
   ```

2. Use the **Link colony buildings** shortcut. Select just the nest, then
   just the trough. Repeat for each adjacent pair. The links work both ways;
   repeat a pair to remove it. Shift-select one building to inspect its links.
   The large dot marks the building you inspected, smaller dots mark its
   neighbors and an × marks a suspended link. Crossing routes do not connect.
   Leave ground access through walls or gates.
3. Open the unloader, choose **firearm magazine** (normal), set stock to **4**
   and press Enter. Put four magazines in the loader under the open hoist
   and 12 normal pellets in the trough. Give the nest one armored saddle and two
   normal pellets. With the default target of one it hatches a worker in
   three seconds. The animal eats at the trough before picking up its load.
4. Pull ammunition from the ribbed steel unloader with an inserter. Feed the loader
   and trough from the north so the animal can keep supplying the wall. It
   can serve another connected loader before returning home. It sleeps with
   its remaining reserve when there is no work; consumption wakes it again.

### Supply a distant wall

With the original saddle, align the south edges as above and link **nest →
trough → loader → unloader**. Use center-to-center gaps of **3.5, 4 and
1,275 tiles** respectively. Leave the walking lane open. Request 12 normal
firearm magazines at the wall. Put 12 in the loader, 12 pellets in the trough
and one saddle plus two hatch pellets in the nest. After the first delivery,
empty the unloader and restock the loader to repeat. No food is needed at the wall.

**40 chunks (1,280 tiles)** is the range from a fully fed pickup, not from
any nest. At rated weight the outward trip spends 76,800 kJ, leaving exactly
51,200 kJ for the empty return. That leaves nothing for extra links. In the
layout above, the four tiles between trough and loader cost another 160 kJ
each way. The worker reaches the trough with 180 kJ left on its first return
and can eat there before walking the last 3.5 tiles home.

### Supply three stops on one round

[Watch automatic and ordered rounds](docs/biters.gif). Research **Reinforced
panniers** for these two examples. Link the nest to a stocked trough, the
trough to a loader, and the loader to three unloaders in a chain. Link the
last unloader back to the trough. Leave four tiles between the centers of
the loader and each successive unloader and keep the south approaches open.
Set the targets before adding stock or hatching the worker.

- **Automatic (top):** set normal firearm magazine targets of 4, 6 and 8.
  Put 18 magazines in the loader. One pickup serves all three without wires.
- **Ordered (bottom):** set the first wall to 8 magazines, the workshop to
  20 iron plates and the last wall to 10 magazines. Open the nest, choose a
  linked building by coordinates and click **Add stop** for each row below.
  Set the item, quality and amount on each transfer. Use ↑ to reorder and
  the bin to remove a row. Check **Repeat these stops instead of automatic
  service**. A balanced list takes effect immediately for the next round.
  Until the pickups and deliveries match, the nest keeps its last valid list.
  Closing discards unfinished changes. You can always turn repetition off.

  | Stop | Transfer |
  | --- | --- |
  | Loader | Pick up 18 firearm magazines |
  | Same loader | Pick up 20 iron plates |
  | First wall | Deliver 8 firearm magazines |
  | Workshop | Deliver 20 iron plates |
  | Last wall | Deliver 10 firearm magazines |
  | Trough | Feed if needed |

Supply the loader, put 12 pellets in the trough and hatch one worker per
nest. Hover the moving worker to inspect the individual stacks and remaining
reserve. The saddle shows up to two item icons. In the two runs above,
**18 and 38 useful items** arrived respectively. Each worker took **four
pellets** through its first return, excluding the two used to hatch it.
The mixed load weighed 200 kg. These are first trips, not steady fuel rates:
with fresh stock and all three targets emptied again, the second mixed round
used the remaining reserve without another pellet.

Match each pickup to later drops of the same item and quality. Pickups supply
those drops in order, never above the receiver's current deficit. Other nests
remain automatic. Editing the list or unchecking repeat affects the next
round, not cargo already aboard. Blueprint the whole route: an enabled copy
with missing stops stays inactive with an alert until repaired.

### Capacity, food and controls

- Saddles mix items and qualities from the start, up to 24 items, 120 kg
  and 12 slots. **Reinforced panniers** raises this to 48 items and 240 kg,
  still in 12 slots. Separate deliveries need separate slots. One heavier item can
  ride alone, at a speed and feed penalty. Items whose spoilage triggers
  world effects (including in nested storage) stay in the loader with an alert.
- Twelve magazines fill the original saddle. Nominal speed falls from 3 to 2
  tiles/s at rated weight. Each pellet adds **32,000 kJ**. Workers eat whole
  pellets toward 128,000 kJ and keep the surplus. Upgrading preserves the
  existing reserve; only newly eaten pellets get the higher value. Add the
  straight-line distances between linked service points, including approaches.
  Empty and rated legs cost 40 and 60 kJ per tile respectively. Walking around
  obstacles costs time. Allow a second per transfer and 1.5 seconds per meal.
  These are tuning values, not measured throughput. Robots can fly over water
  and machinery; a colony trades that freedom for an earlier start.
- Put pellets in a linked loader to replenish troughs below four back to 16.
  Keep a stocked trough within reach. If the colony runs dry, feed one
  directly. Workers never eat their shipments. A nest houses eight, including
  paid hatches. Reducing the target does not kill surplus animals.
- The loader waits up to 10 seconds by default for a full load, unless a
  smaller batch meets the remaining request. **Rush on positive E** skips
  that wait only. **Require positive G** gates new hatches, offers or requests
  at that building. Each enabled condition uses the sum on both wires.
  A silent wire keeps the gate closed. Disconnect the last wire to suspend
  both conditions. Manual disable still holds. Reconnect to restore them.
  Gates do not cancel paid hatches or loaded trips. Troughs expose contents.

### Recovery

A blocked link diverts traffic. After repeated failures, one crossing can
retry after 5, 20 and 80 seconds, then automatic trials stop. Two casualties
on a link within a minute stop automatic trials immediately. Clear or defend
the route, open either endpoint and choose **Test link**. A full or missing
receiver no longer holds the worker indefinitely. Fill the single-wall
example's receiver with eight stacks of copper to try it: the worker brings
the four magazines back. Remove one copper stack to allow a fresh attempt.
On longer rounds, the worker leaves what fits, finishes the other stops and
returns leftovers to their own loaders. A failed return leaves an alert and
the goods with the worker. Within reach, hover a stopped worker and press
**Ctrl+Shift+B** to collect it and its load. Insert the worker into a nest
with a free berth. Recover a wreck by hand, inserter or deconstruction; a
damaged saddle can be repaired, but does not replace the animal. If a wreck
cannot fit, clear space and use the same key over the marked cache.

Back up the save first. Turning off **Domesticated cargo biters** in startup
settings stops work and packs workers, cargo and paid inputs for local
recovery. Empty remaining station inventories normally. Re-enable to use the
remaining assets. Restore your backup before removing the mod or downgrading
past this feature.

## Hydraulic flumes

[Watch a crate take the bypass and return to the pickup](docs/flumes.gif)

Research **Hydraulic flumes** after Logistics and Fluid handling (50 red and
green science). One electric pump drives both legs of a closed circuit. Feed
several smelter banks from the same fleet, or load something else on the way
home. For a short one-way trip, a belt saves water, power and space.

### A loop with a bypass

Each symbol is one tile. Use ordinary channels for the arrows, **A** and
**B**. Point the pump **P**, Take channel **A**, sluice **S** and Put channel
**B** east. At the bottom junction use a west-facing channel. Press **R** or
**Shift+R** to turn a part in hand or under the cursor. A yellow arrow like
those on a transport belt points downstream on the exposed bed. A bend or
merge has one arrow; a sluice has one at each outlet. You can still see the
paint through shallow water. Once the channel fills, follow the current.
A channel with a single side inlet forms a bend; add a second inlet for a
merge. Hover to check outlets and faults.

```text
  pipe source    destination
   │   │         │
 → P → A → S → → B → ↓
 ↑         ↓         ↓
 ↑         ↓         ↓
 ↑         ↓         ↓
 ↑ ← ← ← ← ← ← ← ← ← ←
```

1. Connect water to **either side** of the pump (north or south here) and supply
   **60 kW**. The 31 tiles take 124 water to prime, then **1 water per second**
   while circulating, even without crates. Keep the pipe connected. Replacing
   a tile costs another four water. The ports never join the two pipe networks.
2. Put 78 iron ore in a steel chest immediately north of A. With an empty
   cursor click A, select **Take**, **North**, turn on **Use filters** and
   choose iron ore. Put a wooden chest north of B. Set B to **Put**, **North**.
   Changes take effect immediately. **Pass** carries crates without service.
3. Carry one wooden flume crate. Click P and Shift-click the crate into the
   reserve. Set **Manual target** to 1 and press Enter. Inserters use the same slots.
   A new pump starts at zero; a request never creates stock. The first 48 ore
   ride straight through S. The same crate returns for the remaining 30.
   S alternates, so a loaded crate may take the bypass before reaching B.
4. **To drain**, set the target to 0. New pickups pause while
   above target. Keep deliveries open, release any forced gate and leave room
   in the pump. Shift-click a stack out or use an inserter to free space. Excess
   empties return at P. A loaded crate keeps circulating until unloaded.

After **Hydraulic flumes** and **Steel processing**, research **Steel flume
crates** (50 red and green science). One steel plate makes two crates. Stock either
kind in the pump. The four slots start with two wood and two steel filters.
You can change or clear them. The pump launches the first crate in slot order
and leaves other items for you to retrieve. Wood carries up to **48**
items of one quality and steel **96**, both capped at one native stack.
That’s 96 iron plates but only 50 iron ore in steel. Neither crate is cargo.

The pump can launch once per four paid steps. Each pickup has its own
four-step cooldown. A pickup uses a chest or a finished machine output; a delivery uses a chest or recipe
input. The selected neighbor must belong to your force. Partial batches leave as they are.
A machine gets an offer only when a vanilla inserter would start feeding it.
For example, a cable assembler short by one copper plate can take all 48 from
a wooden crate or 96 from a steel one. The next crate skips that machine until
it needs more. That overshoot favors throughput over even distribution; use
belts and small inserters to spread a scarce supply. Chests still take what fits.
A loaded crate never tops up. A partial or refused delivery continues to the next stop,
without retrying while queued. Cargo ages normally. A batch that could
spoil into more than a slot can hold stays at the source.

### Filters and optional flume circuits

For a west-side copper pickup, put a chest immediately west of a northbound
channel. Choose **Take → West**, **Use filters → Allowlist**, then copper plate
in one of the five slots. Leave **Any** checked for any quality where shown.
Choose **Put → West** at a different channel to unload to its west instead.
The side rotates with the channel. Filters off accepts any legal cargo; an
empty allowlist accepts nothing and an empty denylist excludes nothing.

Connect a red or green wire to show the circuit controls. Removing the last
wire suspends the gate and restores manual filters, so transfers may resume.
Reconnect to use the saved controls with the new network's signals.

**Set filters** replaces those slots with the first five positive item signals
from red and green combined, sorted by internal name then quality. On a silent
wire an allowlist stops transfers. Turn **Set filters** off to
restore your manual slots and their previous on/off setting. This is separate
from **Enable/disable**, which compares a signal to a signed number or a second
signal. A missing signal counts as zero.

Wire P to A with **one** red wire. On A keep the iron ore filter, check
**Enable/disable**, pick the iron ore item signal and set **< 48**. The first
batch loads; another empty skips that pickup while 48 ore are aboard.
Each arrival reads the last settled sum of red and green once. A condition
permits a batch, not a reservation: simultaneous pickups can overshoot.
Give B a separate condition, for example **D > 0** from a green constant
combinator. Turning off D skips this delivery, not the current or the sluice.

On a wired pump, **Read fleet statistics** reports **C** (afloat), **E**
(empty) and **L** (loaded). **Read cargo contents** reports onboard items by
quality, including covered and stopped crates but not reserve, chests or salvage.
Both start on. You can turn either off or change the three statistic signals.
Connecting both colors to one reader doubles the report. Conflicting pumps
clear their reports.

Enable **Set target from** and choose a signal (default **T**) to request its
red and green sum. Missing or negative means zero. Keep active signals distinct;
item signals are reserved while reading cargo. At least one seat stays free.
Uncheck the override or cut the last wire to return to the manual target.

* **Sluices** accept from behind. Zero or disconnected virtual **S** alternates
  available exits, straight first. Red plus green **S > 0** forces straight
  (**+**); **S < 0** forces the side outlet (**−**), normally right. Mirroring
  a plan swaps the sluice side. A forced crate waits rather than
  diverting. Change S before it enters the exit, not after. Merging channels
  take turns between waiting approaches. Only actual passages count.
* **Covered flumes** need an entrance and aligned exit pointing the same way,
  up to five tiles center to center. Each intervening tile takes the same
  time, fluid and queue space as an open channel. Inspect the mouths for
  reach and pairing. Surface traffic stays separate.
* A cut return, missing fluid or power stops affected traffic. Inspect the
  pump and sections for the reason. Repair the route and refill new sections.
  Mine an occupied tile to recover its contents. Check for **Recovered flume
  cargo** at the reported position after damage or a crossing change; open or
  mine that crate. Blueprints copy the layout, pump tier, fluid choice, target,
  contact sides, filters, conditions and wires, not fill, cargo or crates.
  Research still applies on the receiving force.
* Turning off **Hydraulic flumes** in startup settings freezes trips and
  disables crafting. Mine what you need; surviving crates resume only on
  working paths after re-enabling. Back up first. Restore the backup rather
  than opening a populated save with the mod removed.

### Before upgrading a flume loop

**Breaking change:** dedicated flume loaders and collectors are gone. Their
contents, items, ghosts and old blueprint stops do **not** convert, even if
you turn flumes off. Back up the map and its matching mod ZIP **before**
installing the update. On the old build, stop feeding the loop, drain the
freight, reclaim the crates, empty both station inventories and dismantle
the retired stops. Save that prepared factory separately.

Upgrade a copy. Fill each gap with an ordinary channel pointing downstream.
Place a chest or machine beside it, choose **Take** or **Put**, select the
side and filter, and stock the pump. Move inventory-reading wires to the
chest, not the channel. Check a full trip and return before saving new
blueprints. To roll back, restore the untouched backup **and** old ZIP;
don't downgrade a resaved map.

### Upgrading from 0.1.2

Back up the save and mod ZIP together. **Reconnect disconnected pumps**: water
or lubricant now costs one unit per game second per powered circulating pump,
not per inlet or crate. Both sides can supply the selected fluid; check nearby
pipes before resuming. A shortage stops the next step, not the one already
paid for. Restore the selected supply to resume without losing fill or cargo.
Check both flume and brigade contacts before restarting: previously ignored
infinity chests, linked chests and compatible modded storage can now transfer.
Single filters move to slot one; blank filters stay off. Existing thresholds
stay active, and circuit **Set filters** starts off.
For rollback, restore both backups, not just the old mod.

### Upgrading from 0.1.1

Also follow the [0.1.2 upgrade notes](#upgrading-from-012) above and check
[legacy brigade layouts](#upgrading-an-automatic-line).

Follow the [drain and rebuild steps](#before-upgrading-a-flume-loop) before
upgrading. A gap in an imported plan is not a working stop.

### Changing fluid and upgrading a pump

Research **Flume pump engineering** after Electric engine to upgrade a pump
with two electric engine units and four advanced circuits. **Lubricated
flumes** requires Lubricant, not pump engineering. Either upgrade works alone.

Click the pump with an empty cursor. **Flush connected flumes…** previews
how many sections will be emptied. **Cancel** leaves them alone. **Discard
flume fluid** empties the entire connected component, including covered and
partly filled sections, but leaves freight in place and pipes untouched.
Change the pipe supply separately, then select **Water** or **Lubricant**.
The pump waits for your selection and refuses the wrong supply. Joining
unlike fills stops the loop until you separate or flush them.

### 100-tile ore run

Build the perimeter of a **103 × 3** rectangle, clockwise. Number columns
0–102 from the left. Point the pump north in the middle of the left edge and
connect five pipes to its west side. Use **207 channels** for the rest. On
the eastbound top row, configure **Take** at 1 and **Put** at 101,
both facing a chest to the north. Prime all 208 sections with **832 units
once**, then keep supplying **1 unit/s** (892 total after a minute of flow).
Stock the pump with **52 wooden crates**, set
its target to **52**, supply iron ore and keep the receiving chest drained.

The standard wooden setup costs **345 iron, 18 copper and 26 wood**, including
the crates, pipes and an offshore pump. Whole crafts leave one spare channel.
The pump accounts for 203 iron. Both comparisons exclude the source and
receiver inventories. A line of 100 fast belts costs 1,150 iron. Switching all 52 crates to steel takes 26 steel plates,
bringing the loop to **449 iron equivalents, 18 copper and no wood** before
productivity. At 30 ore/s, each ore costs 2 kJ and 1/30 water after priming.
Lubricant replaces the water supply and needs continuous production; its
production costs are not included in the motor figures.

| Pump / fill (wood) | Tiles/s | First receipt from feed | Ore/s | Motor |
|---|---:|---:|---:|---:|
| Standard / water | 2.5 | 41.12 s | 30 | 60 kW |
| Twin-piston / water | 3.75 | 27.25 s | 45 | 90 kW |
| Standard / lubricant | 3.75 | 27.25 s | 45 | 90 kW |
| Twin-piston / lubricant | 5 | 20.52 s | 60 | 120 kW |

Factorio 2.1.25, base and Space Age: direct feed in ordinary 50-ore stacks,
48 ore per crate, no stacking bonus. Over complete laps after three minutes
of warm-up, all four used **2 kJ per ore** including empty returns. Inserters,
smaller batches and queues can reduce throughput.

### When steel pays off

On the same standard water loop, steel changes capacity, not speed. At 30/s
both fleets spend the same power. A busy plate line can get twice the output
without changing the pump, but ore gains only two items a trip.

| 100-tile route | Input per dispatch | First receipt | Items/s | kW | kJ/item |
|---|---:|---:|---:|---:|---:|
| Red belt, ore or plates | 1 per lane every 4 ticks | 26.67 s | 30 | 0 | 0 |
| Wood, ore or plates | 48 | 41.12 s | 30 | 60 | 2 |
| Steel, metered ore or plates | 48 | 41.12 s | 30 | 60 | 2 |
| Steel, saturated ore | 50 | 41.12 s | 31.25 | 60 | 1.92 |
| Steel, saturated plates | 96 | 41.12 s | 60 | 60 | 1 |

Measured in both editions over eight full laps after warm-up, counting only
items removed at the destination. Direct feed and drain exclude inserters.
Saturated pickups received stacks of 50 ore or 100 plates; the metered pickup
received only 48 per opening. All flumes dispatched every 96 ticks.

## Magnetic freight rails

Send an addressed shell down one lane and bring it back empty on another.
Research **Magnetic freight rails** after Robotics and Electric energy
accumulators with red, green and blue science. Use its own guideways, not
train tracks. [Watch the loaded trip, full receiver and empty return (60 fps)](docs/magnetic.mp4).

### Build the 50-ore shuttle

1. Put two 3×3 stations **16 tiles center to center** on a powered grid.
   Face A east and B west. Looking out from either station, the straight fork
   on the left sends and the flared rollers on the right receive.
   Set A to **Loader**, address **A**, send to **B**. Set B to **Receiver**,
   address **B**. Choices take effect immediately.
2. Fill the north and south rows of the gap as shown, leaving the middle
   row empty. Each lane is 13 pieces long. Rotate **every** piece to point
   along its lane. The narrow, copper-banded ends point out. Hover to
   check the direction, then power all four coils.
   Hover over each coil or address switch and press **Ctrl+Shift+M** to
   set it. Press Enter to finish a speed edit. Leave other addresses unset.

   ```text
   A    Boost 12 → 5 straights → B: Straight → 5 straights → Brake 0    B
   A    Brake 0  ← 5 straights ← A: Straight ← 5 straights ← Boost 18   B
   ```

3. Before loading, fill B with 800 copper plates. Give A **one magnetic
   freight shell and 50 iron ore**. The shell launches after batching,
   accelerates off the deck through the fork and coasts through the switch.
   Watch for a single forward pulse at launch and paired lights sweeping
   back at the brake. The rollers bring the shell to rest before unloading.
   Each departure and arrival takes 12 ticks (0.2 seconds at normal speed).
   The **Receiver full** alert means the ore is still aboard. Remove 100
   copper plates to free a slot: B gets 50 ore and the same empty shell
   turns and heads back to A. Feed more ore at A and unload B with ordinary inserters
   to repeat. No wires needed.

The public chest has eight slots. Wire it to a feeding inserter to meter
stock; it doesn't count the sealed shell or its four cargo slots. A loader
dispatches when full or after two seconds from the first cargo, on its next
service check. It needs charge, a booster at the exit and a route to the
right address. The empty leg must reach the original loader, not a copy.
Blueprint both lanes and stations with their inserters and wires, rotate
the whole layout together, then supply power, a new shell and stock. Copies
keep settings, not live trips. Empty a berth before changing role or address.

### Plan for a stop

* Open a station for its address and destination. Hover over a guideway
  for its exits or a coil for its direction, mode and target speed.
  Open the loader. Choose an item and count or use
  the docked load. Compare **Loaded run** and **Empty return**. The station
  lists each checkpoint’s coordinates, predicted speed, limit and number
  of full brake tiles needed to stop. The preview
  assumes full charge and clear traffic unless you simulate denial at the
  first junction or berth. Warnings do **not** prevent launch.
* Switches route A–H straight or right. Merges accept traffic from behind
  and the left; crossings keep both directions straight. Keep elbows and
  turning switches at or below 30 tiles/s. For up to 75 tiles/s, use the
  45° arcs to join diagonals at matching corners. Match exits, force and
  surface. A missing rule, gap or loop prevents departure; there is no detour.
* This single-shell example needs no conflicting entry. **Before sharing a
  line**, place enough consecutive brake coils immediately before each
  conflict on every approach. Give them a nonzero through speed for clear
  traffic; denial makes them aim for a stop. A waiting shell needs charge
  to restart. Use zero at the station throat; a premature stop elsewhere
  needs a retune to Boost. Free a blocked exit or collect a stopped shell
  to break a circular queue.
* Each launch costs 162.5 kJ. Coasting is passive. A coil can add up to 2.4 MJ
  of motion for 1.5 MJ of electricity or remove up to 2.4 MJ even without
  power. Brakes return one eighth of removed motion (at most 300 kJ per
  pulse), limited by free space in a 600 kJ
  bank. The station catch absorbs just 32 kJ. Heavier loads need more
  braking at the same speed. Check both legs before raising speeds.
* **Derailments can hurt friendly players and buildings.** Keep the runout
  clear. On clear ground press **Ctrl+Shift+M** and select **Retire & collect**
  for stopped shells or wrecks. No power needed. Cargo goes to your character
  on that surface or the platform hub. Make space and retry for leftovers.
  A destroyed shell is not refunded.
* Back up before changing startup settings. Turning off **Magnetic freight
  rails** retires trips for collection and leaves equipment mineable. Turning
  it back on won't replay them. To uninstall or downgrade, restore a backup.

### A 60-tile ore shuttle

Move B to **60 tiles center to center** from A. Keep the same addresses
and one shell. Each lane now has 57 pieces, without switches. Outbound,
place three boosts set to 60, 51 straights and three brakes set to zero.
Returning, use one boost to 60, 55 straights and one brake to zero. Power
both stations and all eight coils. Drain B and feed A **50 ore every
12.5 seconds**. The first receipt took 242 ticks from feeding, including
the two station transfers and the wait for the next service check.

At that pace the grid used **102.5 kJ per ore** including the empty return:
four full boosts, two launches and four fully recovered brakes cost
`(4 × 1,500 + 2 × 162.5 − 4 × 300) / 50` kJ per ore. A full bank wastes
the next brake's output but never prevents stopping.

| 60-tile service | Ore/s | kW | kJ/ore |
|---|---:|---:|---:|
| Paced shuttle | 4 | 410 | 102.50 |
| 44 four-item robots, base speed, two dedicated ports | 4 | 856.88 | 214.22 |
| Same shuttle, next batch queued on the return | 9.09 | 931.82 | 102.50 |
| One boost to 12 and one brake to zero each way | 3.79 | 39.17 | 10.34 |
| One boost to 18 and one brake to zero each way, 200 ore | 25.97 | 182.47 | 7.025 |

Factorio 2.1.25, base and Space Age, direct feed and drain. The matched
rows each delivered 2,400 ore over 600 seconds after warm-up. The other
rows measure continuous batches (50 ore unless noted) over complete cycles. Power includes
station, coil and port buffer changes; the robot figure is a window average,
not an exact flight cost. The eight-coil build uses 106 straights; the
four-coil build uses 110. Including the stations and shell, their recipe
shares are 1,998.2 iron / 1,327 copper and 1,567.4 iron / 959 copper
respectively, before rounding to whole crafts. Existing ports reduce the
extra cost of adding robots to a factory.

## Quantum exchange chambers

[Watch the two workshops exchange plates](docs/quantum.gif)

After researching logistic robotics, processing units and accumulators,
research **Quantum exchange** with red, green and blue science.
Each 3×3 chamber is an ordinary inserter-accessible inventory with **eight slots
and a 1,000 kg limit**. The rings swap everything, not just the requested item.
Use filtered unloading so the return load doesn't go back into the supply line.

### Trade across a canal

1. Put two normal chambers **nine tiles apart, center to center**. Supply
   1 MW to each. The two grids needn't connect. Open each chamber, enter
   **0427**, then press Enter. Set **Minimum kg** to **40** and press Enter
   or select another control. Leave the item blank. No wiring is needed.
2. Load **40 iron plates** on the left and **40 copper plates** on the right.
   The shutters open to show one item from each load. Press **Alt** to see
   each 10 MJ capacitor’s charge bar. Hover over a chamber for its status.
   Open it to check the four-digit frequency, other chambers and stored charge.
   Once both sides have 4 MJ, the rings accelerate for three seconds.
   To interrupt, mark one chamber for deconstruction **away from construction
   robots**. The rings stop without a flash or debit. Cancel the mark to
   start a fresh spin.
3. The shutters close, the rims flash, then the shutters open to reveal
   40 copper on the left and 40 iron on the right. Nothing bounces back.
   Unload the copper, wait at least 18 ticks, then put in the
   next 40 iron. Do the reverse at the other end. Each request must go false
   and then true; the low periods don't need to overlap.

### Trade between planets (Space Age)

After Fulgora, research **Interplanetary exchange** with Quantum exchange
and electromagnetic science unlocked. Use the same chambers and settings
as above, one on Nauvis and one on Vulcanus. Check **Interplanetary** on
**both** before entering the frequency. Load 40 iron on Nauvis and 40 copper on Vulcanus.
The panel lists the other planet and coordinates. Expect one swap after
three seconds of synchronization. **Only a successful planetary swap** starts
five simulation minutes of recharge at each installed chamber. Both must finish
before the next three-second spin: **303 seconds between deliveries** at best.
The panel shows the longer wait separately from charge and request status.
You can unload, refill, charge and reset requests while waiting. A failed spin
starts no wait. Local exchanges neither start nor obey the planetary timer.
Retuning, changing partners, trading locally or toggling the method won't erase it.
Mining ends that chamber's wait, not its partner's. Plans copy neither timer.

**Example: restart a speed module 2 assembler on Vulcanus.**

1. On a free planetary frequency (e.g. **0427**), power both chambers. Set
   **Minimum kg** to **200** on each. On Nauvis also set **Item ≥** to five
   processing units. Leave the item condition empty on Vulcanus.
2. Put 20 counterweights in each chamber. On Vulcanus, filter a fast inserter
   to processing units only. Feed an assembling machine 2 supplied with four
   speed modules and five advanced circuits per craft. Unload its output.
3. Add exactly five processing units on Nauvis. The chambers trade 216.67 kg
   for 200 kg, using two of eight slots against one. The assembler takes the
   chips; both ends still have 20 weights. At normal quality the pair spends
   about **16.62 MJ**. No rocket or launch window is needed for this delivery.
4. Leave the sender without chips for at least 18 ticks. After the inserter
   clears the receiver, remove one weight there for a second, then put it back.
   That resets its mass request. Load the next five chips. A full capacitor
   alone cannot skip either the request reset or the planetary wait.

Use a ready pair for a small urgent order. An established platform can bring
several orders on one trip; a second pair needs its own frequency, power and
ballast. See the [timed factory comparison](docs/transport-balance.md#five-processing-units-for-vulcanus).
Before switching builds, back up, stop inputs, empty both chambers and rebuild
on a copy. Recheck any timer that assumed three-second planetary repeats.

Frequency **0000** is untuned. Local frequencies are per force and surface;
planetary frequencies are per force across planets. You can run all three
0427 pairs at once: one local pair per planet and one interplanetary pair.
Platforms cannot join. Research never opts existing chambers in. A locked
planetary copy remains isolated: confirm its frequency after research, or uncheck
Interplanetary to use it locally. Use exactly two members per frequency
in each network. On **!**, check the coordinates in the panel and
retune the extra member. Blueprints and settings paste copy the controls,
not energy, cargo or an exchange in progress. Ghosts don't count until built.
Incoming changes and spoilage still apply during the spin: the **actual**
loads must qualify at delivery. An interruption never buys a rearm.

**Balance and power.** Both loads must have positive mass and the lighter
must be at least 90% of the heavier. The pair pays **8 MJ at perfect balance**,
whether exchanging 10 kg or 100 kg each way, across a canal or between
planets. Distance and total mass do not change the price. The multiplier rises to 1.25× at 97.5%, 1.5× at 95%,
2× at 92.5% and 3× at 90%, interpolating between those points. Each end pays
half, less 5% per building quality level (up to 25%); better chambers also
charge faster. Stored power works in a blackout. For expensive trips the
chambers bank excess locally for this pair only. Interference pauses that
credit; losing or retuning a partner forfeits the excess, not the charge in
the surviving capacitor. For one-way deliveries, robots avoid paying for a
return load.

**Controls.** Enabled checks are ANDed: item quantity across qualities,
minimum mass and a positive letter signal (sum of red and green). With none
selected, any nonempty load requests a trade. Cutting the last wire suspends
signal checks and reports, not the local thresholds. Reconnect to restore
the saved options; a silent wire reads zero. For permanent ballast, leave
nine 10 kg counterweights at each end. Set both gates to **G > 0**, add ten
iron plates on one side and raise G at both ends. That's 100 kg against 90 kg;
the pair pays **24 MJ**, or **12 MJ per end** at normal quality. Each
chamber must bank 2 MJ above its 10 MJ capacitor. All weights swap too. Lower G at each end after delivery, remove the plates,
load the next batch and raise G again. Hold changes through a sample (every
18 ticks). Mass alone won't reset while enough ballast remains.

* **Red** reports **L/P** local/partner grams, **D** local minus partner grams,
  **E** equilibrium in hundredths of a percent, **F** local funding percent,
  **A/B** local/partner armed requests, **I** interference and **S** success
  for one tick. Enable local contents here if needed.
* **Green** can report partner items by quality. Enable this in the exchange
  panel. Reverse the two outputs with the
  last checkbox. An unavailable partner clears remote readings at the next
  sample. Neither end forwards arbitrary wire inputs.

Back up before changing startup settings. Disabling **Quantum exchange chambers**
stops exchanges, power draw and outputs. Remove cargo and mine existing chambers
normally. After re-enabling, let each request go low before loading again.
Restore the pre-upgrade save rather than uninstalling or downgrading in place.

## Local testing

Run `python3 -B tools/build.py` and place the resulting versioned ZIP in a
test profile's `mods/` directory. Enable **Transportation Galore**.

`python3 -B tools/smoke.py` builds the same ZIP and runs the six-tile crossing
in isolated base and Space Age directories with Factorio 2.1.25. It expects
`~/.local/share/factorio-engines/2.1.25/headless/bin/x64/factorio` and its
matching bundled data. Override the directory containing `headless/` with
`--engines PATH`. The runner prints the scratch path and ZIP hash; it starts
a loopback-only server to save before contact, then opens the save in a new
process, checks every bucket and releases the jam. No player saves are used.
With a graphical installation under `base/`, add `--demo` to capture the
same scene without the reload. Close the client after delivery.

For the [window checklist](docs/transport-controls.md), run `python3 -B
tools/smoke.py tests/transport-windows.lua --demo` and repeat with
`tests/transport-shortcuts.lua`. Use `--demo-space-age` for Space Age and
prefix either command with `TG_COMPACT=1` for 75% UI scale. Each run builds
its own copy of the player ZIP in the printed scratch directory.

Run `python3 -B tools/smoke.py tests/transport-plans.lua --direct-ticks 5000`
for robot-built wired and unwired plans. `tests/transport-suspension.lua`,
`tests/flume-transfer.lua` and `tests/courier-recovery.lua` take no extra flags
for current-build interruption checks. They change one
startup setting at a time on copies of occupied saves, recover cargo,
check that an independent route still works and reload with the method on.

Run `python3 -B tools/smoke.py tests/research.lua --demo` in English and
repeat with `--demo-space-age`. The client checks translated technology names,
descriptions, recipe names and effects, then opens Clockwork couriers. Search
for Courier baskets, Automatic winding and Courier springs. Each should have
two levels with a single level number and a distinct benefit in the tooltip.

**Automation compatibility probes** (not player controls). On the 0.1.1
baseline, `python3 -B tools/smoke.py tests/biter-legacy-automation.lua`
saves a loaded factory in each edition. Keep each `saves/tg.zip` with its
`mods/`, `script-output/loop.txt` and warm/cold logs. The plan includes
the original station ghosts. Always upgrade a copy. The same command on
this branch instead checks a current Take/Put loop with five floats, a
loaded arm stopped by a third crane, both charged winders and a working
colony. It compares the first replay tick with uninterrupted play. Do not
use that current save as the historical input.

Run `python3 -B tools/smoke.py tests/transport-benchmark.lua` without a
legacy input for disabled, unbuilt, idle and active current-build scenes.
For the [historical update-time comparison](docs/transport-balance.md), run
`python3 -B tools/smoke.py tests/transport-benchmark.lua --legacy DIR` with
that preserved directory. Keep other clients closed while measuring.

For the flume and brigade upgrade, keep the **released** 0.1.2 ZIP outside
the build directory. Run `python3 -B tools/smoke.py tests/flume-transfer.lua
--legacy /path/to/transportation-galore_0.1.2.zip`. This creates a populated
rollback save per edition with a loaded flume and no retired equipment.
Upgrade copies with flumes enabled and disabled first, then add a current
crane and save during a paid stroke. Replay with each method disabled in
turn. It also saves a partial delivery after conversion and checks
that each method can stop and restart while the other keeps working. Use the
same ZIP argument with `tests/transport-benchmark.lua` for the released versus
candidate comparison. It separates dry idle from powered zero-crate circulation
and adds a direct arm from a steel chest to a paused gear assembler. Check
`TG_DIRECT` for 30 plates per 120 ticks separately from the three-arm relay.
Only the historical baseline uses automatic stations. The candidate uses
explicit links at 0, 6 and 12 tiles and ordinary chests at equal offsets.
Run `python3 -B tools/smoke.py tests/transport-routes.lua` separately for
the postal, biter, magnetic and quantum idle/active pairs. Both benchmarks
check fast handlers in untimed replays, not in the measured player ZIP.

Run `python3 -B tools/smoke.py tests/flume-focus.lua --demo` in a disposable
client (or `--demo-space-age`). After the wired and unwired reference windows,
click the pump, then middle-click the first reserve filter. Shift-click the plates in and back out,
then Shift-click the wood in. Right-click the wood to split it, drag the half
to the empty slot and Shift-click both stacks back. The two inserters should
move the steel through the same inventory and moving away should close it.
On return, rotate the pump four times with **R**. Wait for the robots to
upgrade it and build the second pump. Open the original and type a target
of **1** and press Enter. The fixture revokes settings
access while the window is open. Reopen it: the target must still be **0**.
Type **2** with access restored, press Enter, Escape and reopen. Marking the pump for deconstruction should close
the panel and return focus. Close the client after `TG_DELIVERED`.

Run `python3 -B tools/smoke.py tests/item-contacts.lua --direct-ticks 150`
to test the crate and bucket slots independently of routing. `TG_DEMAND`
compares initial stock, insertion queries, vanilla inserter pickup and actual
receipt on separate machines with crafting stopped. For example,
take ore from a steel chest to a stone furnace, then take finished plates
to a gear assembler. Storage works both ways up to its bar. Machines supply
only finished output and accept only compatible recipe inputs, never fuel
or modules. A full input leaves the remainder aboard; a marked, replaced,
foreign or ambiguous target or changed recipe cancels that contact.

`python3 -B tools/smoke.py tests/flume-pump.lua --direct-ticks 650` tests
the tank with a filtered reserve and separate red/green outputs. Fast
replacement needs to reconnect the script wires. Run `python3 -B tools/smoke.py
tests/flume-migration.lua --legacy PATH` with the baseline run directory
to test missing prototypes and gaps in a real obsolete plan, including a
disabled-first save, cold mining and re-enabled replay. The fixture rebuilds
the gaps explicitly. Add `--demo` for the base client. Confirm the migration
notice, then press **Ctrl+Z** to undo the deconstruction mark on the new
channel. Close after `TG_DELIVERED`.

Run `python3 -B tools/smoke.py tests/brigade-direct.lua` to replay the same
trip from both sides of contact, and `tests/brigade-recovery.lua` with the
same command for removal and disabled/resumed saves. `tests/brigade-fluid.lua`
checks 40 partial pours and compares the powered arm with a pipe at both
speeds, then saves an isolated reclaim trial across startup changes. Use `tests/brigade-sort.lua
--direct-ticks 1900` for mixed products and gates, `tests/brigade-plan.lua
--direct-ticks 5500` for robot-built copies and `tests/brigade-showcase.lua
--demo` for the working two-line example. Keep the pointer at the window
center for the reach preview. Close after the second pour and last plate
delivery. For a headless check, use `--direct-ticks 650` instead.

For a two-player check, host the `tests/brigade-window.lua` scene on a
private server. Both players open their own arm. The first adds the left
chest as pickup, presses Escape, then adds the other arm as delivery. Have
the second player reopen after linking. Click the peer twice more to remove
and restore the connection, then reopen the receiving arm and turn on Use
filters. Once the circuit panel appears and disappears, close and reopen
that arm. Leave the allowlist empty until `TG_WINDOW release`, then turn
filters off. Expect one delivery of 30 plates and both drives exhausted.

Use `python3 -B tools/smoke.py tests/brigade-midpoint.lua` to interrupt a
paid 12-tile handoff, save with the span blocked and restore the original
link after reload. It also checks clearance, rotation and mirrored plans. Run
`python3 -B tools/smoke.py tests/brigade-conflict.lua` to check a saved
obstructed swing, native alert renewal, repair, recurrence and removal.
It also checks alternating input from two loaded arms and an unlinked neighbor.
Run `python3 -B tools/smoke.py tests/brigade-rate.lua --direct-ticks 96000`
for the 48-tile comparison and a robot-built copy on a force without the
speed upgrade. This longer run starts from a fresh scene, not a mid-trip save.

For the postal shuttle run `python3 -B tools/smoke.py tests/postal.lua`.
The playerless server uses a test-only setup in a disposable copy to fit
three shuttles, one per vehicle type. After the blocked pass it reloads the
save with the unchanged player ZIP, recouples each train and checks the eight
magazines, partial rounds and both ore loads on return. A fourth shuttle
tests the trailing hook at speed and a cold reload during spring reset.
All four run off-grid. Add `--demo` for the cargo view in the base client.
Run `python3 -B tools/smoke.py tests/postal-upgrade.lua --legacy DIR` with
the preserved 0.1.1 smoke directory to check old caption removal, mail
and role retention through rail removal and repair. Regenerate
the postal artwork with `blender -b --python-exit-code 1 -P art/postal/model.py -- "$frames"`
and `python3 art/postal/pack.py "$frames"` using an empty temporary directory.
Render the fitted wagon separately with `research=$(mktemp -d)`,
`blender -b -t 2 --python-exit-code 1 -P art/postal/research.py -- "$research"`
then `python3 art/pack-research.py transportation-galore/railway-postal-service/art "$research"/*.png`.

Run `python3 -B tools/smoke.py tests/courier-start.lua --direct-ticks 4500`
for the four-gear unlock, handcrafting and two pre-electric deliveries.
Replace `--direct-ticks 4500` with `--demo` or `--demo-space-age` to watch.
For the shorter restart loop run `python3 -B tools/smoke.py tests/couriers.lua`.
The same trip runs in both profiles. It saves partway out of the junction,
checks the basket after a cold restart, reads the blocked dock, frees one
slot and checks all 12 plates and the empty beetle back at the winder.
Use `--demo` for the continuous graphical replay. Use the same smoke command
with `tests/courier-power.lua` and `tests/courier-service.lua` for upgrades
and reloads. The latter adds a test-only chemical fuel with a burnt result.
Run `tests/courier-jump.lua` and `tests/courier-recovery.lua` for a midair
restart and disable/re-enable. Use `tests/courier-upgrade.lua --legacy DIR`
with the preserved 0.1.1 smoke directory to upgrade live bookings.
Run `tests/courier-queue.lua` for a loaded crossing saved behind a character.
For a playable traffic check use `tests/courier-drive.lua --demo`. When the
loaded beetle stops at the character, walk south past **both** lanes. After
the empty return, remote view centers on a separate folded beetle. Point at
it, turn with Ctrl+Shift+R, then wind with Ctrl+Shift+W.
For fresh scenes use `tests/courier-collision.lua --direct-ticks 60`,
`tests/courier-defense.lua --direct-ticks 38500`,
`tests/courier-rules.lua --direct-ticks 550`,
`tests/courier-basket.lua --direct-ticks 6500`,
`tests/courier-speed.lua --direct-ticks 550`,
`tests/courier-range.lua --direct-ticks 26500` and
`tests/courier-rate.lua --direct-ticks 264000` for the 52-tile example.
Regenerate the artwork with
`blender -b -t 1 --python-exit-code 1 -P art/couriers/model.py -- "$frames"` and
`python3 art/couriers/pack.py "$frames"` in a fresh temporary frame directory.
For research icons, use a separate empty directory:
`blender -b -t 2 --python-exit-code 1 -P art/couriers/research.py -- "$research"`
then `python3 art/pack-research.py transportation-galore/clockwork-couriers/art "$research"/*.png`.

For the colony, `python3 -B tools/smoke.py tests/biters.lua` restarts mid-trip,
checks a refused load, its return and delivery after repair. Add `--demo` to
watch the handcraft, machine batches and trip without restarting.
Use `tests/biter-returns.lua` without extra flags
for a cold restart with identical cargo from two suppliers, a lost origin
and salvage. Run `tests/biter-rounds.lua`, `tests/biter-saddle.lua`,
`tests/biter-dispatch.lua` and `tests/biter-stamp.lua` with `--direct-ticks 6000`.
The stamp test invokes the tag writer with fixture settings, then uses real
construction robots. For range, loaded returns and path repairs, use
`tests/biter-range.lua --direct-ticks 166000`, `tests/biter-return-feed.lua
--direct-ticks 79000` and `tests/biter-blocked.lua --direct-ticks 7600`.
Use `tests/biter-upgrade.lua --legacy DIR` with the preserved 0.1.1 smoke
directory to check live and recovered workers across upgrade and restart.
For the two-lane demonstration use `tests/biter-rounds.lua
--demo`. For `tests/biter-editor.lua --demo`, keep the prefilled nest open,
enable the list, move the plate pickup up once on the first loading prompt,
then disable the list on the second. Watch each round return before closing.
To rebuild the
hardware and editable scenes, run `blender -b -t 1 --python-exit-code 1 -P art/biters/model.py -- "$frames"`
then `python3 -B art/biters/pack.py "$frames"` with an empty frame directory.
Render the research icons separately with `research=$(mktemp -d)`,
`blender -b -t 2 --python-exit-code 1 -P art/biters/research.py -- "$research"`
then `python3 art/pack-research.py transportation-galore/domesticated-cargo-biters/art "$research"/*.png`.

Run `python3 -B tools/smoke.py tests/flume-changeover.lua` to check the mixed
loop and its connected sluice. Add `--demo` for the pump controls. Run
`tests/flume-mixed.lua` for robot construction, a blackout, reload and
salvage; `tests/flume-upgrade.lua --direct-ticks 2000` for pump and steel research; and
`tests/transport-bills.lua --direct-ticks 10` for recipe costs. For the
100-tile measurements run `python3 -B tools/smoke.py tests/flume-rate.lua --direct-ticks 56000`.

For the flume loop run `python3 -B tools/smoke.py tests/flumes.lua`. This
primes both paths, exhausts the supply, reloads three fractional payments,
restarts from the opposite bank and saves just past the sluice.
It checks a full chest, rerouting and two deliveries by the same crate in a fresh process.
Run `python3 -B tools/smoke.py tests/flume-cargo.lua --direct-ticks 5200` for
cargo identity, aging, power loss and salvage, and `python3 -B tools/smoke.py
tests/flume-fleet.lua` for a cold reload in a gate queue, partial transfers,
independent pickup clocks and draining with a full reserve. Run
`python3 -B tools/smoke.py tests/flume-wires.lua` for a covered-load reload,
both wire colors, stopped cargo, report switches, remapping, rebuilds,
filters and all six comparisons.
Run `tests/flume-meter.lua --direct-ticks 4200` for matched minutes across
both pumps, both fluids and four fleet states. Use `tests/flume-depth.lua --demo`
for the dry, shallow, stopped and running views; close after the fork comparison.
Run `python3 -B tools/smoke.py tests/flume-corners.lua` to compare equal-length
trips at all four pump and fluid combinations, including reloads entering a
bend, leaving it and waiting in a queue. Run
`python3 -B tools/smoke.py tests/flume-shapes.lua --direct-ticks 6000` for
sluice outlets, rotation, merges and a robot-built blueprint. Run
`python3 -B tools/smoke.py tests/flume-plan.lua --direct-ticks 6000` for
rotated and mirrored loops that start empty and deliver independently.

For native controls, run `python3 -B tools/smoke.py tests/flume-turn.lua --demo`
(or `--demo-space-age`). For each supplied pair, press **R**, place one,
then **Shift+R** and place the other above it, clear of the lower row.
Shift-right-click the lone upper-left channel and Shift-left-click the wired
channel at the left of the lower row. Open the wired channel, check the five
signal filters after the automatic disconnect and reconnect. Choose **Pass**,
**Put**, then **Take**. Uncheck **Set filters** and check for a battery in slot five.
Close it. Left to right, turn each of the six lower parts four times forward
then four times back. Turn the unwired inserter once each way. After the test
revokes rotation, try both turns on the wired channel; neither should move it.

Rebuild the art with
`blender -b -t 3 --python-exit-code 1 -P art/flumes/model.py -- "$frames"`
and `python3 -B art/flumes/pack.py "$frames"` in an empty frame directory.
For flume research icons, use a separate empty directory:
`blender -b -t 2 --python-exit-code 1 -P art/flumes/research.py -- "$research"`
then `python3 art/pack-research.py transportation-galore/hydraulic-flumes/art "$research"/*.png`.

Run `python3 -B tools/smoke.py tests/magnetic.lua` for the shuttle above in
both profiles. It compares reloads during departure, coasting and arrival
with the uninterrupted trip, including the full receiver and empty return. Add
`--demo` for the base client replay or `--demo-space-age` for the same
route rotated a quarter turn. For the 60-tile tests run
`python3 -B tools/smoke.py tests/magnetic-rate.lua --direct-ticks 50000`
and `python3 -B tools/smoke.py tests/magnetic-safety.lua --direct-ticks 2600`.
For interrupted transfers run
`python3 -B tools/smoke.py tests/magnetic-recovery.lua --direct-ticks 2000`.
Run `python3 -B tools/smoke.py tests/magnetic-alerts.lua` to check a full
receiver and a wreck across reload. Add `--direct-ticks 640` for live alerts
or `--legacy DIR` with the preserved 0.1.1 smoke directory to check that
old captions disappear without losing either load.
Rebuild the art with
`blender -b -t 1 --python-exit-code 1 -P art/magnetic/model.py -- "$frames"`
and `python3 -B art/magnetic/pack.py "$frames"` in an empty frame directory.

Render the research artwork separately with `research=$(mktemp -d)`,
`blender -b -t 2 --python-exit-code 1 -P art/magnetic/research.py -- "$research"`
then `python3 art/pack-research.py transportation-galore/magnetic-freight-rails/art "$research"/*.png`.

Run `python3 -B tools/smoke.py tests/quantum.lua` for the canal trade in both
profiles. The fixture also wires readouts, marks and restores the partner,
restarts mid-spin, checks one swap and both pulses, then staggers the resets
using the same plates. Add `--demo` for the continuous base client replay.
Use `--legacy DIR` with the preserved 0.1.1 smoke directory to check that
an upgrade removes old frequency and status labels without restarting the spin.
Run `python3 -B tools/smoke.py tests/quantum-planets.lua` for isolation,
interruption, repeat timing and suspension during recharge. Compare the module
factories with `python3 -B tools/smoke.py tests/quantum-factory.lua --direct-ticks 46000`.
Use `--direct-ticks 330` for `tests/quantum-rate.lua` and `--direct-ticks 21500`
for `tests/quantum-copy.lua`.
The former obstructs a slot after a real transfer prefix to test rollback;
the latter checks robot placement. Add `--demo` instead for the paste test.
For `tests/quantum-panel.lua`, use `--demo` for the canal or `--demo-space-age`
for the two planets. The fixture supplies loaded, charged chambers and opens
each panel in turn. Select Interplanetary first in the two-planet test only.
Set 40 kg and click Frequency. Confirm 11111 to check rejection, then type
0427 slowly, pausing at 04 and 042 before finishing with Enter. Repeat on
the second chamber, first picking up the 40 copper and putting them back in
the same slot. After the swap, watch `demo.log`: type `04` at `TG_TYPE 04`,
leave the field focused through rewiring, then type `27` and press Enter at
`TG_TYPE 27`. Close after `TG_DELIVERED`, not the first swap.

For the multiplayer `quantum-panel` probe, host its fresh `scene.zip` on a
private server and join with two disposable clients using the same mods.
In the first client, type **04** into the selected frequency field. The second
player's cursor cuts and reconnects red. At `TG_TYPE 27`, type **27**
without clicking, then Enter. `TG_WIRE` checks network IDs and mass reports
with the window open and closed. Stop after `TG_DELIVERED`.

To regenerate the chamber art, including the shadow pass:

```sh
frames=$(mktemp -d)
blender -b -t 1 --python-exit-code 1 -P art/quantum/model.py -- "$frames"
blender -b "$frames/vault.blend" -t 1 --python-exit-code 1 -P art/quantum/shadow.py
python3 -B art/quantum/pack.py "$frames"
```

Render the research artwork separately with `research=$(mktemp -d)`,
`blender -b -t 2 --python-exit-code 1 -P art/quantum/research.py -- "$research"`
then `python3 art/pack-research.py transportation-galore/quantum-exchange/art "$research"/*.png`.
The interplanetary PNG contains just the chambers. Space Age draws its Nauvis and Vulcanus star map icons behind them.

The brigade's [Blender source and editable scenes](art/brigade/) are outside
the mod. Rebuild the sprites with Blender 4 and Pillow. To regenerate the
sounds as well, install ffmpeg and append `--audio` to the last command.

```sh
frames=$(mktemp -d)
blender -b -t 6 --python-exit-code 1 -P art/brigade/crane.py -- "$frames"
blender -b "$frames/slewing-crane.blend" -t 6 --python-exit-code 1 -P art/brigade/facings.py
python3 -B art/brigade/sheet.py "$frames"
blender -b -t 1 --python-exit-code 1 -P art/brigade/reach.py -- "$frames"
python3 art/brigade/pack.py "$frames"
```

Render the fitted inventory art separately:

```sh
icons=$(mktemp -d)
blender -b -t 2 --python-exit-code 1 -P art/brigade/icons.py -- "$icons"
python3 -B art/brigade/pack-icons.py transportation-galore/mechanical-bucket-brigade/art "$icons"/*-icon.png
```

Render the research artwork separately with `research=$(mktemp -d)`,
`blender -b -t 2 --python-exit-code 1 -P art/brigade/research.py -- "$research"`
then `python3 art/pack-research.py transportation-galore/mechanical-bucket-brigade/art "$research"/*.png`.

## License

[MIT](LICENSE) © 2026 SirEdvin.
