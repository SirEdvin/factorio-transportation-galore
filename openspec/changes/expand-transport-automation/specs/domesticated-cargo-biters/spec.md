# Spec Delta

## ADDED Requirements

### Requirement: Forty-chunk delivery radius
A pellet SHALL provide ten times the former travel credit: 32,000 kJ. Four pellets from empty SHALL fund 128,000 kJ. Costs SHALL remain 60 kJ per tile at rated load and 40 empty, retaining the existing weight curve, speed penalties, whole-pellet top-ups and separate breeding cost. Dispatch and movement MUST agree on linked distances and the return reserve.

#### Scenario: Serve an outpost without feeding there
- **WHEN** a fully fed worker starts at pickup, carries its rated load 40 chunks (1,280 linked tiles) and returns empty the same distance with no other legs
- **THEN** the round is fundable, the charge after delivery is 51,200 kJ and the return reaches zero without intermediate feeding, slow exhaustion travel, duplicate delivery or a stranded worker
- **AND** a subsequent meal can repeat the trip; extra legs before pickup or back to the nest require their own budget

#### Scenario: Refuse an underfunded promise
- **WHEN** an automatic or ordered round adds a tile beyond that exact budget, overloads the saddle or has only three pellets and no other available feed
- **THEN** no unfunded pickup occurs, a reachable stocked trough can restore eligibility, and neither an empty trough nor its own shipment is counted as a meal
- **AND** a refused load retained for the return is costed at its actual weight and can refuel on that return

#### Scenario: Resume with a real reserve
- **WHEN** a moving, sleeping, feeding or recovered worker is upgraded, reloaded mid-leg or restored from its carried state after shutdown
- **THEN** existing credit is neither multiplied nor truncated to the former limit, the next real pellet credits the new amount once and the remaining journey is charged once
- **AND** exhaustion, removal and salvage preserve custody and existing recovery rules without re-hatching the worker

### Requirement: Quiet colony inspection
The colony SHALL keep saddle contents and on-demand link inspection legible without permanent route or status captions.

#### Scenario: Inspect a suspended link
- **WHEN** a player inspects a colony with one suspended connection and then dismisses inspection
- **THEN** the affected connection is distinguishable without color alone, the temporary cue clears and cargo and applicable fault alerts remain available
