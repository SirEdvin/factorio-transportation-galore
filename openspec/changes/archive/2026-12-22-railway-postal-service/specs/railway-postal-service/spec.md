# Spec Delta

## Purpose

Let players resupply outposts by exchanging addressed item stacks with passing freight trains, without changing ordinary freight service.

## ADDED Requirements

### Requirement: Postal service unlock
A dedicated Railway Postal Service technology after automated rail transportation SHALL use automation and logistic science to unlock one configurable electric postal station and a craftable postal cargo wagon variant in base Factorio 2.1 and Space Age.

#### Scenario: First automatic ore shuttle
- **WHEN** a force researches the technology in either game configuration
- **THEN** it can craft both devices and run a ground-level trip without later research, packaging items or another transport method

### Requirement: Independent wagon capacity
Each postal wagon SHALL retain normal cargo-wagon freight capacity and running characteristics and add exactly four independent single-stack postal slots regardless of quality. All four SHALL be available to any covered address without quotas.

#### Scenario: Congested destination
- **WHEN** four stacks for North Wall are aboard and a sender offers a stack for South Wall
- **THEN** the sender retains it, even if ordinary freight slots are empty
- **AND** ordinary freight can still load to its normal capacity and unload without touching mail

#### Scenario: Mixed freight train
- **WHEN** a postal wagon runs with vanilla and third-party wagons under an existing schedule
- **THEN** only postal wagons exchange mail, without changing train length, speed, group, schedule, interrupts or stops through postal actions
- **AND** mail does not contribute to freight readings, full or empty cargo conditions or ordinary inserter access to the train

### Requirement: Shared address and route management
Players SHALL manage named addresses and reusable unordered routes per force and surface from a shortcut and the wagon panel. The manager SHALL default to the current surface, allow surface selection, show receiver and assignment counts and allow addresses with no receivers. Each wagon SHALL accept one route assignment independently of its train.

#### Scenario: Shared route edit
- **WHEN** a player adds an address to a route shared by two wagons
- **THEN** both gain that coverage on their next crossing while another wagon on the same train with a different route is unchanged

#### Scenario: Rename versus reassignment
- **WHEN** a player renames a registered address
- **THEN** all local stations, routes and in-transit mail retain their association under its new name
- **AND** subsequently assigning one receiver to a different address changes only that receiver

#### Scenario: Same names elsewhere
- **WHEN** another force or surface has the same route and address names
- **THEN** its receivers cannot accept this network's mail, suppress missing-address warnings or inherit edits

### Requirement: Sender-driven pickup
In Send mode a station SHALL offer its entire nonempty slot at the next eligible crossing to a wagon with space whose route covers the selected address, irrespective of receiver availability. Ordinary inserters SHALL be able to supply it. Neither a full stack nor a request is required.

#### Scenario: Dispatch before the outpost exists
- **WHEN** an inserter places one magazine at a ready sender and a covered wagon passes before any receiver is built
- **THEN** the slot empties into one rack position with that address and the wagon reports the missing destination

#### Scenario: Unsuitable wagon
- **WHEN** a passing wagon is unassigned, lacks the destination on its route or has no postal space
- **THEN** the stack stays in the sender and the arm remains ready for a later eligible wagon

### Requirement: Address-first receipt
In Receive mode a station SHALL take one whole stack only into an empty slot, only for its own address still covered by the passing wagon's route, and only if its optional item filter accepts the stack. Ordinary inserters SHALL be able to empty it. Multiple stations SHALL be able to share an address.

#### Scenario: Filter cannot override an address
- **WHEN** a Wall receiver filtered to magazines encounters Mine magazines, Wall repair packs and Wall magazines
- **THEN** it takes only the Wall magazines, skipping earlier nonmatches
- **AND** without a filter either Wall stack would qualify but the Mine stack would not

#### Scenario: Occupied or disabled receiver
- **WHEN** the first receiver contains even a partial matching stack or is disabled by circuit, power or cooldown
- **THEN** mail stays aboard without a missing-address warning and another available matching receiver can catch it on the same trip

### Requirement: Rail position and layer
Each station SHALL serve a single horizontal or vertical straight rail transfer point on one layer. Elevated service SHALL be available with elevated rails. Only one arm SHALL occupy a point per layer from either side. Placement restrictions SHALL NOT restrict wagon travel.

#### Scenario: Overlapping track
- **WHEN** ground and elevated arms serve coincident track, including a train spanning both layers
- **THEN** each arm exchanges only with the wagon crossing its own rail and layer, never with a neighboring or vertically overlapping wagon

#### Scenario: Placement conflict
- **WHEN** a player or robot attempts to bind a second arm to the same point and layer or target a diagonal, curve, ramp or non-straight junction
- **THEN** the unsupported binding is rejected visibly without consuming the placement item or disturbing the first arm
- **AND** successive distinct points on straight track remain usable

#### Scenario: Track removed
- **WHEN** the bound rail disappears
- **THEN** the arm cannot transfer to another track by proximity and its contents remain recoverable

### Requirement: Moving crossings only
An eligible moving postal wagon SHALL exchange at most one stack with an arm per passage in either direction, including at the fastest supported base and expansion train speeds. A new passage SHALL require fully clearing the interaction zone first. No stationary or deferred catch is allowed.

#### Scenario: High-speed sample gap
- **WHEN** a wagon crosses a ready arm between observations from either direction with eligible mail and space
- **THEN** the arm transfers exactly once even if no observation lands precisely on the transfer point

#### Scenario: Stop and reverse
- **WHEN** a wagon parks beside the arm, reverses within the zone or waits there until a previously blocked arm becomes ready
- **THEN** standing still does not trigger a transfer and no consumed or missed crossing is replayed
- **AND** after full clearance a new crossing in the opposite direction can transfer again

### Requirement: Powered arm recovery
Both station modes SHALL support circuit enablement and ordinary electrical operation. A successful transfer SHALL start a mechanical recovery interval. Low power SHALL slow recovery; a blackout SHALL prevent exchange. The station SHALL visibly distinguish sending, receiving and recovery and show a canvas bag changing hands, without creating a physical bag item.

#### Scenario: Consecutive wagons
- **WHEN** another eligible wagon crosses during recovery
- **THEN** it is skipped without slowing the train and a subsequent crossing after recovery is eligible

#### Scenario: Power and circuit interruption
- **WHEN** power is absent or the enable condition is false at crossing
- **THEN** no cargo moves, no new recovery starts and restoring operation does not replay the crossing
- **AND** losing power after a successful catch does not reverse or repeat it

### Requirement: Missing destination warnings
Mail SHALL remain aboard indefinitely until delivered or recovered, subject to normal item changes such as spoilage. A missing local receiver or removal of coverage SHALL raise a map-locatable no-path-style warning identifying the wagon and destination without interrupting freight. Temporary blocks SHALL NOT count as missing destinations.

#### Scenario: Last receiver disappears
- **WHEN** the last matching receiver is destroyed or reassigned while mail is aboard
- **THEN** a warning appears and the mail remains aboard even after repeated trips
- **AND** restoring a receiver with coverage clears the warning and allows a later crossing to deliver

#### Scenario: Route no longer covers loaded mail
- **WHEN** an edit or reassignment drops an occupied destination from a wagon's coverage
- **THEN** the stack keeps its original address, remains aboard and warns even when passing a receiver
- **AND** restoring coverage with a receiver present or removing the affected mail clears the resolved warning only

### Requirement: Inspection and manual recovery
The wagon panel SHALL show route, contents, destinations and problems for all four slots. Players SHALL be able to retrieve mail within normal access and capacity limits, but SHALL NOT insert or address mail directly aboard a wagon.

#### Scenario: Retrieve a stranded stack
- **WHEN** an authorized player with room and reach retrieves a stack
- **THEN** the original stack moves once to the player and frees the slot without altering freight

#### Scenario: Refused or stale action
- **WHEN** the player lacks room or reach, the wagon is gone, the selected contents have changed or another player already collected them
- **THEN** the action moves nothing and cannot remove replacement mail

### Requirement: Portable configuration
Blueprints SHALL preserve station mode, address, rail layer, filter, circuit settings and included wagons' route assignments with their definitions. Manual construction and robot revival SHALL resolve them in the destination network without copying cargo, alerts or in-progress actions.

#### Scenario: Fresh import and repeated build
- **WHEN** a player imports a configured route into a fresh surface and robots build its wagons and stations in different orders
- **THEN** missing addresses and routes are created locally and equivalent definitions are reused regardless of address order
- **AND** newly built postal slots and stations are empty and repeated placement creates no duplicate definitions

#### Scenario: Conflicting route name
- **WHEN** a local route has the imported name but a different address set
- **THEN** imported wagons share a separately named equivalent copy, including on repeated import, without modifying existing assignments or coverage

### Requirement: Exactly one cargo owner
Each whole-stack transfer SHALL preserve the actual stack and its metadata. Failed transfers SHALL leave both owners unchanged. Mail SHALL follow the individual wagon through train changes, interruptions and save/reload; visual effects SHALL NOT own or replay cargo.

#### Scenario: Refusal and retry
- **WHEN** a transfer is refused after a candidate was selected and a later independent crossing succeeds
- **THEN** the source retains the stack until success and exactly one destination owns it afterward with quality, ammunition, durability, tags and nested contents intact where applicable

#### Scenario: Cold reload and recoupling
- **WHEN** the game is saved before or after a crossing, reopened and the wagon is uncoupled and joined to another train
- **THEN** the same wagon retains its mail and route, timing and passage history prevent duplicate interaction, and each eligible stack can finish its trip once
- **AND** perishable items age and transform as in normal freight rather than being frozen or refreshed

### Requirement: Safe equipment removal
Mining, robot deconstruction and destruction SHALL recover station and rack cargo once through normal recovery, accessible local drops or an explicit recoverable fallback. Ordinary freight handling SHALL remain native.

#### Scenario: Removal during a catch
- **WHEN** a loaded station or wagon is removed before transfer or during recovery, including where dropping is obstructed
- **THEN** the last committed owner determines what must be recovered, no other owner supplies a duplicate, and no inaccessible or silent loss occurs
- **AND** stale warnings and arm interactions do not target the removed entity

### Requirement: Independent startup switch
The postal startup setting SHALL disable postal production and transfers without deleting installed equipment, preventing cargo recovery or disabling unrelated transport methods.

#### Scenario: Disable and restore a populated save
- **WHEN** a populated save is reopened with postal service disabled
- **THEN** normal freight and unrelated methods still work, mail and station stacks can be recovered, and postal arms and alerts are inactive
- **AND** re-enabling restores saved coverage and remaining mail without replaying missed crossings or restoring withdrawn cargo

### Requirement: Local simulation cost
Postal service SHALL have negligible update cost with nothing built and with all units idle, relative to the same factory without the feature. Active work SHALL follow local crossing opportunities rather than polling every train or scanning the world.

#### Scenario: Empty and idle factory
- **WHEN** matching runs compare the disabled baseline, enabled with no units, and a built but idle installation
- **THEN** no units cause no recurring postal simulation work and idle units cause no continuing exchange or animation work, with no material update-time regression beyond measured run variation

#### Scenario: Active line with unrelated traffic
- **WHEN** a small line repeatedly delivers mail while unrelated trains elsewhere increase
- **THEN** postal checks do not grow with the remote fleet and the same eligible catches, refusals and delivered stack counts are observed
