# Design

## Context

The special wagon is a copy of the vanilla cargo wagon. Its four stacks already live in a separate native container (`tg-postal-rack`), with addresses recorded by slot. `control.lua` creates this state on wagon construction, `track.lua` searches by wagon name, and `gui.lua` anchors to a container. Those assumptions, not the stack transfer, prevent retrofits. The existing smoke scene also creates its wagon by reviving a tagged ghost.

## Goals / Non-Goals

**Goals:** Change how a vehicle acquires and loses a rack. Keep the existing private inventory, local rail checks, shared routes and recovery paths. The original vehicle remains the same entity.

**Non-Goals:** No equipment grids, new vehicle variants, train-wide rack inventory, bulk fitting tool, robot work orders, vehicle route templates or support promise for third-party shapes. No change to train speed, fuel use or routing to simulate impact.

## Decisions

### Bind a paid item to one live vehicle

Use a distinct `tg-postal-rack-kit` item, not the private container as a placeable. First test a craftable, inventory-backed selection tool filtered to the three supported vehicles. Use the completed selection, not best-effort preselection. Compose with the cargo-biter link handler rather than replacing it. The existing cursor-only link tool does not prove that a paid, reusable item works.

Gate the approach on an ordinary click without dragging in the 2.1.25 client. If the selection tool fails, try a normal held item with a build-linked input only if it preserves the identical gesture, does not also perform a vanilla action and passes the same tests. Ship one path. Stop for review if neither works; do not substitute a GUI install button.

At commitment check one unambiguous live target, supported prototype, force, physical surface, reach, permissions, operability, zero speed, deconstruction state, enabled service, matching cursor item and no existing attachment on that side. Prepare an empty private container, consume one held item of the actual quality and bind the node synchronously. Undo incomplete preparation on refusal. Reject ghost cursors and stale or duplicate requests. A vehicle build event alone never pays for a rack.

### Reuse the vehicle node and crossing window

Keep `storage.postal.nodes[unit_number]` as the lookup; train IDs change on recoupling. Project the click onto the vehicle’s local right vector. Reject the center line. Use the same projection from the carriage toward the station, never train velocity. Use one vehicle node and route, slots 1–2 on the right, 3–4 on the left. Retain each purchased side’s quality separately. Count only installed racks in the existing wake condition. Change the occupied-station search to eligible vehicle names, then check for a live rack before sampling or posing. Do not iterate the world's trains or register every vehicle on build.

A spring-loaded hook on a bolted post catches the pouch loop directly. The train supplies the motion; no electric helper or grid check. Compare successive positions against the facing hooks in travel order, not the carriage midpoint. Skip an unsuitable first hook, but latch a blocked attempt or completed passage until clearance. Keep the rail and collision-layer checks and the atomic `cargo.exchange` stack swap. Only a successful handoff starts a one-second spring reset; keep the countdown in the station and stop ticking when idle. Optional circuit gates still apply.

Keep cargo ownership independent of animation. The private native container must remain: the earlier postal trial recorded a missed egg hatch with a script inventory. Keep spoil deadlines and recovery even while ordinary exchanges are disabled. On detach invalidate nearby observations and views, clear warnings, route counts, registration and art, then reevaluate listeners. Reject stale actions by live node identity as well as slot revision: the same vehicle may already have a different rack.

### Open and remove without replacing native controls

Prove the existing relative panel on cargo wagons and test the actual GUI and target reported for locomotives and fluid wagons. Use a matching native anchor when possible. If a host lacks an unambiguous anchor, try a small vehicle-specific companion panel tied to opening and closing that exact vehicle. Both paths must show the correct rack even on a train with two locomotives, leave schedules and fuel usable and close on target changes. Stop for review if this cannot be demonstrated.

Reuse existing route selection, inspection and retrieve-only actions. Remove only after rechecking the stopped host, access, both slots on that side empty and room for one same-quality kit. Return it once, retaining the route and opposite slots until the last side is removed. Do not embed routes in the item. On mining, robot deconstruction or death use the existing single removal path and recovery buffer/spill retry for mail and kit; reserve separate recovery space for both kits when all four slots are occupied. A delayed destruction callback must not refund twice. Never manufacture a kit for a bare host.

### Keep station blueprints; cut only the vehicle path

Guard the postal blueprint writer and build-time tag reader by station identity. Do not remove `network.lua`'s route serialization wholesale: force merges use it to move live assignments. Ignore stale vehicle tags, including old imports and ghost revivals. Do not make a clone carry an attachment or duplicate a hidden container. Keep unrelated methods' event filters and blueprint callbacks intact. Replace the tagged-wagon setup in `tests/postal.lua` with a fixture that exercises the same attachment and assignment logic; keep proof of the real input separate in the client. No shipped test interface.

### Visual fit and cost

Replace the roof pans and gathered sacks with two steel hooks per side and a new reinforced canvas pouch with a hanging loop. Orient the brackets with the vehicle and keep the roof clear. Align the trackside hook with the facing loop on both axes and layers. Show the post folded clear when blocked, a short swing at receipt and a spring return, not a reaching gripper. Use the existing Blender sources under `art/postal/` for any changes and a rack rather than a wagon for the item and warning icon. Show occupancy without labels; keep route details in the panel. Require approval of uncaptioned idle and working client views before integration.

Keep 50 red and green packs each after automated rail transportation: a scheduled shuttle is enough infrastructure. Start the kit at two steel plates and two electronic circuits, the existing upgrade minus the wagon. Each station still costs one inserter, two steel, two gears and two circuits. Two stations plus one kit cost six steel, six gears, eight circuits and two iron plates after expanding the inserters.

Worked estimate, not a measurement: send eight magazines in one stack 100 tiles once per minute on an existing oil train. The mechanical posts use no electricity for pickup, delivery or reset. Account separately for the existing train and any powered inserters. With the earlier postal design's baseline robot assumptions (one magazine per flight, no payload upgrades), ten robots can ideally make about 8.69 round trips/minute. Eight round trips cost 8 x 200 x (5 + 0.05 / 0.05) kJ = 9.6 MJ, plus 3 x 50 kW x 60 s = 9 MJ for three dedicated ports. That alternative also needs two logistics chests. Existing ports reduce the difference. Exclude common inserters and already scheduled rail service; a dedicated train would invalidate the comparison. The lower incremental price buys no dispatch guarantee: a missed catch waits a full pass.

### Measured trip and update cost

Factorio 2.1.25 headless, seed 1. Each cell is the median whole update in ms/tick and the range of five separate 10,800-tick runs. The benchmark loaded the player ZIP after setup. The same two locomotives and fluid wagon carried 12,000 crude oil. The first three cases parked the train; the rest ran a two-stop automatic schedule with 1,309 ticks of waiting at each end. The two posts were 100 tiles apart, with one facing rack on the tank. The distant lines each added another independently scheduled, fitted oil train, not another pair of posts.

| Case | Base | Space Age |
| --- | --- | --- |
| Disabled, no units | 0.1046 (0.1016–0.1058) | 0.1170 (0.1129–0.1242) |
| Enabled, no units | 0.1055 (0.1043–0.1194) | 0.1189 (0.1140–0.1497) |
| Parked, two posts and one rack | 0.1172 (0.1130–0.1257) | 0.1372 (0.1303–0.1494) |
| Moving, no units | 0.1119 (0.1110–0.1154) | 0.1261 (0.1237–0.1264) |
| Active | 0.1244 (0.1201–0.1315) | 0.1434 (0.1383–0.1653) |
| Active, blocked outbound | 0.1232 (0.1152–0.1296) | 0.1435 (0.1344–0.1488) |
| Active, eight distant trains | 0.1319 (0.1306–0.1424) | 0.1423 (0.1332–0.1678) |
| Blocked outbound, eight distant trains | 0.1300 (0.1275–0.1331) | 0.1459 (0.1345–0.1844) |

Every active run delivered three stacks of eight in three minutes, including three misses followed by three reverse deliveries in each blocked run. Separate instrumented replays counted 995 hook samples and six track checks through tick 10,795 with or without the eight distant trains. The parked installation still checks approaches every fifth tick. Its median exceeded disabled by 0.0126 ms in base and 0.0202 ms in Space Age; these are whole-engine differences, not isolated Lua timings.

The two engines consumed 22.871 MJ of coal over three cycles, both with and without mail (7.624 MJ per cycle). No additional train fuel or post electricity was measured. The fixture fed and drained the slots directly, excluding inserters. Compare that incremental cost with the **estimated** 18.6 MJ per eight magazines for dedicated robots and ports above, not with a free dedicated railway.

## Risks / Trade-offs

- More local candidates → filter by installed identity before sampling; benchmark unrelated traffic and verify delivery counts alongside update time.
- Inaccessible controls or double charges → gate on real clicks, native windows and two-player contention, not fabricated event tables alone.
- Two open drafts claim the same unpublished capability → reconcile before sync. This change replaces the wagon unlock, carrier scope and vehicle blueprint rules and powered transfer, not cargo protections. Do not archive the original over this one.

## Save scope

No migration of unpublished prototypes or saves. Verify cold reload, disable and re-enable on saves made with side racks.
