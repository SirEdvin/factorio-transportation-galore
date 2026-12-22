# Spec Delta

## MODIFIED Requirements

### Requirement: Spring budget and activation
A full winding SHALL last 64, 128 or 256 tiles by spring research level regardless of load. Each completed tile SHALL consume 5 kJ; no other activity consumes range. New couriers SHALL start parked, empty and unwound unless placed for automatic activation at an operational winder. Explicit local or remote hand winding SHALL give a full charge without tools or consumables.

#### Scenario: Park and activate
- **WHEN** a beetle is placed off a winder and rotated
- **THEN** it remains stationary without a breakdown alert until wound, then leaves on its chosen heading

#### Scenario: Final step
- **WHEN** an empty or full beetle travels its last tile onto an operational stop winder
- **THEN** it docks before exhaustion is evaluated and can recharge; turns, waiting, loading and unloading cost no range
- **AND** away from a winder a depleted courier cannot take an extra step

### Requirement: Station recognition and cargo identity
Dedicated loaders and unloaders SHALL exchange items through their own storage, with one optional item filter each and a configurable north, east, south or west departure. A basket SHALL hold up to 12 items initially and more after basket research, never above native stack size, of a single type and quality. Where quality exists, stations and routing filters SHALL support exact, comparison and unrestricted quality matches.

#### Scenario: Incompatible visitor
- **WHEN** a loaded copper courier enters an iron-only stop, or an exact quality filter rejects a load
- **THEN** it skips service without waiting, retains its cargo and follows the station's configured exit, including a reversal

#### Scenario: Compatible top-up
- **WHEN** a partially filled basket visits a loader with mixed goods under an any-quality or comparison filter
- **THEN** only compatible items of its actual type and quality can join that load; an empty basket can subsequently choose another commodity
- **AND** when quality is unavailable ordinary item filtering works without quality controls

### Requirement: Buffered mechanical winding
Burner winders SHALL accept standard chemical fuels independently of cargo. Electric winders SHALL use supplied electricity. Both SHALL charge a bounded flywheel independently of visits, cease charging at capacity, transfer only missing spring energy and provide cardinal departures. A fully supplied automatic winding takes two simulation seconds initially; winding research SHALL shorten service and increase recharge rate for both types.

#### Scenario: Stored reserve and interrupted service
- **WHEN** power or fuel runs out during a stop visit
- **THEN** the winder uses available reserve, retains partial progress and waits for sufficient new energy to release a fully wound beetle without burning its cargo

#### Scenario: Pass-through with low reserve
- **WHEN** a partially wound courier visits a pass-through winder
- **THEN** it takes at most the available top-up and departs without waiting for replenishment; no visit creates free energy or permits movement at zero range

## ADDED Requirements

### Requirement: Independent courier research
Separate force research paths SHALL raise basket capacity, improve automatic winding and extend spring range in two steps from 64 to 128 to 256 tiles. The starting burner loop MUST remain usable without research. No upgrade SHALL require replacing existing couriers or stations, change walking speed or grant free stored energy.

#### Scenario: Improve just the basket
- **WHEN** only basket research completes and a loader serves a compatible large stack
- **THEN** a full-basket setting follows the new attainable capacity, explicit minima still apply up to that capacity, and transfers still obey filters and one-second service
- **AND** robot-built copies retain the chosen loading policy but gain neither cargo nor another force’s research

#### Scenario: Improve just winding
- **WHEN** a burner and electric winder each charge from empty and then service identical partially unwound visitors after winding research
- **THEN** both replenishment and sufficiently funded service take less time, but the same missing joules are paid and the available tile count is unchanged

#### Scenario: Improve just range
- **WHEN** spring research is completed without faster winding, including while a beetle is away from its winder
- **THEN** existing charge buys exactly the same remaining distance; buffers can fund full springs of 640 kJ and 1,280 kJ at the respective levels
- **AND** manual recovery restores the researched range; circuit deployment requires a clear exit, one spare and the full researched charge, and local signals report actual energy and remaining tiles

#### Scenario: Upgrade during service
- **WHEN** research changes during a winding or deployment and the trip is cold-reloaded
- **THEN** that service honors its original terms once and subsequent services use the new terms; disabling or deconstructing the winder cannot duplicate stock, charge or the visitor
