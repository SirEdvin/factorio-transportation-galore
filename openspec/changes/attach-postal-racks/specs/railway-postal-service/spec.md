# Spec Delta

## Purpose

Let players send addressed stacks on passing trains by fitting reusable postal racks to existing vehicles without disturbing their ordinary work.

## ADDED Requirements

### Requirement: Postal service unlock
In base Factorio 2.1 and Space Age, Railway Postal Service after automated rail transportation SHALL unlock the postal station and a standalone Postal Rack instead of a special wagon. Crafting a rack SHALL NOT consume a vehicle.

#### Scenario: New or previously researched force
- **WHEN** a force completes the research or upgrades with it completed and the service enabled
- **THEN** it can craft both devices without later science and cannot craft new postal wagons

### Requirement: Manual fitting
A player SHALL install one rack by holding it and clicking one stopped, accessible locomotive, cargo wagon or fluid wagon of their force. Each vehicle SHALL accept at most one rack. Installation SHALL consume exactly one real item on success and nothing on refusal.

#### Scenario: Retrofit an operating line
- **WHEN** the player fits a stopped locomotive, loaded cargo wagon or filled fluid wagon within reach
- **THEN** the same vehicle gains a visible empty, unassigned rack without having to empty it, mine it or disconnect the train
- **AND** the rack follows the vehicle as it turns, with occupied pockets distinguishable from empty ones without Alt-mode

#### Scenario: Invalid or competing attempt
- **WHEN** the target is artillery, moving, already equipped, marked for deconstruction, a ghost, inaccessible, ambiguous or no longer valid, or the actor lacks permission or the held item
- **THEN** the attempt changes neither inventory nor vehicle and gives the player feedback
- **AND** simultaneous attempts on one eligible target can charge at most one player and never fit multiple racks

### Requirement: Independent rack capacity
Each fitted vehicle SHALL have exactly four single-stack postal slots regardless of quality, shared by all addresses on its route. Mail SHALL be separate from ordinary inventories, pumps, inserters, train contents signals and wait conditions. Postal actions SHALL NOT alter vehicle capacity, fuel, passengers, running characteristics, train composition, groups, schedules, interrupts or stops.

#### Scenario: Full rack, available freight space
- **WHEN** all four slots hold mail for Wall and a sender offers a fifth stack for another covered destination
- **THEN** the sender retains it even if the vehicle has spare freight space
- **AND** a cargo wagon can still load to full capacity, a fluid wagon can pump normally and a locomotive can refuel and carry its driver

### Requirement: Routes belong to fitted vehicles
Players SHALL manage named addresses and shared routes per force and surface from the shortcut and equipped vehicle panel. The manager SHALL default to the current surface and show surface selection, assignments and receiver counts. Each rack SHALL independently use one route or none. Changing coverage SHALL NOT redirect mail already aboard.

#### Scenario: Two racks on one train
- **WHEN** only the rear rack's route covers Wall and a ready sender offers mail for Wall
- **THEN** the front rack passes without consuming the catch and the rear rack can collect it
- **AND** editing the shared route affects all its assigned racks but not other routes or identically named networks on another force or surface

#### Scenario: Missing destination
- **WHEN** a covered sender dispatches before a receiver exists, the last receiver disappears or coverage is withdrawn
- **THEN** mail stays aboard with a map warning identifying its vehicle and destination until restored or recovered, subject to normal spoilage
- **AND** renaming the address retains identity, while reassigning a station does not readdress mail

### Requirement: Powered moving handoff
Each electric station SHALL exchange at most one whole stack per moving passage of a fitted vehicle on its own straight cardinal rail and layer, in either direction. A successful exchange SHALL visibly move the bag and start powered recovery. Unfitted traffic SHALL NOT trigger catches or spend recovery.

#### Scenario: Pickup and receipt
- **WHEN** an assigned vehicle with space passes an inserter-fed sender covering a destination on its route, then a ready receiver for that destination
- **THEN** the sender transfers its entire offered stack even if partial, and the empty receiver takes the first matching stack still covered and accepted by its optional filter
- **AND** ordinary inserters can drain the receiver for the next trip; no packaging item is needed

#### Scenario: Missed catch and return
- **WHEN** a receiver is occupied, mismatched, unpowered, recovering, blocked by positive red or lacks required positive green at crossing
- **THEN** it takes nothing, starts no new recovery and does not report a temporary block as a missing destination
- **AND** stopping, reversing inside the zone or restoring power does not retry the miss; after full clearance a new passage can deliver exactly once
- **AND** power loss during recovery pauses progress without undoing a successful exchange

#### Scenario: Track identity
- **WHEN** vehicles cross between samples at supported speeds, on adjacent lines or on overlapping ground and elevated rails where available
- **THEN** only the vehicle crossing the station's bound point on its own layer can exchange there, including a train spanning layers
- **AND** no second arm can claim that point on the same layer; invalid placement or rail removal cannot divert a catch to a neighboring track or silently consume a rejected placement

### Requirement: Inspection and manual removal
The equipped vehicle's panel SHALL show its route, four slots, destinations and problems. Authorized players within reach SHALL be able to retrieve whole stacks but not load mail manually. Removal through this panel SHALL require a stopped vehicle, an empty rack and space to return it.

#### Scenario: Reuse the rack
- **WHEN** the player retrieves the last stack and removes the rack
- **THEN** one rack of the installed quality returns to the player, the panel and mounting disappear, and the vehicle no longer participates
- **AND** fitting that rack again starts empty and unassigned without deleting the shared route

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
- **WHEN** a player or robot mines a vehicle or station, or it is destroyed during a trip or arm recovery
- **THEN** the last owner releases its mail exactly once to the mining result or local recovery, retaining any undroppable remainder for visible, retryable recovery
- **AND** an installed rack is recoverable once, stale interactions and alerts end, and native vehicle, freight and passenger handling remains independent

### Requirement: Save compatibility and startup control
Existing saves SHALL retain the value of old postal wagons and their mail without granting new installations from blueprints. Disabling the service SHALL stop crafting, fitting, transfers and alerts while leaving inspection, retrieval, removal and native transport usable.

#### Scenario: Upgrade an existing postal line
- **WHEN** a save containing a loaded postal wagon, a spare postal wagon item and ordinary trains is upgraded and reloaded
- **THEN** the existing line retains freight, schedule, route and addressed mail with one usable rack, the spare retains one wagon and one rack's value, and no other vehicle is retrofitted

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
