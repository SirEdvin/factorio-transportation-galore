# Design

## Context

The special wagon is a copy of the vanilla cargo wagon. Its four stacks already live in a separate native container (`tg-postal-rack`), with addresses recorded by slot. `control.lua` creates this state on wagon construction, `track.lua` searches by wagon name, and `gui.lua` anchors to a container. Those assumptions, not the stack transfer, prevent retrofits. The existing smoke scene also creates its wagon by reviving a tagged ghost.

## Goals / Non-Goals

**Goals:** Change how a vehicle acquires and loses a rack. Keep the existing private inventory, crossing logic, shared routes and recovery paths. The original vehicle remains the same entity.

**Non-Goals:** No equipment grids, new vehicle variants, train-wide rack inventory, bulk fitting tool, robot work orders, vehicle route templates or support promise for third-party shapes. No changes to how stations decide when to catch.

## Decisions

### Bind a paid item to one live vehicle

Use a distinct `tg-postal-rack-kit` item, not the private container as a placeable. First test a craftable, inventory-backed selection tool filtered to the three supported vehicles. Use the completed selection, not best-effort preselection. Compose with the cargo-biter link handler rather than replacing it. The existing cursor-only link tool does not prove that a paid, reusable item works.

Gate the approach on an ordinary click without dragging in the 2.1.25 client. If the selection tool fails, try a normal held item with a build-linked input only if it preserves the identical gesture, does not also perform a vanilla action and passes the same tests. Ship one path. Stop for review if neither works; do not substitute a GUI install button.

At commitment check one unambiguous live target, supported prototype, force, physical surface, reach, permissions, operability, zero speed, deconstruction state, enabled service, matching cursor item and no existing attachment. Prepare an empty private container, consume one held item of the actual quality and bind the node synchronously. Undo incomplete preparation on refusal. Reject ghost cursors and stale or duplicate requests. A vehicle build event alone never pays for a rack.

### Reuse the vehicle node and crossing window

Keep `storage.postal.nodes[unit_number]` as the lookup; train IDs change on recoupling. Keep item quality on the attachment independently of host quality. Count only installed racks in the existing wake condition. Change the occupied-arm search to eligible vehicle names including retained legacy bodies, then check for a live rack before sampling or posing. Do not iterate the world's trains or register every vehicle on build.

Keep the rail and collision-layer checks, passage latch, charge recovery and `cargo.exchange` stack swap. The private native container must remain: the earlier postal trial recorded a missed egg hatch with a script inventory. Keep spoil deadlines and recovery even while ordinary exchanges are disabled. On detach invalidate nearby observations and views, clear warnings, route counts, registration and art, then reevaluate listeners. Reject stale actions by live node identity as well as slot revision: the same vehicle may already have a different rack.

### Open and remove without replacing native controls

Prove the existing relative panel on cargo wagons and test the actual GUI and target reported for locomotives and fluid wagons. Use a matching native anchor when possible. If a host lacks an unambiguous anchor, try a small vehicle-specific companion panel tied to opening and closing that exact vehicle. Both paths must show the correct rack even on a train with two locomotives, leave schedules and fuel usable and close on target changes. Stop for review if this cannot be demonstrated.

Reuse existing route selection, inspection and retrieve-only actions. Remove only after rechecking the stopped host, access, four actual empty stacks and room for one same-quality kit. Return it once before clearing the attachment in the same handler. Do not embed routes in the item. On mining, robot deconstruction or death use the existing single removal path and recovery buffer/spill retry for mail and kit; reserve separate recovery space for the kit when all four slots are occupied. A delayed destruction callback must not refund twice. Never manufacture a kit for a bare host.

### Keep station blueprints; cut only the vehicle path

Guard the postal blueprint writer and build-time tag reader by station identity. Do not remove `network.lua`'s route serialization wholesale: force merges use it to move live assignments. Ignore stale vehicle tags, including old imports and ghost revivals. Do not make a clone carry an attachment or duplicate a hidden container. Keep unrelated methods' event filters and blueprint callbacks intact. Replace the tagged-wagon setup in `tests/postal.lua` with a fixture that exercises the same attachment and assignment logic; keep proof of the real input separate in the client. No shipped test interface.

### Visual fit and cost

Retain the steel pockets and canvas bags in `display.lua` as oriented sprites, not a second moving entity. Tune the mount to the cargo roof, tank spine and locomotive body without obscuring the cab, exhaust or tank fittings. Align the catch pocket with the arm on both axes and layers. Use the existing Blender sources under `art/postal/` for any changes and a rack rather than a wagon for the item and warning icon. Show occupancy without labels; keep route details in the panel. Require approval of uncaptioned idle and working client views before integration.

Keep 50 red and green packs each after automated rail transportation: a scheduled shuttle is enough infrastructure. Start the kit at two steel plates and two electronic circuits, the existing upgrade minus the wagon. Each station still costs one inserter, two steel, two gears and two circuits. Two stations plus one kit cost six steel, six gears, eight circuits and two iron plates after expanding the inserters.

Worked estimate, not a measurement: send eight magazines in one stack 100 tiles once per minute on an existing oil train. One pickup and one delivery cost 2 x 30 kJ = 60 kJ of recovery per minute, excluding idle and supply overhead. The present drive declares zero drain; do not count the old draft's proposed idle load as measured. With the earlier postal design's baseline robot assumptions (one magazine per flight, no payload upgrades), ten robots can ideally make about 8.69 round trips/minute. Eight round trips cost 8 x 200 x (5 + 0.05 / 0.05) kJ = 9.6 MJ, plus 3 x 50 kW x 60 s = 9 MJ for three dedicated ports. That alternative also needs two logistics chests. Existing ports reduce the difference. Exclude common inserters and already scheduled rail service; a dedicated train would invalidate the comparison. The lower incremental price buys no dispatch guarantee: a missed catch waits a full pass.

## Risks / Trade-offs

- More local candidates → filter by installed identity before sampling; benchmark unrelated traffic and verify delivery counts alongside update time.
- Inaccessible controls or double charges → gate on real clicks, native windows and two-player contention, not fabricated event tables alone.
- Two open drafts claim the same unpublished capability → reconcile before sync. This change replaces the wagon unlock, carrier scope and vehicle blueprint rules, not station or cargo protections. Do not archive the original over this one.

## Migration Plan

1. Back up the previous save and package. Prefer retaining the old entity as a hidden compatibility body rather than replacing a coupled vehicle. Retire its crafting unlock, not the prototypes needed to load old saves. Keep existing nodes, stacks, assignment, crossing history and vehicle identity; add missing kit quality once using the old wagon's quality. Refresh recipe availability for researched forces. Never grant a rack just because a body has the old name.
2. A legacy body without an attachment is ordinary cargo stock. Mining it yields the cargo wagon, not a new bundled postal wagon; refund an installed kit through the same removal path only. For unplaced legacy items, preserve a one-time exchange of a real old item for a cargo wagon and loose kit of matching quality, never an automatic installation. Verify the exchange preserves stored vehicle data and cannot be triggered by blueprint tags. Stop for review if parity fails rather than discarding old items or replacing live trains.
3. Test upgrade, second reload, disabled recovery and re-enable on isolated copies. Roll back with the original package and pre-upgrade save together, not by stripping prototypes from a converted save.
