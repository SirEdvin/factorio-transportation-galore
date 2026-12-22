# hydraulic-flumes Specification

## Purpose

Hydraulic flumes move batches of items through open industrial channels. Players build a powered water circuit and manage a finite supply of reusable crates rather than laying a one-way conveyor.

## Requirements

### Requirement: Independent item transport
Hydraulic flumes SHALL be enabled by default through their own startup setting and unlock as a complete craftable system in Factorio 2.1 with base alone or with Space Age. They SHALL operate within one force and surface without altering ordinary transport.

#### Scenario: Research and build without other methods
- **WHEN** a player researches flumes in either edition with no other transport method from the mod enabled
- **THEN** the player can craft the pump, channels, covered crossing, sluice, loader, collector and wooden crates using base-game ingredients and complete a delivery

#### Scenario: Keep neighboring systems separate
- **WHEN** normal belts, inserters, other forces' channels or a matching layout on another surface border or overlap the route in map coordinates
- **THEN** no cargo or current crosses those boundaries and ordinary logistics continue normally; inserters can service station inventories but cannot take or add passing freight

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
- **THEN** movement and station transfers stop without losing position, fluid or cargo and resume automatically when powered

### Requirement: Water is a fill cost
A pump SHALL draw the selected fluid from a standard pipe connection to fill new route sections. Filled sections SHALL retain that fluid unless explicitly flushed without continuing supply, including through power cuts and reconnection. Removing a section SHALL discard only its own fill.

#### Scenario: Prime once
- **WHEN** a dry water-mode loop receives insufficient water or a non-water supply
- **THEN** it cannot carry freight until the remaining water is supplied
- **AND** after filling, disconnecting the pipe permits repeated trips with no further water input

#### Scenario: Extend a running loop
- **WHEN** a new dry branch joins a filled loop
- **THEN** the existing route keeps working and the branch becomes usable only after its additional volume is supplied, without charging again for retained sections

### Requirement: Physical crate cycle
Loaders SHALL dispatch only real empty crates with available cargo, up to the smaller of the crate limit and one native stack of one item and quality. Collectors SHALL unload into accessible output inventories and release the same empty crates downstream. Empty returns SHALL traverse the channel, including the pump, before reuse.

#### Scenario: One crate makes two trips
- **WHEN** a loader holds more than one batch but no crates, then receives one crate
- **THEN** nothing leaves before the crate arrives, one batch leaves with it, and the next waits for its physical return
- **AND** a final partial batch travels without waiting for more cargo

#### Scenario: A useful return journey
- **WHEN** an empty crate reaches another supplied loader after unloading
- **THEN** it can carry a different batch to the next collector; a loaded crate passes a loader unchanged and an empty crate passes a collector unchanged

### Requirement: Finite queues and backpressure
Crates SHALL travel single-file through bends and stations without overtaking or overlap. A collector unable to finish a transfer SHALL retain the crate and all unaccepted contents, blocking following crates up to the available channel space.

#### Scenario: Full or partially available destination
- **WHEN** the collector accepts none or only part of a load and its approach fills
- **THEN** the queue backs up visibly, no extra launches enter occupied space, and the current continues moving
- **AND** freeing capacity delivers only the remainder and releases the crate exactly once

#### Scenario: Return path temporarily blocked
- **WHEN** the exit is occupied after unloading
- **THEN** the empty crate waits there, cannot be reused remotely, and leaves once space opens without repeating the delivery

### Requirement: Local traffic control
A two-exit sluice SHALL alternate successful passages between available exits in automatic mode, skipping unavailable exits. A two-input merge SHALL alternate successful admissions while both inputs wait. Only actual passage SHALL advance a turn.

#### Scenario: Alternate and bypass
- **WHEN** both exits flow and have space, then one backs up
- **THEN** successive crates alternate initially and use the free exit while the other is blocked

#### Scenario: Merge fairly
- **WHEN** two queued inputs compete for a single exit that repeatedly stops and starts
- **THEN** they enter in turn, one crate at a time; a lone ready input does not wait for absent traffic

### Requirement: Circuit override at the sluice
The sluice SHALL use the summed virtual signal S on its connected wires: positive forces the marked straight exit, negative forces the side exit, and zero or disconnected restores automatic routing. Selection SHALL bind only when a crate enters the exit.

#### Scenario: Forced exit unavailable
- **WHEN** a circuit selects a blocked or stagnant exit while the other is open
- **THEN** the crate waits without diverting or stopping the current; changing the signal can release it to the other exit
- **AND** subsequent changes cannot redirect an already admitted crate

### Requirement: Short covered crossings
A matched, aligned pair of covered flume ends SHALL carry one directed stream beneath intervening infrastructure with travel time and queue capacity corresponding to the traversed distance. The crossing SHALL NOT connect to an intersecting route.

#### Scenario: Independent crossing
- **WHEN** crates cross under a surface stream and the covered exit backs up
- **THEN** the covered stream queues back to its entrance while the surface stream continues independently

#### Scenario: Missing or incompatible end
- **WHEN** the opposite end is absent, reversed or beyond the displayed reach
- **THEN** the gap does not conduct either fluid or admit crates

### Requirement: Cargo identity and recovery
Every crate and cargo stack SHALL have exactly one owner through loading, transit, waiting, unloading and removal. Preserve native item state, including quality and normal spoilage. Reject any unsupported stack before transfer and visibly explain the refusal.

#### Scenario: Stateful freight
- **WHEN** a supported stack with item-specific data or perishable cargo waits through an outage and reload
- **THEN** the recipient gets the same state or its normal aged result, not a fresh item, a duplicate or an equivalent count of generic items

#### Scenario: Remove occupied infrastructure
- **WHEN** a player or robot mines an occupied station, channel or crossing end, or it is destroyed
- **THEN** affected crates and contents remain recoverable exactly once at the site or through mining returns, even if the receiving inventory is full
- **AND** unaffected crates remain on their sections until a valid path exists

#### Scenario: Cold reload
- **WHEN** a save is reopened mid-trip, with a waiting gate or after partial unloading
- **THEN** positions, queue order, next turns, fill and outstanding contents match uninterrupted play without repeating an earlier transfer

### Requirement: Construction without copying stock
Blueprints and construction robots SHALL reproduce pump tier, selected fluid, layout, orientations, crossing endpoints and included circuit wiring without copying fluid, cargo, crates or live routing state.

#### Scenario: Rebuild a working layout
- **WHEN** robots build a blueprint of a populated loop in a different order
- **THEN** ghosts do not conduct flow, the completed copy starts dry and empty, and it works after its own selected fluid, power, crates and cargo are supplied

### Requirement: Readable machinery
Players SHALL be able to identify direction, loaded versus empty crates, sluice selection and stalled freight at game scale. Directional motion and localized status cues SHALL distinguish missing, incompatible or mixed fluid, missing return, conflicting pumps, power failure and congestion without relying on color alone.

#### Scenario: Diagnose the stoppage
- **WHEN** a full collector is followed by a power cut and restoration
- **THEN** the player sees flowing fluid beneath the queue, then still fluid and a power indication, then renewed flow with the queue still present until space opens

### Requirement: Safe startup disablement
Turning flumes off SHALL prevent new production of flume equipment and stop flume operation without removing stored items or disabling unrelated logistics. Existing equipment SHALL remain recoverable by mining. Re-enabling SHALL NOT recreate recovered stock.

#### Scenario: Disable a populated system
- **WHEN** a populated save is opened with flumes disabled, part of the loop is mined and the save is reopened with flumes enabled
- **THEN** no disabled transport occurred, other methods remained functional, mined cargo is accounted for once and remaining crates resume only after the route is usable

### Requirement: Low simulation overhead
Flumes SHALL have negligible impact on update time when absent or idle and SHALL limit ongoing movement work to active traffic rather than repeatedly processing installed channel length.

#### Scenario: Unused and idle installations
- **WHEN** the same factory runs without flumes, with flumes enabled but none built, and with an idle installation
- **THEN** neither unused case shows a reproducible update-time increase beyond baseline variation; both avoid recurring channel walks and wake correctly when supplied

#### Scenario: Small working installation
- **WHEN** a supplied loop completes repeated deliveries beside a blocked branch
- **THEN** the active path keeps delivering without repeated visits to every waiting crate, and the blocked path resumes when cleared

### Requirement: Invest in stations rather than path length
A standard water loop SHALL cost 30% of the iron in a red belt spanning the same reference distance. Pumps and stations together SHALL account for more than half that bill, with open channels cheaper per tile than before. The separately researched advanced pump SHALL cost more than the standard one and require electric engine units and other components.

#### Scenario: Price a complete ore circuit
- **WHEN** pricing the 100-tile trip with 205 channels, one standard pump, one loader, one collector, 52 crates, five pipes and an offshore pump at whole crafts without productivity
- **THEN** the bill contains 345 iron plates versus 1,150 for 100 red belts; report wood, copper and initial fill separately

### Requirement: Independent pump and fluid progression
The base system SHALL move larger batches than the old 30-item crates at less than 4 tiles/s while maintaining throughput. Advanced pumps and lubricant SHALL unlock through independent research in either edition. Installing either alone SHALL provide blue-belt throughput; installing both SHALL provide 60 items/s without stacking.

#### Scenario: Measure all four combinations
- **WHEN** the reference loop is continuously supplied with ore in full attainable batches and drained after warm-up over complete laps
- **THEN** standard water delivers 30 items/s, advanced water 45, standard lubricant 45 and advanced lubricant 60, counting only collected ore
- **AND** fresh launches and circulating empties obey the same service limit, including after clearing a queue; no second pump, added crate supply or continuous makeup fluid is needed

#### Scenario: Unlock either first
- **WHEN** only one upgrade is researched
- **THEN** its 45 items/s configuration works without the other unlock; research alone neither replaces the pump nor changes retained fluid
- **AND** copying settings or using construction robots cannot enable an unresearched tier

### Requirement: Manual fluid changeover
A player SHALL explicitly flush the connected flume system at its pump before changing a retained fill. The action SHALL warn that it discards all flume fluid in that component, never external pipe contents or freight. It MUST NOT pump fluid back out, mix supplies or automatically displace a different fluid.

#### Scenario: Convert a loaded water loop
- **WHEN** the operator connects lubricant to a water-filled loop, then confirms a flush, selects researched lubricant and supplies it
- **THEN** connection alone does not convert it; flushing clears even covered and partial sections, pausing crates in place with their contents and order intact
- **AND** no path resumes until primed with the selected fluid and powered; after reload and disconnection of the supply, the same crates continue without a duplicate handoff

#### Scenario: Reconnect unlike sections
- **WHEN** sections filled with different fluids join or a pump is replaced
- **THEN** retained fluid is not converted or lost from intact sections; a mixed system visibly stops until separated or flushed, independent loops continue and the sluice circuit still controls exits after restart

#### Scenario: Upgrade or suspend an old save
- **WHEN** loading a pre-upgrade loop or disabling the feature during a changeover and then re-enabling it
- **THEN** old fill remains water, old pumps remain standard, and actual cargo, progress, selected mode and paid fill survive without free lubricant or replay; removal uses normal crate recovery
