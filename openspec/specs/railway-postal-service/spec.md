# railway-postal-service Specification

## Purpose

Let players send addressed stacks on passing trains by fitting reusable postal racks to existing vehicles without disturbing their ordinary work.

## Requirements

### Requirement: Postal service unlock
In base Factorio 2.1 and Space Age, Railway Postal Service after automated rail transportation SHALL unlock the postal station and a standalone Postal Rack instead of a special wagon. Crafting a rack SHALL NOT consume a vehicle.

#### Scenario: New or previously researched force
- **WHEN** a force completes the research or upgrades with it completed and the service enabled
- **THEN** it can craft both devices without later science and cannot craft new postal wagons

### Requirement: Manual fitting
A player SHALL install one rack by holding it and clicking the desired side of a stopped, accessible locomotive, cargo wagon or fluid wagon of their force. Each vehicle SHALL accept at most one rack per side. Installation SHALL consume exactly one real item on success and nothing on refusal.

#### Scenario: Retrofit an operating line
- **WHEN** the player fits a stopped locomotive, loaded cargo wagon or filled fluid wagon within reach
- **THEN** the same vehicle gains an empty two-hook side rack, initially unassigned unless the other side already has a route without having to empty it, mine it or disconnect the train
- **AND** the rack follows the vehicle as it turns, with occupied hooks distinguishable from empty ones without Alt-mode

#### Scenario: Invalid or competing attempt
- **WHEN** the target is artillery, moving, already equipped on the selected side, marked for deconstruction, a ghost, inaccessible, ambiguous or no longer valid, or the actor lacks permission or the held item
- **THEN** the attempt changes neither inventory nor vehicle and gives the player feedback
- **AND** simultaneous attempts on one eligible side can charge at most one player and never fit multiple racks

### Requirement: Independent rack capacity
Each installed side SHALL have two single-stack hooks regardless of quality. Both sides SHALL share one vehicle route. Mail SHALL be separate from ordinary inventories, pumps, inserters, train contents signals and wait conditions. Postal actions SHALL NOT alter vehicle capacity, fuel, passengers, running characteristics, train composition, groups, schedules, interrupts or stops.

#### Scenario: Full rack, available freight space
- **WHEN** both facing hooks hold mail for Wall and a sender offers a fifth stack for another covered destination
- **THEN** the sender retains it even if the opposite side or ordinary freight inventory has space
- **AND** a cargo wagon can still load to full capacity, a fluid wagon can pump normally and a locomotive can refuel and carry its driver

### Requirement: Routes belong to fitted vehicles
Players SHALL manage named addresses and shared routes per force and surface from the shortcut and equipped vehicle panel. The manager SHALL default to the current surface and show surface selection, assignments and receiver counts. Each equipped vehicle SHALL independently use one route or none. Changing coverage SHALL NOT redirect mail already aboard.

#### Scenario: Two racks on one train
- **WHEN** only the rear rack's route covers Wall and a ready sender offers mail for Wall
- **THEN** the front rack passes without consuming the catch and the rear rack can collect it
- **AND** editing the shared route affects all its assigned racks but not other routes or identically named networks on another force or surface

#### Scenario: Missing destination
- **WHEN** a covered sender dispatches before a receiver exists, the last receiver disappears or coverage is withdrawn
- **THEN** mail stays aboard with a map warning identifying its vehicle and destination until restored or recovered, subject to normal spoilage
- **AND** renaming the address retains identity, while reassigning a station does not readdress mail

### Requirement: Facing side only
Stations SHALL transfer only to or from their facing side, independent of travel direction. Mail SHALL stay on its physical side through reversals and turns.

#### Scenario: Reverse with mail on the far side
- **WHEN** a train reverses past a receiver with matching mail only on the far side
- **THEN** the receiver takes nothing and spends no recovery, even when both sides are fitted

#### Scenario: Bare side
- **WHEN** a sender faces an unfitted side
- **THEN** the sender retains the stack without charging recovery or using the opposite rack

### Requirement: Mechanical hook-to-hook handoff
Each spring-loaded trackside hook SHALL exchange at most one whole stack per moving passage of a fitted vehicle on its own straight cardinal rail and layer, in either direction. A station SHALL need no electricity to exchange or reset. The bag SHALL visibly change hooks as the eligible facing hook passes the post. Only a successful exchange SHALL start a one-second spring reset. Unfitted traffic SHALL NOT trigger catches or spend recovery.

#### Scenario: Pickup and receipt
- **WHEN** an assigned vehicle with space passes an inserter-fed sender covering a destination on its route, then a ready receiver for that destination
- **THEN** the sender transfers its entire offered stack even if partial, and the empty receiver takes the first matching stack still covered and accepted by its optional filter
- **AND** ordinary inserters can drain the receiver for the next trip; no packaging item is needed

#### Scenario: Trailing hook without a power grid
- **WHEN** only the trailing hook is eligible and a train passes a post in either direction without poles or power
- **THEN** the leading hook passes untouched and the trailing hook exchanges once at contact, even between samples
- **AND** the spring resets without power; saving and reloading during reset neither repeats the transfer nor clears the delay

#### Scenario: Missed catch and return
- **WHEN** a receiver is occupied, mismatched or resetting at crossing, or its connected circuit supplies positive red or lacks required positive green
- **THEN** the hook stays clear, takes nothing, starts no new recovery and does not report a temporary block as a missing destination
- **AND** stopping, reversing inside the zone or clearing the obstruction does not retry the miss; after full clearance a new passage can deliver exactly once

#### Scenario: Track identity
- **WHEN** vehicles cross between samples at supported speeds, on adjacent lines or on overlapping ground and elevated rails where available
- **THEN** only the vehicle crossing the station's bound point on its own layer can exchange there, including a train spanning layers
- **AND** no second post can claim that point on the same layer; invalid placement or rail removal cannot divert a catch to a neighboring track or silently consume a rejected placement

### Requirement: Inspection and manual removal
The equipped vehicle's panel SHALL show its route, two slots per fitted side, destinations and problems. Authorized players within reach SHALL be able to retrieve whole stacks but not load mail manually. Removal through this panel SHALL require a stopped vehicle, an empty selected rack and space to return it.

#### Scenario: Reuse the rack
- **WHEN** the player retrieves the last stack and removes the rack
- **THEN** one rack of the installed quality returns to the player, the selected mounting disappears, and the opposite rack, mail and assignment remain intact
- **AND** only removing the final side closes the panel and unassigns the vehicle; refitting a bare vehicle starts empty and unassigned

#### Scenario: Refuse unsafe actions
- **WHEN** removal is attempted while loaded or moving, or retrieval or removal has insufficient room, stale state, lost reach or insufficient permission
- **THEN** the action explains the refusal and transfers nothing, including when another player has already replaced the rack or its contents

### Requirement: Station-only blueprint support
Blueprints and copy/paste SHALL omit postal attachments, rack requests, vehicle routes, route definitions and mail. Construction robots SHALL NOT install racks. Station settings and native vehicle settings SHALL remain portable independently.

#### Scenario: Copy a working train and its stations
- **WHEN** a player or robots build a copy including fitted rolling stock and configured stations
- **THEN** new vehicles are bare, with no pending installation or route even after a later manual fitting, and the original racks and cargo stay intact
- **AND** stations retain mode, address, rail layer, filter, circuit configuration and wires, resolving addresses locally without copying contents

#### Scenario: Old blueprint or existing target
- **WHEN** a vehicle blueprint carries legacy postal tags or is applied over an already equipped vehicle
- **THEN** no rack is granted, requested or removed, and no vehicle route is created, assigned or overwritten

### Requirement: Continuous cargo ownership
Mail and its destination SHALL follow the specific equipped vehicle through uncoupling, recoupling and cold reload. A failed transfer SHALL leave both owners unchanged. Successful handoffs and recovery SHALL preserve actual stack metadata and normal spoilage.

#### Scenario: Interrupted trip
- **WHEN** a blocked, loaded vehicle is saved, reopened, coupled to another train and passes a matching receiver again
- **THEN** its original mail delivers once, without replaying the old passage, refreshing freshness or losing quality, ammunition, durability, tags or nested contents

#### Scenario: Vehicle or station removed
- **WHEN** a player or robot mines a vehicle or station, or it is destroyed during a trip or spring reset
- **THEN** the last owner releases its mail exactly once to the mining result or local recovery, retaining any undroppable remainder for visible, retryable recovery
- **AND** each installed side kit is recoverable once at its own quality, stale interactions and alerts end, and native vehicle, freight and passenger handling remains independent

### Requirement: Startup control
Disabling the service SHALL stop crafting, fitting, transfers and alerts while leaving inspection, retrieval, removal and native transport usable.

#### Scenario: Disable and restore
- **WHEN** an equipped save is opened disabled, some mail or equipment is recovered and service is enabled again
- **THEN** remaining assignments and cargo resume without replaying passes or restoring removed items, and other transport methods remain usable throughout

### Requirement: Local simulation cost
Postal service SHALL have negligible impact on update time when absent or idle. Active work SHALL follow nearby crossing opportunities, not the size of the world's fleet.

#### Scenario: Unused service
- **WHEN** the same factory runs with service disabled, enabled without units, then with idle stations and parked racks
- **THEN** no units cause no recurring postal simulation and idle units cause no ongoing exchanges or animations, with no material regression beyond run variation

#### Scenario: Active line with unrelated traffic
- **WHEN** a small line repeatedly exchanges mail while remote traffic increases
- **THEN** local checks do not grow with the remote fleet, and eligible catches, refusals and delivered stack counts remain correct

### Requirement: Readable postal roles without duplicate captions
A post SHALL distinguish sending from receiving without relying on color alone. Alt-mode MUST NOT repeat the post's status as floating prose. Inspection and alerts SHALL still explain missing rail, spring reset, disabled service and missing destinations where applicable.

#### Scenario: Watch two posts exchange mail
- **WHEN** a player observes a sender and receiver through a catch, reset, track removal and reload with Alt-mode toggled
- **THEN** the role and hook occupancy remain readable, the bag changes hands once, detailed status remains available on inspection and no obsolete caption returns
- **AND** route management, rack operations, blueprint settings and externally connected gates remain usable without new periodic checks on idle posts

### Requirement: Immediate postal settings and external gates
Post, vehicle and manager windows SHALL use vanilla-style controls with immediate valid settings, including individual shared route membership changes, without Apply or a separate settings Save. Only externally connected posts SHALL show and evaluate their circuit controls. Postal station stock SHALL remain a native public slot; fitted racks SHALL remain separate and retrieval-only for players.

#### Scenario: Edit coverage from either entry point
- **WHEN** a player opens the manager by shortcut or from an equipped vehicle, selects a surface, changes address coverage and returns to a vehicle or post
- **THEN** the relevant assignments, receiver counts and coverage reflect each committed change across the correct force and surface without overwriting concurrent edits or readdressing carried mail
- **AND** completed valid post mode, address, rail layer, filter and vehicle route changes persist without reopening; creation and renaming still require a complete valid unique name

#### Scenario: Keep public and private slots distinct
- **WHEN** a player quick-transfers station stock and inspects a locomotive, cargo wagon or fluid wagon carrying mail
- **THEN** only the station exposes its public mail slot; each fitted side shows its actual hooks with no manual loading, retaining authorized retrieval and stopped empty-rack removal

#### Scenario: Disconnect a post requiring green
- **WHEN** positive green is required and a connected network falls silent, loses the final external wire, then reconnects
- **THEN** silence blocks a new catch, disconnection hides the circuit group and restores local service, and reconnection restores the saved green requirement and red veto using live signals
- **AND** power, ghosts and helper connections alone cannot activate the gate, and a wire change never repeats an accepted catch

### Requirement: Postal receive filter slot
The post window SHALL use a single inserter-style item slot for its optional receive filter. It SHALL preserve item-only matching, without adding a quality restriction, list mode or extra receive slots.

#### Scenario: Restrict and restore receiving
- **WHEN** a player selects an item, cancels a replacement, reopens the post and clears the slot using the inserter gesture
- **THEN** the selected item restricts receipt immediately and persists through cancellation and reopening; clearing permits any otherwise eligible item without Apply
- **AND** neither gesture changes sending behavior, address, rail layer, wiring, route membership or actual stock; closing the picker returns to the same accessible post
