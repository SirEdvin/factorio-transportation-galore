# Spec Delta

## ADDED Requirements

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

## MODIFIED Requirements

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

### Requirement: Visible mechanical state
Players SHALL be able to distinguish travelling, waiting, parked, servicing and collapsed couriers, inspect remaining walking-equivalent tiles and cargo, and identify station exit, service mode, junction routing and stored winding energy without relying on color alone.

#### Scenario: Observe the loop
- **WHEN** a player watches a delivery at factory zoom and inspects a courier
- **THEN** articulated legs, a winding key, visible basket contents, scoop, tipping basket, flywheel and winding chuck reflect actual movement and service; inspection shows the cargo, status and remaining range

#### Scenario: Inspect a stopped beetle
- **WHEN** a player toggles Alt-mode near a blocked or collapsed courier
- **THEN** its pose, cargo and useful route markers remain legible, with a specific cause on inspection and applicable alerts rather than repeated floating prose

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

### Requirement: Infrastructure-only construction plans
Blueprints SHALL reproduce arrows, stations, junction routings, directions, thresholds, filters, circuit settings and wiring but never courier entities, cargo, reserves, charge, visitors or rotation history. Construction robots SHALL be able to rebuild that infrastructure and remove courier equipment safely.

#### Scenario: Copy a running route
- **WHEN** a blueprint including parked, collapsed and moving beetles and a charged deploy winder is built by robots
- **THEN** the new route retains configured behavior with empty inventories, fresh arbitration and no deployed couriers; actual items and energy are required to start it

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
