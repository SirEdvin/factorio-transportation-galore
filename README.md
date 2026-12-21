# Transportation Galore

A Factorio 2.1 mod exploring new ways to move items, fluids and players.

## Mechanical bucket brigade

Research **Mechanical bucket brigade** with red and green science. Put the 2×2
pedestals on a powered grid, **six tiles from center to center** (four clear
tiles between footprints). Only the feet need ground. Swing over a belt, pipe,
ground railway, cliff or narrow stretch of water without moving it.

### Try a right-angle crossing

[Watch the 11-second in-game crossing](docs/brigade.gif)

Use the following centers relative to your first station. Point **all five
arrows east**, even the one at the end. Rotate with **R**. Hover over the last
station while it's empty and press **Ctrl+B** to change it to Unload. **Alt**
shows the modes and connected spans.

```text
(0,0) Load →   (6,0) Arm →   (12,0) Split →
                                    ↓ right branch
                             (12,6) Arm →    (18,6) Unload →
```

Feed the first chest with an inserter. Try 60 iron plates. The first 30 go
over the crossing, turn right at the junction, then turn east at the arm.
Take plates out of the last chest with another inserter. To see backpressure,
fill the output chest with copper first. The last two buckets wait with 30
plates each; make room and both loads arrive without touching the arms.

* A station loads forward or unloads from behind. A bucket takes the first
  available stack, up to 30 compatible items and never above the item's stack
  size. Partial loads depart too. The chest is accessible; the bucket isn't.
* An ordinary arm sends forward and takes **one** rear or side input. If two
  arrows feed it, remove one or use a junction. Opposing arrows don't link.
* **Ctrl+B** also reverses an empty, idle junction. Split takes from behind and
  alternates left/right; Merge takes from the sides and sends forward. Sides
  are relative to the arrow. A positive virtual **L** or **R** (red + green)
  closes that splitter exit for new strokes. Zero or negative opens it.
* Each neighbor spends 10 kJ to start. A paid exchange finishes even if power
  fails. The empty bucket comes back at the same contact. No extra bucket item
  or return belt is needed. A loop with no empty buckets stalls.
* To break a jam, drain a station or mine a loaded machine. Blueprint the
  layout and wires, not the cargo. Disabling **Mechanical bucket brigade** in
  startup settings stops new work and hides the unlocks. Extract the chests
  and mine the machines to recover cargo even while disabled. If a wreck has
  nowhere safe to drop cargo, clear ground near the reported location. Save a
  backup before removing the mod itself; that also removes its prototypes.

### A straight 48-tile line

Place stations at 0 and 48 with seven arms at 6, 12, 18, 24, 30, 36 and 42.
Face all nine forward; set the last to Unload. With full batches, existing
power coverage and continuous feed and extraction, the design rate is 30
plates per three 40-tick beats (receive, send, reset): **15 plates/s** at 60
ticks/s. That's one unstacked yellow belt, not a measured benchmark. The line
costs 68 iron and 3 copper versus 72 iron for 48 belts. Eight exchanges use
160 kJ per load, or 80 kW at that rate. Belts need no power and win on short
runs; smaller stacks, sparse feed or contention reduce brigade throughput.

## Railway postal service

[Watch the mail catch, missed delivery and return trip](docs/postal.gif)

Supply a wall without adding a stop to your ore shuttle. Research **Railway
postal service** after automated rail transportation (50 red and green packs).
Upgrade a cargo wagon with two steel plates and two electronic circuits. Its
normal freight space stays available to inserters and train wait conditions.
The four dark pockets on the roof are for mail only.

1. Use the **Postal routes and addresses** shortcut. On the shuttle's surface,
   type `Wall` and click **Add address**. Type `Perimeter`, click **Add route**,
   tick **Serve** beside Wall and **Save coverage**. Use **Edit stops** to
   change coverage for every wagon assigned to a route. This never edits a
   train schedule. Names and assignments belong to your force and surface.
2. Replace one empty wagon with a **Postal cargo wagon**. Open it, select
   Perimeter and **Apply**. Each wagon chooses independently. A route permits
   pickup; it doesn't check that the train will visit the wall.
3. Power two **Postal stations** beside a straight east–west railway. For
   example, with rail centers at `(-5,1)` and `(5,1)`, put both stations south
   of the track at `(-5,4)` and `(5,4)`. Rotate **before** placing so the
   turquoise marker points north onto the rail center, three tiles away.
   Only one fork can claim a point per layer. For overlapping tracks, choose
   elevated placement in the manager first, or switch layers at the station.
4. Open the first station, choose **Send → Wall** and **Apply**. Set the other
   to **Receive → Wall**, optionally filter for firearm magazines, and apply.
   Feed eight magazines to the sender with an inserter before the train
   passes. Put a copper plate in the receiver to block the first pass. Take
   it out after the wagon clears the fork. The stack comes back on the next
   pass. Drain the receiver with an inserter to keep the service running.

Each fork exchanges **one whole stack per moving passage**, in either
direction. It needs about a second of powered recovery (30 kJ at 30 kW).
Low power slows the return. A positive virtual red signal on the two wires
combined blocks a catch; optionally require positive green as well. A miss
is final until the wagon clears the fork and passes again. A receiver must
be empty, even if it holds the right item. Multiple receivers can share Wall.

Missing receivers or lost coverage raise a map warning. Mail stays aboard
and continues to spoil. Restore coverage or open the wagon within reach,
**Refresh** and **Retrieve** into a free inventory slot. Renaming an address
keeps its mail; changing one station's address doesn't redirect existing mail.
Blueprints carry settings and route definitions, not mail. Conflicting routes
import under a numbered name. Mining recovers cargo; if a wreck can't spill,
clear ground near the reported position for an automatic retry.

Turn off **Railway postal service** in startup settings to stop crafting,
catches and alerts. Freight, manual retrieval and mining remain available.
Re-enable to resume service. Back up the save before removing the mod itself.

## Local testing

Run `python3 -B tools/build.py` and place the resulting versioned ZIP in a
test profile's `mods/` directory. Enable **Transportation Galore**.

`python3 -B tools/smoke.py` builds the same ZIP and runs the crossing above
in isolated base and Space Age directories with Factorio 2.1.25. It expects
`~/.local/share/factorio-engines/2.1.25/headless/bin/x64/factorio` and its
matching bundled data. Override the directory containing `headless/` with
`--engines PATH`. The runner prints the scratch path and ZIP hash; it starts
a loopback-only server to save before contact, then opens the save in a new
process, checks every bucket and releases the jam. No player saves are used.
With a graphical installation under `base/`, add `--demo` to capture the
same scene without the reload. Close the client after delivery.

For the postal shuttle run `python3 -B tools/smoke.py tests/postal.lua`.
The fixture revives configured ghosts, seeds the slots, drives the mixed
train and saves after the blocked pass. It checks all eight magazines,
the partial magazine's remaining rounds and both wagons' ore through the
return trip. Add `--demo` for the same scene in the base client. Regenerate
the postal artwork with `blender -b --python-exit-code 1 -P art/postal/model.py -- "$frames"`
and `python3 art/postal/pack.py "$frames"` using an empty temporary directory.

The editable [Blender source](art/brigade/model.py) is outside the mod. To
regenerate the sprites and sounds with Blender 4, Pillow and ffmpeg:

```sh
frames=$(mktemp -d)
blender -b --python-exit-code 1 -P art/brigade/model.py -- "$frames" ewns
python3 art/brigade/pack.py "$frames" ewns
```

## License

[MIT](LICENSE) © 2026 SirEdvin.
