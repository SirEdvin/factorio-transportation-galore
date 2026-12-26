# Spec Delta

## MODIFIED Requirements

### Requirement: Mechanical start and compatible progression
Clockwork Couriers SHALL work independently in Factorio 2.1 base and Space Age. Crafting four iron gear wheels SHALL automatically complete the visible Clockwork couriers root for a new force, unlocking handcrafting of a courier, arrows, both cargo stations, junctions and a burner winder without a lab, science packs or electricity. Electricity and circuit control SHALL extend rather than replace the mechanical route.

#### Scenario: First delivery before power
- **WHEN** a new force completes the trigger, builds a loop from starting materials and supplies fuel and stock without electricity
- **THEN** a beetle loads, delivers, winds and returns for another trip, including through a mechanical sorter

#### Scenario: Later upgrades
- **WHEN** electronics and then the circuit network are unlocked or already known on an existing save
- **THEN** electric winders and then wire controls are available to the same fleet without replacing couriers, changing vanilla transport or requiring another method

#### Scenario: Complete the starter milestone once
- **WHEN** a new force crafts three iron gear wheels, saves, reloads and crafts the fourth
- **THEN** the six starter recipes stay locked until the fourth craft and unlock together without consuming the gears again or granting any upgrades
- **AND** receiving gears without crafting does not complete the trigger, and a different fresh force remains locked

### Requirement: Independent courier research
Separate force research paths SHALL raise basket capacity, improve automatic winding and extend spring range in two steps from 64 to 128 to 256 tiles. Each first level SHALL require Clockwork couriers alongside automation science; second levels retain their existing prerequisites. The burner loop MUST remain usable without science research. No upgrade SHALL require replacing existing couriers or stations, change walking speed or grant free stored energy.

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

## ADDED Requirements

### Requirement: Preserve starter entitlement on upgrade
Forces with pre-trigger access SHALL retain the mechanical start on upgrade without repeating the milestone. Later initialization, settings changes and force creation SHALL NOT grant that entitlement to unrelated new forces.

#### Scenario: Upgrade a working colony of beetles
- **WHEN** a pre-trigger save with earned upgrades and a courier in service is upgraded, reconfigured and cold-reloaded
- **THEN** the root remains complete and the old recipes, upgrades, remaining charge, cargo and pending service survive without a second payout
- **AND** a newly created force still needs four crafts, even if it copies a researched force's blueprint

#### Scenario: Toggle the method
- **WHEN** the method is disabled on a populated save and later enabled again
- **THEN** while disabled neither the root nor its recipes are available, stored goods remain recoverable and unrelated methods keep working
- **AND** re-enabling restores prior access without unlocking incomplete research or duplicating a trip
