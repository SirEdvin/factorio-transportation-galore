# Proposal

## Why

A crane can already reach into a chest or a chemical plant, but feeding two machines still means crafting a separate fork and lining up fixed ports. Let players lay out the overhead route directly and let the receiving machines decide which loads fit.

## What Changes

- **BREAKING** for new builds: research unlocks one Brigade arm. Stop offering stations and junctions for crafting. Keep old saves, stock, plans, buffers, branch rules and paid transfers usable; no automatic conversion that discards contents.
- Choose multiple pickup and delivery points in the world, not a grid. Mix buildings within 6 tiles with arms within 12 in any direction. One edit connects both peers. Remember missing positions and plan against ghosts; never substitute a replacement mid-swing.
- Rotate sources and destinations independently after successful contacts. Look one hop ahead before picking up, so a full gear assembler need not stop copper reaching a cable assembler. No destination rules, priorities or network planner.
- Give the arm inserter-style global allow/deny filters, circuit **Set filters** and whole-arm **Enable/disable**. No branch controls on new arms.
- Show reach while placing other buildings. A big electric pole, substation or third arm across the straight path suspends that connection with a native alert. Keep other connections working and resume automatically when clear.
- Keep fixed 40/20-tick strokes and 30-item loads; raise the fluid limit from 50 to 75 units. The familiar exchange rhythm crosses a crowded factory without moving its belts. The researched 48-tile line targets one red belt at lower iron cost in exchange for power, setup and clearance. Belts win on short runs; pipes win for continuous bulk fluid.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `mechanical-bucket-brigade`: explicit world connections, fair local transfers, arm controls, clearance, capacity, construction and compatibility with existing routes.

## Impact

Affects brigade prototypes, settings, GUI, contact, routing, scheduling, rendering, recovery, blueprint and upgrade paths, English locale, examples, balance evidence and test fixtures. Keep existing research, startup switch and private buckets. No new dependency, transport method or flume behavior.

Apply and sync `improve-flumes-and-transfer-compatibility` first. Its brigade delta is still a draft at this base. Preserve its capability-based contact and recovery checks; this change supersedes its single-target and automatic peer fallback rules for new arms. Reconcile both overlapping requirements before sync, not by editing that change here. This PR carries planning only.
