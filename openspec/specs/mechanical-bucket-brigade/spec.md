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
Machines SHALL connect automatically through compatible cardinal ports exactly six or twelve tiles apart center to center, on the same surface and force. The nearest real brigade pedestal at either spacing SHALL take precedence. Placement SHALL indicate reach and direction. An ordinary arm SHALL take one incoming line straight through or around a right angle, never act as a merge.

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
- **AND** Alt-mode reveals connected spans and localized roles or faults

### Requirement: Inserter-served endpoints
One station type SHALL support loading and unloading. Ordinary inserters SHALL access the station buffer but not a suspended bucket. Each departure SHALL carry at most one compatible stack within both the bucket and native stack limits. A loader SHALL dispatch a partial load at its next eligible service opportunity.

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
Each machine SHALL have one intrinsic bucket. A handoff SHALL exchange a loaded bucket for an empty one with exactly one neighbor on a shared beat. The sender SHALL spend the following beat resetting before receiving again. Independent pairs SHALL move concurrently without a line-wide barrier.

#### Scenario: Follow a loaded bucket
- **WHEN** a supplied chain runs through several free arms
- **THEN** each relay receives, passes and resets in sequence, loads advance at most one span per beat and empty buckets return at the same contacts
- **AND** articulated arms approach smoothly, visibly exchange distinguishable loaded and empty suspended buckets with a localized latch sound, and retract in a traveling wave without wrapping to the opposite pose at contact or return

#### Scenario: Compare sustained plate delivery
- **WHEN** the powered 48-tile reference line is continuously supplied with stackable iron plates and drained after warm-up
- **THEN** it sustains 15 plates/s before the speed upgrade and 30 plates/s (one unstacked red belt) after it over complete cycles without counting empty returns or initial stock as extra deliveries

### Requirement: Local distribution and branch gates
A junction SHALL operate as a T splitter from rear to left/right or a T merger from left/right to front. It SHALL alternate successful handoffs among continuously eligible sides, skipping unavailable sides without filtering cargo by destination or item. A positive combined red and green virtual L or R signal SHALL close that relative splitter output for new handoffs only.

#### Scenario: Split and merge fairly
- **WHEN** both sides remain eligible across successive decisions at a splitter or merger
- **THEN** each side wins in turn, no machine participates in two simultaneous exchanges and a losing offer retains its cargo

#### Scenario: Close and reopen an output
- **WHEN** a selected branch closes after a stroke starts and the other branch stays available
- **THEN** the paid stroke finishes, subsequent loads use the other branch and the closed branch rejoins rotation after its signal becomes zero or negative

#### Scenario: Congestion reaches a fork
- **WHEN** a destination stops draining and its branch fills back to the splitter
- **THEN** the other open branch continues; if neither can receive, loads wait upstream without further exchange sounds or motion costs and flow resumes when capacity returns

### Requirement: Powered strokes
Both neighbors SHALL have sufficient stored electricity before either pays for a stroke. Once funded, a stroke SHALL complete despite grid failure if the pair remains valid. Waiting for power SHALL NOT require manual resynchronization.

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
Blueprints SHALL preserve directions, modes and included circuit wiring without copying cargo, charge, active handoffs or routing history. Construction robots SHALL build working machines regardless of placement order.

#### Scenario: Rebuild a working fork
- **WHEN** robots complete a blueprint of an active wired fork with a corner and both station modes
- **THEN** the new machines start empty, respect the copied layout and wiring, and operate independently once powered and supplied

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
