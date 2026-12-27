# Spec Delta

## ADDED Requirements

### Requirement: Single four-tile-square brigade arm
The unified Brigade arm SHALL occupy a 4×4 footprint, with 6-tile building and 12-tile peer reach measured from the pivot. Only that arm SHALL exist as brigade equipment. The old automatic arm, station and junction, their stock, recipes, controls and automatic links SHALL NOT be available, even hidden. Affected saves and plans require a documented backup, drain and rebuild rather than automatic conversion.

#### Scenario: Place and wire the larger base
- **WHEN** a player or robot places, rotates, mirrors or repairs the arm beside occupied tiles, a diagonal peer and a nearby machine
- **THEN** the footprint, selection, working hardware, wire terminals and obstruction cues agree, overlap is refused, and there is no pickup from under the base
- **AND** legal tile centers and pivots through the respective limits are reachable, just-outside targets are not, and an intervening base blocks only spans crossing its interior

#### Scenario: Build without old parts
- **WHEN** prototypes are inspected with either startup setting or an obsolete blueprint is imported
- **THEN** no retired machine or fallback connection appears; when enabled the current arm and ordinary chests support direct transfer, splitting and merging by explicit selection alone
- **AND** an inserter can feed a single item followed by incompatible stock into the chest and retrieve separate deliveries downstream, but cannot access a suspended bucket

#### Scenario: Reconfigure a busy fork
- **WHEN** an output arm gates off during a paid exchange, then the remaining chest fills and is drained
- **THEN** the paid exchange settles once, subsequent choices skip unavailable peers, partial loads stay owned, and eligible branches resume fair service without branch-specific gates or automatic discovery

### Requirement: One bucket per demand decision
An arm SHALL use current vanilla inserter demand for a recipe ingredient at one-hop destination selection, booking and contact. Account for recipe, quality and effective speed. When wanted, offer the actual remaining bucket once, up to 30 items within native limits, not the numeric deficit or researched inserter hand size. Storage, peer transfers and fluids retain their own rules.

#### Scenario: Enough stock despite physical room
- **WHEN** a cable assembler is at its vanilla threshold and is the only destination for copper plates
- **THEN** the arm keeps the link but starts no futile pickup or delivery and spends no energy; below threshold one accepted bucket can overshoot, and the next decision sees that stock immediately

#### Scenario: Lose demand before contact
- **WHEN** another bucket or crate satisfies the recipe during a paid swing, including across reload
- **THEN** the arm moves no items to that slot, keeps its load and turn, and neither refunds nor repeats the payment; later useful delivery moves only what physically fits

### Requirement: Immediate arm settings and wired controls
The arm SHALL apply completed filters and settings immediately without Apply. The vanilla-style circuit panel and its effects SHALL require a real external connection, not research, power or a ghost. Losing the final wire SHALL restore manual filters and suspend the gate while retaining saved choices.

#### Scenario: Reconnect while selecting
- **WHEN** an arm loses its final external wire during targeting, then reconnects to a silent network
- **THEN** manual behavior applies during the gap, the returning panel matches actual connectivity, and the saved gate and circuit filters use zero signals, not stale ones
- **AND** edits from another player cannot be overwritten by returning from targeting; incomplete fields do not change accepted controls

## MODIFIED Requirements

### Requirement: Directed overhead connections
Arms SHALL use only explicit, directed, same-force and same-surface peer connections at any nonzero distance up to 12 tiles between pivots, including diagonals. A delivery and the reciprocal pickup SHALL describe one connection.

#### Scenario: Interrupt a long reach
- **WHEN** a third arm is built halfway along an explicit twelve-tile link before contact
- **THEN** the original pair cannot exchange through it, even if the nearer pedestal cannot receive
- **AND** removing it restores the original connection if both ends remain compatible, without adding a route through it

#### Scenario: Cross a busy corridor
- **WHEN** explicitly connected arms stand on valid ground with belts, pipes, ground rails, a cliff or a narrow water gap between them
- **THEN** the handoff crosses that span without changing the intervening terrain, track or other logistics

#### Scenario: Reject invalid neighbors
- **WHEN** a candidate is beyond reach, on another force or surface, unselected, a ghost or the arm itself
- **THEN** no load passes over that connection

#### Scenario: Correct a conflicting layout
- **WHEN** two explicitly selected sources offer to one free receiving arm and another arm blocks one span
- **THEN** only the obstructed link raises a native obstruction alert and stops; after clearance both sources can take turns without a conflict alert

#### Scenario: Read a line without overlays
- **WHEN** a player watches an unselected line outside Alt-mode
- **THEN** the pivot, moving arm and open or loaded bucket show transfer direction and cargo without permanent arrows or text
- **AND** Alt-mode reveals connected spans and compact role or fault cues, with localized detail on inspection rather than repeated captions

#### Scenario: Make and break a connection from either end
- **WHEN** a player selects a delivery from A to B or a pickup on B from A at a legal off-axis spacing
- **THEN** both views show one directed connection, not a return route; removing it from either end removes both views and stops new bookings
- **AND** a fresh neighbor at 6 or 12 tiles never joins by proximity, clearing or rotation; two selected inputs take turns without a conflict alert

#### Scenario: Remember an absent target
- **WHEN** a selected building or peer is mined, a target is selected as a ghost or one end is built first
- **THEN** the surviving connection remembers its position and direction but cannot transfer through absence, an incompatible replacement or a ghost
- **AND** a compatible rebuild restores service automatically with a fresh booking unless the player removed the connection while it was absent

### Requirement: Removal and repair
Removing or invalidating a participant SHALL release its partner and prevent stale transfers to replacements. Player, robot and applicable platform mining SHALL recover the removed machine's actual contents once. Destruction SHALL leave any undelivered cargo recoverable.

#### Scenario: Remove either partner around contact
- **WHEN** either participant is mined before or after coupling
- **THEN** the load is returned through mining only if the removed participant owns it, otherwise the survivor keeps it; ordinary chests retain their own stock

#### Scenario: Interrupt and rebuild
- **WHEN** a machine is rotated away from its booked target, marked for deconstruction or removed during motion
- **THEN** no stale handoff completes and transfers resume from current ownership only after a valid reconnection (including a newly cleared twelve-tile link) or cancellation of deconstruction

#### Scenario: No safe salvage position
- **WHEN** destruction leaves no safe place for the remaining items
- **THEN** the force is notified of the location, cargo survives reload and becomes recoverable once space clears even if the brigade is disabled

### Requirement: Blueprint and robot construction
Blueprints SHALL preserve explicit relative contacts, directions, manual filters and mode, both circuit controls and included wires. They SHALL NOT copy cargo, energy, live signals, active handoffs or routing history. Construction robots SHALL build working machines in any placement order.

#### Scenario: Rebuild a working fork
- **WHEN** robots build an explicit wired fork with a corner, two receiving arms and external chests
- **THEN** the new machines start empty, respect transformed ports, filters, points and wiring after rotation or mirroring, and operate independently once powered and supplied

#### Scenario: Build a fresh configured route
- **WHEN** robots build a rotated or mirrored plan of connected arms, multiple building targets, a missing peer and a wired arm in either order
- **THEN** points and reciprocal links transform once, settings and included wiring survive, and empty copies operate with their own power, inputs and signals without changing the original
- **AND** a deliberately disconnected arm stays disconnected; settings paste, cloning and ghost repair preserve relative configuration without duplicating live cargo or leaving stale peer links

### Requirement: Reload and independent suspension
A save SHALL retain actual cargo ownership, paid progress, reset timing and routing turns. Disabling only the brigade SHALL halt exchanges and keep cargo accessible without requiring re-enablement. Re-enabling SHALL resume from remaining contents without replaying canceled work.

#### Scenario: Cold reload around coupling
- **WHEN** a save is reopened before contact, after contact, during reset or while blocked
- **THEN** the next owner, debit count, next pickup and delivery turns and eventual delivered quantities match an uninterrupted run with the same inputs

#### Scenario: Disable a populated factory
- **WHEN** a copied save with buffered cargo and active exchanges is loaded with the brigade disabled
- **THEN** no further handoffs occur, external chests stay usable, buckets can be recovered by mining and unrelated transport continues
- **AND** re-enabling restores researched operation without restoring recovered items or charging for canceled work again

### Requirement: Distinct brigade equipment icons
The craftable arm SHALL show a complete diagonal boom and hanging bucket in inventory, crafting and entity tooltips. Silhouettes SHALL be legible without relying on color or text.

#### Scenario: Choose equipment before placement
- **WHEN** a player examines the arm at ordinary inventory size and inspects crafting, research and entity tooltips
- **THEN** the arm shows a diagonal boom and hanging bucket
- **AND** the same role is recognizable across views without confusing the inventory icon with either research composition

#### Scenario: Place the selected equipment
- **WHEN** the player or construction robots build a configured arm line with ordinary storage
- **THEN** the placed machinery matches the arm icon and its connections and loaded and empty exchanges remain recognizable; the unlock offers only the arm

### Requirement: Independent direct crane contacts
An arm SHALL support multiple explicit pickups and deliveries at selected tile centers within 6 tiles of its pivot, including diagonals, alongside peer connections without a station. Selection and service SHALL use live port capability, not entity type, for storage, product outputs and ingredient inputs. Respect force, surface, authorization, clearance, direction and capacity.

#### Scenario: Reach two machines
- **WHEN** the player selects a diagonal machine output and a legal recipe input within reach, with nonblocking buildings under the swing
- **THEN** the powered arm visibly reaches those tiles, takes at most 30 compatible items within native limits and supplies only the chosen input, repeating without a relay
- **AND** out-of-range points, its own footprint, ambiguous or stale contacts, ghosts, marked or foreign buildings and incompatible inventories cause no transfer

#### Scenario: Connect a direct end to a relay
- **WHEN** a selected source feeds a peer line ending at a selected building, or either direct setting is cleared
- **THEN** clearing removes only that selection, unrelated links remain, no building or peer joins implicitly and unrelated explicit routes retain their timing
- **AND** a direct stroke needs the arm's normal energy and time, no debit from the building, and no new stroke while blocked without useful work

#### Scenario: Destination changes during a swing
- **WHEN** the recipe, target identity, usable space or settings change after departure
- **THEN** only an actual compatible acceptance by the intended live endpoint counts, a partial transfer retains its remainder and no replacement receives a stale delivery
- **AND** a save during the swing or after acceptance resumes with one owner, one payment and no replay

#### Scenario: Serve a compatible building not listed by type
- **WHEN** a player selects ordinary, logistic, infinity, linked or compatible modded storage or a working machine at a valid tile
- **THEN** selection and operation agree about available port roles; a temporarily empty or full endpoint remains selectable but pays for no futile new swing
- **AND** legal deposits and removals preserve native metadata and shared inventory counts; neither an overlapping character nor an unrelated helper becomes a contact

#### Scenario: Protect other inventory roles
- **WHEN** another inventory has the same numeric position as a storage or machine slot, automation is forbidden in one direction, or a target becomes inoperable during a swing
- **THEN** the arm never touches personal stock, private freight, modules or fuel, takes no ingredients, never fills a product slot and respects each automation prohibition separately
- **AND** restoring a legal port allows a new booking without replaying the refused swing

### Requirement: Universal item and liquid buckets
Each bucket SHALL carry at most 30 compatible items within the native stack limit or up to 75 units of one fluid. The same arm acting alone, relaying, splitting or merging SHALL handle successive loads of either kind without barrels or specialization. Direct ends SHALL use port capabilities, not entity types: draw only from storage or outputs and pour only into compatible storage or inputs. Manual recovery SHALL require compatible storage.

#### Scenario: Alternate kinds across a shared line
- **WHEN** a source continuously offers both products and a filtered line has suitable receiving buildings
- **THEN** neither kind starves, each physically traverses every handoff, the visible bucket distinguishes solids, liquid and empty state, and no item is manufactured to represent the fluid
- **AND** only a compatible output is drained, never a recipe ingredient, and the same bucket can carry solids after emptying

#### Scenario: Preserve heat and quantity
- **WHEN** a hot batch reaches a wrong-fluid, temperature-incompatible, full or partially available input
- **THEN** refusal leaves the destination and load unchanged, partial acceptance transfers only what fits, remaining fluid retains its temperature and accepted contents mix under normal rules
- **AND** repeated partial acceptance and cold reload conserve amount and thermal content within native precision

#### Scenario: Recover a suspended fluid load
- **WHEN** a contact fails, the line loses power, a participant is mined or destroyed on either side of coupling, or the method is switched off mid-transfer
- **THEN** exactly one owner retains the liquid or provides visible, force-local recovery into compatible storage even without power, free site space or re-enablement
- **AND** a partial recovery, reload and reactivation cannot replay a pour, duplicate a payment or retire the remaining liquid

#### Scenario: Losing a fluid provider or clearing a surface
- **WHEN** a mod that defines a carried fluid is removed and the save is reopened
- **THEN** the batch remains in custody without a pour, including if the arm is mined; restoring the fluid allows the original amount and temperature to be delivered or recovered once
- **AND** clearing or deleting the surface removes its recovery records without accessing destroyed buckets or affecting other surfaces

#### Scenario: Identify a real storage port
- **WHEN** a compatible modded storage building, ordinary pipe, unverified mixed-direction port and a machine with filtered inputs and outputs are considered for direct contact or recovery
- **THEN** verified storage works in both directions and for authorized recovery; a mere fluid connection or uncertain role is not storage, and machines accept only legal direct operations for the current recipe
- **AND** a changed port, recipe, filter or temperature constraint at contact cannot divert, discard or duplicate the load; a partial recovery retains the exact balance for a reachable authorized retry

### Requirement: Capability checks across the brigade lifecycle
Direct contact selection SHALL preserve relative blueprint positions and existing circuit routing without copying live ownership. Capability checks SHALL be local to selection, endpoint demand, contact or recovery, never a recurring scan of all buildings or sleeping relays.

#### Scenario: Rebuild and interrupt a mixed route
- **WHEN** robots rebuild a rotated or mirrored plan beside different eligible storage and an explicit fork with a wired receiving arm, then a booked target is marked, replaced or disabled across a reload
- **THEN** only the selected live ports and allowed branch receive new loads, the replacement cannot inherit an old swing, and any outstanding batch remains with one owner
- **AND** disabling the brigade suspends transfer without preventing recovery or stopping flumes; re-enabling permits a safe retry

#### Scenario: Compare idle and active contacts
- **WHEN** a matched factory is measured with the brigade disabled, unbuilt, built idle and operating against storage and machines
- **THEN** unbuilt and idle cost stays within baseline variation and active contacts maintain the normal stroke cadence without polling unrelated entities

### Requirement: World selection and placement reach
A player SHALL configure new arms through an inserter-style window and world targeting, not a tile grid. The view SHALL show selected connections and distinguish pickup from delivery without relying on color. Only authorized edits SHALL alter the route.

#### Scenario: Choose several targets in one session
- **WHEN** a player opens an arm with an empty cursor and picks Add pickup or Add delivery
- **THEN** the panel hides, the world distinguishes eligible building tiles within 6 and peer pivots within 12, and the player can toggle multiple targets, including ghosts, with a preview of blocked paths and their blockers
- **AND** each valid click immediately updates the intended connection at both participating arms once, without weighting duplicates; Escape returns to the same window with committed changes intact and no Apply or discard step

#### Scenario: Lose access while selecting
- **WHEN** the arm disappears, permission or reach is lost, the player leaves or changes surface or force, or another player edits a participant
- **THEN** stale edits cannot overwrite either endpoint; targeting and guides clear without losing the player's cursor contents, trapping focus or changing unrelated controls

#### Scenario: Place a building beside working arms
- **WHEN** a player holds another building or its ghost for placement near installed arms with Alt off
- **THEN** the player sees nearby six-tile working radii and distinct configured pickup and delivery cues, with a separate twelve-tile peer reach when placing arms
- **AND** cues update as the player moves, do not leak to other players and disappear on clearing the cursor; ordinary play has no permanent route arrows or floating text

### Requirement: Arm-wide filters and circuit control
A new arm SHALL offer global manual item and fluid filters with allowlist or denylist, independent circuit Set filters and whole-arm Enable/disable controls only while externally connected by red or green wire. Filters govern pickup and peer receipt. New connections SHALL NOT have individual filters, gates or priorities. No signal controls bucket size or publishes held contents.

#### Scenario: Use manual filters without wires
- **WHEN** a player turns Use filters off, then tests an allowlist and a denylist with items and fluids
- **THEN** off accepts all otherwise compatible cargo, allow accepts matches only and deny excludes matches only, including empty lists; no restriction permits an illegal port
- **AND** changing a filter cannot strand cargo already in the bucket or override a receiving arm's restrictions

#### Scenario: Substitute live filters
- **WHEN** a wired arm enables Set filters with or without a gate and red and green signals add, cancel or disappear
- **THEN** only item and fluid identities with positive combined values are allowed; virtual signals and nonpositive totals add nothing and an empty result permits no pickup
- **AND** turning it off restores the unchanged manual settings without affecting the gate; L and R have no special branch meaning on new arms

#### Scenario: Gate an entire arm
- **WHEN** a player on a wired arm enables comparison of a combined signal against a signal or signed constant, with missing values zero, and it becomes false
- **THEN** no new direct or peer stroke involving that arm starts or spends energy; cargo stays recoverable and unrelated arms continue
- **AND** a gate or filter change alone cannot revoke a paid stroke, and restoring permission or disabling the gate resumes eligible work without manual intervention or replay

## REMOVED Requirements

### Requirement: Inserter-served endpoints
**Reason**: Station buffers and reversible station modes are removed.
**Migration**: Use Single four-tile-square brigade arm with ordinary chests and external inserters.

### Requirement: Local distribution and branch gates
**Reason**: Specialized splitters, mergers, branch filters and L/R modes are removed.
**Migration**: Use Destination-aware round-robin with explicit peers and Arm-wide filters and circuit control on receiving arms.

### Requirement: Preserve established factories
**Reason**: Automatic equipment and the previous footprint are not supported upgrade targets.
**Migration**: Follow Single four-tile-square brigade arm. Restore the backup with the previous mod to empty old machines; rebuild without legacy roles. Reload and independent suspension still protects current layouts.
