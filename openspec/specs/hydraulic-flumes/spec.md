# hydraulic-flumes Specification

## Purpose

Hydraulic flumes move batches of items through open industrial channels. Players build a powered water circuit and manage a finite supply of reusable crates rather than laying a one-way conveyor.

## Requirements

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

### Requirement: Water is a fill cost
Both pump tiers SHALL accept the selected water or lubricant from either lateral side, charging four units per new section. Filled sections SHALL retain their fill through power loss, supply interruption and reconnection unless explicitly flushed. Circulation requires separate operating fluid. Removing a section SHALL discard only its own fill.

#### Scenario: Prime once
- **WHEN** a dry water-mode loop receives insufficient water or a non-water supply
- **THEN** it cannot carry freight until the remaining water is supplied
- **AND** after filling, exhaustion of accessible supply and paid time stops circulation but does not empty the loop; supplying operating fluid resumes it without another prime

#### Scenario: Extend a running loop
- **WHEN** a new dry branch joins a filled loop
- **THEN** the existing route keeps working and the branch becomes usable only after its additional volume is supplied, without charging again for retained sections

#### Scenario: Either side supplies the same pump
- **WHEN** a standard or advanced pump is rotated or mirrored and fed first from one flank, then the other, then both
- **THEN** either side alone can prime and run it without changing the route, both together pay only one bill and the pump does not bridge the two external networks
- **AND** an incompatible side is not drained, flushed or mixed with a valid feed on the other side

### Requirement: Physical crate cycle
A pump SHALL launch real empty crates from its reserve. Pickup channels SHALL fill only passing empties with one compatible batch of at most 48 items in wood or 96 in steel, bounded by the native stack limit and one quality. Delivery channels SHALL give the accepted quantity to their selected destination. The same crate SHALL continue physically through the loop until retrieved.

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

### Requirement: Local traffic control
A two-exit sluice SHALL alternate successful passages between available exits in automatic mode, skipping unavailable exits. A two-input merge SHALL alternate successful admissions while both inputs wait. Only actual passage SHALL advance a turn.

#### Scenario: Alternate and bypass
- **WHEN** both exits flow and have space, then one backs up
- **THEN** successive crates alternate initially and use the free exit while the other is blocked

#### Scenario: Merge fairly
- **WHEN** two queued inputs compete for a single exit that repeatedly stops and starts
- **THEN** they enter in turn, one crate at a time; a lone ready input does not wait for absent traffic

### Requirement: Circuit override at the sluice
The sluice SHALL use the summed virtual signal S on its connected wires: positive forces the straight exit, negative forces the side exit, and zero or disconnected restores automatic routing. Selection SHALL bind only when a crate enters the exit.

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
- **WHEN** a player or robot mines an occupied pump, channel or crossing end, or it is destroyed
- **THEN** affected crates and contents remain recoverable exactly once at the site or through mining returns, even if the receiving inventory is full
- **AND** unaffected crates remain on their sections until a valid path exists

#### Scenario: Cold reload
- **WHEN** a save is reopened mid-trip, with a waiting gate or after partial unloading
- **THEN** positions, queue order, next turns, fill and outstanding contents match uninterrupted play without repeating an earlier transfer

### Requirement: Construction without copying stock
Blueprints and construction robots SHALL reproduce pump tier, selected fluid, manual target, target control, signal assignments and both reporting switches, relative banks, manual filter slots and qualities, filter mode and toggles, both independent conditions including activation, operands and comparator, layout, orientations, crossing endpoints and included circuit wiring without copying fluid, cargo, crates, prepaid runtime, live signal values or routing state.

#### Scenario: Rebuild a working layout
- **WHEN** robots build a blueprint of a populated loop in a different order after rotation or reflection
- **THEN** contacts track the transformed sides, ghosts do not conduct flow or transfer, the completed copy starts dry and empty, and it works after its own selected fluid, power, crates and cargo are supplied

#### Scenario: Upgrade and reuse an existing setup
- **WHEN** existing or pasted settings specify pickup or delivery with a single lateral contact and threshold
- **THEN** Take or Put preserves the side, quality and first filter, inverting the old Enable if comparison once to preserve behavior, with Set filters off unless configured; an originally blank single filter remains unrestricted
- **AND** invalid restrictions and front/rear contacts revert to pass-through rather than redirecting service; a new blueprint restores manual settings even if circuit control was active when copied

### Requirement: Readable machinery
Players SHALL be able to identify direction, loaded versus empty crates, sluice selection and stalled freight at game scale. Directional motion and localized status cues SHALL distinguish missing, incompatible or mixed fluid, missing return, conflicting pumps, power failure and congestion without relying on color alone.

#### Scenario: Diagnose the stoppage
- **WHEN** a queue at a forced blocked exit is followed by a power cut and restoration
- **THEN** the player sees flowing fluid beneath the queue, then still fluid and a power indication, then renewed flow with the queue still present until space opens; no world text, floating arrows or permanent arrow trails appear even in Alt-mode

#### Scenario: Inspect a dry bend
- **WHEN** a player previews a channel, places it and inspects a dry bend or a sluice
- **THEN** preview cues disappear on construction and a simple yellow belt-style arrow painted on the exposed bed points downstream on straights, bends and merges, with one arrow per sluice outlet
- **AND** selection identifies outlets and faults without color alone, and working currents, crate contents and gate movement remain visible without overlays

#### Scenario: Walk behind a working channel on screen
- **WHEN** a character overlaps the image of a dry or running straight, bend, merge, pump, service fitting, sluice, crossing mouth or passing full crate in any orientation
- **THEN** flume parts, moving fluid and freight do not paint over the character; cargo remains legible outside the overlap and disappears correctly under covers
- **AND** at normal zoom with Alt off beside a vanilla transport belt, the bed arrows remain legible on dry and partially filled sections without selection; full sections hide them even when stopped, with no change to walking or collision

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
A standard water loop with wooden crates SHALL cost 30% of the iron in a red belt spanning the same reference distance. The pump alone SHALL account for 203 iron plates, more than half that bill, with open channels cheaper per tile than before. The separately researched advanced pump SHALL cost more than the standard one and require electric engine units and other components.

#### Scenario: Price a complete ore circuit
- **WHEN** pricing the 100-tile trip with 207 channels, one standard pump, 52 wooden crates, five pipes and an offshore pump at whole crafts without productivity
- **THEN** the bill contains 345 iron plates versus 1,150 for 100 red belts; report wood, copper and initial fill separately

### Requirement: Independent pump and fluid progression
With wooden crates, the base system SHALL move larger batches than the old 30-item crates at less than 4 tiles/s while maintaining throughput. Advanced pumps and lubricant SHALL unlock through independent research in either edition. With wooden crates, installing either alone SHALL provide blue-belt throughput; installing both SHALL provide 60 items/s without stacking.

#### Scenario: Measure all four combinations
- **WHEN** the wooden-crate reference loop has continuous operating fluid and is continuously supplied with ore in full attainable batches and drained after warm-up over complete laps
- **THEN** standard water delivers 30 items/s, advanced water 45, standard lubricant 45 and advanced lubricant 60, counting only collected ore
- **AND** empty launches and each pickup are each limited to one successful service per four pump steps, including after clearing a queue; no second pump or added crate supply is needed; both tiers use the same one unit per second of operating fluid

#### Scenario: Unlock either first
- **WHEN** only one of the pump and lubricant upgrades is researched with wooden crates in service
- **THEN** its 45 items/s configuration works without the other unlock; research alone neither replaces the pump nor changes retained fluid
- **AND** copying settings or using construction robots cannot enable an unresearched tier

### Requirement: Manual fluid changeover
A player SHALL explicitly flush the connected flume system at its pump before changing a retained fill. The action SHALL warn that it discards all flume fluid in that component, never external pipe contents or freight. It MUST NOT pump fluid back out, mix supplies or automatically displace a different fluid.

#### Scenario: Convert a loaded water loop
- **WHEN** the operator connects lubricant to a water-filled loop, then confirms a flush, selects researched lubricant and supplies it
- **THEN** connection alone does not convert it; flushing clears even covered and partial sections, pausing crates in place with their contents and order intact
- **AND** no path resumes until primed with the selected fluid, powered and supplied for operation; after reload, exhaustion and resupply, the same crates continue without a duplicate handoff

#### Scenario: Reconnect unlike sections
- **WHEN** sections filled with different fluids join or a pump is replaced
- **THEN** retained fluid is not converted or lost from intact sections; a mixed system visibly stops until separated or flushed, independent loops continue and the sluice circuit still controls exits after restart

#### Scenario: Upgrade or suspend an old save
- **WHEN** loading a pre-upgrade loop or disabling the feature during a changeover and then re-enabling it
- **THEN** old fill remains water, old pumps remain standard, and actual cargo, progress, selected mode and paid fill survive without free lubricant or replay; removal uses normal crate recovery

### Requirement: Rounded channel elbows
An ordinary channel with exactly one connected inlet perpendicular to its facing SHALL form a rounded steel elbow between those sides. The bed, walls and current SHALL meet the adjoining channels without gaps or stray straight rims. The turn SHALL be readable at normal zoom with Alt-mode off, without a separate item or manual shape selection.

#### Scenario: Follow either fluid around a bend
- **WHEN** a left or right bend in any orientation is dry, filled with water or filled with lubricant
- **THEN** the dry bed or filled channel follows the same curve, with the working current moving from inlet to outlet and the cargo distinguishable above it
- **AND** a backed-up queue leaves the current flowing, a power failure stops it, and inspection still identifies the outlet

#### Scenario: Rebuild a corner or turn it into a merge
- **WHEN** the player rotates a neighbor, adds or removes an inlet, or robots build the same blueprint in another order
- **THEN** the resulting connections determine the shape, including when fed from the side outlet of a sluice, without copying stock or requiring another item
- **AND** straight channels, channels without an inlet, merges, sluices, pumps and crossing mouths keep their ordinary appearance and behavior, including circuit-directed exit selection and merge priority

### Requirement: Crates follow the bend on the existing clock
Loaded and empty crates SHALL follow the curved channel with their cargo attached, retaining one queue position per tile and movement updates every two ticks. Bends SHALL NOT change pump timing, loading intervals, energy charges or delivery rates.

#### Scenario: Compare a bent journey with an equal number of straight steps
- **WHEN** the same crate travels unobstructed along equal-length routes with and without bends
- **THEN** it turns progressively between the inlet and outlet rather than pivoting at the tile center or cutting diagonally across adjacent tiles, and arrives after the same number of ticks
- **AND** standard water takes 24 ticks per step, either upgrade alone takes 16 and both take 12, with no intermediate movement updates on intervening ticks
- **AND** the fully supplied reference loop still delivers 30, 45, 45 and 60 ore/s respectively for standard water, advanced water, standard lubricant and advanced lubricant

#### Scenario: Queue across consecutive turns
- **WHEN** a sluice forced toward a blocked exit backs crates into adjacent same-handed or alternating bends
- **THEN** each crate waits on its own path without overlapping, overtaking or entering an occupied exit
- **AND** opening the exit releases the queue in order, delivering each outstanding load once and returning the same empties

### Requirement: Corner continuity across interruptions
A crate on a bend SHALL retain its position, cargo and remaining travel through a pause or reload. Changes to the channel layout SHALL NOT move it instantly to a different position, reroute a committed transfer or create a second owner.

#### Scenario: Pause and reopen a trip
- **WHEN** a save is reopened on either half of a turn, or a return cut, flush or startup disablement interrupts the turn
- **THEN** an uninterrupted reload matches the original path and timing, while a stopped trip holds its position until enabled, powered, filled and connected again
- **AND** resumption completes the remaining movement without repeating a transfer, even if a neighboring channel was rebuilt

#### Scenario: Upgrade or deconstruct an occupied corner
- **WHEN** an existing save with a crate approaching or waiting at a corner is upgraded
- **THEN** the original position and paid progress survive, the existing move can finish, and subsequent complete turns follow the curved path
- **AND** mining or destroying the occupied section instead makes its crate and cargo recoverable exactly once, with no later delivery of the recovered load

### Requirement: Bounded corner updates
Corner presentation SHALL add no recurring traversal of installed channels or stationary queues. Movement work SHALL remain limited to moving crates.

#### Scenario: Compare absent, idle and working routes
- **WHEN** the same factory runs with flumes disabled, enabled but unbuilt, built and idle, and carrying freight through bends
- **THEN** the unbuilt and idle cases add no reproducible corner-related update cost beyond baseline variation
- **AND** the working loop maintains its delivery schedule without repeatedly processing dormant bends or blocked followers

### Requirement: Separate steel crate research
Steel flume crates SHALL be a separate research after Hydraulic flumes and Steel processing in base and Space Age. It SHALL unlock an all-metal, wood-free reusable crate without requiring lubricant or pump engineering, removing the wooden recipe or converting existing stock.

#### Scenario: Manufacture a steel fleet
- **WHEN** a force with both prerequisites completes Steel flume crates and another force knows only the prerequisites
- **THEN** only the first can automate the new recipe from metal alone and both can still make wooden crates
- **AND** neither force gains a pump, a fill, a speed increase or free crates from research, blueprints or robot construction

### Requirement: Capacity belongs to the physical crate
Wooden and steel crates SHALL circulate together with distinct silhouettes and limits of 48 and 96 items respectively, capped at one native stack of one item and quality. Both types SHALL count as carriers, never as pickup freight. Loading, timing and routing rules SHALL otherwise be the same.

#### Scenario: Load a mixed fleet
- **WHEN** both types are stocked in the pump and a returning empty arrives at a pickup with compatible cargo in multiple slots
- **THEN** the returning empty loads up to its own limit; for a new launch the pump takes the first wooden or steel crate in slot order, regardless of slot defaults or cargo availability
- **AND** with sufficient supply wood takes 48 plates and steel takes 96, a 50-stack of ore fills steel only to 50, partial loads leave as they are and neither hull type is picked up as cargo

#### Scenario: Keep one safe native stack
- **WHEN** a prospective load could spoil into a stack too small for the batch or includes incompatible qualities or aging deadlines
- **THEN** the pickup skips unsafe batches without consuming them, does not combine incompatible stacks and can still ship safe cargo

#### Scenario: Follow both types through a working route
- **WHEN** empty and loaded hulls alternate through bends, a circuit-directed sluice, a covered crossing and a delivery channel
- **THEN** the exposed hulls are distinguishable without color or overlays, cargo remains visible, and the same hulls return with their original quality and capacity
- **AND** movement deadlines, launch spacing, pump power, sluice decisions and queue positions do not depend on material

### Requirement: Mixed fleet continuity
Upgrading, interrupting or removing a loop SHALL preserve each physical crate and its undelivered contents exactly once. Capacity selection SHALL add no recurring work for absent or idle loops.

#### Scenario: Interrupt a partially delivered steel load
- **WHEN** a delivery transfers only part of a 96-item load, a blocked sluice queues that crate and a wooden follower and the save is reopened after a power cut or startup disablement
- **THEN** no transfer occurs while stopped, crafting is unavailable while disabled, and unrelated methods continue
- **AND** restoring service, opening the gate and making room at the destination delivers only the outstanding balance on subsequent passes and returns both original empties
- **AND** deconstructing the occupied section instead recovers the actual crate and remaining contents once, with no later delivery

#### Scenario: Upgrade an old loop and compare operating states
- **WHEN** an existing wooden loop is upgraded and compared with disabled, unbuilt, idle and small active mixed installations
- **THEN** the old load, progress and wooden return survive without granting steel research, unbuilt and idle update cost stays within baseline variation and active service does not repeatedly visit blocked or inactive carriers

### Requirement: Selective transfer on ordinary channels
An ordinary channel SHALL automatically Take on the left and Put on the right facing downstream, with no station or manual activation. Eligibility SHALL depend on the live storage, finished output or ingredient input role and permission for that operation, not a list of entity types. Require a unique same-force building on that surface per bank. Each arrival SHALL attempt each eligible operation at most once, Put before Take, even if departure waits.

#### Scenario: Exchange loads in one visit
- **WHEN** both operations are enabled and a crate delivers plates in full with gears available opposite
- **THEN** the empty crate can take gears before departure, never putting those gears back on that visit; reports show only the resulting load
- **AND** a partial or refused delivery keeps the remainder aboard without pickup; draining or pickup cooldown suppresses Take but not Put, even after reload

#### Scenario: Feed a row of machines
- **WHEN** a crate takes finished plates from a machine and visits two demanding machines with physical room for part and then the remainder
- **THEN** only accepted plates move, the second receives the remainder and the empty is available for pickup without removing ingredients, fuel or modules
- **AND** a nonmatching filter, missing target, incompatible recipe or marked machine cannot claim the load; restoring eligibility works on a subsequent visit

#### Scenario: Gate one contact
- **WHEN** Disable Take if iron ore ≥ 48 is true and the separate Put condition is false
- **THEN** the channel skips Take but may still Put, subject to filters and capacity; another channel touching the same building evaluates its own settings
- **AND** clearing the checkbox or disconnecting the last wire suspends the restriction without erasing its operands or changing the current or sluice S

#### Scenario: Copper contact on the west side
- **WHEN** Take meets an empty crate or Put meets a copper-loaded crate beside a west-side infinity chest with a copper plate filter at any quality
- **THEN** Take loads copper from the chest and Put unloads to it, never the reverse; unrelated stacks stay put
- **AND** ordinary, logistic, linked and compatible modded storage behave the same, accounting for shared contents only once

#### Scenario: Reject lookalike inventories
- **WHEN** the tile has only a private, personal, barred, forbidden, inoperable or ghost target, two eligible buildings or a slot serving another purpose
- **THEN** no transfer occurs at that bank; an unrelated overlapping entity does not hide a unique eligible building
- **AND** automation prohibitions apply independently to insertion and removal; no adjacent substitute is used

### Requirement: Pump-managed circulating fleet
A player SHALL supply and retrieve real empty crates at the pump by hand or inserter. The pump SHALL pursue a nonnegative manual target with optional circuit override. It MUST NOT launch without stock, operating current or safe space, fill the last free seat, or retire a loaded crate.

#### Scenario: Start and drain without wires
- **WHEN** more crates are requested than available, stock is replenished, then the target drops to zero under sustained supply
- **THEN** launches use only actual stock and available seats; while above target new pickups pause, deliveries continue and passing empties return to reserve until the target is met
- **AND** a full reserve or unavailable destination leaves excess crates afloat and inspectable; making room resumes recovery without duplication

#### Scenario: Override and restore
- **WHEN** circuit control is enabled with an external wire attached, the chosen input rises above capacity, falls below zero or disappears, then control is disabled
- **THEN** the request is capacity-limited, negative or absent signals request zero, and switching off restores the unchanged manual target without consuming feedback from the pump's own reports

### Requirement: Circuit inventory of one flume system
On each connected color the pump SHALL independently offer fleet statistics (afloat, empty and loaded counts) and cargo contents (item counts by quality). Include covered, blocked and unpowered sections still connected to that pump. Exclude reserve, external inventories and salvage. Counts SHALL reflect settled transfers by the next output update without repeated route scans.

#### Scenario: Follow one changing load
- **WHEN** both reports are enabled and a mixed-quality fleet moves underground, partially unloads, stops, spoils, resumes, retires an empty and loses an occupied section
- **THEN** at each settled reading empty plus loaded equals total, an internal move never doubles a stack and only current contents are reported, including spoil products

#### Scenario: Rewire or divide a loop
- **WHEN** a path splits, reconnects, gains a conflicting pump, is disabled or is restored from a save
- **THEN** each wired, valid pump reports only its selected data for its own connected fleet, conflicting or disabled pumps clear outputs and restoration does not duplicate readings or forward unrelated inputs

### Requirement: Metered circulation
Each powered pump maintaining a current SHALL consume 1 unit of its selected fluid per game second (60 running ticks), independent of tier, route length, cargo, fleet size and queues. This is additional to initial fill. A pump SHALL NOT consume upkeep while unable to circulate or advance a new interval without paying for it.

#### Scenario: Empty fleet and backed-up freight
- **WHEN** equally long operating windows are measured with no crates, empty crates, loaded traffic or a blocked sluice on either fluid and either tier
- **THEN** each pump consumes 60 operating units per 60 seconds of current, counting partial paid intervals at window boundaries, without drawing down retained fill
- **AND** initial filling without a complete wet return, open returns with no usable path, conflicts, locked modes, power cuts and disabled operation accrue no upkeep debt

#### Scenario: Run dry during a delivery
- **WHEN** available supply cannot pay the next interval, including on an upgraded disconnected loop, or only wrong fluid is present
- **THEN** after paid progress the current, transfers, fleet changes and travel pause with a visible supply reason, distinct from power loss, preserving fill, crate order, cargo and remaining travel
- **AND** restoring the right fluid resumes automatically without duplicate service or back charges; reload, rotation, repeated partial feeds and reconnection neither create free intervals nor bill one twice

### Requirement: Inserter-style flume controls
Channel and pump windows SHALL present a live entity preview, localized status and grouped native-style controls with a separate circuit area only while externally wired. Valid settings SHALL take effect without Apply. Edits SHALL respect current permissions, reach, ownership and concurrent changes. Destructive flushing SHALL still require explicit confirmation.

#### Scenario: Configure beside the line
- **WHEN** a player uses either native flip shortcut over a placed channel
- **THEN** the fittings at inventory contacts, inspection and reopened preview show the swapped banks without changing flow direction or offering a Flip button; a second flip restores both banks
- **AND** there are no manual operation toggles; only a wired panel offers Disable Take if and Disable Put if, each initially unchecked with its comparison hidden until selected
- **AND** hovering the placed channel shows a red entity status naming only the operations currently disabled by circuit; the settings window and its checkbox tooltips omit live circuit status, but incomplete edits still warn inline
- **AND** closing and reopening preserves valid changes; incomplete edits, denied actions, removal, movement out of reach or stale windows cannot overwrite valid settings or trap focus

#### Scenario: Inspect and drain a pump
- **WHEN** a player opens either wired pump, changes the manual target, toggles circuit control, exchanges reserve crates and cancels a flush
- **THEN** the player can see current, requested and maximum fleet, reserve, selected fluid, operating rate and any supply fault; stock, drainage, research locks and reports remain accurate and cancellation discards nothing

### Requirement: Independent filter and circuit controls
Take and Put SHALL share Use filters, five manual item slots, allowlist or denylist, and any or exact quality where available. While externally wired, Set filters SHALL substitute live circuit filters independently of either operation's Disable if condition. Turning it off SHALL restore the saved manual configuration. Each operation SHALL respect both the effective filter and its own gate without changing crate capacity or timing.

#### Scenario: Match the current selection
- **WHEN** manual filtering is off, then enabled with multiple items, qualities or blank slots
- **THEN** off accepts any otherwise legal cargo; an allowlist accepts only matches and a denylist rejects only matches; an empty allowlist accepts nothing and an empty denylist excludes nothing
- **AND** a Take still loads only one compatible batch and a rejected Put retains its load for another stop

#### Scenario: Drive only the filters
- **WHEN** a channel remains wired with Set filters on, with or without a gate, and red and green signals change, cancel, exceed five entries or disappear
- **THEN** the effective slots show up to five distinct positive combined item signals by item and quality in stable name then quality order; non-items and nonpositive totals are ignored
- **AND** the chosen allow or deny rule applies even with no signals, never substituting manual values; disabling Set filters restores the original manual slots and enabled state without changing either gate

#### Scenario: Compare two operands
- **WHEN** a wired channel compares a combined signal with another signal or signed constant using <, ≤, =, ≠, ≥ or >, with absent signals counted as zero
- **THEN** a true active comparison disables only its operation; an unchecked or false comparison imposes no restriction and leaves the effective filters and the other operation intact
- **AND** neither a wire change nor a settings edit repeats a visit while a crate waits for an exit

### Requirement: Player rotation of flume parts
Players SHALL be able to turn channels, both pump tiers, sluices and covered ends one quarter-turn with the normal rotate or reverse-rotate control (default R or Shift+R), during placement and after construction. A turn SHALL update the model, contacts and actual topology together.

#### Scenario: Turn a placed part and restore the loop
- **WHEN** the player rotates each part in hand and in place in both directions, including on a reflected layout with freight
- **THEN** each permitted press turns once, relative transfer sides, ports and bends follow, a broken path pauses affected travel, and restoring the path resumes without losing fill or repeating a transfer
- **AND** an invalid or unauthorized turn changes nothing and unrelated entities retain normal rotation

### Requirement: Bounded operation and safe suspension
Fluid metering, filter selection and visual updates SHALL add no recurring world or route scan. An absent or idle system SHALL retain negligible update cost. A populated loop SHALL tolerate a disable, reload and re-enable cycle without operating while suspended or duplicating payment or cargo.

#### Scenario: Compare installation states
- **WHEN** the same factory is measured with flumes disabled, unbuilt, built idle, circulating without crates and carrying filtered freight
- **THEN** unbuilt and idle update cost stays within baseline variation; operating work follows relevant pumps, visits, moving crates and open windows, not installed length or stationary followers
- **AND** disabling during a partial delivery leaves mining recovery available and the brigade working; on re-enable and resupply only outstanding cargo can transfer

### Requirement: One crate per demand decision
Put into a recipe ingredient slot SHALL require current vanilla inserter demand for that ingredient, taking the recipe, quality and effective crafting speed into account. If wanted, offer the entire remaining load once: up to 48 items from a wooden crate or 96 from a steel crate, subject to native limits. Demand SHALL NOT trim the batch to the shortfall or a researched hand size. No such restriction applies to storage.

#### Scenario: A cable assembler takes one overshooting load
- **WHEN** a copper cable assembler just below its vanilla start threshold has room for a full crate of copper plates and two loaded crates arrive before more is needed
- **THEN** the first unloads its whole batch even across the threshold; the second moves nothing there and can serve another destination, including when both decisions occur in one tick
- **AND** at or above threshold physical room alone does not permit delivery; consumption below it allows a later visit

#### Scenario: A partial transfer does not create another attempt
- **WHEN** a demanding ingredient port can physically take only part of a crate, then the crate waits at the exit across reload
- **THEN** only the accepted amount leaves the crate, no second attempt occurs there, and a downstream chest can take the remainder regardless of recipe demand

### Requirement: Pump inventory and connected circuit panel
Both pump tiers SHALL present a roboport-style machine window with player inventory and four real reserve slots. The first two filters default to wooden crates and the last two to steel crates. Players MAY change or clear them. Pump and channel circuit controls SHALL appear and operate only with a real external red or green connection. Internal helpers, power and ghosts SHALL NOT count. Reconnection restores saved circuit choices, not stale readings.

#### Scenario: Handle physical stock
- **WHEN** the player splits, drags and quick-transfers crates in either direction while an inserter services the pump
- **THEN** both use the same inventory as launch and retirement, with native counts, cursor behavior, current filters and quality; no stack-search buttons, duplicate stock or access to floating cargo appear
- **AND** full slots, denied permissions and lost reach cannot lose stock; upgrade, removal and reload account for every reserve stack once

#### Scenario: Ignore unrelated reserve items
- **WHEN** a player clears the filters and places iron plates in slot one, a steel crate in slot two and a wooden crate in slot four
- **THEN** the pump counts only the two crates as available and launches steel before wood when requested, leaving the plates untouched and retrievable
- **AND** with only plates left, the pump reports no available crates and launches nothing

#### Scenario: Cut the last wire
- **WHEN** a pump and a Take or Put channel lose one of two external wires, then the last, during operation with their windows open or closed
- **THEN** a remaining connection keeps circuit control active; the last cut hides the circuit group, restores manual fleet target and filters, suspends the gate and stops reports without changing the saved selections
- **AND** reconnecting to a silent bus shows the vanilla-style network panel, restores the configured overrides and treats missing signals as zero rather than unwired

#### Scenario: Choose inputs and outputs independently
- **WHEN** a player remaps the fleet target input and the active, empty and loaded output signals, then independently toggles Read fleet statistics and Read cargo contents
- **THEN** only the selected target drives the override, the chosen signals carry the respective counts, and each disabled group clears without muting the other or changing fleet demand
- **AND** with both off there is no report; no input is forwarded or self-counted, ambiguous mappings are refused visibly without corrupting valid settings, and edited signals replace old outputs even at rest
- **AND** settings paste, robot construction and reload preserve choices; copied pumps start with their own inventory and actual readings

### Requirement: Channels replace retired flume equipment
The mod SHALL omit the dedicated flume loader and collector, including their items, recipes, ghosts as supported build targets and conversion behavior. Existing loop continuity guarantees apply to supported parts, not to removed stations. The release SHALL warn players to back up, drain and rebuild affected layouts before upgrading.

#### Scenario: No compatibility station
- **WHEN** a player checks prototypes with the method enabled or disabled, or imports an obsolete station plan
- **THEN** neither retired role exists or converts to a working substitute; when enabled, configuring ordinary Take and Put channels and supplying the pump completes repeated trips with recoverable contents

### Requirement: Flume operand and target pickers
A wired channel SHALL show each operation's comparison as a signal, comparator and one arithmetic-combinator-style right slot offering a signal or signed constant without a separate source switch. Each pump's manual fleet target SHALL open the constant picker only. The picker SHALL pair a slider with exact integer entry and accept a completed choice without Apply.

#### Scenario: Change the threshold without changing the gate
- **WHEN** a player opens Disable Take if iron ore ≥ 48, replaces 48 with signal B and then enters a negative constant
- **THEN** the same slot shows each accepted choice, the left signal and comparator stay unchanged and the next eligible visit uses the new comparison
- **AND** all six comparisons and exact values from -2147483648 through 2147483647 remain selectable; dragging updates the number and entering a precise number does not round it to a slider step

#### Scenario: Set or drain either fleet
- **WHEN** a player clicks the manual target on either pump, sets a value from 0 through 2147483647 and later enables the wired override
- **THEN** zero still drains the fleet, capacity limits actual launches rather than the stored request, and the override disables manual editing without erasing the value
- **AND** losing the final wire restores that value and leaves the native reserve inventory accessible

#### Scenario: Leave an edit unfinished
- **WHEN** the player types a partial or out-of-range value, presses Escape, loses access or loses the final wire during a circuit edit
- **THEN** no draft replaces an accepted value; cancellation returns to the same accessible owner and a stale choice cannot publish on reconnection or after a concurrent edit

### Requirement: Inserter filter slots on Take and Put
Each channel SHALL group Use filters, the allowlist/denylist choice and five adjacent inserter-style slots. Each slot SHALL offer its supported item and quality choices together, with no row of Any checkboxes. With quality disabled the picker SHALL offer items alone.

#### Scenario: Select a quality at the point of use
- **WHEN** a player chooses copper of any quality in one slot and iron of one exact quality in another, then clears just the copper slot using the inserter gesture
- **THEN** the remaining slot visibly identifies the iron restriction and only that restriction survives reopening, settings paste and blueprint construction
- **AND** disabling filtering differs from enabling an empty allowlist, which permits no transfer

#### Scenario: Interrupt circuit filtering
- **WHEN** Set filters takes over while the window is open and the player later turns it off or disconnects the last wire
- **THEN** live slots are read-only while controlled, the list mode still applies and manual slots, qualities and their enabled state return unchanged without altering either saved condition or repeating service
