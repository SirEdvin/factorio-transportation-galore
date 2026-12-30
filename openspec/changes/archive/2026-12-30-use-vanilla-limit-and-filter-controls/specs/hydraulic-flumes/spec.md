# Spec Delta

## ADDED Requirements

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

## MODIFIED Requirements

### Requirement: Construction without copying stock
Blueprints and construction robots SHALL reproduce pump tier, selected fluid, manual target, target control, signal assignments and both reporting switches, relative banks, manual filter slots and qualities, filter mode and toggles, both independent conditions including activation, operands and comparator, layout, orientations, crossing endpoints and included circuit wiring without copying fluid, cargo, crates, prepaid runtime, live signal values or routing state.

#### Scenario: Rebuild a working layout
- **WHEN** robots build a blueprint of a populated loop in a different order after rotation or reflection
- **THEN** contacts track the transformed sides, ghosts do not conduct flow or transfer, the completed copy starts dry and empty, and it works after its own selected fluid, power, crates and cargo are supplied

#### Scenario: Upgrade and reuse an existing setup
- **WHEN** existing or pasted settings specify pickup or delivery with a single lateral contact and threshold
- **THEN** Take or Put preserves the side, quality and first filter, inverting the old Enable if comparison once to preserve behavior, with Set filters off unless configured; an originally blank single filter remains unrestricted
- **AND** invalid restrictions and front/rear contacts revert to pass-through rather than redirecting service; a new blueprint restores manual settings even if circuit control was active when copied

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
