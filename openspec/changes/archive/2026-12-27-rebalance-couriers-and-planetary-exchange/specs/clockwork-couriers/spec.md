# Spec Delta

## MODIFIED Requirements

### Requirement: Floor-directed movement
A courier SHALL walk straight at 4, 6 or 8 tiles per simulation second at starter, first or second spring tier respectively on its current surface until instructed or stopped. Simple arrows SHALL set an absolute cardinal heading without wires or conditions. Couriers SHALL NOT carry players, seek destinations, take detours or turn around automatically.

#### Scenario: Sparse route and turn
- **WHEN** a beetle walks 24 unobstructed tiles to a north arrow from the west
- **THEN** it reaches the turn after 6, 4 or 3 simulation seconds respectively, pivots north and stays on the marked centerline without an instruction on every tile

#### Scenario: Missing instruction
- **WHEN** an intended turn is removed before arrival
- **THEN** the beetle proceeds straight with its cargo until another instruction, obstruction or exhaustion

#### Scenario: No accumulated timing error
- **WHEN** an uninterrupted loaded beetle at the second spring tier walks 24 tiles with a turn after each of the first two 7-tile stretches
- **THEN** it visits each instruction once and arrives in 180 movement ticks, spending 120 kJ, just like an empty beetle on the same path

### Requirement: Physical crossings and queues
Couriers SHALL cross ordinary moving belts without extra cost, displacement or interference with belt contents. They SHALL be vulnerable to trains on ground rail. Two couriers SHALL NOT occupy the same space or inflict collision damage on each other.

#### Scenario: Cross a busy belt and railway
- **WHEN** a loaded courier traverses a working belt and a clear ground track
- **THEN** its heading and speed are unchanged, the belt continues delivering its own items and the basket remains intact
- **AND** a train striking a courier on the track can destroy it and trigger cargo recovery

#### Scenario: Traffic backs up
- **WHEN** a beetle queues behind a stopped courier traveling the same way
- **THEN** it waits upright without alert, overtaking or energy drain and proceeds when the tile clears

#### Scenario: Wait for ground traffic without immunity
- **WHEN** a player, road vehicle or passing ground train blocks an otherwise legal departure, walking step or intended landing before launch
- **THEN** the courier waits upright, reports waiting rather than collapsed, retains cargo and heading and spends no range while held, without issuing a breakdown alert
- **AND** it resumes on its own when clear, without jumping over the obstruction, rerouting, or being protected from a train that actually strikes it

#### Scenario: Save during a partial crossing
- **WHEN** a character blocks the next step after a loaded beetle has entered a junction, a follower queues and the game is saved and reloaded before the character leaves
- **THEN** no courier overlaps another, the admitted exit and partial position survive, and after clearance the leader completes that turn and pays for the walked tile once before the follower proceeds
- **AND** removing the waiting courier instead releases its claims and recovers its actual contents once

### Requirement: Breakdown and deliberate recovery
Head-on deadlock, a permanent obstruction without a legal jump, exhaustion and unmatched routing SHALL stop affected couriers with a distinct folding and ground-drop animation, preserved cargo and a cause-specific map alert for their force. Clearing the cause SHALL NOT restart them. Authorized players SHALL be able to rotate and fully wind them locally or in remote view without a robot.

#### Scenario: Two couriers meet head-on
- **WHEN** two couriers face each other on adjacent tiles or each needs the other’s tile to land a jump, with followers behind them
- **THEN** both opposing beetles collapse without dropping cargo; followers remain standing without additional alerts
- **AND** rotating and winding one does not restart the other until it too is wound

#### Scenario: Correct a route remotely
- **WHEN** a player removes an impassable wall or fixes a missing filter, rotates the affected beetle if needed and explicitly winds it from another surface
- **THEN** the beetle stands up, clears its alert and resumes on a legal heading without moving cargo between surfaces

#### Scenario: A real obstruction remains after traffic clears
- **WHEN** a waiting courier finds a permanent impassable obstacle in its lane after a vehicle leaves
- **THEN** it folds and alerts for obstruction with its basket intact; removing that obstacle alone does not restart it

### Requirement: Independent courier research
Separate force research paths SHALL raise basket capacity, improve automatic winding and extend spring range in two steps from 320 to 640 to 1,280 walking tiles. Each first level SHALL require Clockwork couriers alongside automation science; second levels retain their existing prerequisites. The burner loop MUST remain usable without science packs. Only springs change travel speed. No upgrade SHALL require replacement equipment or grant free energy.

#### Scenario: Improve just the basket
- **WHEN** only basket research completes and a loader serves a compatible large stack
- **THEN** a full-basket setting follows the new attainable capacity, explicit minima still apply up to that capacity, and transfers still obey filters and one-second service
- **AND** robot-built copies retain the chosen loading policy but gain neither cargo nor another force’s research

#### Scenario: Improve just winding
- **WHEN** a burner and electric winder each charge from empty and then service identical partially unwound visitors after winding research
- **THEN** both replenishment and sufficiently funded service take less time, but the same missing joules are paid and the available tile count is unchanged

#### Scenario: Improve just range
- **WHEN** spring research is completed without faster winding, including while a beetle is away from its winder
- **THEN** walking and jumping speed increase, but existing charge buys exactly the same remaining distance; buffers can fund full springs of 3,200 kJ and 6,400 kJ at the respective levels
- **AND** manual recovery restores the researched range; circuit deployment requires a clear exit, one spare and the full researched charge, and local signals report actual energy and remaining tiles

#### Scenario: Upgrade during service
- **WHEN** research changes during a winding or deployment and the trip is cold-reloaded
- **THEN** that service honors its original terms once and subsequent services use the new terms; disabling or deconstructing the winder cannot duplicate stock, charge or the visitor

#### Scenario: Research in motion
- **WHEN** a force finishes spring research while one beetle is partway through a tile and another is airborne
- **THEN** each completes the current tile or jump at its original speed and uses the new tier from the next leg, without changing another force, replaying an instruction or adding charge

### Requirement: Automatic straight building jumps
A courier facing a building obstruction SHALL automatically jump straight to the first legal landing in range without a pad, at twice its walking speed (8, 12 or 16 tiles/s). It MUST reserve a clear landing and afford the entire jump before takeoff. It SHALL NOT jump to bypass queued couriers, ground traffic, water, cliffs, gates controlling its route or a required instruction. Unobstructed movement remains walking.

#### Scenario: Clear a building and land on the last joule
- **WHEN** an empty or loaded courier with 40 kJ faces three building tiles followed by a stop winder four tiles from its center
- **THEN** it visibly arcs with its cargo and moving shadow, lands after 30, 20 or 15 movement ticks respectively, pays 40 kJ once including the landing tile, docks at zero without a walking surcharge and can wind and repeat
- **AND** landing on an arrow applies that instruction once; a junction landing requires fair admission and a clear reserved exit

#### Scenario: An occupied landing is not a longer jump
- **WHEN** two couriers compete for one landing or its required exit is temporarily occupied
- **THEN** only an admitted courier jumps; the other waits upright without spending energy, skipping the first landing or passing traffic, and retries when clear
- **AND** an ordinary walking queue, head-on encounter or closed routing gate retains its previous behavior

#### Scenario: No safe launch
- **WHEN** the obstacle exceeds reach, terrain forbids crossing or the courier lacks even one tile's required charge
- **THEN** no partial jump, debit or landing reservation occurs, the applicable obstruction or exhaustion breakdown retains cargo and deliberate recovery remains available

#### Scenario: Interrupted flight
- **WHEN** the game is saved midair, a landing becomes invalid, the courier is removed or destroyed, or transport is disabled
- **THEN** an uninterrupted reload matches the original path and remaining charge; an invalidated landing safely returns the courier to its origin or local recovery, never into another occupant
- **AND** stopped or cancelled flights leave no stale reservations or second payment; normal recovery and destruction rules apply, including no replay after reactivation

## ADDED Requirements

### Requirement: Player-controlled circulation
Couriers SHALL follow the programmed route even when every pass-through destination is satisfied. They MUST NOT park, add a departure delay or seek another destination based on remote demand. Ordinary station waits, instructions, service, traffic and circuit conditions still apply.

#### Scenario: Satisfied stops and player-controlled dispatch
- **WHEN** a full starter beetle passes three supplied unloaders each targeting four matching items, with an open return route through a fueled winder and loader
- **THEN** it returns with all 12 items, pays normal travel costs and sets out again without a demand check
- **AND** closing the only matching exit of a wired junction holds it without draining range; reopening that exit lets it continue

#### Scenario: A delivery round feeds the remaining stops
- **WHEN** that beetle revisits the same pass-through stops with the first still satisfied and the others empty
- **THEN** it leaves four at each empty stop and returns with four, without changing capacity, service time, filters or the loader's top-up policy
