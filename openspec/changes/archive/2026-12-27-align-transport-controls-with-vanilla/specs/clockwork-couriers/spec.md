# Spec Delta

## ADDED Requirements

### Requirement: Live courier controls
Stations, winders and junctions SHALL use vanilla-style controls with immediate valid edits and no Apply. Circuit commands, exit gates and output settings SHALL be shown separately and operate only after the required research and with an external red or green connection. Helper links and ghosts SHALL NOT count. Preserve manual choices independently of circuit overrides.

#### Scenario: Configure a mechanical route
- **WHEN** a player uses ordinary opening or the courier configuration shortcut to set direction, service, a filter, a completed threshold or a junction exit without wires
- **THEN** the next eligible decision reflects the edit, clearing a minimum deliberately can restore full-basket behavior, and closing or reopening needs no extra commit
- **AND** station stock, fuel and stored beetles use their actual public slots with native transfers and restrictions; no basket is exposed as a chest

#### Scenario: Disconnect a command network
- **WHEN** a researched winder with a saved manual choice, a gated junction and a reporting station lose the last external connection while the UI is open or closed
- **THEN** the circuit panel hides, the manual choice and ordinary exit ranking resume, and reporting stops without duplicating a deployment or changing carried goods
- **AND** reconnecting a silent wire restores saved options with zero inputs, including Wind when neither command is positive; enabling a fleet report does not count stored beetles

#### Scenario: Copy settings without a fleet
- **WHEN** a robot rebuilds a wired plan in stages or a stale player edits a replaced station
- **THEN** valid configuration survives without copying visitors, energy, signals or stock; only actual wires activate circuit behavior and stale edits affect nothing

## MODIFIED Requirements

### Requirement: Mechanical start and compatible progression
Clockwork Couriers SHALL work independently in Factorio 2.1 base and Space Age. Crafting four iron gear wheels SHALL automatically complete the visible Clockwork couriers root for a new force, unlocking handcrafting of a courier, arrows, both cargo stations, junctions and a burner winder without a lab, science packs or electricity. Electricity and circuit control SHALL extend rather than replace the mechanical route.

#### Scenario: First delivery before power
- **WHEN** a new force completes the trigger, builds a loop from starting materials and supplies fuel and stock without electricity
- **THEN** a beetle loads, delivers, winds and returns for another trip, including through a mechanical sorter

#### Scenario: Later upgrades
- **WHEN** electronics and then the circuit network are unlocked or already known on an existing save
- **THEN** electric winders and then wire controls on externally connected devices are available to the same fleet without replacing couriers, changing vanilla transport or requiring another method

#### Scenario: Complete the starter milestone once
- **WHEN** a new force crafts three iron gear wheels, saves, reloads and crafts the fourth
- **THEN** the six starter recipes stay locked until the fourth craft and unlock together without consuming the gears again or granting any upgrades
- **AND** receiving gears without crafting does not complete the trigger, and a different fresh force remains locked
