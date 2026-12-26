# Spec Delta

## MODIFIED Requirements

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

### Requirement: Selective transfer on ordinary channels
An ordinary channel SHALL default to pass-through. Players SHALL be able to Take from or Put into one adjacent inventory with optional filters and no station. Eligibility SHALL depend on the live storage, finished output or ingredient input role and permission for that operation, not a list of entity types. Require a unique same-force building on that surface. Each arrival SHALL have at most one service attempt, even if departure waits.

#### Scenario: Feed a row of machines
- **WHEN** a crate takes finished plates from a machine and visits two compatible machines with room for part and then the remainder
- **THEN** only accepted plates move, the second receives the remainder and the empty is available on the next lap without removing ingredients, fuel or modules
- **AND** an unconfigured neighbor, nonmatching filter, missing target, changed recipe or marked machine cannot claim the load; restoring eligibility works on a subsequent visit

#### Scenario: Gate one contact
- **WHEN** a wired pickup permits iron below a threshold and a delivery has a separate false condition
- **THEN** each samples its own condition before service, a false condition skips only that transfer, and a true condition never overrides a filter or capacity
- **AND** disabling either condition restores its unwired behavior without changing flow, the other condition or sluice S

#### Scenario: Copper contact on the west side
- **WHEN** Take meets an empty crate or Put meets a copper-loaded crate beside a west-side infinity chest with a copper plate filter at any quality
- **THEN** Take loads copper from the chest and Put unloads to it, never the reverse; unrelated stacks stay put
- **AND** ordinary, logistic, linked and compatible modded storage behave the same, accounting for shared contents only once

#### Scenario: Reject lookalike inventories
- **WHEN** the tile has only a private, personal, barred, forbidden, inoperable or ghost target, two eligible buildings or a slot serving another purpose
- **THEN** no transfer occurs and the crate continues with its original contents; an unrelated overlapping entity does not hide a unique eligible building
- **AND** automation prohibitions apply independently to insertion and removal; no adjacent substitute is used

### Requirement: Construction without copying stock
Blueprints and construction robots SHALL reproduce pump tier, selected fluid, manual target, target control, channel modes, relative neighbors, manual filter slots and qualities, filter mode and toggles, both condition operands and comparator, layout, orientations, crossing endpoints and included circuit wiring without copying fluid, cargo, crates, prepaid runtime, live signal values or routing state.

#### Scenario: Rebuild a working layout
- **WHEN** robots build a blueprint of a populated loop in a different order after rotation or reflection
- **THEN** contacts track the transformed sides, ghosts do not conduct flow or transfer, the completed copy starts dry and empty, and it works after its own selected fluid, power, crates and cargo are supplied

#### Scenario: Upgrade and reuse an existing setup
- **WHEN** a populated 0.1.2 save, an old blueprint or pasted settings specify pickup or delivery with a single filter and threshold
- **THEN** Take or Put preserves the side, quality, first filter and comparison, with Set filters off; an originally blank filter remains unrestricted
- **AND** invalid restrictions never broaden access, and a new blueprint restores manual settings even if circuit control was active when copied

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

## ADDED Requirements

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
Channel and pump windows SHALL present a live entity preview, localized status and grouped native-style controls with a separate circuit area. Valid settings SHALL take effect without Apply. Edits SHALL respect current permissions, reach, ownership and concurrent changes. Destructive flushing SHALL still require explicit confirmation.

#### Scenario: Configure beside the line
- **WHEN** a player opens a channel with the normal empty-cursor action, chooses Pass, Take or Put and selects a cardinal neighbor for service
- **THEN** the panel, inspection and tooltips use these names; Pass never transfers, Take loads an empty crate and Put unloads a matching load, without changing flow direction
- **AND** closing and reopening preserves valid changes; incomplete edits, denied actions, removal, movement out of reach or stale windows cannot overwrite valid settings or trap focus

#### Scenario: Inspect and drain a pump
- **WHEN** a player opens either pump, changes the manual target, toggles circuit control, exchanges reserve crates and cancels a flush
- **THEN** the player can see current, requested and maximum fleet, reserve, selected fluid, operating rate and any supply fault; stock, drainage, research locks and reports remain accurate and cancellation discards nothing

### Requirement: Independent filter and circuit controls
Take and Put SHALL each offer Use filters, five manual item slots, allowlist or denylist, and any or exact quality where available. Set filters SHALL substitute live circuit filters independently of Enable/disable. Turning it off SHALL restore the saved manual configuration. Each arrival SHALL respect both the effective filter and the gate without changing crate capacity or timing.

#### Scenario: Match the current selection
- **WHEN** manual filtering is off, then enabled with multiple items, qualities or blank slots
- **THEN** off accepts any otherwise legal cargo; an allowlist accepts only matches and a denylist rejects only matches; an empty allowlist accepts nothing and an empty denylist excludes nothing
- **AND** a Take still loads only one compatible batch and a rejected Put retains its load for another stop

#### Scenario: Drive only the filters
- **WHEN** Set filters is on, with or without a gate, and red and green signals change, cancel, exceed five entries or disappear
- **THEN** the effective slots show up to five distinct positive combined item signals by item and quality in stable name then quality order; non-items and nonpositive totals are ignored
- **AND** the chosen allow or deny rule applies even with no signals, never substituting manual values; disabling Set filters restores the original manual slots and enabled state without changing the gate

#### Scenario: Compare two operands
- **WHEN** Enable/disable compares a combined signal with another signal or signed constant using <, ≤, =, ≠, ≥ or >, with absent signals counted as zero
- **THEN** only a true comparison permits service subject to other restrictions; disabling it leaves the effective filters intact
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
