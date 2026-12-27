# domesticated-cargo-biters Specification

## Purpose

Let players supply scattered stock targets with nest-owned, armored animals that walk linked ground routes, eat locally and return home when demand subsides.

## Requirements

### Requirement: Independent colony bootstrap
Players SHALL be able to establish and sustain a colony after early oil processing in Factorio 2.1 base and Space Age without wild specimens, combat, another transport method or expansion research.

#### Scenario: No hostile nests
- **WHEN** a player researches domestication on a peaceful map or a map without enemy bases
- **THEN** an artificial nest with its own starter culture, armored saddles and non-spoiling feed made from water, coal and petroleum gas in a chemical plant suffices to hatch the first worker and its successors
- **AND** the player can build and operate the entire route before unlocking logistic robots

#### Scenario: Optional biological feed
- **WHEN** Space Age biology is available
- **THEN** a nutrients recipe produces the same feed for breeding and troughs without replacing synthetic production
- **AND** without Space Age the synthetic chain remains complete with no missing ingredient or technology references

### Requirement: Nest-owned workforce
Each nest SHALL automatically hatch up to its configured target within housing capacity, spending feed and one saddle per hatch. Incubating, deployed and resting workers count toward the target. Workers SHALL retain their home while sharing work across the connected colony.

#### Scenario: Population control
- **WHEN** a supplied nest reaches its target, the target falls, or breeding is disabled
- **THEN** it starts no further incubation, finishes paid incubation once and kills no surplus animal
- **AND** a later loss below the target allows replacement only with breeding enabled, space and supplies

#### Scenario: Repeatable working day
- **WHEN** a fed worker finishes unloading and another reachable job is ready
- **THEN** it can proceed to another loader without going home first
- **AND** when work ends it returns to rest inside its own reachable nest, ready for the next request without a new hatch, food drain or aimless wandering

### Requirement: Explicit pheromone links
Players SHALL be able to connect and disconnect same-force, same-surface colony buildings with a linking tool. Links are bidirectional; direct links need no intermediate dispenser. Players SHALL be able to inspect links and suspended connections without a permanent overlay.

#### Scenario: Crossing routes
- **WHEN** two routes cross, nearby buildings are placed or an invalid cross-force or cross-surface link is attempted
- **THEN** no implicit connection, worker sharing or cargo exchange occurs between those networks

#### Scenario: Guided ground travel
- **WHEN** a player routes a delivery through dispensers around a factory
- **THEN** the worker visits the linked waypoints in order, walks around obstacles between them and only services a stop on physical arrival
- **AND** it cannot pass through an impassable wall or water, destroy obstacles, or take an unlinked shortcut to skip a waypoint

### Requirement: Demand and dispatch
Multiple loaders SHALL serve multiple unloaders by exact item and quality stock targets without wiring. New assignments MUST subtract local stock and outstanding commitments, reserve available supply and demand once, and recheck them at pickup. Equally eligible requests SHALL make progress under sustained supply.

#### Scenario: Competing sources
- **WHEN** multiple nests and loaders see the same shortfall while stock is already incoming
- **THEN** they jointly reserve no more than the remaining shortfall and never promise the same available items twice
- **AND** a cancelled pickup, lost worker, changed stock or short transfer frees only the unfulfilled commitment that no longer has a carrier

#### Scenario: Adaptive partial loads
- **WHEN** matching stock is available and the saddle is full, the batch covers remaining demand, the loader's configured maximum wait expires or emergency dispatch is active
- **THEN** an eligible worker takes the available permitted batch without waiting for more
- **AND** otherwise the partial batch waits from first eligible stock without restarting the timer on each addition or dispatching empty

#### Scenario: Replenishment after consumption
- **WHEN** an unloader reaches its target and inserters later remove stock
- **THEN** dispatch stops at satisfaction and resumes for the new deficit without manual reset, including across successive delivery cycles

### Requirement: Physical saddle limits
From the first saddle, each trip SHALL support multiple item types and qualities in distinct stacks, bounded by total item count, actual weight and free slots. Initial limits SHALL exceed 12 items and 40 kg. Increasing load SHALL slow movement and raise food cost per unit distance. Carrying capacity SHALL be researchable and the loaded saddle visually distinguishable.

#### Scenario: Light and heavy loads
- **WHEN** dispatching abundant light items, heavier items, or mixed qualities
- **THEN** the first applicable limit stops loading without merging distinct qualities or substituting one for another, and researching capacity improves eligible loads without bypassing the count ceiling

#### Scenario: Indivisible overweight cargo
- **WHEN** one requested item alone exceeds the weight allowance
- **THEN** it can travel alone at an additional speed and food penalty without permitting another item in that trip

### Requirement: Distributed feeding and recovery
Workers SHALL spend energy for travel, seek reachable stocked troughs when hungry and take time to eat. Exhaustion SHALL slow movement without causing starvation death, cargo disposal or free ongoing work. Troughs SHALL accept direct replenishment and request deliveries of feed from connected loaders.

#### Scenario: Remote trough runs dry
- **WHEN** a remote trough needs feed and a supplied worker can make the run without relying on the empty trough
- **THEN** the colony reserves and delivers feed even under competing ordinary demand, without consuming the shipment in transit
- **AND** hungry workers can refill there and resume work

#### Scenario: Total outage
- **WHEN** every accessible trough empties and a worker exhausts its reserve
- **THEN** it takes no new ordinary work, retains custody and can finish or seek recovery slowly without repeatedly visiting empty troughs
- **AND** a player can restart service by directly stocking a reachable trough without replacing workers or resetting the network

### Requirement: Minimal station automation
Manual settings SHALL suffice. Optional circuits SHALL gate new nest incubation, loader dispatch and unloader requests, permit emergency departure at the loader and expose trough feed contents. No per-worker schedule or programmable dispenser SHALL be necessary.

#### Scenario: Conflicting signals
- **WHEN** a loader receives emergency dispatch while its dispatch gate or the destination request gate is closed
- **THEN** it starts no delivery; emergency overrides batching only, not stock, demand, feeding, capacity or safety checks
- **AND** reopening the gates permits an eligible partial batch to leave immediately on the next dispatch evaluation

#### Scenario: Gate changes during work
- **WHEN** a gate closes after pickup or incubation starts
- **THEN** already loaded deliveries and paid hatches can finish once, no new gated work starts, and trough contents remain readable independently

### Requirement: Shared route failure handling
Workers SHALL tolerate ordinary detours and transient queues. Repeated navigation failures SHALL suspend the affected connection for the colony, divert work over available linked alternatives and leave unaffected routes working.

#### Scenario: Impassable segment
- **WHEN** multiple workers encounter a persistently blocked link
- **THEN** only one recovery attempt at a time is allowed for that link at progressively increasing intervals, independent of waiting population
- **AND** after a finite retry budget the link stays suspended with a map alert and no automatic attempts until player intervention

#### Scenario: Repair or diversion
- **WHEN** a different linked path is available or the player repairs and reactivates the link
- **THEN** new work can use the alternative or the verified repaired connection, the resolved alert clears and held cargo is not loaded twice
- **AND** a brief queue alone does not permanently close a healthy route

### Requirement: Armored noncombatants
Workers SHALL belong to the owning force, resist damage through their armor and remain vulnerable to hostile attacks. They MUST NOT attack, retaliate, join raids, change wild units or change force diplomacy.

#### Scenario: Passing a defensive line
- **WHEN** a worker passes its own turrets and encounters hostile units
- **THEN** friendly defenses do not deliberately target it, enemy attacks can kill it and it inflicts no attack damage even while idle or hit
- **AND** ordinary defenses still engage wild enemies under the world's normal rules

#### Scenario: Dangerous route
- **WHEN** combat repeatedly kills workers on a connection
- **THEN** the colony suspends that connection, alerts the player and sends no automatic replacement through the danger until manual reactivation, even if the nest breeds replacements

### Requirement: Exact cargo custody
Every item SHALL have one recoverable owner throughout transport. Transfers MUST preserve native stack properties and normal spoilage effects, count only actual deliveries and retain any remainder. Unsupported cargo MUST be refused visibly before pickup rather than silently altered.

#### Scenario: Destination fills or disappears
- **WHEN** a destination accepts only part of a load or becomes full
- **THEN** the worker credits only accepted quantities, releases the unmet commitment, skips that stop’s remainder and continues to other stops without retrying this round
- **AND** the same rule applies to removed or unreachable destinations; after other stops the worker returns each remainder to its original loader or retains it with an alert for local recovery

#### Scenario: Exceptional stacks
- **WHEN** a shipment has quality, partial ammunition, durability, tags, equipment, nested contents or a spoil timer
- **THEN** the delivered or recovered stacks match the actual accepted contents including elapsed spoilage, with no reset, recreation or credit for spoiled-away requests

### Requirement: Local salvage and removal
Deaths SHALL produce persistent, locatable saddle wrecks with recoverable cargo and a recyclable damaged saddle. Stranded workers SHALL be collectable alive with their cargo. Recovery MUST NOT require another animal to enter danger.

#### Scenario: Salvaging a casualty
- **WHEN** a loaded worker dies
- **THEN** its reservation closes once, a map alert locates the non-expiring wreck and a player or inserter can retrieve cargo, or construction robots can recover it through deconstruction
- **AND** the damaged saddle can contribute to a replacement without granting a free animal

#### Scenario: No room to recover
- **WHEN** a wreck cannot be placed, a receiving inventory fills, or a recovery object is removed with contents
- **THEN** undelivered contents remain locally recoverable with an alert, never silently deleted or returned a second time

#### Scenario: Abandoned worker or building
- **WHEN** a home, station or dispenser is mined, destroyed or deconstructed, or a route is severed mid-trip
- **THEN** invalid assignments stop, affected workers reroute, return or become visibly recoverable with cargo, and stored workers, committed breeding inputs and station contents are accounted for once
- **AND** collecting a living worker removes its old assignment and permits redeployment without duplicating population or cargo

### Requirement: Blueprint and robot construction
Blueprints SHALL copy building settings and internal pheromone links, not live logistics state. Players and construction robots SHALL be able to build and remove infrastructure without creating links to the original colony.

#### Scenario: Rotated or partial copy
- **WHEN** robots place a rotated blueprint out of order or build only part of a colony
- **THEN** completed endpoint pairs restore only their intended internal links, missing endpoints stay disconnected, and copied settings contain no workers, stock, trips, reservations or failure history

### Requirement: Durable and independently switchable operation
A dedicated startup setting SHALL disable this method without affecting other transport. Save transitions MUST preserve custody, population, feeding, commitments and safety state without replaying completed work.

#### Scenario: Cold reload
- **WHEN** a save reloads during incubation, batching, movement, partial unloading, feeding, a suspended route or recovery
- **THEN** outstanding work resumes or remains safely suspended with the same remaining obligations, without duplicate charges, hatches, retries or transfers

#### Scenario: Disable and re-enable on a populated save
- **WHEN** this method is disabled with active trips, stocked stations, resting animals and wrecks
- **THEN** production, breeding, movement and dispatch stop, existing goods and workers remain recoverable, and unrelated methods continue working
- **AND** re-enabling restores eligible operation without reclaiming recovered items or replaying old jobs

### Requirement: Bounded colony work
The method SHALL have negligible update impact when unused or resting. Active scheduling SHALL scale with relevant changes and due work, not repeated world searches, continuous route recalculation or repeated commands for unchanged journeys.

#### Scenario: No colony and resting colony
- **WHEN** the same factory runs without this feature, enabled with nothing built, and with an established fully resting colony
- **THEN** neither enabled case shows material repeatable update-time overhead against baseline, the empty case performs no periodic colony work and the resting case performs no per-animal movement, hunger or path checks

#### Scenario: Small active installation
- **WHEN** a small colony sustains deliveries while another connection is blocked
- **THEN** healthy deliveries continue, unchanged active legs receive no redundant orders and unreachable-path retries stop as specified
- **AND** total update time, worker counts and delivered work can be compared on the same factory and engine as the idle cases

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

### Requirement: Optional fish feed
Domesticated cargo biters SHALL unlock a distinct recipe in both editions that converts one raw fish and nothing else into ten of the existing stable feed pellets by hand or in an assembler. Fish SHALL NOT be required to start or sustain a colony.

#### Scenario: Make and spend fish pellets
- **WHEN** a player researches domestication without any expansion research, crafts one batch by hand and runs another in an assembler
- **THEN** each craft consumes exactly one raw fish and yields ten ordinary non-spoiling pellets without productivity or quality bonuses
- **AND** those pellets stack with equivalent synthetic pellets, pay the same hatch and travel costs and work with existing troughs and supply filters; raw fish is not itself a pellet

#### Scenario: Retain every existing source
- **WHEN** fish is unavailable or the player does not select the new recipe
- **THEN** coal, petroleum gas and water still provide synthetic pellets in either edition and only Space Age offers the existing separately researched nutrient route

#### Scenario: Reconcile access without changing colony stock
- **WHEN** a populated save with researched and unresearched forces is upgraded, reloaded, disabled and enabled again
- **THEN** the recipe is available only to forces with domestication while the method is enabled, without requiring repeat research
- **AND** no feed, travel credit or cargo is granted or lost by the recipe change, existing recovery remains available and other methods keep working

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

### Requirement: Live colony controls
Colony buildings SHALL keep actual public inventories alongside vanilla-style settings. Valid settings and complete ordered route edits SHALL take effect without Apply. Only an external red or green connection SHALL show and activate relevant circuit options, including the gate and loader emergency command. The manual disable option SHALL remain independent.

#### Scenario: Edit a repeat route without losing a round
- **WHEN** a player uses the colony linking shortcut, opens the nest, completes a legal stop list, enables repetition, reorders stops during a round and later disables repetition
- **THEN** each valid change persists immediately, future dispatch sees the new order or mode and the committed round settles once under its accepted instructions
- **AND** an incomplete stop, lost access, changed link or stale concurrent edit cannot replace the last valid route or discard existing reservations; closing abandons only unfinished input

#### Scenario: Adjust requests and storage
- **WHEN** a player sets population, loader wait, requested item, quality or stock and quick-transfers items in a nest, loader, unloader or trough
- **THEN** completed settings affect eligible work without reopening, native inventory counts reflect actual stock and visitors' saddles and reserved loads do not become public slots

#### Scenario: Wire and unwire a colony
- **WHEN** a gate and emergency command are configured, both signals disappear on connected wires and the last real wire is then removed
- **THEN** connected silence leaves a positive gate closed, but disconnect hides the circuit group and restores local operation without an emergency override; manual disable still prevents new work
- **AND** a ghost alone cannot activate automation; reconnection restores saved settings with current signals, never bypasses a gate and never replays paid incubation or dispatch
