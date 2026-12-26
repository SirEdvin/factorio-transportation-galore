# Spec Delta

## ADDED Requirements

### Requirement: Automatic straight building jumps
A courier facing a building obstruction SHALL automatically jump straight to the first legal landing in range without a pad. It MUST reserve a clear landing and afford the entire jump before takeoff. It SHALL NOT jump to bypass queued couriers, ground traffic, water, cliffs, gates controlling its route or a required instruction. Unobstructed movement remains walking.

#### Scenario: Clear a building and land on the last joule
- **WHEN** an empty or loaded courier with 40 kJ faces three building tiles followed by a stop winder four tiles from its center
- **THEN** it visibly arcs with its cargo and moving shadow, pays 40 kJ once including the landing tile, docks at zero without a walking surcharge and can wind and repeat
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

### Requirement: Preserve stored charge during capacity changes
Fivefold capacity SHALL apply to all new hand winds, automatic services and deployments without multiplying actual stored joules. Manual recovery SHALL still give the full current range. Winding speed research SHALL remain independent.

#### Scenario: Upgrade a busy fleet
- **WHEN** an old save contains a partially charged visitor, a beetle away, a partly filled flywheel and services already priced at the old rate
- **THEN** actual charge and fuel survive, old work completes once on the quoted terms, the next service uses the enlarged spring and neither research nor reload tops up a buffer
- **AND** both winder types can fully service all tiers, deployments require all new joules, and the panel and local circuit report actual remaining walking range or stored energy in their existing units

## MODIFIED Requirements

### Requirement: Spring budget and activation
A full winding SHALL last 320, 640 or 1,280 walking tiles (1,600, 3,200 or 6,400 kJ) by spring research level regardless of load. Walking SHALL consume 5 kJ per completed tile and jumping 10 kJ per tile from launch through landing; no other activity consumes range. New couriers SHALL start parked, empty and unwound unless placed for automatic activation at an operational winder. Explicit local or remote hand winding SHALL give a full charge without tools or consumables.

#### Scenario: Park and activate
- **WHEN** a beetle is placed off a winder and rotated
- **THEN** it remains stationary without a breakdown alert until wound, then leaves on its chosen heading

#### Scenario: Final step
- **WHEN** an empty or full beetle travels its last tile onto an operational stop winder
- **THEN** it docks before exhaustion is evaluated and can recharge; turns, waiting, loading and unloading cost no range
- **AND** away from a winder a depleted courier cannot take an extra step

### Requirement: Visible mechanical state
Players SHALL be able to distinguish travelling, waiting, parked, servicing and collapsed couriers, inspect remaining walking-equivalent tiles and cargo, and identify station exit, service mode, junction mode and stored winding energy without relying on color alone.

#### Scenario: Observe the loop
- **WHEN** a player watches a delivery at factory zoom and inspects a courier
- **THEN** articulated legs, a winding key, visible basket contents, scoop, tipping basket, flywheel and winding chuck reflect actual movement and service; inspection shows the cargo, status and remaining range

#### Scenario: Inspect a stopped beetle
- **WHEN** a player toggles Alt-mode near a blocked or collapsed courier
- **THEN** its pose, cargo and useful route markers remain legible, with a specific cause on inspection and applicable alerts rather than repeated floating prose

### Requirement: Buffered mechanical winding
Burner winders SHALL accept standard chemical fuels independently of cargo. Electric winders SHALL use supplied electricity. Both SHALL charge a flywheel holding two full springs at the current range tier independently of visits, cease charging at capacity, transfer only missing spring energy and provide cardinal departures. A fully supplied automatic winding takes two simulation seconds initially; winding research SHALL shorten service and increase recharge rate for both types.

#### Scenario: Stored reserve and interrupted service
- **WHEN** power or fuel runs out during a stop visit
- **THEN** the winder uses available reserve, retains partial progress and waits for sufficient new energy to release a fully wound beetle without burning its cargo

#### Scenario: Pass-through with low reserve
- **WHEN** a partially wound courier visits a pass-through winder
- **THEN** it takes at most the available top-up and departs without waiting for replenishment; no visit creates free energy or permits movement at zero range

### Requirement: Breakdown and deliberate recovery
Head-on deadlock, an obstruction without a legal jump, exhaustion and unmatched routing SHALL stop affected couriers with a distinct folding and ground-drop animation, preserved cargo and a cause-specific map alert for their force. Clearing the cause SHALL NOT restart them. Authorized players SHALL be able to rotate and fully wind them locally or in remote view without a robot.

#### Scenario: Two couriers meet head-on
- **WHEN** two couriers face each other in adjacent tiles and followers queue behind them
- **THEN** both opposing beetles collapse without dropping cargo; followers remain standing without additional alerts
- **AND** rotating and winding one does not restart the other until it too is wound

#### Scenario: Correct a route remotely
- **WHEN** a player removes an impassable wall or fixes a missing filter, rotates the affected beetle if needed and explicitly winds it from another surface
- **THEN** the beetle stands up, clears its alert and resumes on a legal heading without moving cargo between surfaces

### Requirement: Independent courier research
Separate force research paths SHALL raise basket capacity, improve automatic winding and extend spring range in two steps from 320 to 640 to 1,280 walking tiles. The starting burner loop MUST remain usable without research. No upgrade SHALL require replacing existing couriers or stations, change walking speed or grant free stored energy.

#### Scenario: Improve just the basket
- **WHEN** only basket research completes and a loader serves a compatible large stack
- **THEN** a full-basket setting follows the new attainable capacity, explicit minima still apply up to that capacity, and transfers still obey filters and one-second service
- **AND** robot-built copies retain the chosen loading policy but gain neither cargo nor another force’s research

#### Scenario: Improve just winding
- **WHEN** a burner and electric winder each charge from empty and then service identical partially unwound visitors after winding research
- **THEN** both replenishment and sufficiently funded service take less time, but the same missing joules are paid and the available tile count is unchanged

#### Scenario: Improve just range
- **WHEN** spring research is completed without faster winding, including while a beetle is away from its winder
- **THEN** existing charge buys exactly the same remaining distance; buffers can fund full springs of 3,200 kJ and 6,400 kJ at the respective levels
- **AND** manual recovery restores the researched range; circuit deployment requires a clear exit, one spare and the full researched charge, and local signals report actual energy and remaining tiles

#### Scenario: Upgrade during service
- **WHEN** research changes during a winding or deployment and the trip is cold-reloaded
- **THEN** that service honors its original terms once and subsequent services use the new terms; disabling or deconstructing the winder cannot duplicate stock, charge or the visitor
