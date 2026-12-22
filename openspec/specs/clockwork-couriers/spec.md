# clockwork-couriers Specification

## Purpose

Let players program pre-electric item deliveries with visible spring-driven beetles, ground instructions and mechanical stations, then automate routing and fleet management with circuits.

## Requirements

### Requirement: Mechanical start and compatible progression
Clockwork Couriers SHALL work independently in Factorio 2.1 base and Space Age. The starting player SHALL be able to handcraft a courier, arrows, both cargo stations, junctions and a burner winder without research or electricity. Electricity and circuit control SHALL extend rather than replace the mechanical route.

#### Scenario: First delivery before power
- **WHEN** a new force builds a loop from starting materials and supplies fuel and stock without electricity
- **THEN** a beetle loads, delivers, winds and returns for another trip, including through a mechanical sorter

#### Scenario: Later upgrades
- **WHEN** electronics and then the circuit network are unlocked or already known on an existing save
- **THEN** electric winders and then wire controls are available to the same fleet without replacing couriers, changing vanilla transport or requiring another method

### Requirement: Floor-directed movement
A courier SHALL walk straight at 3 tiles per simulation second on its current surface until instructed or stopped. Simple arrows SHALL set an absolute cardinal heading without wires or conditions. Couriers SHALL NOT carry players, seek destinations, take detours or turn around automatically.

#### Scenario: Sparse route and turn
- **WHEN** a beetle walks 24 unobstructed tiles to a north arrow from the west
- **THEN** it reaches the turn in eight simulation seconds, pivots north and stays on the marked centerline without an instruction on every tile

#### Scenario: Missing instruction
- **WHEN** an intended turn is removed before arrival
- **THEN** the beetle proceeds straight with its cargo until another instruction, obstruction or exhaustion

### Requirement: Physical crossings and queues
Couriers SHALL cross ordinary moving belts without extra cost, displacement or interference with belt contents. They SHALL be vulnerable to trains on ground rail. Two couriers SHALL NOT occupy the same space or inflict collision damage on each other.

#### Scenario: Cross a busy belt and railway
- **WHEN** a loaded courier traverses a working belt and a clear ground track
- **THEN** its heading and speed are unchanged, the belt continues delivering its own items and the basket remains intact
- **AND** a train striking a courier on the track can destroy it and trigger cargo recovery

#### Scenario: Traffic backs up
- **WHEN** a beetle queues behind a stopped courier traveling the same way
- **THEN** it waits upright without alert, overtaking or energy drain and proceeds when the tile clears

### Requirement: Spring budget and activation
A full winding SHALL last 64, 128 or 256 tiles by spring research level regardless of load. Each completed tile SHALL consume 5 kJ; no other activity consumes range. New couriers SHALL start parked, empty and unwound unless placed for automatic activation at an operational winder. Explicit local or remote hand winding SHALL give a full charge without tools or consumables.

#### Scenario: Park and activate
- **WHEN** a beetle is placed off a winder and rotated
- **THEN** it remains stationary without a breakdown alert until wound, then leaves on its chosen heading

#### Scenario: Final step
- **WHEN** an empty or full beetle travels its last tile onto an operational stop winder
- **THEN** it docks before exhaustion is evaluated and can recharge; turns, waiting, loading and unloading cost no range
- **AND** away from a winder a depleted courier cannot take an extra step

### Requirement: Visible mechanical state
Players SHALL be able to distinguish travelling, waiting, parked, servicing and collapsed couriers, inspect remaining tiles and cargo, and identify station exit, service mode, junction mode and stored winding energy without relying on color alone.

#### Scenario: Observe the loop
- **WHEN** a player watches a delivery at factory zoom and inspects a courier
- **THEN** articulated legs, a winding key, visible basket contents, scoop, tipping basket, flywheel and winding chuck reflect actual movement and service; inspection shows the cargo, status and remaining range

### Requirement: Station recognition and cargo identity
Dedicated loaders and unloaders SHALL exchange items through their own storage, with one optional item filter each and a configurable north, east, south or west departure. A basket SHALL hold up to 12 items initially and more after basket research, never above native stack size, of a single type and quality. Where quality exists, stations and routing filters SHALL support exact, comparison and unrestricted quality matches.

#### Scenario: Incompatible visitor
- **WHEN** a loaded copper courier enters an iron-only stop, or an exact quality filter rejects a load
- **THEN** it skips service without waiting, retains its cargo and follows the station's configured exit, including a reversal

#### Scenario: Compatible top-up
- **WHEN** a partially filled basket visits a loader with mixed goods under an any-quality or comparison filter
- **THEN** only compatible items of its actual type and quality can join that load; an empty basket can subsequently choose another commodity
- **AND** when quality is unavailable ordinary item filtering works without quality controls

### Requirement: Load to a minimum
Loaders SHALL have an adjustable minimum departure load defaulting to a full attainable basket. A stop SHALL wait for a sufficient compatible batch, then load once up to capacity. A pass-through SHALL take what is available once without waiting for the minimum. A supplied load takes one simulation second.

#### Scenario: Batch becomes available
- **WHEN** an empty beetle needs 12 items and only five are available at a stop
- **THEN** the five remain in station storage until the remaining seven are available; the loader then performs one operation
- **AND** with a lower minimum and more stock it takes more than the minimum up to capacity

#### Scenario: Opportunistic pickup
- **WHEN** the same empty beetle passes a loader offering only five items in pass-through mode
- **THEN** it leaves with five; if no transfer is possible it skips the operation

### Requirement: Unload against local demand
Unloaders SHALL respect an adjustable target for matching stock in the station, unrestricted by default. A stop SHALL unload progressively until empty. A pass-through SHALL deliver at most the current deficit that fits and leave with the balance. A supplied unload takes one simulation second; prolonged service SHALL NOT repeat the full animation per item.

#### Scenario: Smaller target than basket
- **WHEN** a beetle brings 12 items to a stop holding four against a target of five
- **THEN** it deposits one, waits with eleven and feeds openings as stock is consumed until empty, never overfilling the target

#### Scenario: Distribution round
- **WHEN** the same delivery visits a pass-through with the same initial stock
- **THEN** it deposits one and continues with eleven; a full or satisfied destination takes nothing and does not detain it

### Requirement: Buffered mechanical winding
Burner winders SHALL accept standard chemical fuels independently of cargo. Electric winders SHALL use supplied electricity. Both SHALL charge a bounded flywheel independently of visits, cease charging at capacity, transfer only missing spring energy and provide cardinal departures. A fully supplied automatic winding takes two simulation seconds initially; winding research SHALL shorten service and increase recharge rate for both types.

#### Scenario: Stored reserve and interrupted service
- **WHEN** power or fuel runs out during a stop visit
- **THEN** the winder uses available reserve, retains partial progress and waits for sufficient new energy to release a fully wound beetle without burning its cargo

#### Scenario: Pass-through with low reserve
- **WHEN** a partially wound courier visits a pass-through winder
- **THEN** it takes at most the available top-up and departs without waiting for replenishment; no visit creates free energy or permits movement at zero range

### Requirement: Protected crossing and fair admission
Junction plates SHALL default to crossing mode, preserving heading, and support switching to routing mode. In both modes they SHALL admit only one courier at a time with a clear departure. Incoming directions SHALL receive round-robin service among eligible approaches, skipping empty or obstructed ones.

#### Scenario: Blocked eastbound queue
- **WHEN** the eastbound exit is occupied while a southbound approach has a clear path
- **THEN** eastbound traffic waits outside the crossing and southbound traffic can pass; clearing the exit restores the eastbound turn in the fair rotation

#### Scenario: Continuous contention
- **WHEN** all four approaches repeatedly have eligible couriers
- **THEN** each receives a turn before one receives a second, independent of cargo distribution history

### Requirement: Circuit-first routing and strict distribution
Routing mode SHALL provide one independent filter and optional circuit condition per cardinal exit. Exclude disabled exits before ranking exact item and quality, item with quality comparison, item with any quality, any cargo or empty, then Otherwise. Equally ranked matching exits SHALL alternate in strict round-robin, advancing only after a successful crossing. Physical blockage SHALL NOT cause fallback.

#### Scenario: Electrical overflow versus physical obstruction
- **WHEN** an exact-quality exit is disabled by circuit and a broader item exit is enabled and matches
- **THEN** the broader exit wins; if the exact exit is instead enabled but physically blocked the beetle waits for it

#### Scenario: Equal filters under congestion
- **WHEN** two matching exits alternate and the next required exit is occupied
- **THEN** that approach waits without consuming its turn or taking the other exit; unrelated eligible approaches can still proceed
- **AND** a changed condition after entry does not redirect an admitted beetle mid-crossing

#### Scenario: Disabled route versus absent match
- **WHEN** matching exits exist but all are disabled and no enabled fallback matches
- **THEN** the courier waits without collapse or warning until routing becomes possible
- **AND** if no configured filter matches even ignoring circuit gates, it collapses before entry with a no-matching-route alert instead of proceeding straight

### Requirement: Breakdown and deliberate recovery
Head-on deadlock, hard obstruction, exhaustion and unmatched routing SHALL stop affected couriers with a distinct folding and ground-drop animation, preserved cargo and a cause-specific map alert for their force. Clearing the cause SHALL NOT restart them. Authorized players SHALL be able to rotate and fully wind them locally or in remote view without a robot.

#### Scenario: Two couriers meet head-on
- **WHEN** two couriers face each other in adjacent tiles and followers queue behind them
- **THEN** both opposing beetles collapse without dropping cargo; followers remain standing without additional alerts
- **AND** rotating and winding one does not restart the other until it too is wound

#### Scenario: Correct a route remotely
- **WHEN** a player removes a wall or fixes a missing filter, rotates the affected beetle if needed and explicitly winds it from another surface
- **THEN** the beetle stands up, clears its alert and resumes on a legal heading without moving cargo between surfaces

### Requirement: Winder fleet management
Both winders SHALL support local and circuit selection of Wind, Deploy and Collect. Wind services visitors without consuming stored beetles. Deploy SHALL accept crafted couriers by hand or inserter and release them fully wound only onto a clear exit. Collect SHALL store only empty visitors as items and service loaded visitors normally.

#### Scenario: Blocked deployment
- **WHEN** a circuit requests deployment but energy, placement or departure space is insufficient
- **THEN** the stored beetle remains accounted for and no duplicate is created; one successful release exchanges one item for one fully wound courier

#### Scenario: Recover surplus units
- **WHEN** a loaded and then an empty visitor arrive in Collect mode
- **THEN** the first retains its load and receives normal winding; only the second becomes a stored item, and lack of storage never destroys a visitor

### Requirement: Optional station and fleet outputs
Stations SHALL offer independently selectable inventory, local operating and fleet outputs. Local information SHALL include occupancy, visitor cargo, remaining spring and applicable flywheel and stored beetle counts. Fleet reporting SHALL default off and count deployed couriers of the station's force and surface without route membership configuration.

#### Scenario: Fleet census
- **WHEN** a reader enables fleet reporting during deployment, working, waiting, breakdown, recovery and collection
- **THEN** total equals the sum of moving, working, waiting, parked and collapsed counts, excluding stored beetle items, other forces and other surfaces
- **AND** turning it off removes its fleet signals without suppressing selected local outputs

### Requirement: Infrastructure-only construction plans
Blueprints SHALL reproduce arrows, stations, junction modes, directions, thresholds, filters, circuit settings and wiring but never courier entities, cargo, reserves, charge, visitors or rotation history. Construction robots SHALL be able to rebuild that infrastructure and remove courier equipment safely.

#### Scenario: Copy a running route
- **WHEN** a blueprint including parked, collapsed and moving beetles and a charged deploy winder is built by robots
- **THEN** the new route retains configured behavior with empty inventories, fresh arbitration and no deployed couriers; actual items and energy are required to start it

### Requirement: Interruption and destruction safety
At every interruption the system SHALL account for cargo exactly once, preserving native stack attributes and normal spoilage. Mining or robot deconstruction SHALL recover the courier and contents or defer unsafe removal. Destruction SHALL lose the beetle but spill its cargo for recovery without a persistent wreck.

#### Scenario: Destination disappears or fills
- **WHEN** an unloader fills or is removed during a partial transfer
- **THEN** only accepted goods belong to the destination or its recoverable contents; the rest stay aboard, with neither a second payout nor silent deletion

#### Scenario: Destroy or remove a loaded courier
- **WHEN** a train or enemy destroys a loaded courier on crowded ground
- **THEN** its remaining cargo is recoverable exactly once and no beetle item is awarded
- **AND** deliberate removal instead accounts for the beetle and goods even with limited player or robot storage

#### Scenario: Save with work in flight
- **WHEN** a save is reloaded during movement, junction traversal, partial service, deployment, collection or collapse
- **THEN** headings, progress, range, inventory, energy, turns, queue ownership and alerts remain consistent without replay, extra energy, duplicate couriers or orphaned reservations

### Requirement: Independent startup disablement
A courier-specific startup setting SHALL allow disabling this method on an existing save without losing assets or disrupting other methods. Disabled machinery SHALL NOT perform transport, charge, deploy or publish live signals. Existing goods and equipment SHALL remain recoverable.

#### Scenario: Disable and re-enable on a populated copy
- **WHEN** the setting is disabled with a loaded courier, occupied station and charged winder and the save is reopened
- **THEN** new courier production and operation stop, cargo can be recovered and unrelated transport continues
- **AND** after extraction and re-enabling, only surviving equipment, actual stock and remaining energy can resume, without replaying prior service

### Requirement: Negligible unused and idle cost
With no installation or all units idle, courier overhead SHALL be negligible against the same factory with the method disabled. Active work SHALL scale with relevant movement, service and changes rather than repeated surface or fleet scans.

#### Scenario: No units built
- **WHEN** matched runs compare the disabled baseline to enabled with no courier infrastructure
- **THEN** no recurring courier simulation runs and update time shows no reproducible increase beyond baseline variation

#### Scenario: Dormant routes and stalled queues
- **WHEN** parked beetles and inactive stations are benchmarked, and blocked and collapsed fleets are examined separately
- **THEN** the idle run stays within baseline variation; dormant couriers are not repeatedly stepped and warnings or necessary wake checks do not rescan the fleet

#### Scenario: Small active installation
- **WHEN** the matched active installation repeatedly delivers and returns with optional telemetry off and then on
- **THEN** delivery and cargo totals remain correct and measured update time, unit counts and engine version are available for comparison with the unused runs

### Requirement: Independent courier research
Separate force research paths SHALL raise basket capacity, improve automatic winding and extend spring range in two steps from 64 to 128 to 256 tiles. The starting burner loop MUST remain usable without research. No upgrade SHALL require replacing existing couriers or stations, change walking speed or grant free stored energy.

#### Scenario: Improve just the basket
- **WHEN** only basket research completes and a loader serves a compatible large stack
- **THEN** a full-basket setting follows the new attainable capacity, explicit minima still apply up to that capacity, and transfers still obey filters and one-second service
- **AND** robot-built copies retain the chosen loading policy but gain neither cargo nor another force’s research

#### Scenario: Improve just winding
- **WHEN** a burner and electric winder each charge from empty and then service identical partially unwound visitors after winding research
- **THEN** both replenishment and sufficiently funded service take less time, but the same missing joules are paid and the available tile count is unchanged

#### Scenario: Improve just range
- **WHEN** spring research is completed without faster winding, including while a beetle is away from its winder
- **THEN** existing charge buys exactly the same remaining distance; buffers can fund full springs of 640 kJ and 1,280 kJ at the respective levels
- **AND** manual recovery restores the researched range; circuit deployment requires a clear exit, one spare and the full researched charge, and local signals report actual energy and remaining tiles

#### Scenario: Upgrade during service
- **WHEN** research changes during a winding or deployment and the trip is cold-reloaded
- **THEN** that service honors its original terms once and subsequent services use the new terms; disabling or deconstructing the winder cannot duplicate stock, charge or the visitor
