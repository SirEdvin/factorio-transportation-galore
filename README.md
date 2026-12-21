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

The editable [Blender source](art/brigade/model.py) is outside the mod. To
regenerate the sprites and sounds with Blender 4, Pillow and ffmpeg:

```sh
frames=$(mktemp -d)
blender -b --python-exit-code 1 -P art/brigade/model.py -- "$frames" ewns
python3 art/brigade/pack.py "$frames" ewns
```

## License

[MIT](LICENSE) © 2026 SirEdvin.
