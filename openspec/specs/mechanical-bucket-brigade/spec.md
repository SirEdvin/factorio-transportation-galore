# mechanical-bucket-brigade Specification

## Purpose

Carry item batches over factory obstacles by exchanging suspended buckets between powered neighbors. The visible rhythm shows where a line has capacity and where it is backed up.

## Requirements

### Requirement: Independent availability
The brigade SHALL be enabled by default through its own startup setting and unlock the arm, junction and station together through one automation and logistic science technology in Factorio 2.1 base and Space Age. It SHALL NOT require a separate bucket item or alter unrelated logistics.

#### Scenario: Research in either content mode
- **WHEN** a force completes the brigade technology in an enabled game
- **THEN** it can craft all three machines from base ingredients and begin exchanging buckets without another unlock or bucket supply

#### Scenario: Disabled on a fresh game
- **WHEN** the brigade is disabled before map creation
- **THEN** no brigade research, crafting or transport is available and unrelated logistics remain usable

### Requirement: Directed overhead connections
Brigade peer ports not assigned to building contact SHALL connect automatically through compatible cardinal ports exactly six or twelve tiles apart center to center, on the same surface and force. The nearest real brigade pedestal at either spacing SHALL take precedence. Placement SHALL indicate reach and direction. An ordinary arm SHALL take one incoming line straight through or around a right angle, never act as a merge.

#### Scenario: Interrupt a long reach
- **WHEN** a real pedestal is built halfway along a twelve-tile link before contact
- **THEN** the original pair cannot exchange through it, even if the nearer pedestal cannot receive
- **AND** removing the middle pedestal restores the longer link if both ends remain compatible

#### Scenario: Cross a busy corridor
- **WHEN** compatible pedestals stand on valid ground with belts, pipes, ground rails, a cliff or a narrow water gap between them
- **THEN** the handoff crosses that span without changing the intervening terrain, track or other logistics

#### Scenario: Reject invalid neighbors
- **WHEN** a candidate is diagonal, at another spacing, on another force or surface, a ghost or facing output to output
- **THEN** no load passes over that connection

#### Scenario: Correct a conflicting layout
- **WHEN** two outputs point into one ordinary arm
- **THEN** it raises a native alert and accepts neither input until the ambiguity is removed, after which the alert clears and valid transfers resume automatically

#### Scenario: Read a line without overlays
- **WHEN** a player watches an unselected line outside Alt-mode
- **THEN** the forward fork, pivot and open or loaded bucket show orientation and cargo without permanent arrows or text
- **AND** Alt-mode reveals connected spans and compact role or fault cues, with localized detail on inspection rather than repeated captions

### Requirement: Inserter-served endpoints
One station type SHALL support loading and unloading. Ordinary inserters SHALL access the station buffer but not a suspended bucket. Each station departure SHALL carry at most one compatible stack within both the bucket and native stack limits. A loader SHALL dispatch a partial load at its next eligible service opportunity.

#### Scenario: Sparse and mixed input
- **WHEN** an inserter supplies a single item followed by incompatible cargo and the route is available
- **THEN** the first item travels without waiting for a full stack, the incompatible cargo travels separately and an ordinary inserter can retrieve both at the destination

#### Scenario: Partial unload
- **WHEN** only part of a bucket fits in the unloading buffer
- **THEN** only the accepted quantity enters the buffer, the bucket holds the balance and no replacement load is accepted until that balance clears

#### Scenario: Change configuration safely
- **WHEN** a player tries to reverse a station or junction with cargo, a nonempty station buffer or a stroke in progress
- **THEN** the mode stays unchanged until the player retries with the machine empty and at rest

### Requirement: Reciprocal movement and visible rhythm
Each machine SHALL have one intrinsic bucket. A peer handoff SHALL exchange a loaded bucket for an empty one with exactly one neighbor on a shared beat. The sender SHALL spend the following beat resetting before receiving again. Independent pairs SHALL move concurrently without a line-wide barrier.

#### Scenario: Follow a loaded bucket
- **WHEN** a supplied chain runs through several free arms
- **THEN** each relay receives, passes and resets in sequence, loads advance at most one span per beat and empty buckets return at the same contacts
- **AND** articulated arms approach smoothly, visibly exchange distinguishable loaded and empty suspended buckets with a localized latch sound, and retract in a traveling wave without wrapping to the opposite pose at contact or return

#### Scenario: Compare sustained plate delivery
- **WHEN** the powered 48-tile reference line is continuously supplied with stackable iron plates and drained after warm-up
- **THEN** it sustains 15 plates/s before the speed upgrade and 30 plates/s (one unstacked red belt) after it over complete cycles without counting empty returns or initial stock as extra deliveries

### Requirement: Local distribution and branch gates
A junction SHALL operate as a T splitter from rear to left/right or a T merger from left/right to front. It SHALL alternate successful handoffs among continuously eligible sides, excluding unavailable and filter-ineligible outputs. A positive combined red and green virtual L or R signal SHALL close that relative splitter output for new handoffs only.

#### Scenario: Split and merge fairly
- **WHEN** both sides remain eligible across successive decisions at a splitter or merger
- **THEN** each side wins in turn, no machine participates in two simultaneous exchanges and a losing offer retains its cargo

#### Scenario: Close and reopen an output
- **WHEN** a selected branch closes after a stroke starts and the other branch stays available
- **THEN** the paid stroke finishes, subsequent loads use the other branch only if eligible and the closed branch rejoins rotation after its signal becomes zero or negative

#### Scenario: Congestion reaches a fork
- **WHEN** a destination stops draining and its branch fills back to the splitter
- **THEN** the other open branch continues for eligible loads; if neither can receive, loads wait upstream without further exchange sounds or motion costs and flow resumes when capacity returns

#### Scenario: Sort mixed freight strictly
- **WHEN** left admits only iron plates and right only water, then the iron path fills or is closed by L while a plate load waits
- **THEN** water and iron use only their own exits, the waiting plates never divert and a nonmatching load waits without spending motion energy or advancing the turn
- **AND** clearing both filters restores unrestricted alternation, overlapping allowlists alternate among open matches and the merger remains fair

#### Scenario: Change a booked filter
- **WHEN** the player edits an allowlist after booking but before contact
- **THEN** the committed stroke keeps its original rule and destination, subsequent offers use the edit, and a batch that spoils into an ineligible item before contact stays with its sender

### Requirement: Powered strokes
For a peer exchange both neighbors SHALL have sufficient stored electricity before either pays for a stroke. Once funded, a stroke SHALL complete despite grid failure if the pair remains valid. Waiting for power SHALL NOT require manual resynchronization.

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
- **THEN** the load is returned through mining only if the removed participant owns it, otherwise the survivor keeps it; station buffer contents are returned once as well

#### Scenario: Interrupt and rebuild
- **WHEN** a machine is rotated out of alignment, marked for deconstruction or removed during motion
- **THEN** no stale handoff completes and transfers resume from current ownership only after a valid reconnection (including a newly exposed twelve-tile link) or cancellation of deconstruction

#### Scenario: No safe salvage position
- **WHEN** destruction leaves no safe place for the remaining items
- **THEN** the force is notified of the location, cargo survives reload and becomes recoverable once space clears even if the brigade is disabled

### Requirement: Blueprint and robot construction
Blueprints SHALL preserve directions, modes, relative pickup and delivery points, per-output item and fluid filters and included circuit wiring without copying cargo, charge, active handoffs or routing history. Construction robots SHALL build working machines regardless of placement order.

#### Scenario: Rebuild a working fork
- **WHEN** robots complete a blueprint of an active wired fork with a corner and both station modes
- **THEN** the new machines start empty, respect transformed ports, filters, points and wiring after rotation or mirroring, and operate independently once powered and supplied

### Requirement: Reload and independent suspension
A save SHALL retain actual cargo ownership, paid progress, reset timing and routing turns. Disabling only the brigade SHALL halt exchanges and keep cargo accessible without requiring re-enablement. Re-enabling SHALL resume from remaining contents without replaying canceled work.

#### Scenario: Cold reload around coupling
- **WHEN** a save is reopened before contact, after contact, during reset or while blocked
- **THEN** the next owner, debit count, next junction turn and eventual delivered quantities match an uninterrupted run with the same inputs

#### Scenario: Disable a populated factory
- **WHEN** a copied save with buffered cargo and active exchanges is loaded with the brigade disabled
- **THEN** no further handoffs occur, station contents can be extracted, buckets can be recovered by mining and unrelated transport continues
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

### Requirement: Price the installed line for researched throughput
The standard line SHALL cost 75% of the iron in an equal-length red belt before productivity, independent of research. The price covers both stations and every relay, not shared power or external handling. Non-iron inputs SHALL be reported separately.

#### Scenario: Buy one reference line
- **WHEN** a player crafts stations for positions 0 and 48 and arms for 12, 24 and 36, expanding gears, circuits and other intermediates to plates
- **THEN** the bill contains 414 iron plates versus 552 for 48 red belts and the upgrade needs no additional machines

### Requirement: Research a faster shared beat
A second technology after the initial unlock SHALL cost the same 50 automation and 50 logistic science packs at 20 seconds per unit. It SHALL double the existing force’s handoff cadence without changing the 30-item bucket limit, energy per stroke, link geometry or distribution rules.

#### Scenario: Research during a stroke
- **WHEN** research completes during an exchange and the game is saved and reloaded before the next handoff
- **THEN** the paid pair completes once, its reset is respected, and the same line settles into the faster rhythm with no second charge or extra cargo
- **AND** unresearched forces retain the slower rhythm even when building a researched force’s blueprint by robot

#### Scenario: Upgraded line stalls safely
- **WHEN** a branch is circuit-closed and the remaining output fills or is deconstructed at the higher rate
- **THEN** the original gate, recovery and backpressure rules still apply; disabling the method suspends new work and re-enabling does not replay a stroke

### Requirement: Distinct brigade equipment icons
The arm, station and junction SHALL each have a complete, distinct silhouette in inventory, crafting and entity tooltips. Each icon SHALL depict its own equipment without detached fragments, clipping, distortion or dependence on color or text.

#### Scenario: Choose equipment before placement
- **WHEN** a player compares the three icons at ordinary inventory size and follows them to their recipes and entity tooltips
- **THEN** the arm shows a diagonal boom and hanging bucket, the station an open hopper and folded arm, and the junction a branching head
- **AND** the same role is recognizable across views without confusing the inventory icon with either research composition

#### Scenario: Place the selected equipment
- **WHEN** the player or construction robots place the three roles in a working line
- **THEN** their placed appearance, reach, routing, circuit connections and loaded and empty exchange animations remain unchanged

### Requirement: Independent direct crane contacts
An ordinary arm SHALL support a player-selected pickup tile and drop tile independently within a six-tile radius of its pivot, including diagonals. Each configured end SHALL replace only that peer connection. No endpoint station SHALL be needed. Selection and transfer MUST identify compatible external storage, product outputs and ingredient inputs by capability, not entity type. Respect force, surface, authorization, live target, direction and capacity.

#### Scenario: Reach two machines
- **WHEN** the player selects a diagonal machine output and a legal recipe input within reach, with other buildings under the swing
- **THEN** the powered arm visibly reaches those tiles, takes at most 30 compatible items within native limits and supplies only the chosen input, repeating without a relay
- **AND** out-of-range points, its own footprint, ambiguous or stale contacts, ghosts, marked or foreign buildings and incompatible inventories cause no transfer

#### Scenario: Connect a direct end to a relay
- **WHEN** a selected source feeds a peer line ending at a selected building, or either direct setting is cleared
- **THEN** each active end has just one role, clearing restores normal peer discovery, nearby buildings never intercept default links and existing station-fed routes retain their timing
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
Each bucket SHALL carry at most one compatible stack or one finite batch of one fluid. The same arm, relay, splitter and merger SHALL handle successive loads of either kind without barrels or specialization. Direct ends SHALL use port capabilities, not entity types: draw only from storage or outputs and pour only into compatible storage or inputs. Manual recovery SHALL require compatible storage. Buffered item stations SHALL NOT accept liquid.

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
- **WHEN** robots rebuild a rotated or mirrored plan beside different eligible storage and a wired splitter, then a booked target is marked, replaced or disabled across a reload
- **THEN** only the selected live ports and allowed branch receive new loads, the replacement cannot inherit an old swing, and any outstanding batch remains with one owner
- **AND** disabling the brigade suspends transfer without preventing recovery or stopping flumes; re-enabling permits a safe retry

#### Scenario: Compare idle and active contacts
- **WHEN** a matched factory is measured with the brigade disabled, unbuilt, built idle and operating against storage and machines
- **THEN** unbuilt and idle cost stays within baseline variation and active contacts maintain the normal stroke cadence without polling unrelated entities
