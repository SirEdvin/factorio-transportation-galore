# mechanical-bucket-brigade Specification

## Purpose

Carry item batches over factory obstacles by exchanging suspended buckets between powered neighbors. The visible rhythm shows where a line has capacity and where it is backed up.

## Requirements

### Requirement: Independent availability
The brigade SHALL remain independently enabled by default in Factorio 2.1 base and Space Age. The existing automation and logistic science unlock SHALL offer just the Brigade arm for new construction. Neither a separate bucket item nor changes to unrelated logistics are required.

#### Scenario: Research in either content mode
- **WHEN** a force completes the brigade technology in an enabled game
- **THEN** it can craft the arm from base ingredients and configure transfers immediately; neither station nor junction is craftable, including for previously researched forces

#### Scenario: Disabled on a fresh game
- **WHEN** the brigade is disabled before map creation
- **THEN** no brigade research, crafting or transport is available and unrelated logistics remain usable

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

### Requirement: Reciprocal movement and visible rhythm
Each machine SHALL have one intrinsic bucket. A peer handoff SHALL exchange a loaded bucket for an empty one with exactly one neighbor on a shared beat. The sender SHALL spend the following beat resetting before receiving again. Independent pairs SHALL move concurrently without a line-wide barrier.

#### Scenario: Follow a loaded bucket
- **WHEN** a supplied chain runs through several free arms
- **THEN** each relay receives, passes and resets in sequence, loads advance at most one span per beat and empty buckets return at the same contacts
- **AND** articulated arms approach smoothly, visibly exchange distinguishable loaded and empty suspended buckets with a localized latch sound, and retract in a traveling wave without wrapping to the opposite pose at contact or return

#### Scenario: Compare sustained plate delivery
- **WHEN** the powered 48-tile five-arm line with direct chest endpoints is continuously supplied with stackable iron plates and drained after warm-up
- **THEN** it sustains 15 plates/s before the speed upgrade and 30 plates/s (one unstacked red belt) after it over complete cycles without counting empty returns or initial stock as extra deliveries

#### Scenario: Measure full and partial buckets
- **WHEN** a tank supplies 150 units to an unobstructed direct arm followed by a smaller remainder
- **THEN** two full 75-unit loads deliver the first 150 and the remaining amount travels without padding; visible fill reflects actual volume
- **AND** with continuous full supply and drainage over complete steady cycles, the direct arm delivers 37.5 units/s initially and 75 units/s researched

#### Scenario: Distance does not change the clock
- **WHEN** powered arms alternate short, diagonal and maximum spans and make direct contacts
- **THEN** each stroke lasts 40 ticks initially or 20 after research, including at the shortest reach; neither a diagonal nor a longer span changes the cost or reset
- **AND** each pivot participates in at most one stroke at once and the visible buckets meet at the selected contact

### Requirement: Powered strokes
Each participating arm SHALL pay 10 kJ per stroke, with no charge to an external building. Both peers SHALL have sufficient electricity before either pays. Waiting or losing contention SHALL cost no motion energy. Once funded, a stroke SHALL complete despite grid failure if the pair remains valid. Waiting for power SHALL NOT require manual resynchronization.

#### Scenario: One empty buffer
- **WHEN** one partner lacks the required energy
- **THEN** neither pays or moves until both can fund the stroke, after which the pair resumes automatically

#### Scenario: Disconnect after payment
- **WHEN** the grid fails during a paid stroke
- **THEN** the handoff completes exactly once and only remaining stored energy can fund further exchanges before power returns

### Requirement: Single cargo owner and native item state
Cargo SHALL belong to the sender until successful coupling and to the receiver thereafter. A refused exchange SHALL leave ownership unchanged. Handoffs, waiting and recovery SHALL preserve native item properties and normal spoilage, including applicable spoil effects.

#### Scenario: Failed coupling and retry
- **WHEN** a booked handoff cannot transfer the stack at contact
- **THEN** the original owner retains it, the pair becomes available again and a successful retry delivers it only once

#### Scenario: Unique and perishable cargo
- **WHEN** tagged, equipped, partly used, quality or perishable items travel or wait on a blocked line in a supporting game mode
- **THEN** tags, equipment, ammunition, durability and quality match native controls, and spoilage proceeds on the native schedule without refreshing, freezing or resurrecting cargo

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

### Requirement: Idle and active simulation cost
The brigade SHALL have negligible update-time impact when absent, idle or permanently backed up. Increasing the number of sleeping intermediate arms SHALL NOT increase recurring cargo checks. Active work SHALL follow moving pairs and local recovery needs rather than the size of the factory.

#### Scenario: No machines built
- **WHEN** the enabled empty installation is compared with the same factory with the feature disabled
- **THEN** no recurring brigade simulation work runs and measured update time remains within baseline variation

#### Scenario: Idle and fully blocked lines
- **WHEN** an empty line and a nonperishable line backed up at a full sink are each left settled
- **THEN** only relevant endpoints or recovery conditions are checked, intermediate arms stay asleep, update cost remains negligible against the matched baseline and new input or capacity wakes the line

#### Scenario: Mixed factory
- **WHEN** a small active line runs alongside unrelated sleeping lines
- **THEN** it maintains its delivery cadence without waking sleeping relays, and the installation returns to idle behavior after draining

#### Scenario: Wired, obstructed and idle arms
- **WHEN** connected idle arms are added alongside a wired waiting endpoint, an obstructed span and running traffic
- **THEN** clearance, signal sampling, alerts and placement guides do not repeatedly scan all buildings or sleeping relays; only relevant work persists and obstruction renewal ends after clearance

### Requirement: Price the installed line for researched throughput
The 48-tile reference line SHALL use five ordinary arms at unchanged cost before productivity at either tier. Compare against 48 red belts at researched throughput. Report shared endpoint storage, external handling and power separately.

#### Scenario: Buy one reference line
- **WHEN** a player crafts arms at 0, 12, 24, 36 and 48, expanding gears, circuits and other intermediates to plates
- **THEN** the arms cost 410 iron plates and no copper versus 552 iron for the belts, excluding the same two endpoint chests, and the upgrade needs no additional machines
- **AND** each full delivered load in steady state costs 100 kJ including direct pickup, four peer exchanges and direct delivery

### Requirement: Research a faster shared beat
A second technology after the initial unlock SHALL cost the same 50 automation and 50 logistic science packs at 20 seconds per unit. It SHALL double the existing force’s handoff cadence without changing the 30-item or 75-fluid-unit limits, energy per stroke, link geometry or distribution rules.

#### Scenario: Research during a stroke
- **WHEN** research completes during an exchange and the game is saved and reloaded before the next handoff
- **THEN** the paid pair completes once, its reset is respected, and the same line settles into the faster rhythm with no second charge or extra cargo
- **AND** unresearched forces retain the slower rhythm even when building a researched force’s blueprint by robot

#### Scenario: Upgraded line stalls safely
- **WHEN** one receiving arm is circuit-disabled and the remaining output fills or is deconstructed at the higher rate
- **THEN** the original gate, recovery and backpressure rules still apply; disabling the method suspends new work and re-enabling does not replay a stroke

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

### Requirement: Destination-aware round-robin
An arm SHALL rotate independently among eligible pickup sources and delivery targets, mixing buildings and peers. It SHALL check for an immediate compatible destination before taking external cargo, never plan a downstream route. A turn advances only after actual transfer. A partial delivery SHALL retain the balance before any new pickup.

#### Scenario: Supply two recipes without branch settings
- **WHEN** a mixed chest holds iron before copper, the gear assembler has enough iron despite free space and the cable assembler needs copper
- **THEN** the arm skips iron, delivers copper and resumes supplying iron when the gear assembler needs it again, without requiring a second filter or an intermediate junction
- **AND** no useful destination means no new external pickup or motion charge; an empty eligible peer suffices even when its own final consumer is blocked

#### Scenario: Share both ends fairly
- **WHEN** several continuously eligible sources and receivers compete, including peer offers, machine contacts and two unrestricted chests
- **THEN** both ends take turns independently without starvation; empty, full, blocked, gated or incompatible candidates are skipped and rejoin when eligible
- **AND** losing an offer or a failed contact spends no turn, no participant double-books and no load moves two spans in a beat

#### Scenario: Lose capacity during motion
- **WHEN** a sink fills after pickup or takes only part of a load
- **THEN** the arm holds the unaccepted cargo, tries other eligible destinations on later strokes, and waits safely if none qualify; a full loop does not create an empty bucket

### Requirement: Arm-wide filters and circuit control
Every arm SHALL offer manual item and fluid filters with an allowlist or denylist, even without wires. Only an external red or green wire SHALL expose and activate the independent Set filters and whole-arm Enable/disable controls. Filters govern pickup and peer receipt. New connections SHALL NOT have individual filters, gates or priorities. No signal controls bucket size or publishes held contents.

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

### Requirement: Overhead clearance and obstruction alerts
A connection SHALL be obstructed when the straight line between its endpoints crosses the footprint interior of a big electric pole, substation or intervening brigade arm. Exclude both endpoints. Construction SHALL remain possible. Suspend only affected connections, retaining their settings and automatically resuming when clear.

#### Scenario: Cross a diagonal or a direct reach
- **WHEN** each blocker is placed in turn on a peer span or between a pivot and a selected building tile, then moved just clear
- **THEN** only an actual crossing blocks service; near misses, ghosts, small and medium poles, cables, crossing swings and ordinary low equipment do not obstruct it
- **AND** available alternatives continue in rotation without paying for the blocked route

#### Scenario: Find and clear a blockage
- **WHEN** one or more configured paths on an arm are obstructed
- **THEN** a native map-locatable alert and Alt warning triangle identify the affected arm, inspection identifies the connection and blocker, and the fault survives reload without duplicate alerts
- **AND** removing the final obstruction or unlinking the last affected connection clears the warning; empty sources, missing targets and full sinks alone do not raise it

#### Scenario: Obstruct a paid stroke
- **WHEN** construction blocks a paid path before or after contact
- **THEN** before contact the original owner retains the load and no payment is refunded; after contact completed transfers and applicable reset timing stand, with no replay on clearance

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

### Requirement: Brigade arm operand and filter slots
The arm SHALL use one arithmetic-combinator-style right operand for its wired comparison, without a separate Constant/Signal switch. Its manual filters SHALL use the inserter layout: Use filters, allowlist or denylist and five adjacent slots for the whole arm. The slot picker SHALL keep item quality selection where supported and accept fluids but not virtual signals as cargo.

#### Scenario: Change a whole-arm comparison
- **WHEN** a player opens the right slot and selects another signal or uses the synchronized slider and exact entry to set a signed integer from -2147483648 through 2147483647
- **THEN** the slot shows the choice and the completed comparison takes effect immediately, keeping the left signal and comparator, without revoking a paid stroke
- **AND** invalid typing, Escape, lost access, a stale window or loss of the final wire cannot replace the accepted comparison

#### Scenario: Filter items and liquids together
- **WHEN** a player picks an item and a fluid, clears one by the inserter gesture and returns from world targeting
- **THEN** the other choice remains visible and governs eligible pickups and peer receipts across all links; no per-link filters or separate quality checkboxes appear

#### Scenario: Separate live control from saved slots
- **WHEN** the player enables Set filters with more than five positive distinct cargo signals while a manual denylist is configured
- **THEN** the window indicates circuit control, prevents manual slot edits and does not present five slots as the limit of accepted signals
- **AND** turning it off or cutting the last wire restores the saved manual mode and slots, including after reload
