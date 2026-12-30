# clockwork-couriers Specification

## Purpose

Let players program pre-electric item deliveries with visible spring-driven beetles, ground instructions and mechanical stations, then automate routing and fleet management with circuits.

## Requirements

### Requirement: Mechanical start and compatible progression
Clockwork Couriers SHALL work independently in Factorio 2.1 base and Space Age. Crafting four iron gear wheels SHALL automatically complete the visible Clockwork couriers root for a new force, unlocking handcrafting of a courier, arrows, both cargo stations, junctions and a burner winder without a lab, science packs or electricity. Electricity and circuit control SHALL extend rather than replace the mechanical route.

#### Scenario: First delivery before power
- **WHEN** a new force completes the trigger, builds a loop from starting materials and supplies fuel and stock without electricity
- **THEN** a beetle loads, delivers, winds and returns for another trip, including through a mechanical sorter

#### Scenario: Later upgrades
- **WHEN** electronics and then the circuit network are unlocked or already known on an existing save
- **THEN** electric winders and then wire controls on externally connected devices are available to the same fleet without replacing couriers, changing vanilla transport or requiring another method

#### Scenario: Complete the starter milestone once
- **WHEN** a new force crafts three iron gear wheels, saves, reloads and crafts the fourth
- **THEN** the six starter recipes stay locked until the fourth craft and unlock together without consuming the gears again or granting any upgrades
- **AND** receiving gears without crafting does not complete the trigger, and a different fresh force remains locked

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
Players SHALL be able to distinguish travelling, waiting, parked, servicing and collapsed couriers, inspect remaining walking-equivalent tiles and cargo, and identify station exit, service mode, junction routing and stored winding energy without relying on color alone.

#### Scenario: Observe the loop
- **WHEN** a player watches a delivery at factory zoom and inspects a courier
- **THEN** articulated legs, a winding key, visible basket contents, scoop, tipping basket, flywheel and winding chuck reflect actual movement and service; inspection shows the cargo, status and remaining range

#### Scenario: Inspect a stopped beetle
- **WHEN** a player toggles Alt-mode near a blocked or collapsed courier
- **THEN** its pose, cargo and useful route markers remain legible, with a specific cause on inspection and applicable alerts rather than repeated floating prose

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
Loaders SHALL have an adjustable minimum departure load defaulting to a full attainable basket. A stop SHALL wait for a sufficient compatible batch, then load once up to capacity. Constant zero SHALL replace the loader pass-through checkbox and take what is available once without waiting for the minimum. A supplied load takes one simulation second.

#### Scenario: Batch becomes available
- **WHEN** an empty beetle needs 12 items and only five are available at a stop
- **THEN** the five remain in station storage until the remaining seven are available; the loader then performs one operation
- **AND** with a lower minimum and more stock it takes more than the minimum up to capacity

#### Scenario: Opportunistic pickup
- **WHEN** the same empty beetle passes a loader offering only five items with a constant minimum of zero
- **THEN** it leaves with five; if no transfer is possible it skips the operation

#### Scenario: Signal minimum versus explicit zero
- **WHEN** a researched loader with a saved signal receives a positive combined red and green value
- **THEN** it uses that minimum up to attainable capacity at service, including the final transfer check
- **AND** zero, a negative or missing signal, or disconnection means Full, never pass-through. Reconnection restores the saved selection unless replaced.

### Requirement: Unload against local demand
Unloaders SHALL respect an adjustable target for matching stock in the station, unrestricted by default. A stop SHALL unload progressively until empty. A pass-through SHALL deliver at most the current deficit that fits and leave with the balance. A supplied unload takes one simulation second; prolonged service SHALL NOT repeat the full animation per item.

#### Scenario: Smaller target than basket
- **WHEN** a beetle brings 12 items to a stop holding four against a target of five
- **THEN** it deposits one, waits with eleven and feeds openings as stock is consumed until empty, never overfilling the target

#### Scenario: Distribution round
- **WHEN** the same delivery visits a pass-through with the same initial stock
- **THEN** it deposits one and continues with eleven; a full or satisfied destination takes nothing and does not detain it

### Requirement: Buffered mechanical winding
Burner winders SHALL accept standard chemical fuels independently of cargo. Electric winders SHALL use supplied electricity. Both SHALL charge a flywheel holding two full springs at the current range tier independently of visits, cease charging at capacity, transfer only missing spring energy and provide cardinal departures. A fully supplied automatic winding takes two simulation seconds initially; winding research SHALL shorten service and increase recharge rate for both types.

#### Scenario: Stored reserve and interrupted service
- **WHEN** power or fuel runs out during a stop visit
- **THEN** the winder uses available reserve, retains partial progress and waits for sufficient new energy to release a fully wound beetle without burning its cargo

#### Scenario: Pass-through with low reserve
- **WHEN** a partially wound courier visits a pass-through winder
- **THEN** it takes at most the available top-up and departs without waiting for replenishment; no visit creates free energy or permits movement at zero range

### Requirement: Protected crossing and fair admission
Junction plates SHALL always route by cargo. They SHALL admit only one courier at a time with a clear departure. Incoming directions SHALL receive round-robin service among eligible approaches, skipping empty or obstructed ones.

#### Scenario: Blocked eastbound queue
- **WHEN** the eastbound exit is occupied while a southbound approach has a clear path
- **THEN** eastbound traffic waits outside the crossing and southbound traffic can pass; clearing the exit restores the eastbound turn in the fair rotation

#### Scenario: Continuous contention
- **WHEN** all four approaches repeatedly have eligible couriers
- **THEN** each receives a turn before one receives a second, independent of cargo distribution history

### Requirement: Circuit-first routing and strict distribution
Each junction SHALL have four rows of five independent item/quality slots ordered clockwise from its facing. Choose the first matching row, otherwise the first unfiltered row. No routing switch, per-exit gates or tie rotation. Never change an admitted courier's reservation.

#### Scenario: Equal filters under congestion
- **WHEN** multiple sides match, even if an earlier row is blank or a later match has stricter quality
- **THEN** take the first match, waiting for that exit if obstructed, without a no-route alert
- **AND** an empty basket or unmatched item takes the first unfiltered side, including the facing on a fresh junction

#### Scenario: Electrical overflow versus physical obstruction
- **WHEN** a researched, externally wired junction sees a nonzero E, S, W or N value on combined red and green
- **THEN** only that compass row uses the first five item signals with the same signed value, ordered by item name and quality, matching that quality exactly; exclude fluids and virtual signals
- **AND** the live slots are read-only, no matching signals means no items allowed on that side, and zero or disconnection restores manual slots without an enable switch

#### Scenario: Disabled route versus absent match
- **WHEN** no row matches and no unfiltered row exists
- **THEN** wait upright before entry with cargo and charge intact and a force map alert. Retry automatically, clearing the alert when a route exists. Save/reload, disabling, removal and changed signals must not replay an admitted crossing or leave a stale alert.

### Requirement: Breakdown and deliberate recovery
Head-on deadlock, a permanent obstruction without a legal jump, or exhaustion SHALL stop affected couriers with a distinct folding and ground-drop animation, preserved cargo and a cause-specific map alert for their force. Clearing the cause SHALL NOT restart them. Authorized players SHALL be able to rotate and fully wind them locally or in remote view without a robot.

#### Scenario: Two couriers meet head-on
- **WHEN** two couriers face each other on adjacent tiles or each needs the other’s tile to land a jump, with followers behind them
- **THEN** both opposing beetles collapse without dropping cargo; followers remain standing without additional alerts
- **AND** rotating and winding one does not restart the other until it too is wound

#### Scenario: Correct a route remotely
- **WHEN** a player removes an impassable wall, rotates the affected beetle if needed and explicitly winds it from another surface
- **THEN** the beetle stands up, clears its alert and resumes on a legal heading without moving cargo between surfaces

#### Scenario: A real obstruction remains after traffic clears
- **WHEN** a waiting courier finds a permanent impassable obstacle in its lane after a vehicle leaves
- **THEN** it folds and alerts for obstruction with its basket intact; removing that obstacle alone does not restart it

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
Blueprints SHALL reproduce arrows, stations, junction routings, directions, thresholds, filters, circuit settings and wiring but never courier entities, cargo, reserves, charge, visitors or rotation history. Construction robots SHALL be able to rebuild that infrastructure and remove courier equipment safely.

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

### Requirement: Preserve starter entitlement on upgrade
Forces with pre-trigger access SHALL retain the mechanical start on upgrade without repeating the milestone. Later initialization, settings changes and force creation SHALL NOT grant that entitlement to unrelated new forces.

#### Scenario: Upgrade a working colony of beetles
- **WHEN** a pre-trigger save with earned upgrades and a courier in service is upgraded, reconfigured and cold-reloaded
- **THEN** the root remains complete and the old recipes, upgrades, remaining charge, cargo and pending service survive without a second payout
- **AND** a newly created force still needs four crafts, even if it copies a researched force's blueprint

#### Scenario: Toggle the method
- **WHEN** the method is disabled on a populated save and later enabled again
- **THEN** while disabled neither the root nor its recipes are available, stored goods remain recoverable and unrelated methods keep working
- **AND** re-enabling restores prior access without unlocking incomplete research or duplicating a trip

### Requirement: Automatic straight building jumps
A courier facing a building obstruction SHALL automatically jump straight to the first legal landing in range without a pad, at twice its walking speed (8, 12 or 16 tiles/s). It MUST reserve a clear landing and afford the entire jump before takeoff. It SHALL NOT jump to bypass queued couriers, ground traffic, water, cliffs, a junction without a route or a required instruction. Unobstructed movement remains walking.

#### Scenario: Clear a building and land on the last joule
- **WHEN** an empty or loaded courier with 40 kJ faces three building tiles followed by a stop winder four tiles from its center
- **THEN** it visibly arcs with its cargo and moving shadow, lands after 30, 20 or 15 movement ticks respectively, pays 40 kJ once including the landing tile, docks at zero without a walking surcharge and can wind and repeat
- **AND** landing on an arrow applies that instruction once; a junction landing requires fair admission and a clear reserved exit

#### Scenario: An occupied landing is not a longer jump
- **WHEN** two couriers compete for one landing or its required exit is temporarily occupied
- **THEN** only an admitted courier jumps; the other waits upright without spending energy, skipping the first landing or passing traffic, and retries when clear
- **AND** an ordinary walking queue, head-on encounter or missing route retains its previous behavior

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

### Requirement: Live courier controls
Stations, winders and junctions SHALL use vanilla-style controls with immediate valid edits and no Apply. Circuit commands, directional filter overrides and output settings SHALL be distinct from manual settings and operate only after the required research and with an external red or green connection. Helper links and ghosts SHALL NOT count. Preserve manual choices independently of circuit overrides.

#### Scenario: Configure a mechanical route
- **WHEN** a player uses ordinary opening or the courier configuration shortcut to set service, a filter, a completed threshold or a junction exit without wires
- **THEN** the next eligible decision reflects the edit, clearing a minimum deliberately can restore full-basket behavior, and closing or reopening needs no extra commit
- **AND** native rotation and flips set departure on all stations; no exit selector is shown. Unloaders and winders retain separate options to leave with cargo or a partial charge.
- **AND** station stock, fuel and stored beetles use their actual public slots with native transfers and restrictions; no basket is exposed as a chest

#### Scenario: Disconnect a command network
- **WHEN** a researched winder with a saved manual choice, a signal-filtered junction and a reporting station lose the last external connection while the UI is open or closed
- **THEN** circuit controls hide, manual choices and junction rows resume, and reporting stops without duplicating a deployment or changing carried goods
- **AND** reconnecting a silent wire restores saved options with zero inputs, including Wind when neither command is positive; enabling a fleet report does not count stored beetles

#### Scenario: Copy settings without a fleet
- **WHEN** a robot rebuilds a wired plan in stages or a stale player edits a replaced station
- **THEN** valid configuration survives without copying visitors, energy, signals or stock; only actual wires activate circuit behavior and stale edits affect nothing

### Requirement: Player-controlled circulation
Couriers SHALL follow the programmed route even when every pass-through destination is satisfied. They MUST NOT park, add a departure delay or seek another destination based on remote demand. Ordinary station waits, instructions, service, traffic and circuit conditions still apply.

#### Scenario: Satisfied stops and player-controlled dispatch
- **WHEN** a full starter beetle passes three supplied unloaders each targeting four matching items, with an open return route through a fueled winder and loader
- **THEN** it returns with all 12 items, pays normal travel costs and sets out again without a demand check
- **AND** removing the only match when all sides have filters holds it without draining range; restoring the match lets it continue

#### Scenario: A delivery round feeds the remaining stops
- **WHEN** that beetle revisits the same pass-through stops with the first still satisfied and the others empty
- **THEN** it leaves four at each empty stop and returns with four, without changing capacity, service time, filters or the loader's top-up policy

### Requirement: Courier thresholds and single filter slots
Station limits SHALL offer a synchronized slider and exact integer input. Only a wired loader also offers signals in the same picker. Set minimum load is off for Full; clearing restores Full. Each cargo station SHALL have its own single inserter-style filter slot with all supported quality choices inside the picker, not a separate comparator beside it.

#### Scenario: Distinguish full from a fixed minimum
- **WHEN** a player opens the loader normally or by shortcut, accepts 17, reopens and deliberately clears the minimum
- **THEN** the first choice persists as 17 and the second visibly selects Full, tracking attainable capacity after research rather than storing a fixed amount
- **AND** fixed values 0 through 48 remain available; an unfinished blank, cancellation or rejected input does not silently select Full or change inventory

#### Scenario: Limit unloading
- **WHEN** a player sets a stock target from 0 through 2147483647 using the displayed value
- **THEN** the exact accepted amount governs subsequent service without Apply, zero means unlimited and closing the picker returns to the same station

#### Scenario: Compare qualities without changing routes
- **WHEN** the player picks unrestricted, exact or comparison quality on a station, then clears one slot using the inserter gesture
- **THEN** each slot conveys its own item and quality rule, clearing affects only that slot and existing station service rules remain intact
- **AND** without quality support only item selection is shown; no slot adds a list mode or extra filters
