# Spec Delta

## ADDED Requirements

### Requirement: Selective transfer on ordinary channels
An ordinary channel SHALL default to pass-through. Players SHALL be able to select pickup or delivery, one adjacent side and optional item filters without a station. Only compatible same-force chests or finished machine outputs and recipe inputs on that surface qualify. Each arrival SHALL have at most one service attempt, even if departure waits.

#### Scenario: Feed a row of machines
- **WHEN** a crate takes finished plates from a machine and visits two compatible machines with room for part and then the remainder
- **THEN** only accepted plates move, the second receives the remainder and the empty is available on the next lap without removing ingredients, fuel or modules
- **AND** an unconfigured neighbor, nonmatching filter, missing target, changed recipe or marked machine cannot claim the load; restoring eligibility works on a subsequent visit

#### Scenario: Gate one contact
- **WHEN** a wired pickup permits iron below a threshold and a delivery has a separate false condition
- **THEN** each samples its own condition before service, a false condition skips only that transfer, and a true condition never overrides a filter or capacity
- **AND** disabling either condition restores its unwired behavior without changing flow, the other condition or sluice S

### Requirement: Pump-managed circulating fleet
A player SHALL supply and retrieve real empty crates at the pump by hand or inserter. The pump SHALL pursue a nonnegative manual target with optional circuit override. It MUST NOT launch without stock, operating current or safe space, fill the last free seat, or retire a loaded crate.

#### Scenario: Start and drain without wires
- **WHEN** more crates are requested than available, stock is replenished, then the target drops to zero under sustained supply
- **THEN** launches use only actual stock and available seats; while above target new pickups pause, deliveries continue and passing empties return to reserve until the target is met
- **AND** a full reserve or unavailable destination leaves excess crates afloat and inspectable; making room resumes recovery without duplication

#### Scenario: Override and restore
- **WHEN** circuit control is enabled, the chosen input rises above capacity, falls below zero or disappears, then control is disabled
- **THEN** the request is capacity-limited, negative or absent signals request zero, and switching off restores the unchanged manual target without consuming feedback from the pump's own reports

### Requirement: Circuit inventory of one flume system
The pump SHALL report the actual circulating crate total, empty and loaded counts and onboard item counts by item and quality. Include covered, blocked and unpowered sections still connected to that pump. Exclude reserve, external inventories and salvage. Counts SHALL reflect settled transfers by the next output update without repeated route scans.

#### Scenario: Follow one changing load
- **WHEN** a mixed-quality fleet moves underground, partially unloads, stops, spoils, resumes, retires an empty and loses an occupied section
- **THEN** at each settled reading empty plus loaded equals total, an internal move never doubles a stack and only current contents are reported, including spoil products

#### Scenario: Rewire or divide a loop
- **WHEN** a path splits, reconnects, gains a conflicting pump, is disabled or is restored from a save
- **THEN** each valid pump reports only its own connected fleet, conflicting or disabled pumps clear outputs and restoration does not duplicate readings or forward unrelated inputs

### Requirement: Retire dedicated flume stations
Loaders and collectors SHALL no longer be craftable, placeable as working stations, required for service or usable as a fallback. Old equipment and plans SHALL convert to ordinary channel positions without guessing transfer targets. Old inventories and occupied seats MUST remain recoverable exactly once.

#### Scenario: Upgrade a working factory
- **WHEN** a populated loop with buffered stacks, spare crates, partial unloading, a moving boat and a queue is upgraded, including with flumes disabled first
- **THEN** converted tiles retain orientation and connectivity, buffered contents are returned or visibly recoverable with metadata intact, and no new cargo is taken until contacts are configured
- **AND** the pump starts from actual afloat count, paid movement, contents, fill and order survive, and reload, subsequent mining or re-enabling cannot recreate a transfer

#### Scenario: Rebuild without old services
- **WHEN** old items, ghosts or an imported station blueprint are used after upgrade
- **THEN** the equivalent passive channel is obtainable with no duplicated stock or hidden working station, obsolete inventory connections are identified and configured channels can repeat the trip without either retired role

## MODIFIED Requirements

### Requirement: Independent item transport
Hydraulic flumes SHALL be enabled by default through their own startup setting and unlock as a complete craftable system in Factorio 2.1 with base alone or with Space Age. They SHALL operate within one force and surface without altering ordinary transport.

#### Scenario: Research and build without other methods
- **WHEN** a player researches flumes in either edition with no other transport method from the mod enabled
- **THEN** the player can craft the pump, channels, covered crossing, sluice and wooden crates using base-game ingredients and complete a delivery

#### Scenario: Keep neighboring systems separate
- **WHEN** normal belts, inserters, other forces' channels or a matching layout on another surface border or overlap the route in map coordinates
- **THEN** no cargo or current crosses those boundaries and ordinary logistics continue normally; inserters can supply or retrieve pump reserve crates but cannot take or add passing freight

### Requirement: Closed directed current
The selected working fluid SHALL propel crates at the speed of the installed pump and fluid combination only along directed routes from the outlet back to the intake of the single powered pumping station in a connected flume system. Gates and cargo queues SHALL NOT obstruct the current itself.

#### Scenario: Open path or conflicting direction
- **WHEN** a return is cut or a channel is reversed on one of two parallel paths
- **THEN** crates stop on the invalid stretch, no new crates enter it, and the intact filled path remains available
- **AND** repairing and filling the stretch restores service without resetting its cargo

#### Scenario: Competing pumps
- **WHEN** a player joins two pumps into the same system
- **THEN** that system visibly stops until separated or reduced to one pump; unrelated loops continue

#### Scenario: Power interruption
- **WHEN** the pump exhausts its electrical supply during transit
- **THEN** movement and channel transfers and fleet changes stop without losing position, fluid or cargo and resume automatically when powered

### Requirement: Physical crate cycle
A pump SHALL launch real empty crates from its reserve. Pickup channels SHALL fill only passing empties with one compatible batch of at most 48 items, bounded by the native stack limit and one quality. Delivery channels SHALL give the accepted quantity to their selected destination. The same crate SHALL continue physically through the loop until retrieved.

#### Scenario: One crate makes two trips
- **WHEN** a supplied pickup has multiple batches, a powered pump requests one crate and receives its first empty
- **THEN** nothing leaves the source before the empty arrives, one batch leaves with it, and the next waits for its physical return
- **AND** a final partial batch travels without waiting for more cargo

#### Scenario: A useful return journey
- **WHEN** an empty crate reaches another supplied pickup after unloading
- **THEN** it can carry a different batch to the next delivery; a loaded crate passes a pickup unchanged and an empty passes a delivery unchanged

### Requirement: Finite queues and backpressure
Crates SHALL travel single-file through bends and service points without overtaking or overlap. Occupied exits and gates SHALL cause backpressure, but refusal by a building SHALL NOT block circulation.

#### Scenario: Full or partially available destination
- **WHEN** a delivery destination accepts none or only part of a load
- **THEN** the same crate proceeds with its remainder and can serve another destination without waiting for space in the first
- **AND** if a gate instead blocks the exit, a visible queue forms beneath a moving current, launches respect capacity and clearing the gate never repeats that visit

#### Scenario: Return path temporarily blocked
- **WHEN** the exit is occupied after unloading
- **THEN** the empty crate waits there, cannot be reused remotely, and leaves once space opens without repeating the delivery

### Requirement: Circuit override at the sluice
The sluice SHALL use the summed virtual signal S on its connected wires: positive forces the straight exit, negative forces the side exit, and zero or disconnected restores automatic routing. Selection SHALL bind only when a crate enters the exit.

#### Scenario: Forced exit unavailable
- **WHEN** a circuit selects a blocked or stagnant exit while the other is open
- **THEN** the crate waits without diverting or stopping the current; changing the signal can release it to the other exit
- **AND** subsequent changes cannot redirect an already admitted crate

### Requirement: Cargo identity and recovery
Every crate and cargo stack SHALL have exactly one owner through loading, transit, waiting, unloading and removal. Preserve native item state, including quality and normal spoilage. Reject any unsupported stack before transfer and visibly explain the refusal.

#### Scenario: Stateful freight
- **WHEN** a supported stack with item-specific data or perishable cargo waits through an outage and reload
- **THEN** the recipient gets the same state or its normal aged result, not a fresh item, a duplicate or an equivalent count of generic items

#### Scenario: Remove occupied infrastructure
- **WHEN** a player or robot mines an occupied pump, channel or crossing end, or it is destroyed
- **THEN** affected crates and contents remain recoverable exactly once at the site or through mining returns, even if the receiving inventory is full
- **AND** unaffected crates remain on their sections until a valid path exists

#### Scenario: Cold reload
- **WHEN** a save is reopened mid-trip, with a waiting gate or after partial unloading
- **THEN** positions, queue order, next turns, fill and outstanding contents match uninterrupted play without repeating an earlier transfer

### Requirement: Construction without copying stock
Blueprints and construction robots SHALL reproduce pump tier, selected fluid, manual target, target control, channel modes, relative neighbors, filters, circuit conditions, layout, orientations, crossing endpoints and included circuit wiring without copying fluid, cargo, crates or live routing state.

#### Scenario: Rebuild a working layout
- **WHEN** robots build a blueprint of a populated loop in a different order after rotation or reflection
- **THEN** contacts track the transformed sides, ghosts do not conduct flow or transfer, the completed copy starts dry and empty, and it works after its own selected fluid, power, crates and cargo are supplied

### Requirement: Readable machinery
Players SHALL be able to identify direction, loaded versus empty crates, sluice selection and stalled freight at game scale. Directional motion and localized status cues SHALL distinguish missing, incompatible or mixed fluid, missing return, conflicting pumps, power failure and congestion without relying on color alone.

#### Scenario: Diagnose the stoppage
- **WHEN** a queue at a forced blocked exit is followed by a power cut and restoration
- **THEN** the player sees flowing fluid beneath the queue, then still fluid and a power indication, then renewed flow with the queue still present until space opens; no floating status sentences or built direction arrows appear even in Alt-mode

#### Scenario: Inspect a dry bend
- **WHEN** a player previews a channel, places it and inspects a dry bend or a sluice
- **THEN** preview cues disappear on construction, selection identifies outlets and faults without color alone, and working currents, crate contents and gate movement remain visible without overlays

### Requirement: Invest in stations rather than path length
A standard water loop SHALL cost 30% of the iron in a red belt spanning the same reference distance. The pump alone SHALL account for more than half that bill, with open channels cheaper per tile than before. The separately researched advanced pump SHALL cost more than the standard one and require electric engine units and other components.

#### Scenario: Price a complete ore circuit
- **WHEN** pricing the 100-tile trip with 207 channels, one standard pump, 52 crates, five pipes and an offshore pump at whole crafts without productivity
- **THEN** the bill contains 345 iron plates versus 1,150 for 100 red belts; report wood, copper and initial fill separately

### Requirement: Independent pump and fluid progression
The base system SHALL move larger batches than the old 30-item crates at less than 4 tiles/s while maintaining throughput. Advanced pumps and lubricant SHALL unlock through independent research in either edition. Installing either alone SHALL provide blue-belt throughput; installing both SHALL provide 60 items/s without stacking.

#### Scenario: Measure all four combinations
- **WHEN** the reference loop is continuously supplied with ore in full attainable batches and drained after warm-up over complete laps
- **THEN** standard water delivers 30 items/s, advanced water 45, standard lubricant 45 and advanced lubricant 60, counting only collected ore
- **AND** empty launches and each pickup are each limited to one successful service per four pump steps, including after clearing a queue; no second pump, added crate supply or continuous makeup fluid is needed

#### Scenario: Unlock either first
- **WHEN** only one upgrade is researched
- **THEN** its 45 items/s configuration works without the other unlock; research alone neither replaces the pump nor changes retained fluid
- **AND** copying settings or using construction robots cannot enable an unresearched tier
