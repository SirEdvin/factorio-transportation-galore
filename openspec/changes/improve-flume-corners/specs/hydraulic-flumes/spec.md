# Spec Delta

## ADDED Requirements

### Requirement: Rounded channel elbows
An ordinary channel with exactly one connected inlet perpendicular to its facing SHALL form a rounded steel elbow between those sides. The bed, walls and current SHALL meet the adjoining channels without gaps or stray straight rims. The turn SHALL be readable at normal zoom with Alt-mode off, without a separate item or manual shape selection.

#### Scenario: Follow either fluid around a bend
- **WHEN** a left or right bend in any orientation is dry, filled with water or filled with lubricant
- **THEN** the dry bed or filled channel follows the same curve, with the working current moving from inlet to outlet and the cargo distinguishable above it
- **AND** a backed-up queue leaves the current flowing, a power failure stops it, and Alt-mode still identifies the outlet

#### Scenario: Rebuild a corner or turn it into a merge
- **WHEN** the player rotates a neighbor, adds or removes an inlet, or robots build the same blueprint in another order
- **THEN** the resulting connections determine the shape, including when fed from the side outlet of a sluice, without copying stock or requiring another item
- **AND** straight channels, channels without an inlet, merges, sluices, stations and crossing mouths keep their ordinary appearance and behavior, including circuit-directed exit selection and merge priority

### Requirement: Crates follow the bend on the existing clock
Loaded and empty crates SHALL follow the curved channel with their cargo attached, retaining one queue position per tile and movement updates every two ticks. Bends SHALL NOT change pump timing, loading intervals, energy charges or delivery rates.

#### Scenario: Compare a bent journey with an equal number of straight steps
- **WHEN** the same crate travels unobstructed along equal-length routes with and without bends
- **THEN** it turns progressively between the inlet and outlet rather than pivoting at the tile center or cutting diagonally across adjacent tiles, and arrives after the same number of ticks
- **AND** standard water takes 24 ticks per step, either upgrade alone takes 16 and both take 12, with no intermediate movement updates on intervening ticks
- **AND** the fully supplied reference loop still delivers 30, 45, 45 and 60 ore/s respectively for standard water, advanced water, standard lubricant and advanced lubricant

#### Scenario: Queue across consecutive turns
- **WHEN** a full collector backs crates into adjacent same-handed or alternating bends
- **THEN** each crate waits on its own path without overlapping, overtaking or entering an occupied exit
- **AND** clearing the collector releases the queue in order, delivering each outstanding load once and returning the same empties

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
