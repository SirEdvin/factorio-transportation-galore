# Transportation Galore

A Factorio 2.1 mod exploring new ways to move items, fluids and players.

Install **0.3.0** from the [Mod Portal](https://mods.factorio.com/mod/transportation-galore)
or put [transportation-galore_0.3.0.zip](https://github.com/SirEdvin/factorio-transportation-galore/releases/download/0.3.0/transportation-galore_0.3.0.zip)
in your `mods` folder without extracting it.

**New in 0.3.0:** Send a [Cargo Mimic](#cargo-mimics) across a shared aisle
or plant a [Factory organism](#factory-organism) to supply a cluster of machines.
Back up your save and matching mods together. Try the update on a copy.
To roll back, restore both backups.

**Coming from before 0.2.0?** Follow these steps before updating.
Old colony orders and blueprints are not converted.

1. **On the old version**, stop inputs and orders. Let workers return, collect
   stranded workers and wrecks, then empty and mine the old colony buildings.
   Drain flumes, empty exchange chambers and collect all courier beetles.
2. **Open a copy first.** Rebuild [colonies](#domesticated-cargo-biters) with
   provider and requester bays. Set requests again and make new blueprints.
   Check courier exits and junction filters. Inspect both banks of every
   flume channel, including former pass-throughs, before restarting.
3. To roll back, restore the original save **and** its mods together.

**Skipping 0.1.4?** A beetle saved in motion can prevent loading. Before
updating, also drain and dismantle [automatic brigade lines](#upgrading-an-automatic-line)
and [dedicated flume stations](#before-upgrading-a-flume-loop). Rebuild with
linked 4×4 arms and ordinary channels. Check circuit timing and [pump supplies](#upgrading-from-012).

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
copper. Under **Input**, select **R** or **G** to read just one wire, or
leave both checked to add them. Hover a letter for its network ID. Every
positive item or fluid total counts, even beyond five signals.
No positive signal means no pickup. Turn **Set filters** off to restore the
manual list. Disconnecting the last wire also restores the manual list and
suspends the gate. Reconnect to use the saved controls with the new signals.
Independently, check **Enable/disable** and set **A > 0**. Click the right
slot to enter the constant or choose another signal. Send virtual A = 1 to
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
   to **Receive → Wall**. Click **Item filter** to accept only firearm
   magazines of any quality. Escape cancels a replacement; right-click the
   slot to accept any parcel addressed to Wall. Sending ignores this slot.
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

The first landing is the only one considered. A reserved landing, missing
route or busy exit makes the beetle wait. It won't jump a queue,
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
and range. Rotate a station with **R** or **Shift+R** and mirror it with
**H** or **V**. Its physical exit sets departure.
Try this loop (coordinates in tiles, east is right, south is down):

```text
(-7,-2) →            Loader →   Junction →     Belt ↓    (7,-2) ↓
                     (-4,-2)     (-2,-2)         x=3

Winder ↑                                                 (7,2) ← Unloader
(-7,2)
```

1. Rotate each piece before placement. Face the blank junction east.
   Keep both lanes clear except for the belt. Stay out of
   the beetle's way: you count as an obstacle too.
2. Check **Minimum load**, enter 3 and put three iron plates in the loader, as in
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
A loader waits for **Full** by default: one basket or one stack of a single
item and quality, whichever is smaller. **Full** follows basket upgrades.

Check **Minimum load** to choose a constant or, when wired, a signal.
Drag the slider or type a whole number and press Enter. Escape cancels.
Click the slot to change it; uncheck or right-click to restore **Full**.

- **1–48:** Wait for at least that many, capped by what fits. Take more if
  available. A fixed 12 stays 12 after research. Old default 12 means Full.
- **Constant 0:** Take what fits once, even if that means leaving empty.
  This replaces the loader pass-through checkbox, including in old plans.
- **Signal:** Use its combined red and green value. For example, **B = 5**
  allows a five-plate load. Missing, zero or negative signals mean **Full**,
  not empty departure. Disconnecting also means Full; reconnect to resume.

Each cargo station has one item slot. With quality enabled,
choose a quality and comparison inside the picker, or choose **Any quality**.
Right-click a slot to clear only that filter. An unloader normally waits
until empty. Click **Target** and enter zero or right-click it for
**Unlimited**. Check **Allow partial drop** to deliver what fits
once and move on. **Allow partial winding** lets a courier take the energy
available at a winder rather than waiting for a full charge. Incompatible
loads follow the exit without service. A supplied load or unload takes one second.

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
beetle continues on its own. An impassable obstacle, empty spring or head-on
pair folds the affected beetles and raises a map alert. Fix the route,
turn if needed, then wind each fallen beetle. Followers wait on their own.
Trains can destroy beetles; look for the spilled cargo, not a wreck. Clear
space at the marked location if a spill has to retry.

**Junctions.** Press **Ctrl+Shift+G** over the plate. Each side has five
item slots. The first matching row wins, even if a later row has a more
specific quality. If nothing matches, including an empty basket, the first
blank row wins. A fresh junction sends **all** traffic toward its facing.
Rotate to change the first side. Rows follow the plate around clockwise
(counterclockwise when mirrored). The junction reserves the chosen exit
before entry and takes turns between eligible approaches. A busy exit queues
its courier, rather than diverting it. If no row matches and none is blank,
the courier waits upright with a **No route** map alert. It keeps its cargo
and charge and resumes automatically when a route opens.

**Circuit filters.** After circuit network research, wire the junction and
hover over a direction to see how to override its filters. Send **E = 1024**,
**iron plate = 1024** and **copper plate = 1024**. East now accepts these
two items. Send **S = 2048** and **coal = 2048** to route coal south.
**E**, **S**, **W** and **N** always mean the physical compass sides. Each
nonzero value selects the first five item signals with that exact count
(red plus green, ordered by item name then quality). Only the sign and value
must match, not the wire color. Signal filters match the reported quality.
The row is read-only while controlled; a group with no items accepts nothing.
Remove the letter or send zero to restore that side's manual filters.

**Upgrading junctions:** Drain routes first. Old item rules become the first
slot; old gates, alternation and special rules no longer apply. Check every
junction, especially former straight-through crossings, and recapture plans.
A lost route no longer needs hand winding. Previously folded couriers still do.

**Fleet.** Each flywheel stores two full spring charges from chemical
fuel or, after electronics, the grid. The first slot is for spare beetles.
Wind services visitors; Deploy spends a spare and a full spring charge at a clear exit;
Collect stores empty visitors only. Research circuit networks and connect a
red or green wire for filters, reports and **Circuit commands**. Your manual
choice stays separate: removing the last wire restores it and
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
loading, add an east-facing junction at (4,0). Leave East blank, filter
all other rows to coal, and send **E = 1024** alone. The courier waits.
Send **firearm magazine = 1024** or disconnect the wire to release it.
It doesn't burn range while waiting. This is cheaper to build than
a long belt for occasional attacks; use a belt for sustained fire. See the
[measured comparison](docs/transport-balance.md#three-turret-ammunition-round).

**Cost example.** For a longer run use a loader facing east at (0,0), an
unloader facing south at (24,0), arrows west at (24,2) and north at (0,2),
and a westbound burner winder at (12,2). That costs 36 iron including the
beetle, like 24 yellow belts, before shared feeders. Feed coal, wait for a
full flywheel, place the beetle on the winder and keep the loader stocked
and unloader clear. Leave the minimum at **Full**.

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
processing, batteries, steel and advanced circuits. No robot research is needed.

To craft a **Culture nest**, collect two **Slightly damaged biter eggs**.
Your force has an 80% chance to find one when it destroys a wild biter spawner,
even before research. Spitter spawners and ordinary Space Age eggs won’t work.
With spoilage enabled, use the eggs within two game hours. Otherwise, discard
extras with **Discard a slightly damaged biter egg**. Neither produces a biter.

If enemy bases were disabled at map creation, research unlocks synthesis in a
chemical plant instead: 50 pellets, 200 petroleum gas and 500 water per egg.
Peaceful mode alone does not unlock synthesis.

### Raise and equip workers

Put **colony pellets** in a new nest. It spends two per hatch and stops
at **50 workers at home**. From empty that costs 100 pellets, not counting
meals. Exactly 20 at home is still dormant. At **19**, breeding starts again
and continues to 50. Animals on jobs don't count. The breeding cutoff isn't a
housing limit: workers can return above 50 if there is space.

The nest has **64 slots** shared by workers, food and equipment. A returning
biter needs one free slot and space for its saddle. If both won't fit below
the inventory bar, it walks to the nearest reachable nest with room in the
same colony. If none can take it, it waits outside with its saddle and raises
an alert. Free space in a connected nest and it retries automatically. Inserters
and **Read contents** see the same inventory you do.
Saddles stack to **50** and pellets to **200**.

An **armored saddle** equips one working biter at a time. It stays with the
animal across deliveries and returns to the nest when the animal rests.
Sleeping workers keep their health and travel credit without consuming food.
To get a first shipment moving, set up the route and put one saddle and six
normal pellets in the nest: two for the birth and four for a full meal.

Connect a wire to show **Circuit connection** → **Input** → **Breed if**. For example,
set **G > 0** to breed only while the signal is positive. Silence is zero.
Disconnecting the last wire restores automatic breeding without erasing
the condition. Pausing preserves progress and prepaid food. If a returning animal
fills the reserve first, the nest refunds both pellets. Dispatch and returns
continue regardless of the breeding signal.

One raw fish makes ten pellets by hand or in an assembler. Workers won't eat
raw fish. A chemical plant turns one coal, 20 petroleum gas and 40 water
into five pellets. Space Age adds **Pellet fermentation** after agriculture:
five nutrients make five pellets.

### Supply a wall without wires

1. Place a **Culture nest**, a red **Colony provider station** at the supply
   and a blue **Colony requester station** at the wall. Leave each south
   approach clear. Hover a building or hold a station to see coverage. Station
   centers must be inside a nest's 65×65 square. Overlapping nests of the
   same force on the same surface join automatically; stations don't extend
   coverage. Leave a walkable path around machines and walls.
2. Open the requester. Under **Logistic requests**, click a slot, choose
   **firearm magazine** (normal), enter **4** as the minimum and press Enter.
   Click the slot to edit it, Escape to cancel or right-click to clear it.
3. Put four magazines in the provider. Give the nest one armored saddle
   and six normal pellets. The worker eats, walks to the stock, takes four
   magazines to the wall and returns with its saddle.
4. Pull ammunition from the requester with an inserter. The request stays
   active, so replenishing the provider starts another trip.

Each station has eight inventory slots. Only providers offer stock; even
excess stock in a requester stays there. Workers subtract items in stock
and already on the way. To feed a remote nest, request pellets next to it
and move them into the nest with an inserter.

**Request groups:** Use the pencil on a section to name it **Wall supply**.
Select that group at another requester to share edits. **Add section** lets
one stop keep extra local requests. For example, six shared magazines at ×2
plus one local magazine requests thirteen. Untick the shared section at that
stop to leave just its one local magazine.

**Circuits:** Connect a red or green wire and check **Set requests**. Positive
item signals add to the manual requests by quality. A signal of two iron
plates alongside Wall supply requests both items. Switch off **Read contents**
on the input wire to avoid feeding the chest's own stock back into its order.
Removing the wire leaves the manual groups intact. Only cargo biters serve
these stations, even under a roboport; **Request from buffer chests** has no
effect. The “Logistic requests disabled” tooltip refers to robot service,
not to biters. No robot research is required.

### Supply three stops on one round

With **Reinforced panniers**, set three requesters to request 4, 6 and 8 normal
firearm magazines. Give the provider 18 magazines and the nest a saddle
and six pellets. A worker can take all three orders in one pickup. Hover the
worker to inspect each stack and the remaining travel reserve.

### Capacity, food and controls

- Saddles mix items and qualities from the start, up to 24 items, 120 kg
  and 12 slots. **Reinforced panniers** raises this to 48 items and 240 kg,
  still in 12 slots. Separate deliveries need separate slots. One heavier item can
  ride alone, at a speed and feed penalty. Items whose spoilage triggers
  world effects (including in nested storage) stay in the supplying station with an alert.
- Twelve magazines fill the original saddle. Nominal speed falls from 3 to 2
  tiles/s at rated weight. Each pellet adds **32,000 kJ**. Workers eat whole
  pellets toward 128,000 kJ and keep the surplus. Reinforced panniers
  increase capacity, not the energy in a pellet. Add the
  straight-line distances between service points, including approaches.
  Empty and rated legs cost 40 and 60 kJ per tile respectively. Walking around
  obstacles costs time. Allow a second per transfer and 1.5 seconds per meal.
  These are tuning values, not measured throughput. Robots can fly over water
  and machinery; a colony trades that freedom for an earlier start.
- Feed the nest directly by hand or inserter. Workers never eat their shipments.
  A fully fed worker has a theoretical 1,280-tile rated outward journey with
  an empty return of the same length. Include the approach to pickup and
  the walk home in the budget. A rejected load costs more to return than an
  empty saddle. The worker can stop for a meal at a stocked nest on the way.
  Without enough feed, it slows down but keeps its load and saddle.

### Recovery

A blocked path suspends that journey. After repeated failures, one crossing can
retry after 5, 20 and 80 seconds, then automatic trials stop. Two casualties
on a path within a minute stop automatic trials immediately. Clear or defend
the route, open either endpoint and choose **Retry path**. A full or missing
receiver no longer holds the worker indefinitely. Fill the single-wall
example's receiver with eight stacks of copper to try it: the worker brings
the four magazines back. Remove one copper stack to allow a fresh attempt.
On longer rounds, the worker leaves what fits, finishes the other stops and
returns leftovers to their supplying stations. A failed return leaves an alert and
the goods with the worker. Within reach, hover a stopped worker and press
**Ctrl+Shift+B** to collect it and its load. Return the worker and saddle to a nest. Recover a wreck by hand, inserter or deconstruction; a
damaged saddle can be repaired, but does not replace the animal. If a wreck
cannot fit, clear space and use the same key over the marked cache.

**Upgrading from manual routes or combined stations:** back up first and stay on the old version
while you stop new orders, let workers return, collect stranded animals and
wrecks, and empty all buildings. Mine the old colony buildings before updating.
Rebuild nests and stations, set requests again and capture fresh blueprints.
Combined stations, loaders, unloaders, troughs, dispensers and links are not converted.

Turning off **Domesticated cargo biters** in startup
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

**Upgrading a channel:** Drain the loop first. Both banks now work on every
channel, including former pass-through tiles. Check both sides for unintended
transfers before restarting. A chest between parallel channels can be served by
both; a condition on one won't stop the other. Existing lateral contacts keep
their bank. An old **Enable if** becomes the equivalent **Disable if** with
the opposite comparison. Front/rear contacts get an empty allowlist: move the
building to a bank, reset the filters and recapture the plan.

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
   cursor click A, turn on **Use filters** and choose iron ore. Put a wooden
   chest north of B. Close the window and press **H** over B so Put faces
   left (north). No other settings are needed.
3. Carry one wooden flume crate. Click P and Shift-click the crate into the
   reserve. Click the number beside **Manual target**, type **1** or move the
   slider, then press Enter or click **Set constant**. Escape cancels the edit.
   Inserters use the same slots.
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

By default, a channel takes from the left and puts to the right facing downstream.
Look for the scoop on the Take side and the rollers on the Put side. Both
work automatically. With no eligible building, crates just pass by.
For a west-side copper pickup, put a chest immediately west of a northbound
channel. Select **Use filters → Allowlist**, then copper plate
in one of the five slots. With quality enabled, choose **Any quality** or one
quality in the picker and confirm with the green check. Right-click a filled
slot to clear just that filter.
To unload west at another northbound channel, hover over that channel
with an empty cursor and use **Flip horizontal** (**H**)
or **Flip vertical** (**V**). Either swaps the banks without reversing the
current. Press either again to swap back. Left and right face downstream.
Both banks rotate with the channel. Filters off accepts any legal cargo; an
empty allowlist accepts nothing and an empty denylist excludes nothing.

**Exchange on one tile:** On an eastbound channel, put a plate receiver to
the south and a chest of gears to the north. If filtering, allow both
plates and gears in the same row. The crate offers
its plates first, then picks up gears on that visit only if empty. A partial
delivery leaves the gears untouched. Use separate channels for different
filters. Draining still allows Put but prevents reloading.

Connect a red or green wire to show the circuit controls. **Input** adds
**R** and **G** by default. Uncheck a color to ignore its signals. Hover
the wire control for its network ID. A disconnected color is grayed out.
With a wire attached but neither input selected, all signals read as zero.
Removing the last wire suspends both conditions and restores manual filters,
so transfers may resume.
Reconnect to use the saved controls with the new network's signals.

**Set filters** replaces those slots with the first five positive item signals
from the selected inputs, sorted by internal name then quality. On a silent
wire an allowlist stops transfers. Turn **Set filters** off to
restore your manual slots and their previous on/off setting. This is separate
from **Disable Take if** and **Disable Put if**. Check either to reveal its
condition. While the condition is true, only that operation stops. Hover over
the channel in the world to see which operation the circuit has disabled.
Uncheck the condition or disconnect the wire to resume. A missing signal
counts as zero.

To try the gate, start with 78 iron ore at A, two wooden crates in P and
the target at **0**. Wire P to A with **one** red wire. On A keep the iron
ore filter, check **Disable Take if**, pick iron ore on the left and **≥** in
the middle. Click the right slot, type **48** and press Enter. The same slot
can hold a signal instead. Set P's target to **2**. The first crate loads 48;
the next passes A empty because the loop already carries 48. Once B unloads the
first batch, the next eligible crate takes the remaining 30.
Each arrival reads the last settled sum of the selected inputs once. Simultaneous
pickups can overshoot the threshold. At B, try **Disable Put if D > 0**
with a green wire to a constant combinator. A positive D skips this delivery
without stopping the current or the sluice.

On a wired pump, **Read fleet statistics** reports **C** (afloat), **E**
(empty) and **L** (loaded). **Read cargo contents** reports onboard items by
quality, including covered and stopped crates but not reserve, chests or salvage.
Both start on. You can turn either off or change the three statistic signals.
Use **Output** to choose which wires carry reports independently of **Input**.
Sending both colors to one reader doubles the report. Conflicting pumps clear
their reports.

Enable **Set target from** and choose a signal (default **T**) to request its
sum on the selected inputs. Missing or negative means zero. Keep active signals distinct;
item signals are reserved while reading cargo. At least one seat stays free.
The read-only **Circuit target** shows the live request. Uncheck the override
or cut the last wire to return to the saved **Manual target**.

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
Place a chest or machine on the appropriate bank and set filters if needed.
Close the window and press **H** over the channel if it faces the wrong bank.
Stock the pump. Move inventory-reading wires to the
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
the eastbound top row, place chests north of 1 and 101. Press **V** over 101
so Take at 1 and Put at 101 both face north.
Prime all 208 sections with **832 units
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
   see its track. Use the **Boost / Brake** switch and click **Target speed**.
   Drag the slider or type a whole number and press Enter.
   Boost accepts 1–120 tiles/s, Brake 0–120. Set a positive speed before
   switching a stopped brake to Boost. Escape cancels just the edit.
   Leave other addresses unset.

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
  In **Routing**, a receiver needs only its own address. At a loader,
  choose a sample under **Trip forecast** and click its count for one item
  to four stacks. A shell is not cargo. If a smaller stack makes the sample
  too large, lower the count. Right-click the item to clear it and use the
  docked load instead. **Loaded run** and **Empty return** are forecasts:
  they neither launch a shell nor spend charge. Read the speed as predicted
  speed / limit in tiles/s. **Brakes** counts the full coils needed to stop.
  Hover over a checkpoint for its coordinates. Forecasts assume full charge
  and clear traffic. Check **Simulate blockage** to test a stop before the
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
  clear. Click the shell in the window title, or press **Ctrl+Shift+M** on
  clear ground, then select **Retire & collect**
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
   **0427**, then press Enter. Click **Minimum mass (kg)**, enter **40**
   and press Enter. Leave the item blank. No wiring is needed.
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
   **Minimum mass (kg)** to **200** on each. On Nauvis select processing
   units under **Minimum items**, then click the adjacent count and enter **5**. Leave the item condition empty on Vulcanus.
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

**Controls.** Frequency is a four-digit address, not a limit. Type the whole
address and press Enter. For a limit, click its slot, drag the slider or type
an exact number, then confirm. Escape keeps the old value. Set mass to zero
to ignore weight or right-click the item to remove its count requirement.
The item is a condition, not a cargo filter: the entire inventory trades.

All enabled checks must pass: item quantity across qualities,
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

## Factory organism

[Watch the science workshop stop and restart (38 seconds)](docs/factory-organism.mp4).

**Choose the site before planting.** A core automatically claims public chests
and tanks before machines, even when a machine is closer. Measure 16 tiles
center to center from the core **or any claimed building**. Leave a wider gap
around storage that must stay out of reach. There is no protected-chest toggle.

Roots grow at **one tile per second**. Accelerated growth raises this to two,
then four tiles per second. It doesn't change reach, cost or delivery rate.
Hover over a member to see which buildings belong to the same core. Thin veins
between members grow in spare time and never cost points or delay a new claim.

**Control it with wires.** An unwired core runs and grows automatically. Open
it to see its reserves, territory and growth target. Connect a circuit wire to
reveal two optional conditions. If **Enable if** fails, the whole core sleeps
without losing its territory or paid growth. If only **Grow if** fails, it
keeps delivering and earning points but stops expanding. A missing signal on
a connected network counts as zero. Removing the last external wire resumes
automatic operation; reconnecting uses the saved conditions and live signals.

For example, set **Grow if** to `B > 0` and send B from a constant combinator.
Switch off the combinator, leaving the wire in place, to hold the current
boundary. Select **Read core statistics** to send growth points (G), transfer
points (T), connected machines (M), storage buildings (S) and distinct machines
served last pass (R). The two point signals round down without spending the
fraction. Both the input and output terminals accept red and green wires.
Choose either or both colors independently for each terminal. Keep the two
networks separate if you don't want reports to feed back into conditions.

Each new core starts with 100 growth points and 5,000 transfer points. Starting
a tile costs one growth point. Six chests spaced 16 tiles apart in a line from
the core leave just four points. A seventh span then stalls after four tiles.
Waiting doesn't refill it. The organism needs to deliver a finished product
directly into another machine to earn points. Neither crafting alone nor
feeding machines from storage pays it back.

Barrel loops don't feed the organism. Moving the empty barrel, 50 units of
water and the refilled barrel costs 2.5 transfer points and earns nothing.
For recipes that ignore only part of a product or ingredient in production
statistics, the smaller counted fraction determines the reward. The whole
delivery still uses capacity.

**Mining kills the organism.** You get five gears, not a reusable core. Another
planting costs 10 raw fish, 20 wood, 10 electronic circuits and five gears.
Ordinary stock stays in the buildings. In Space Age, use the fish before they
spoil; the crafted core keeps.

Blueprints copy the circuit settings and included wires, not the organism's
territory, reserves or unfinished growth. Robots need a fresh core even after
Undo. If they plant it before connecting the wires, it can start growing right
away. Wire the site first if the boundary matters.

To retire a core, leave a wire connected and make **Enable if** false. Drain
the buildings with ordinary logistics before mining if you need their contents
elsewhere. Turning off **Factory organism** in startup settings instead suspends
all cores. On return they resume with surviving connections and no credit for
the time off. Back up the save and matching mod ZIP together before changing
versions. Restore both together to roll back.

**Try an unwired science cell.** Count tile centers relative to the core at
(0, 0). Put a chest with ten iron plates and five copper plates at (−4, 0), a
gear assembler at (0, −4) and an automation science assembler at (4, 0).
At (4, 2), point an inserter from science into an empty chest at (4, 3).
Power the assemblers and inserter. Don't put an inserter on the gears. The
organism delivers them directly, earning enough to pay for the next plates.
Each pack costs four transfers. Its one direct gear delivery earns 4.4 transfer
points and one growth point, leaving 0.4 extra transfer points per pack.

**Try a battery plant.** In another clearing, put an acid tank four tiles west
of a new core and a powered chemical plant making batteries four tiles east.
Keep the plant's acid inlet clear of pipes. Supply iron and copper plates and
remove batteries by inserter. Each 20 units of sulfuric acid from the tank
costs 0.2 points. Add a working acid plant five tiles south of the core and
leave its output for the organism. Those same 20 units delivered directly now
earn 0.88 transfer points before cost and 0.2 growth points. The plant's
output takes priority over the tank. To test it, supply the acid plant with
water, sulfur and iron. Keep the plate chests beyond the reach of **every**
member and run belts to the battery plant if you want to isolate acid delivery.

**When to keep a belt or pipe.** With tier-one assemblers, the ten iron and
five copper above produced exactly five packs. On a longer continuous line,
roots and a belt both sustained six packs a minute, but the first pack reached
the chest after 38.6 seconds with roots versus 17.2 with a belt. Seven pipes
matched a new core's 15 batteries a minute for just seven iron plates. Plant
where one core can serve several recipes across a crowded floor; give a busy
line its own supply if other machines compete for the same capacity.
See [factory comparisons](docs/transport-balance.md#factory-organism-production-comparisons).

**Read the tendrils.** A steady pulse means the building took part in the last
delivery pass. Still red tissue is idle. If the organism has stock and a willing
receiver but can't afford the delivery, the affected tendrils turn black over
four seconds. They stay attached. A direct machine delivery can restart service
even at zero reserve if it earns enough to pay for itself.

**Factory organism delivery interval** is a map setting in seconds. At the
initial rate, one second allows 30 items or 3,000 fluid units across the whole
territory. Five seconds allows 150 items or 15,000 units in one pass. Longer
intervals check fewer inventories, but a small input buffer can run dry before
the next pass. Unused capacity expires. Accelerated metabolism raises the rate
to 60, 120 and 240 points per second without speeding up growth.

## Cargo Mimics

[Watch the circuit workshop stop and restart (38 seconds)](docs/cargo-mimics.mp4).

A Mimic carries its whole inventory through an aisle. Use a belt for a steady stream of plates; a Mimic is useful when several machines share an aisle and you want to redirect a batch without rebuilding it.

Research **Cargo Mimics** after Steel processing, Advanced circuit and Circuit network (100 automation and logistic science packs each). Craft two **Mimic resting bays** (each costs four steel plates, ten electronic circuits and two advanced circuits) and one **Cargo Mimic** (five steel chests, 100 electronic circuits and 50 advanced circuits).

Place the bays on the same surface with a walkable approach. Leave the right-hand terminal exposed for wires. Place the Mimic on a free bay, not on the ground. It starts in Manual. Load the chest directly or with an inserter. The red bar limits automatic insertion; it doesn't discard stacks behind it. The bay itself never stores cargo.

**Controls:** Click a bay or its parked chest. Use the pencil beside the bay name, type the new name and press Enter. On a parked chest, the panel beside the inventory belongs to that visitor. **Send to…** filters destinations as you type. Click a name or press Enter to send it to the first result. **Cancel order** stops a pending Manual trip before departure. Click a walking Mimic within reach with an empty cursor to change its mode without opening the travelling inventory. Switching to Manual in transit stops it after this delivery.

For an unwired gear line, name one bay **Plates** and another **Gears**. Point an inserter from an iron supply into Plates and one from Gears into a gear assembler. Take finished gears out with a third inserter. Start the Mimic at Plates and enter these instructions in order:

1. Iron plate ≥ 20 → Gears
2. Iron plate = 0 → Plates

In Manual, choose **+ Add instruction**, select the destination, then click the empty slot beside **+ Signal** and choose iron plate. Confirm a count with Enter, then choose the comparison. Click the right operand again to use another signal instead. Escape cancels an unfinished selection. **First match** previews what would win in Manual. In Automatic, each completed edit takes effect immediately, even while the chest is open.

**+ Station** adds a location test; click **At** to invert it. Click **AND** to switch to **OR**. AND binds first. The arrows beside a destination move the whole instruction. The arrows beside a condition move only that test, leaving AND and OR in place. To delete a rule, click its trash can and confirm **Remove**.

Switch to **Automatic**. The first true instruction wins. If it names the current stop the Mimic stays. With neither condition true it also stays, so a partially unloaded chest doesn't turn around. The threshold is not a pickup limit: inserters can keep filling a waiting chest. In **Manual**, use **Send to** and select a name for one trip, without changing the instructions.

For a circuit workshop, start at **Iron**. Load iron plates there and copper cable at **Cable**. At **Circuits**, use two filtered inserters to empty the chest into separate buffers feeding the same assembler. Limit the loading arms to one item per swing for these batch sizes:

1. At Iron **AND** iron plate ≥ 100 → Cable
2. At Cable **AND** copper cable ≥ 300 → Circuits
3. Iron plate = 0 **AND** copper cable = 0 → Iron

The last rule waits for both ingredients to leave, whichever unloads first. Rename the empty Circuits bay to pause the next delivery; restore the name to resume it. For steady production, [compare the measured belt and Mimic lines](docs/transport-balance.md#cargo-mimics-when-the-aisle-matters-more-than-throughput).

Bays with the same name share traffic. The nearest available bay is booked before the chest moves. A busy first choice doesn't let a lower instruction win. If every bay is occupied, add a spare bay with the requested name to let one visitor leave. A missing name needs a matching bay; **No path** needs a clear approach. Opening a passage lets a stranded visitor retry automatically.

For two consumers, name both bays **Gears**. Wire each to its own gear output chest. In **Circuit connection**, turn on **Read contents** at both bays and set **Enable if** to iron gear wheels < 50. On a narrow screen, open the circuit section below the parked visitor's instructions. The nearest open bay wins; if both have enough gears the loaded Mimic waits at Plates. Closing a gate doesn't recall an incoming trip. On a wired bay the program reads the circuit, even when silent. Without **Read contents**, the return rule would see zero iron before unloading. **Read stopped Mimic** sends its stable ID separately. Disconnect the last wire to restore local inventory comparisons and open admission.

Blueprint a parked Mimic together with its bay. Construction robots place the bay first, then spend a separate Mimic item. A copy starts empty in Manual with its own instructions and ID. Walking visitors aren't copied. Copied names **share traffic** with the originals on the same surface and force; rename the copies and change their destinations before switching to Automatic if you want an independent line. Shift-right-click a parked visitor and Shift-left-click another to copy instructions without moving stock.

To dismantle a route, switch to Manual and let the current leg finish. Cancel outstanding construction ghosts. Empty and mine the visitor before its bay. A full inventory can prevent mining; make room and try again. A bay with an incoming visitor is reserved, not free to remove.

If the path is blocked, open the aisle to let the Mimic retry, or mine the stopped Mimic to cancel the trip. Mining returns the carrier and leaves its load in **Recovered Mimic cargo** at that spot. If a walker is destroyed, only the load survives. When the ground is too crowded, clear space for the drops or open the recovery chest yourself. Opening it stops automatic drops.

Back up the save before changing startup settings. Turning off **Cargo Mimics** stops new production, dispatch and reporting, frees bookings and freezes walkers. Drain parked visitors normally, or mine stopped ones and collect their recovery chests. Re-enabling lets surviving trips find a free bay of the original name. Disabling is **not** uninstalling: before rollback, also remove the empty bays and equipment, clear ghosts and save separately. Restore the backup if you can't drain the factory safely.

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

For the factory organism, `python3 -B tools/smoke.py tests/organism-colors.lua
--direct-ticks 310` checks each wire color alone and both together, using the
same signal for conditions and reports on separate terminals.
`python3 -B tools/smoke.py tests/organism-growth.lua`
restarts with a paid root and a reinforcing vein paused. Add `--direct-ticks
1150` for the uninterrupted run. Use `tests/organism-benchmark.lua` without
extra flags to measure 32 machines at both delivery intervals. Idle means the
method is enabled with no core placed. Only that comparison against disabled
has a +0.01 ms/tick limit. A settled core without stock, blocked inputs and
active deliveries are timed separately. Run it without a busy renderer.

Run `python3 -B tools/smoke.py tests/mimic-factory.lua` to restart the three-stop workshop in transit and check both unloading orders. Add `--demo` for the base-client recording instead. Wait for `TG_DELIVERED` before closing. The raw autosave is a test scene, not a standalone player save. For the matched 90-tile comparison use `tests/mimic-rate.lua --direct-ticks 121000`; for update costs use `tests/mimic-benchmark.lua` without extra flags.

For the [window checklist](docs/transport-controls.md), run `python3 -B
tools/smoke.py tests/transport-windows.lua --demo` and repeat with
`tests/transport-shortcuts.lua`. Use `--demo-space-age` for Space Age and
prefix either command with `TG_COMPACT=1` for 75% UI scale. Each run builds
its own copy of the player ZIP in the printed scratch directory. In the
window test, click each building when prompted and press Escape at `TG_CLOSE`.
For the final junction, hover over it and press **Ctrl+Shift+G** instead of
clicking. At `TG_MAIL select`, choose iron plate in the postal receiver. Reopen the chooser,
press Escape, then close the chest. The fixture reopens it; right-click the
item to clear it. Wait for `TG_DELIVERED windows`.

Run `python3 -B tools/smoke.py tests/transport-plans.lua --direct-ticks 5000`
for robot-built wired and unwired plans. `tests/transport-suspension.lua`,
`tests/flume-transfer.lua` and `tests/courier-recovery.lua` take no extra flags
for current-build interruption checks. They change one
startup setting at a time on copies of occupied saves, recover cargo,
check that an independent route still works and reload with the method on.

Run `python3 -B tools/smoke.py tests/research.lua --demo` in English and
repeat with `--demo-space-age`. The client checks translated technology names,
descriptions, recipe names and effects, then opens Courier springs 2. Search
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
Prefix it with `TG_WINDOW_BENCH=1` to also replay the active save with a player
and the filtered channel closed, open, open and closed. Compare those elapsed
times to each other, not to the playerless update times or graphical FPS.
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
upgrade it and build the second pump. Open the original and click the manual
target. The fixture revokes settings access while the window is open, so the
panel closes. Reopen it: the target must still be **0**. Click the number,
type **2** with access restored, press Enter, Escape and reopen. Marking the pump for deconstruction should close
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
filters. Search for `signal-A` in the first cargo slot (no results), then
choose iron plate. Choose water in the second slot and right-click to clear
only water. Start Add pickup and press Escape. Check Enable/disable, set the
right slot to `-2147483648`, then replace it with virtual B. Select Denylist,
check Set filters and reopen the right slot. Losing the wire should dismiss
the picker and restore the iron denylist. Close and reopen the arm. The
fixture checks blocked pickup, reconnects six signals and removes A during
the final stroke. Expect one delivery of 30 plates and both drives exhausted.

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
Run `python3 -B tools/smoke.py tests/courier-minimum.lua` to check empty
and partial pickups, interrupted loading, signal fallback and restart.
For `tests/courier-window.lua --demo`, open the center loader. Check **Minimum
load**, enter 0, then change the slot to 1, 48 and 17. Shift-click
the plates into your inventory. Close and reopen with **Ctrl+Shift+G**,
right-click the minimum and reopen to check **Full**. The fixture connects
a wire. Check **Minimum load**, choose virtual **B** and reopen. After
the fixture disconnects and reconnects, uncheck **Minimum load**.
Select iron plate (at least rare with `--demo-space-age`) and reopen.
At the unloader to the left, enter 2147483647, reopen and enter zero.
Use the shortcut on the junction to the right and clear its first item slot;
South should retain coal. Check that East shows five live filters and then
restores the manual battery in slot five when disconnected.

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
Run `tests/courier-junction.lua` for a no-route restart, blocked first match,
combined signal groups and a changed signal after admission.
Run `tests/courier-queue.lua` for a loaded crossing saved behind a character.
For a playable traffic check use `tests/courier-drive.lua --demo`. When the
loaded beetle stops at the character, walk south past **both** lanes. After
the empty return, remote view centers on a separate folded beetle. Point at
it, turn with Ctrl+Shift+R, then wind with Ctrl+Shift+W.
For fresh scenes use `tests/courier-collision.lua --direct-ticks 60`,
`tests/courier-defense.lua --direct-ticks 45500`,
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

Run `python3 -B tools/smoke.py tests/biter-eggs.lua` to check wild drops,
peaceful and enemy-free maps, research and the startup switch. It reloads
before simulating two game hours, then checks expiry or disposal. A separate
test enables native spoilage without loading Space Age.

For the colony, `python3 -B tools/smoke.py tests/biters.lua` restarts mid-trip,
checks a refused load, its return and delivery after repair. Add `--demo` to
watch the handcraft, machine batches and trip without restarting.
Use `tests/biter-returns.lua` without extra flags
for a cold restart with identical cargo from two suppliers, a lost origin
and salvage. Run `python3 -B tools/smoke.py tests/biter-saddle.lua` without
extra flags for the paid-hatch restart, thresholds and 31 returns split
between two nests. Use `tests/biter-housing.lua` for inserters, bars and
saddle stacking, and `tests/biter-docking.lua` to reload a waiting worker,
fill its alternate nest on approach and reopen the first nest. Run `tests/biter-rounds.lua`,
`tests/biter-dispatch.lua` and `tests/biter-stamp.lua` with `--direct-ticks 6000`.
The stamp test invokes the tag writer with fixture settings, then uses real
construction robots. For range, loaded returns and path repairs, use
`tests/biter-range.lua --direct-ticks 166000`, `tests/biter-return-feed.lua
--direct-ticks 79000` and `tests/biter-blocked.lua --direct-ticks 16100`.
Run `tests/biter-recovery.lua --direct-ticks 5000` for a dangerous path,
removing a nest during transport and full salvage storage. Run the same
fixture with `--demo` or `--demo-space-age` and press **Ctrl+Shift+B**
over the stranded worker to recover its original gear and ammunition.
Use `tests/transport-suspension.lua` without extra flags for startup off/on
on a populated save built by this version, including recovered stock.

Run `python3 -B tools/smoke.py tests/biter-groups.lua` for shared and local
requests, signals, an order reduced after pickup, robot isolation and reload.
For the station windows, run `tests/biter-editor.lua --demo` or `--demo-space-age`.
Under **Wall supply**, edit the magazine count and press Escape. Right-click
to clear the slot. In Space Age, try three uncommon magazines. Turn off
**Read contents**, check **Set requests**, then set four normal magazines
in the shared group. Check the separate 12-plate circuit request, the turret
refill and the worker's return.

For concurrent edits, host `tests/biter-peers.lua` on a private server with
two clients. Both open the shared request. The first types 18 without
confirming; the second confirms 4. Check the first player's window when
moved out of reach, then verify the restored request and one delivery.

For the nest window run `python3 -B tools/smoke.py tests/biter-nest.lua --demo`
or use `--demo-space-age`. Once the circuit panel appears, Shift-click the
iron plates into the nest and back. Check **Breed if** and leave **G > 0**.
Watch the signal pause and resume breeding. After the delivery, check the
worker and saddle. In Space Age the test fills the nest during the trip;
watch the biter wait outside with an alert until two slots open up.

To inspect breeding manually, open a wired nest and enable **Breed if**. Clear G
mid-hatch, remove the wire, then reconnect. Check that the prepaid hatch
resumes just once and only live connections expose the controls.

To rebuild the
hardware and editable scenes, run `blender -b -t 1 --python-exit-code 1 -P art/biters/model.py -- "$frames"`
then `python3 -B art/biters/pack.py "$frames"` with an empty frame directory.
For the damaged egg, run `blender -b -t 2 --python-exit-code 1 -P art/biters/egg.py -- "$frames"`
then `python3 -B art/biters/pack-egg.py "$frames" transportation-galore/domesticated-cargo-biters/art`.
Keep the shell and fracture aligned. Space Age supplies its own shell; only the
base-game fallback and the shared fracture are packaged.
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
filters and all six comparisons. Run `python3 -B tools/smoke.py
tests/flume-picker.lua --direct-ticks 60` for signed slider values and a
rewire between opening and confirming a condition in the same tick.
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

Run `python3 -B tools/smoke.py tests/flume-exchange.lua` to check two-bank
exchange, cargo totals, independent conditions, partial unloading across
reload, shared filters and draining.

For native controls, run `python3 -B tools/smoke.py tests/flume-turn.lua --demo`
(or `--demo-space-age`). For each supplied pair, press **R**, place one,
then **Shift+R** and place the other above it, clear of the lower row.
Shift-right-click the lone upper-left channel and Shift-left-click the wired
channel at the left of the lower row. Open the wired channel, check the five
signal filters after the automatic disconnect and reconnect. Check that only
the circuit panel has operation checkboxes. Close the window. Hover over the same
channel and press **H**, then **V**. Check that the banks swap and return
while the channel keeps pointing north. Reopen it.
Uncheck **Set filters** and check for a battery in slot five.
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
each panel in turn. Follow `TG_LIMIT`: set mass to 1000, cancel a replacement,
set zero, then choose iron plate. Reject zero items, set 2147483647, change to
1, restore 2147483647 and clear the item. Type 33 kg and wait for `TG_LIMIT confirm`
before pressing Enter. This revokes settings permission after typing. At
`TG_LIMIT reach`, type 44 kg without pressing Enter. The test moves the
character out of reach, checks the picker closes and reopens the chamber
with neither draft applied. At `TG_PANEL`, select Interplanetary in the two-planet
test only.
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
