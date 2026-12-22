# Design

## Context

The checkout has a base-only Factorio 2.1 manifest and no playable method, Lua entry points or test runner. See `proposal.md` for the use case. Keep flume prototypes, runtime, locale and graphics together under `transportation-galore/`, with thin settings, data and control entry points and `tg-` names. No framework or new dependency.

Canal Belts illustrates the visual vocabulary; Pneumatic Tube Transport illustrates directional routing. Borrow neither assets nor code. The deciding difference is that the player must build a route home for both the water and the crates.

## Goals / Non-Goals

**Goals:** Make the simplest working loop easy to read, let a second consumer share the same water and fleet, and keep congestion local until a queue physically reaches a junction.

**Non-Goals:** Pressure or elevation simulation, multiple cooperating pumps, water consumption per delivery, programmable destinations, crate tiers, custom configuration panels, passenger or fluid freight, and changes to vanilla logistics.

## Decisions

### Prime sections, not a second pipe network

Use a water-only vanilla pipe inlet and electrical supply at the pump. The pipe delivers quantity, not direction: vanilla fluid segments share contents rather than exposing a local current (Wube, Friday Facts 416). A flume has oriented ports. Ordinary one-tile channels turn automatically from a compatible neighbor and can merge two approaches; only a sluice splits. A covered entrance pairs with the nearest free aligned exit in range (initially four intervening tiles); reserve its whole length, not a teleport. Never connect by proximity alone.

On construction, rotation, removal or pairing changes, invalidate affected adjacent components, including both halves of a split. Use filtered events where available. Group by force and surface and count pumps ignoring direction. With exactly one pump, intersect forward reachability from its outlet with reverse reachability from its intake. Treat the pump as the boundary, not a shortcut. Only those routes can fill. Repeat the two walks over filled sections when a fill completes to establish current; a half-filled new branch cannot starve the original loop. Power gates the result without rebuilding topology. Gate settings change crate admission only.

Charge a fixed volume per tile of travel, including covered distance. Keep fill on each physical section, not in a copied network total. Credit only water actually withdrawn, in stable order, preserving partial fills. Remove fill with its section; re-pairing discards only the old covered span. No refunds into pipes. No hydraulic work per tile in steady state. Start with one constant pump draw while circulating, not an energy tariff per crate or length. Test actual electrical draw with the water supply disconnected: a native pump stalled on a full fluid output is not proof of paid circulation.

### One carrier, one owner

First test native transport lines with inventory-bearing items on a short loop. A belt reskin is insufficient: require one isolated stream, correct spacing, stops and bends, no loose-item access or ordinary belt connections, recoverable stack identity, controllable gates and a readable crate. If the engine cannot deliver those together, use a small ordered queue per stretch between decisions with distance along the stretch, a native inventory holding the actual crate and payload, and a moving visual. Test the same contract before expanding either approach; ship one backend, not both. The 2.1.28 API documents `LuaTransportLine`, `LuaItemStack.transfer_stack`, `LuaEntity.get_signal` and `LuaGameScript.create_inventory`; those interfaces do not establish the needed behavior in the engine.

A loader accepts empty crate items and ordinary cargo through native inventory slots. Prefer a returning empty, otherwise take one stored crate only with a ready batch and space to launch. Pass through an arriving empty if no cargo waits. Skip crate items as freight. Take from the first eligible slot, never manufacture a generic stack from a count. A collector serves the first loaded crate, accepts only what fits, then releases the empty once the exit clears. A return loader can now use it. No address map or hidden overflow buffer. Do not inject a new crate into the last free circulation space; allow existing crates to advance into vacated space so a full train can still move.

Read actual residual stacks after each transfer, not just success flags. On refusal retain ownership and retry only what remains. Keep native state including the crate's own quality. Compare aging and spoil effects against a normal inventory in both modes; refuse unrepresentable payloads at the source with a localized reason rather than round-tripping incomplete metadata. No extra cargo copy in animation or blueprint data.

### Decide at the junction

At admission, read the sum of red and green virtual S. Mark straight with `+` and side with `-` relative to the gate. Zero chooses the next available output; forced traffic waits for the selected exit. After a successful passage prefer the opposite exit next. Merges use the same successful-turn rule on inputs. Break simultaneous ties by local port order, not build order. Save the turn. No signal polling along the route or advance reservations that survive a signal change.

### Pay only for work that exists

Use native animation for repeating ripples and moving parts. Change their state on transitions. If scripted motion is necessary, advance moving crates only; put stopped queues to sleep behind their head. Wake on downstream space or topology changes. Where vanilla power, pipe input, inserter activity, collector capacity or circuit changes lack a suitable event, sample only the relevant pumps, waiting stations or blocked gate heads at a bounded cadence; recheck power before movement and signals at admission. Retire motion callbacks when drained and every periodic callback when no work or observation remains. No world scans, per-tile idle checks or repeated searches for traffic.

### Unlock and price the complete trip

Propose a red/green science technology after `logistics` and `fluid-handling`: bulk ore distribution now competes with splitters, and players know pumps and pipes. Use plates for troughs, gears for mechanisms, circuits for control and wood for buoyancy. No expansion ingredients. The following is a tuning example, not a measured rate or a fixed recipe contract.

Compare 100 tiles from loading to collection at 30 iron ore/s, with the return carrying no useful freight. At 4 tiles/s and a free-running pitch of 4 tiles, one 30-item batch/s is the ceiling. Allow queues to close up when stopped. Budget 100 out + 100 back + 4 for turns = 204 tiles of travel. At 51 seconds moving plus an assumed 1 second total station service, 52 crates are needed at one launch/s. Neither station can take more than one second per batch. Count only items actually unloaded after warm-up; smaller stacks, starvation and turns can reduce that rate.

| Construction input | Example recipe or basis | Iron plates | Copper plates | Wood |
| --- | --- | ---: | ---: | ---: |
| Two yellow runs | 200 belts, 1 plate + 1 gear per pair | 300 | 0 | 0 |
| Flume troughs including return and turns | 204 plates, one per tile | 204 | 0 | 0 |
| Flume pump | 4 pipes + 4 gears + 2 circuits | 14 | 3 | 0 |
| Loader and collector | Each 4 plates + 2 gears + 2 circuits | 20 | 6 | 0 |
| Crates | 1 wood + 1 plate per pair | 26 | 0 | 26 |
| Dedicated water supply | 1 offshore pump + 5 pipes | 12 | 0 | 0 |
| **Complete unbranched loop** | **No sluice required** | **276** | **9** | **26** |
| Optional sluice | 2 gears + 2 circuits | 6 | 3 | 0 |
| **Loop with one gate** | **Before adding branch length and another collector** | **282** | **12** | **26** |

Use base 2.1.28 recipes without productivity: gear = 2 iron, pipe = 1 iron, circuit = 1 iron + 1.5 copper. Compare at the same feed and drain boundaries with existing power nearby; exclude identical handling on both sides only. Charge any extra inserters, poles, branch runs, crossings and stations actually needed in the measured build. Price a covered pair from two channels plus plates for the cover. The loop pays extra wood, copper, power and land for flexible reuse; don't pretend these are iron. If it cannot sustain the example, reprice both layouts at measured equal delivery, including the actual fleet and service time, before choosing recipes.

### Visual language

Model original worn steel troughs with seams, foam streaks pointing downstream, banded wooden crates with a visible load marker, a rotating pump impeller, lifting arms and hinged gate paddles. Dry metal, still water and moving ripples must read differently. Stop crates but not ripples in a jam. Mark paired culvert mouths and show direction, reach and localized failure reasons on inspection. Keep editable Blender files outside the ZIP. Inspect bends, occlusion, all rotations and queues in the graphical client.

## Risks / Trade-offs

- Native belts can expose freight; private inventories can age differently → prove isolation, identity, spoil timing, visibility and retrieval before committing to a carrier. Stop for review if neither works.
- Damaged or full routes can immobilize a fleet → preserve positions and allow local recovery. Recover the old span before replacing a covered pair. Use mining returns or verified safe ground placement, never both for the same items. Retain any remainder in accessible recovery storage until taken; do not clear its last owner on failed placement.
- Silent input changes can strand a sleeping route → verify wake-up with real inserters, wire changes and power restoration, then compare idle time with repeated baseline runs. A pump per system limits layouts but avoids arbitration and pressure balancing.

## Migration Plan

Default `tg-enable-hydraulic-flumes` on. Initialize empty state for existing saves. Persist ownership, position, fill and turns; restore required subscriptions on load without mutating saved state there. Reconcile changed prototypes and settings during configuration change. While disabled keep item and entity definitions for recovery, suppress research and crafting access, stop circulation and transfers, and retain removal handling. Revalidate surviving paths when re-enabled; never recreate mined stock. Use a copied populated save to verify both transitions. For rollback to a version without these prototypes, restore the pre-change backup rather than loading a populated save without its owners.
