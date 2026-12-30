# magnetic-freight-rails Specification

## Purpose

Let players move items by shaping the speed of reusable freight containers along a dedicated guideway, trading track space, power and braking distance against delivery time and accident risk.

## Requirements

### Requirement: Independent directional guideway
Players SHALL be able to research, craft and operate narrow, one-way magnetic freight routes in Factorio 2.1 base and Space Age independently of other transport methods. Only compatible ports on the same surface and force SHALL connect. The method MUST NOT change vanilla rail connectivity, signalling, schedules or train handling.

#### Scenario: Build a mixed route
- **WHEN** a player connects straights, diagonals, gentle and sharp curves, a crossing, a switch and stations beside an operating railway
- **THEN** a container follows the connected guideway in its marked direction, cannot transfer to ordinary rails or a foreign network, and trains still use their original route and signals

#### Scenario: Rebuild a configured layout
- **WHEN** construction robots build a blueprint of a working route, including rotated pieces
- **THEN** the resulting ports, coil modes and targets, station settings and switch rules match the transformed layout, independent of build order
- **AND** ghosts neither move freight nor reserve track, and copies inherit no cargo, shells, energy, live reservations or trips

### Requirement: Reusable station service
Stations SHALL accept inserter service, load a supplied empty shell up to its finite slot capacity, launch a nonempty payload toward the configured address and unload only at rest at a matching receiver. After complete unloading the same empty shell MUST travel by guideway to its origin for reuse. Station circuits SHALL expose the public cargo buffer, not freight in transit; routing SHALL work without wires.

#### Scenario: Repeat an automatic shuttle
- **WHEN** a powered loader with a shell is supplied beyond capacity and both lanes are correctly built and powered
- **THEN** excess cargo stays at the source, only accepted items arrive, and the empty shell returns visibly and carries another load without a replacement shell or timetable
- **AND** reading the wired station reports its accessible buffer without changing dispatch or switch decisions

#### Scenario: Receiver fills after dispatch
- **WHEN** a correctly braked container reaches a matching receiver that can accept only part or none of the payload
- **THEN** only items actually accepted leave the shell, which holds the berth with the remainder and prevents another entry
- **AND** clearing the buffer resumes unloading without replaying prior transfers; the empty shell leaves only when a return departure is possible

#### Scenario: Missing destination or return leg
- **WHEN** a waiting departure has no configured reachable matching berth, no shell for loading, or no connected route for its leg
- **THEN** it waits with a visible reason and no launch charge, invented shell or remote delivery; restoring the missing condition permits departure

### Requirement: Mass and momentum
Movement SHALL use positive shell mass plus Factorio's weight for the actual cargo at departure. Each funded booster SHALL add bounded energy up to its target speed. Passive track SHALL preserve speed. Braking coils SHALL remove bounded energy toward their target. At equal speed a heavier load MUST require more work to accelerate from rest and more braking capacity to stop.

#### Scenario: Return lane needs different tuning
- **WHEN** a loaded and an empty shell receive the same uncapped boost from rest
- **THEN** the empty shell exits faster and both retain their respective speeds on passive track
- **AND** when brought to the same entry speed, the heavier shell needs a longer sequence of identical braking coils for a suitably chosen boundary load

#### Scenario: Cross several features in a single update
- **WHEN** available movement spans multiple short pieces including a booster, a brake and a junction or hazard
- **THEN** every encountered boundary acts exactly once in travel order, with the remaining time subject to each speed change and no movement past a stop or impact

### Requirement: Power and regeneration
Launch and acceleration SHALL consume half the prior electricity for the same work, including powered restarts. Potential regeneration SHALL also halve for equal braking work. Braking SHALL recover only a strictly lossy share of energy actually removed, limited by available storage or demand. Braking MUST still work without a grid or with a full buffer. Unaccepted energy dissipates; impacts, recovery, load changes and reload MUST NOT create credit.

#### Scenario: Supply fails and recovers
- **WHEN** usable stored charge is exhausted during an outage
- **THEN** new launches wait, moving shells coast through unfunded boosters and brakes still work; a stopped shell needing a powered restart waits with its cargo until charge returns or it is recovered

#### Scenario: Repeated cycle cannot generate energy
- **WHEN** a route repeatedly accelerates and brakes to rest with empty, loaded and mixed trips, including a full recovery buffer and a reload after braking
- **THEN** accepted regeneration is positive with room and demand, zero for zero speed loss, and never exceeds the available lost motion energy
- **AND** each powered cycle consumes net energy after accounting for starting and ending buffers, with no second credit on reload

### Requirement: Local routing and automatic right of way
Switches SHALL select an exit by the current leg's destination; crossings SHALL preserve heading. Multiple shells SHALL share a line in separate clear sections. Conflicting entries MUST be arbitrated automatically and fairly, reserving clearance beyond the junction without granting free braking or rerouting to an incorrect station.

#### Scenario: Two approaches compete
- **WHEN** two properly braked approaches repeatedly request the same crossing or merge
- **THEN** only one shell occupies the conflict at a time, contenders with clear exits each make progress and an obstructed outgoing section does not hold the crossing against a clear movement
- **AND** a following shell cannot pass through a slower leader

#### Scenario: Switch changes during passage
- **WHEN** a player edits a switch after a shell has secured its exit
- **THEN** that shell keeps its committed path while connected and subsequent reservations use the new rule; a missing rule or loop is reported rather than silently selecting another destination

#### Scenario: Traffic denies entry
- **WHEN** a conflict remains occupied as a shell approaches
- **THEN** adequate approach brakes stop the shell short and it restarts on clearance with paid power; inadequate braking causes a physical accident at the obstruction, not overlapping movement or an invisible speed clamp

### Requirement: Physical derailments and collateral damage
Unsafe motion SHALL produce a physical runout along the incoming heading with finite remaining energy. Impacts SHALL be capable of damaging structures, track, player characters, vehicles, enemies and other freight regardless of friendly ownership, subject to normal damage protections. Secondary impacts MUST be possible without repeating an impact or creating energy.

#### Scenario: Corner taken too fast
- **WHEN** the same speed is within the gentle curve limit but above the sharp curve limit
- **THEN** the gentle curve guides the shell and the sharp curve throws it along the entry tangent; an otherwise identical higher-energy runout travels farther or causes greater damage

#### Scenario: Overrun or track break
- **WHEN** a shell exceeds a station's capture capacity or reaches a gap created under or ahead of it while moving
- **THEN** it overruns the catch or leaves the guideway at the break without unloading remotely, skipping the gap or stopping for free

#### Scenario: High-speed chain reaction
- **WHEN** a runaway crosses a narrow damageable target between updates and strikes another moving container with sufficient remaining energy
- **THEN** the nearer target takes the first impact, the second container can derail and cause further damage, off-path bystanders are unaffected by direct hits, and the chain terminates with each payload accounted for

### Requirement: Freight custody and recovery
Each accepted stack SHALL have one owner through loading, transit, waiting, unloading, accidents and recovery. Preserve native quality, tags, durability, ammunition, equipment, contents and spoilage where applicable. A damaged or destroyed shell MUST leave recoverable freight. Recovery MUST work without power, an intact station or free space at the crash site.

#### Scenario: Interrupted transfer or deconstruction
- **WHEN** a player or robot removes a station during partial service, a station is destroyed, or a stopped shell loses its support
- **THEN** already delivered items are not reissued; remaining station stock and held freight stay accessible to the owning force, obsolete locks clear and an intact shell can be retrieved once

#### Scenario: Wreck cannot be emptied immediately
- **WHEN** a crash destroys the shell at an obstructed location and the recovering player lacks inventory space
- **THEN** the wreck or a marked accessible fallback retains all unclaimed stacks across reload, including normal spoilage outcomes; a later claim retrieves only the remainder and never recreates a destroyed shell

### Requirement: Legible speed and failure feedback
Players SHALL see moving metal shells, loaded versus empty state, directional coil pulses and distinct regenerative braking. An on-demand preview SHALL show expected speed, limits, stopping distance and the first unsafe point for a selected load or empty return. Warnings MUST NOT forbid dispatch solely for unsafe speeds.

#### Scenario: Diagnose an unsafe approach
- **WHEN** a player inspects a powered route with insufficient brakes and then adds braking capacity
- **THEN** the overlay distinguishes the overrun from the corrected stopping point, states its power and traffic assumptions and matches observed travel under those assumptions
- **AND** a stopped or wrecked shell shows its reason and recovery location without relying on color alone

### Requirement: Repeatable shared simulation
The same ordered inputs SHALL yield the same positions, switch choices, reservation order, energy transfers, impact order and inventory outcomes in uninterrupted play, after cold reload and across a multiplayer late join.

#### Scenario: Resume disputed passage and recovery
- **WHEN** a save is resumed or another player joins during a disputed junction approach, a runout or a partial unload
- **THEN** peers agree on the subsequent ordered effects without desync, replayed damage, lost ownership, duplicated debits or stale locks

### Requirement: Independent shutdown
A dedicated startup setting SHALL disable magnetic operations without disabling other methods. Existing equipment and outstanding freight MUST remain recoverable with the method turned off and MUST NOT reappear as live trips on reactivation.

#### Scenario: Disable on a populated save
- **WHEN** a copy containing moving, blocked, docked and wrecked shells is loaded with the method disabled
- **THEN** no new construction, launches, movement, accident damage or recovery credit occurs, and all outstanding cargo and surviving shells can be retrieved without power
- **AND** vanilla and other installed transport continue operating; re-enabling does not replay retired trips or duplicate recovered items

### Requirement: Installation cost and idle behavior
The method SHALL compare installed materials and net energy per useful delivery with dedicated robots at equal distance and throughput, including returns. Lower energy cost than robots is intentional; the half-cost rule takes precedence over parity. It MUST have negligible unused and idle update cost and MUST NOT repeatedly survey the world or idle guideway to operate a small active line.

#### Scenario: Absent and idle installations
- **WHEN** the same factory runs without the feature, with it enabled but unbuilt, and with a fully idle installation
- **THEN** both unused cases show negligible update-time difference against the control, no movement work or passive-track polling, and no station checks when nothing is built

#### Scenario: Sustained service
- **WHEN** a small line completes repeated loaded and empty trips beside dormant track
- **THEN** work follows active traffic and necessary station checks, not passive track length; measured throughput, installed materials and net energy per delivered item can be compared with the matched robot service

### Requirement: Preserve the physical operating envelope
Electrical repricing SHALL NOT change shell or cargo mass, motion per fully funded pulse, coasting, braking authority, catch tolerance, conflicts, impacts or speed limits. At fixed mechanical work, even lossy rounding MUST NOT over-credit braking or supply unpaid propulsion.

#### Scenario: Charge the same trip at half price
- **WHEN** a normal fully funded station launches in either direction and a coil adds the full 2.4 MJ of motion
- **THEN** the launch costs 162.5 kJ instead of 325 kJ and the coil draws 1.5 MJ instead of 3 MJ
- **AND** removing that motion with available capacity yields at most 300 kJ instead of 600 kJ, with no second payout after a save or removal

#### Scenario: Compare a metered round trip
- **WHEN** one shell takes 50 iron ore across the 60-tile reference route every 12.5 seconds and returns empty with four full boosts and four full brakes per round trip, all regeneration used
- **THEN** net cost is 102.5 kJ per ore, down from 205, accounting for both departures and stored energy changes over complete cycles
- **AND** equal fully funded approaches give the previous stopping positions, including a denied junction; the preview and actual safe and unsafe outcomes agree

#### Scenario: Partially charged coil
- **WHEN** a coil cannot afford a full pulse or a release from rest is limited by the next catch
- **THEN** applied motion is bounded by the available charge at the new price and the same mechanical limits; an unpaid restart waits, and existing stored electricity is not doubled on upgrade

### Requirement: Continuous magnetic shell travel
A moving shell SHALL advance by one simulation tick of travel on every tick, not in multi-tick batches. Its visible hull and cargo SHALL follow its physical position together. Smoothness MUST NOT come from delaying the image, reducing the configured speed or skipping track events.

#### Scenario: Watch the loaded and empty lanes
- **WHEN** a shell coasts on straight track at 12 tiles/s outbound and 18 tiles/s returning at 60 ticks/s
- **THEN** consecutive positions advance by 0.2 and 0.3 tiles respectively within position precision, without repeated holds and catch-up jumps
- **AND** with Alt-mode off the item stays on the loaded hull and the same hull returns visibly empty

#### Scenario: Travel across short pieces at speed
- **WHEN** a single tick spans multiple boundaries or an impact
- **THEN** the shell follows the connected path and encounters boosts, turns, brakes, reservations and impacts in travel order exactly once, stopping or derailing at the physical limit
- **AND** an unsafe approach cannot use the docking motion to bypass a denied entry or overrun

### Requirement: Physical station transfers
Departing and arriving shells SHALL spend simulation time moving through intermediate positions between the deck and their respective ports. The station MUST hold the berth exclusively and prevent shell servicing or collection during either transfer. These rules apply to both loaded and empty legs.

#### Scenario: Leave through the sending fork
- **WHEN** an eligible departure has a valid route, clearance and sufficient launch and boost power
- **THEN** the shell accelerates from rest on the deck through the sending fork, reaching the first guideway entry before advancing along the track
- **AND** the launch and first boost are paid once, with no extra propulsion from station travel
- **AND** without those prerequisites the shell waits on the deck without starting a transfer or spending launch energy

#### Scenario: Catch and settle before unloading
- **WHEN** a loaded shell is safely caught and a service check occurs while it rolls from the receiving rollers to the deck
- **THEN** the shell and load move together and ease to rest without a position or height snap; no freight enters the public buffer or its circuit reading before settlement
- **AND** only after settlement can unloading start; a full or partially full receiver retains the remainder aboard and blocks another entry until the berth clears

#### Scenario: Repeat the shuttle
- **WHEN** the receiver accepts the last stack and the return route is available
- **THEN** the same empty shell leaves through the receiver's fork, travels home and settles through the loader's catch before taking the next load
- **AND** queued stock cannot board mid-transfer, even if an inserter feeds the public buffer during arrival

### Requirement: Station transfer continuity and recovery
A transfer MUST retain one physical shell and one owner for each stack. Interrupted trips SHALL preserve recoverable freight and release obsolete reservations. A saved transfer MUST resume from its actual progress, not start over.

#### Scenario: Resume or join during either transfer
- **WHEN** play resumes from a cold save or a player joins during departure or arrival
- **THEN** the next positions, berth occupancy, energy effects and inventory changes match uninterrupted play at the same ticks, without duplicate charges, credits or deliveries
- **AND** older saves with docked or traveling shells continue from their existing state without inserting a transfer retroactively

#### Scenario: Interrupt the handoff
- **WHEN** a station is removed by hand, by robot or by damage during transfer, or the committed exit loses support before track entry
- **THEN** no cargo is delivered remotely, the surviving shell and its contents are recoverable once, and no stale berth or route lock remains
- **AND** disabling magnetic freight on a populated save likewise retires unfinished transfers without replay on reactivation

#### Scenario: Rebuild without copying live motion
- **WHEN** robots build a rotated blueprint captured during a transfer
- **THEN** the new station uses its rotated fork and catch with the copied settings but inherits no shell, cargo, charge, reservation or transfer progress

### Requirement: Active-only magnetic motion updates
Per-tick magnetic motion work SHALL follow moving shells, including station transfers, without increasing the station polling frequency. Unbuilt and idle installations MUST retain negligible update cost relative to the same factory without the method.

#### Scenario: Start and stop beside other transport
- **WHEN** a factory goes from no magnetic equipment to idle stations, then a small active shuttle and finally a blocked or idle berth
- **THEN** only active travel and transfers incur per-tick magnetic motion work, independent of dormant track length, and that work stops with the last movement
- **AND** postal operations, quantum signal pulses and clockwork couriers continue when magnetic movement starts, stops or is disabled

### Requirement: Compact guideway markings
Guideway outlets SHALL show direction by shape. Machine panels or tooltips SHALL expose station addresses, destinations, outgoing headings, branch choices, coil modes and speed targets. Magnetic freight MUST NOT draw text in the world, including in Alt-mode or safety previews. The owning force SHALL still be able to identify a fault and its recovery location without relying on color.

#### Scenario: Diagnose a blocked or wrecked shell
- **WHEN** a player toggles Alt-mode on a switched line with a blocked shell or wreck, opens the safety preview and then recovers the freight
- **THEN** inspection shows routing and braking details, the station lists forecast speeds and stopping distances, alerts or inspection identify the cause and location, and recovery clears obsolete warnings even after reload or upgrade
- **AND** normal view retains visible cargo, the on-demand preview still works and no new passive-track polling, switch change or automatic dispatch veto is introduced

### Requirement: Immediate magnetic freight controls
Station, address switch and coil settings SHALL use vanilla-style controls with no Apply. Each completed valid edit SHALL take effect immediately without overriding live safety checks. The eight public station slots SHALL use the native inventory. Native circuit reading SHALL remain distinct from routing, with circuit options only when externally wired.

#### Scenario: Edit a station while a shell is approaching
- **WHEN** a player moves stock, changes a target and tries to change the role or address of a locked or docked station
- **THEN** native inventory restrictions apply, safe edits persist immediately, refused edits leave visible and actual settings consistent, and no committed transfer is redirected or duplicated
- **AND** wiring reports only the accessible buffer, never a sealed hold; removing the last wire leaves manual operation and routes intact

#### Scenario: Inspect a switch, coil and forecast
- **WHEN** the player opens a switch or coil with the configuration shortcut, changes a route or speed, then predicts a loaded and empty trip from the station
- **THEN** legal changes govern future movement, incomplete input does not affect a trip and predictions remain hypothetical until an actual launch
- **AND** close returns control to the game, recovery remains accessible without a selected station and an unauthorized or stale recovery cannot transfer stock

### Requirement: Coil and forecast value pickers
Coil speed and loaded-run sample count SHALL open constant-only arithmetic-combinator-style pickers with synchronized sliders and exact integer input. The predictor SHALL use one inserter-style item slot without adding filters to actual freight.

#### Scenario: Set a safe speed
- **WHEN** a player opens a coil by shortcut and edits its displayed speed
- **THEN** boosts accept 1 through 120 tiles/s and brakes 0 through 120 tiles/s; valid completion takes effect without Apply, and zero cannot be saved as a boost
- **AND** cancellation, lost access or a rejected change keeps the actual and displayed speed consistent and does not redirect an existing trip

#### Scenario: Change the sample without dispatching freight
- **WHEN** the player chooses a sample item and sets a count from one item through four stacks of that item, then changes to an item with a smaller stack size
- **THEN** the forecast validates the count against the current item, rejects oversized samples and shells and never changes stock, reservations or a real launch
- **AND** clearing the sample slot leaves the empty forecast available without an item filter or circuit override
