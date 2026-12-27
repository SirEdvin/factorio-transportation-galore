# Spec Delta

## ADDED Requirements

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

## MODIFIED Requirements

### Requirement: Construction without copying stock
Blueprints and construction robots SHALL reproduce pump tier, selected fluid, manual target, target control, signal assignments and both reporting switches, channel modes, relative neighbors, manual filter slots and qualities, filter mode and toggles, both condition operands and comparator, layout, orientations, crossing endpoints and included circuit wiring without copying fluid, cargo, crates, prepaid runtime, live signal values or routing state.

#### Scenario: Rebuild a working layout
- **WHEN** robots build a blueprint of a populated loop in a different order after rotation or reflection
- **THEN** contacts track the transformed sides, ghosts do not conduct flow or transfer, the completed copy starts dry and empty, and it works after its own selected fluid, power, crates and cargo are supplied

#### Scenario: Upgrade and reuse an existing setup
- **WHEN** a populated 0.1.2 save, an old blueprint or pasted settings specify pickup or delivery with a single filter and threshold
- **THEN** Take or Put preserves the side, quality, first filter and comparison, with Set filters off; an originally blank filter remains unrestricted
- **AND** invalid restrictions never broaden access, and a new blueprint restores manual settings even if circuit control was active when copied

### Requirement: Selective transfer on ordinary channels
An ordinary channel SHALL default to pass-through. Players SHALL be able to Take from or Put into one adjacent inventory with optional filters and no station. Eligibility SHALL depend on the live storage, finished output or ingredient input role and permission for that operation, not a list of entity types. Require a unique same-force building on that surface. Each arrival SHALL have at most one service attempt, even if departure waits.

#### Scenario: Feed a row of machines
- **WHEN** a crate takes finished plates from a machine and visits two demanding machines with physical room for part and then the remainder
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

### Requirement: Inserter-style flume controls
Channel and pump windows SHALL present a live entity preview, localized status and grouped native-style controls with a separate circuit area only while externally wired. Valid settings SHALL take effect without Apply. Edits SHALL respect current permissions, reach, ownership and concurrent changes. Destructive flushing SHALL still require explicit confirmation.

#### Scenario: Configure beside the line
- **WHEN** a player opens a channel with the normal empty-cursor action, chooses Pass, Take or Put and selects a cardinal neighbor for service
- **THEN** the panel, inspection and tooltips use these names; Pass never transfers, Take loads an empty crate and Put unloads a matching load, without changing flow direction
- **AND** closing and reopening preserves valid changes; incomplete edits, denied actions, removal, movement out of reach or stale windows cannot overwrite valid settings or trap focus

#### Scenario: Inspect and drain a pump
- **WHEN** a player opens either wired pump, changes the manual target, toggles circuit control, exchanges reserve crates and cancels a flush
- **THEN** the player can see current, requested and maximum fleet, reserve, selected fluid, operating rate and any supply fault; stock, drainage, research locks and reports remain accurate and cancellation discards nothing

### Requirement: Independent filter and circuit controls
Take and Put SHALL each offer Use filters, five manual item slots, allowlist or denylist, and any or exact quality where available. While externally wired, Set filters SHALL substitute live circuit filters independently of Enable/disable. Turning it off SHALL restore the saved manual configuration. Each arrival SHALL respect both the effective filter and the gate without changing crate capacity or timing.

#### Scenario: Match the current selection
- **WHEN** manual filtering is off, then enabled with multiple items, qualities or blank slots
- **THEN** off accepts any otherwise legal cargo; an allowlist accepts only matches and a denylist rejects only matches; an empty allowlist accepts nothing and an empty denylist excludes nothing
- **AND** a Take still loads only one compatible batch and a rejected Put retains its load for another stop

#### Scenario: Drive only the filters
- **WHEN** a channel remains wired with Set filters on, with or without a gate, and red and green signals change, cancel, exceed five entries or disappear
- **THEN** the effective slots show up to five distinct positive combined item signals by item and quality in stable name then quality order; non-items and nonpositive totals are ignored
- **AND** the chosen allow or deny rule applies even with no signals, never substituting manual values; disabling Set filters restores the original manual slots and enabled state without changing the gate

#### Scenario: Compare two operands
- **WHEN** a wired channel with Enable/disable compares a combined signal with another signal or signed constant using <, ≤, =, ≠, ≥ or >, with absent signals counted as zero
- **THEN** only a true comparison permits service subject to other restrictions; disabling it leaves the effective filters intact
- **AND** neither a wire change nor a settings edit repeats a visit while a crate waits for an exit

## REMOVED Requirements

### Requirement: Retire dedicated flume stations
**Reason**: This breaking release drops conversion and restoration of retired equipment.
**Migration**: Use Channels replace retired flume equipment; empty the old buffers on the previous build and rebuild with ordinary channels.
