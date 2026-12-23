# Spec Delta

## ADDED Requirements

### Requirement: Continuous magnetic shell travel
A moving shell SHALL advance by one simulation tick of travel on every tick, not in multi-tick batches. Its visible hull and cargo SHALL follow its physical position together. Smoothness MUST NOT come from delaying the image, reducing the configured speed or skipping track events.

#### Scenario: Watch the loaded and empty lanes
- **WHEN** a shell coasts on straight track at 12 tiles/s outbound and 18 tiles/s returning at 60 ticks/s
- **THEN** consecutive positions advance by 0.2 and 0.3 tiles respectively within position precision, without repeated holds and catch-up jumps
- **AND** with Alt-mode off the item stays on the loaded hull and the same hull returns visibly empty

#### Scenario: Travel across short pieces at speed
- **WHEN** a single tick spans multiple boundaries or an impact
- **THEN** the shell follows the connected path and encounters boosts, turns, brakes, reservations and impacts in travel order exactly once, stopping or derailing at the physical limit
- **AND** an unsafe approach cannot use the docking motion to bypass a denied entry or overrun

### Requirement: Physical station transfers
Departing and arriving shells SHALL spend simulation time moving through intermediate positions between the deck and their respective ports. The station MUST hold the berth exclusively and prevent shell servicing or collection during either transfer. These rules apply to both loaded and empty legs.

#### Scenario: Leave through the sending fork
- **WHEN** an eligible departure has a valid route, clearance and sufficient launch and boost power
- **THEN** the shell accelerates from rest on the deck through the sending fork, reaching the first guideway entry before advancing along the track
- **AND** the launch and first boost are paid once, with no extra propulsion from station travel
- **AND** without those prerequisites the shell waits on the deck without starting a transfer or spending launch energy

#### Scenario: Catch and settle before unloading
- **WHEN** a loaded shell is safely caught and a service check occurs while it rolls from the receiving rollers to the deck
- **THEN** the shell and load move together and ease to rest without a position or height snap; no freight enters the public buffer or its circuit reading before settlement
- **AND** only after settlement can unloading start; a full or partially full receiver retains the remainder aboard and blocks another entry until the berth clears

#### Scenario: Repeat the shuttle
- **WHEN** the receiver accepts the last stack and the return route is available
- **THEN** the same empty shell leaves through the receiver's fork, travels home and settles through the loader's catch before taking the next load
- **AND** queued stock cannot board mid-transfer, even if an inserter feeds the public buffer during arrival

### Requirement: Station transfer continuity and recovery
A transfer MUST retain one physical shell and one owner for each stack. Interrupted trips SHALL preserve recoverable freight and release obsolete reservations. A saved transfer MUST resume from its actual progress, not start over.

#### Scenario: Resume or join during either transfer
- **WHEN** play resumes from a cold save or a player joins during departure or arrival
- **THEN** the next positions, berth occupancy, energy effects and inventory changes match uninterrupted play at the same ticks, without duplicate charges, credits or deliveries
- **AND** older saves with docked or traveling shells continue from their existing state without inserting a transfer retroactively

#### Scenario: Interrupt the handoff
- **WHEN** a station is removed by hand, by robot or by damage during transfer, or the committed exit loses support before track entry
- **THEN** no cargo is delivered remotely, the surviving shell and its contents are recoverable once, and no stale berth or route lock remains
- **AND** disabling magnetic freight on a populated save likewise retires unfinished transfers without replay on reactivation

#### Scenario: Rebuild without copying live motion
- **WHEN** robots build a rotated blueprint captured during a transfer
- **THEN** the new station uses its rotated fork and catch with the copied settings but inherits no shell, cargo, charge, reservation or transfer progress

### Requirement: Active-only magnetic motion updates
Per-tick magnetic motion work SHALL follow moving shells, including station transfers, without increasing the station polling frequency. Unbuilt and idle installations MUST retain negligible update cost relative to the same factory without the method.

#### Scenario: Start and stop beside other transport
- **WHEN** a factory goes from no magnetic equipment to idle stations, then a small active shuttle and finally a blocked or idle berth
- **THEN** only active travel and transfers incur per-tick magnetic motion work, independent of dormant track length, and that work stops with the last movement
- **AND** postal operations, quantum signal pulses and clockwork couriers continue when magnetic movement starts, stops or is disabled
