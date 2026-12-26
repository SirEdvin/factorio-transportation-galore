# Spec Delta

## ADDED Requirements

### Requirement: Independent direct crane contacts
An ordinary arm SHALL support a player-selected pickup tile and drop tile independently within a six-tile radius of its pivot, including diagonals. Each configured end SHALL replace only that peer connection. No endpoint station SHALL be needed. Contacts MUST respect force, surface, authorization, live target, direction of transfer and available capacity.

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

### Requirement: Universal item and liquid buckets
Each intrinsic bucket SHALL carry at most one compatible item stack or one finite batch of one fluid. The same arm, relay, splitter and merger SHALL handle successive loads of either kind without barrels or specialization. Direct ends SHALL draw from tanks or machine outputs and pour into compatible tanks or machine inputs. Existing buffered item stations SHALL NOT accept liquid.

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

## MODIFIED Requirements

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

### Requirement: Blueprint and robot construction
Blueprints SHALL preserve directions, modes, relative pickup and delivery points, per-output item and fluid filters and included circuit wiring without copying cargo, charge, active handoffs or routing history. Construction robots SHALL build working machines regardless of placement order.

#### Scenario: Rebuild a working fork
- **WHEN** robots complete a blueprint of an active wired fork with a corner and both station modes
- **THEN** the new machines start empty, respect transformed ports, filters, points and wiring after rotation or mirroring, and operate independently once powered and supplied
