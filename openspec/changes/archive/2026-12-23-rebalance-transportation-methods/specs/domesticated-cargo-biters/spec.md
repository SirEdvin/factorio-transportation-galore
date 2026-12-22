# Spec Delta

## MODIFIED Requirements

### Requirement: Physical saddle limits
From the first saddle, each trip SHALL support multiple item types and qualities in distinct stacks, bounded by total item count, actual weight and free slots. Initial limits SHALL exceed 12 items and 40 kg. Increasing load SHALL slow movement and raise food cost per unit distance. Carrying capacity SHALL be researchable and the loaded saddle visually distinguishable.

#### Scenario: Light and heavy loads
- **WHEN** dispatching abundant light items, heavier items, or mixed qualities
- **THEN** the first applicable limit stops loading without merging distinct qualities or substituting one for another, and researching capacity improves eligible loads without bypassing the count ceiling

#### Scenario: Indivisible overweight cargo
- **WHEN** one requested item alone exceeds the weight allowance
- **THEN** it can travel alone at an additional speed and food penalty without permitting another item in that trip

### Requirement: Exact cargo custody
Every item SHALL have one recoverable owner throughout transport. Transfers MUST preserve native stack properties and normal spoilage effects, count only actual deliveries and retain any remainder. Unsupported cargo MUST be refused visibly before pickup rather than silently altered.

#### Scenario: Destination fills or disappears
- **WHEN** a destination accepts only part of a load or becomes full
- **THEN** the worker credits only accepted quantities, releases the unmet commitment, skips that stop’s remainder and continues to other stops without retrying this round
- **AND** the same rule applies to removed or unreachable destinations; after other stops the worker returns each remainder to its original loader or retains it with an alert for local recovery

#### Scenario: Exceptional stacks
- **WHEN** a shipment has quality, partial ammunition, durability, tags, equipment, nested contents or a spoil timer
- **THEN** the delivered or recovered stacks match the actual accepted contents including elapsed spoilage, with no reset, recreation or credit for spoiled-away requests

## ADDED Requirements

### Requirement: Automatic distribution rounds
By default a worker SHALL combine compatible outstanding requests at a linked loader and distribute one pickup to multiple unloaders without returning between stops. It SHALL allocate quantities by source, destination, item and quality, respecting aggregate capacity, reachable feeding, target deficits, batch waits, emergency and gates. A single eligible delivery MUST NOT require another order.

#### Scenario: Supply several walls from one loader
- **WHEN** a sufficiently rated worker can carry 18 magazines from one loader to linked empty targets of 4, 6 and 8 with sufficient food and no competing reservations
- **THEN** it loads once, delivers all three allocations on one round and does not repeat deliveries until consumption renews demand

#### Scenario: Mix orders and avoid double dispatch
- **WHEN** two workers compete for magazines and plates and stock or demand changes before pickup
- **THEN** remaining deficits and actual available stacks bound every allocation across both workers; a mixed saddle visits the appropriate recipients, never credits the wrong quality and releases obsolete promises once
- **AND** travel speed and feeding reflect the remaining cargo after each transfer, not the initial payload

### Requirement: Optional ordered colony routes
Players SHALL be able to create, inspect, edit, enable and disable repeating routes with ordered linked pickups and deliveries, explicit item, quality and quantity per transfer, and optional feeding stops. A route SHALL constrain its assigned service, not replace the automatic mode for unrelated work. Manual orders MUST respect the same safety, stock, capacity, feeding, reservation and circuit rules.

#### Scenario: Program and repeat a mixed round
- **WHEN** a supplied route specifies one pickup of 18 magazines and 20 plates, then 8 magazines to the north wall, 20 plates to a workshop, 10 magazines to the south wall and a trough visit, with sufficient capacity and renewed demand
- **THEN** the worker follows that order twice, never exceeds each outstanding allocation, eats only from the trough when needed and does not repurpose the reserved load for nearer requests

#### Scenario: Edit or disable a route in flight
- **WHEN** the player changes or disables a route after pickup or a circuit closes a gate
- **THEN** no committed goods are reassigned by the edit, the current round settles once under its accepted instructions, and future dispatch uses the new configuration or returns to automatic service
- **AND** an emergency signal cannot bypass a closed gate for new reservations

#### Scenario: Copy only internal instructions
- **WHEN** construction robots reproduce a complete or partial route blueprint
- **THEN** complete routes reference only the new linked buildings; incomplete routes visibly await repair without dispatching to original stops or inheriting live orders, animals or cargo

### Requirement: Settle every stop and every origin
Both modes SHALL skip failed drops, finish remaining reachable deliveries and return all leftovers to their own pickup loaders, never another supplier. A later round may retry renewed demand. A worker unable to return a remainder MUST retain it with a locatable alert and allow recovery. Failed stops MUST NOT trap other routes in repeated empty trips.

#### Scenario: Partial, missing and reachable recipients
- **WHEN** the first receiver takes only part, a second disappears and a third remains reachable through valid links
- **THEN** the third receives its promised share before any returns, neither failed stop is retried in that round, and only actual remainders go back to their respective loaders
- **AND** blocked demand becomes dispatchable again after repair or available space, without counting returned cargo as delivery

#### Scenario: Lost origin with mixed leftovers
- **WHEN** different loaders supplied the same item, one origin becomes unavailable and the game reloads during returns
- **THEN** other reachable returns complete once, the lost origin’s portion remains recoverable with the worker, and its collection, death or feature shutdown cannot duplicate any portion or leave stale reservations

#### Scenario: Resume an older single-destination shipment
- **WHEN** a populated old save contains a worker waiting at a full unloader
- **THEN** its outstanding amount becomes one allocation with its original owner and source, follows the skip-and-return rule once and is not dispatched again as new cargo
