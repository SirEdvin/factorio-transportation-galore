# domesticated-cargo-biters Specification

## Purpose

Let players supply scattered stock targets with nest-owned, armored animals that walk linked ground routes, eat locally and return home when demand subsides.

## Requirements

### Requirement: Independent colony bootstrap
Players SHALL be able to establish a colony after early oil processing in either edition without another transport method or expansion research. Crafting a nest consumes two Slightly damaged biter eggs once. Destroying a wild biter spawner by the player or their force SHALL have a high chance of dropping one such egg. It is distinct from a Space Age biter egg.

#### Scenario: No hostile nests
- **WHEN** domestication is researched on a map with enemy bases disabled
- **THEN** a costly synthetic recipe supplies the same eggs without wild ingredients, expansion research or an existing colony; water, coal and petroleum gas still make stable feed
- **AND** when enemy bases are enabled, peaceful behavior or clearing nearby nests alone never unlocks synthesis; the colony can operate before logistic robots

#### Scenario: Optional biological feed
- **WHEN** Space Age biology is available
- **THEN** a nutrients recipe produces the same feed for breeding and travel without replacing synthetic production
- **AND** without Space Age the synthetic chain remains complete with no missing ingredient or technology references

#### Scenario: Surplus eggs
- **WHEN** native spoilage is enabled, including without Space Age gameplay
- **THEN** a fresh damaged egg expires after two hours of game time regardless of quality, leaving no item or creature; movement and reload do not refresh it
- **AND** without native spoilage it remains stable and a disposal recipe consumes it without output; neither path changes ordinary eggs or requires the expansion

### Requirement: Nest-owned workforce
A newly placed nest SHALL start in breeding mode. Breeding spends food, not eggs or saddles, until 50 workers are inside. It then stays dormant until fewer than 20 are inside. Only workers at home count, never deployed workers or unfinished hatches. The breeding cutoff MUST NOT limit returns when physical space is available. Workers prefer their home but may settle in another reachable nest in the same colony.

#### Scenario: Population control
- **WHEN** a dormant nest drops to exactly 20 workers inside, then to 19 through dispatch, removal or loss of resident stock
- **THEN** it stays dormant at 20, resumes at 19 and continues through 20 until it has 50 inside, even across a reload
- **AND** if arrivals reach 50 before a hatch completes, no extra worker is produced and no prepaid food is lost or charged twice

#### Scenario: Repeatable working day
- **WHEN** a fed worker with a saddle finishes a delivery and has more eligible work
- **THEN** it can keep that saddle while working, without claiming another; when done it tries its own nest first and releases the same saddle once at the accepting nest
- **AND** it rests without food drain or wandering and can work again without hatching

#### Scenario: Busy nest grows beyond the cutoff
- **WHEN** 31 of 50 workers leave, the nest breeds back to 50 at home and all 31 return
- **THEN** the original nest stays dormant; account for all 81 workers and 31 saddles across the nests and any workers waiting outside. With an otherwise empty inventory, one saddle quality and a second empty reachable nest, 63 workers settle at home and 18 at the second nest

### Requirement: Demand and dispatch
Only a provider SHALL supply its eligible unreserved stock. Only a requester SHALL receive against outstanding item and quality targets within the same colony. Dispatch MUST reserve provider stock and requester deficits once, recheck both at pickup and the remaining need at delivery, and serve equally eligible requests fairly without wiring.

#### Scenario: Competing sources
- **WHEN** a provider has 60 plates and has promised 15, and a requester requests 80, holds 10 and has 25 incoming
- **THEN** all nests combined may book at most 45 more plates between them, regardless of unrelated stock in the requester
- **AND** incoming goods cannot be offered before arrival; a stock change, cancelled pickup, casualty or short transfer releases only the affected outstanding quantity

#### Scenario: Adaptive partial loads
- **WHEN** eligible stock covers only part of a request or a requester reduces its target before collection
- **THEN** the worker may take only the remaining available stock within the current deficit and saddle limits, without waiting for a full load, a second request or a player timer
- **AND** if nothing remains eligible it releases the booking without making an empty delivery or taking promised stock

#### Scenario: Replenishment after consumption
- **WHEN** a station reaches its target and inserters later remove stock
- **THEN** dispatch stops at satisfaction and resumes for the new deficit without manual reset, including across successive delivery cycles

#### Scenario: No needless exchange
- **WHEN** requesters meet their targets or the only matching stock is in another requester
- **THEN** no worker is dispatched; other qualities neither satisfy the request nor consume its reservation

### Requirement: Physical saddle limits
From the first saddle, each trip SHALL support multiple item types and qualities in distinct stacks, bounded by total item count, actual weight and free slots. Initial limits SHALL exceed 12 items and 40 kg. Increasing load SHALL slow movement and raise food cost per unit distance. Carrying capacity SHALL be researchable and the loaded saddle visually distinguishable.

#### Scenario: Light and heavy loads
- **WHEN** dispatching abundant light items, heavier items, or mixed qualities
- **THEN** the first applicable limit stops loading without merging distinct qualities or substituting one for another, and researching capacity improves eligible loads without bypassing the count ceiling

#### Scenario: Indivisible overweight cargo
- **WHEN** one requested item alone exceeds the weight allowance
- **THEN** it can travel alone at an additional speed and food penalty without permitting another item in that trip

### Requirement: Shared route failure handling
Workers SHALL tolerate ordinary detours and transient queues. Repeated navigation failures SHALL suspend the affected journey between endpoints for the colony, allow other eligible suppliers or nests and leave unaffected journeys working. Coverage alone MUST NOT be treated as a walkable path.

#### Scenario: Impassable segment
- **WHEN** multiple workers encounter a persistently blocked approach
- **THEN** only one recovery attempt at a time is allowed for that approach at progressively increasing intervals, independent of waiting population
- **AND** after a finite retry budget the approach stays suspended with a map alert and no automatic attempts until player intervention

#### Scenario: Repair or diversion
- **WHEN** another reachable supplier is available or the player clears the obstruction and retries the suspended journey from the affected building
- **THEN** new work can use the alternative or the verified repaired approach, the resolved alert clears and held cargo is not loaded twice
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
- **AND** the same rule applies to removed or unreachable destinations; after other stops the worker returns each remainder to its original supplying station or retains it with an alert for local recovery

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
- **WHEN** a nest or station is mined, destroyed or deconstructed, or coverage splits mid-trip
- **THEN** invalid assignments stop, affected workers reroute, return or become visibly recoverable with cargo, and workers, reusable saddles, committed breeding inputs and station contents are accounted for once
- **AND** collecting a living worker removes its old assignment and permits redeployment with its health and energy preserved, recovering its saddle separately without duplicating population, equipment or cargo

### Requirement: Blueprint and robot construction
Blueprints and settings paste SHALL copy accepted requests, group membership, multipliers, section state and applicable circuit settings, not live logistics state. Players and construction robots SHALL be able to build and remove infrastructure. Only placement within live coverage determines membership.

#### Scenario: Rotated or partial copy
- **WHEN** robots place a rotated, mirrored or partial blueprint out of order
- **THEN** stations join only local coverage as real nests appear, never a distant original by saved identity; ghosts do not connect islands
- **AND** no stock, workers, saddles, incubation, trips, reservations or failure history are copied; a new nest starts breeding normally

### Requirement: Durable and independently switchable operation
A dedicated startup setting SHALL disable this method without affecting other transport. Save transitions MUST preserve custody, population, feeding, commitments and safety state without replaying completed work.

#### Scenario: Cold reload
- **WHEN** a save reloads during breeding, dormancy, saddle checkout, movement, partial unloading, feeding, a saddle return, a suspended journey or recovery
- **THEN** outstanding work resumes or remains safely suspended with the same remaining obligations, without duplicate charges, hatches, saddle issues, returns, retries or transfers

#### Scenario: Disable and re-enable on a populated save
- **WHEN** this method is disabled with active trips, stocked stations, resting animals and wrecks
- **THEN** new egg drops, colony crafting, breeding, movement and dispatch stop, and existing goods, saddles and workers remain recoverable subject to normal spoilage; unrelated methods continue working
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
Workers SHALL automatically combine compatible requests at a supplying station and distribute one pickup to multiple receiving stations without returning between stops. Each allocation records its origin, destination, item and quality. Respect available provider stock, aggregate capacity, reachable nest feeding, return energy and remaining deficits. A single eligible delivery MUST NOT require another order.

#### Scenario: Supply several walls from one loader
- **WHEN** a sufficiently rated worker can carry 18 magazines from one supplying station to covered empty targets of 4, 6 and 8 with sufficient food and no competing reservations
- **THEN** it loads once, delivers all three allocations on one round and does not repeat deliveries until consumption renews demand

#### Scenario: Mix orders and avoid double dispatch
- **WHEN** two workers compete for magazines and plates and stock or demand changes before pickup
- **THEN** remaining deficits and actual available stacks bound every allocation across both workers; a mixed saddle visits the appropriate recipients, never credits the wrong quality and releases obsolete promises once
- **AND** travel speed and feeding reflect the remaining cargo after each transfer, not the initial payload

### Requirement: Optional fish feed
Domesticated cargo biters SHALL unlock a distinct recipe in both editions that converts one raw fish and nothing else into ten of the existing stable feed pellets by hand or in an assembler. Fish SHALL NOT be required to start or sustain a colony.

#### Scenario: Make and spend fish pellets
- **WHEN** a player researches domestication without any expansion research, crafts one batch by hand and runs another in an assembler
- **THEN** each craft consumes exactly one raw fish and yields ten ordinary non-spoiling pellets without productivity or quality bonuses
- **AND** those pellets stack with equivalent synthetic pellets, pay the same hatch and travel costs and work in nests and as station cargo; raw fish is not itself a pellet

#### Scenario: Retain every existing source
- **WHEN** fish is unavailable or the player does not select the new recipe
- **THEN** coal, petroleum gas and water still provide synthetic pellets in either edition and only Space Age offers the existing separately researched nutrient route

#### Scenario: Reconcile access without changing colony stock
- **WHEN** a populated save with researched and unresearched forces is upgraded, reloaded, disabled and enabled again
- **THEN** the recipe is available only to forces with domestication while the method is enabled, without requiring repeat research
- **AND** no feed, travel credit or cargo is granted or lost by the recipe change, existing recovery remains available and other methods keep working

### Requirement: Forty-chunk delivery radius
A pellet SHALL provide ten times the former travel credit: 32,000 kJ. Four pellets from empty SHALL fund 128,000 kJ. Costs SHALL remain 60 kJ per tile at rated load and 40 empty, retaining the existing weight curve, speed penalties, whole-pellet top-ups and separate breeding cost. Dispatch and movement MUST agree on journey distances and the return reserve.

#### Scenario: Serve an outpost without feeding there
- **WHEN** a fully fed worker starts at pickup, carries its rated load 40 chunks (1,280 unobstructed tiles within connected coverage) and returns empty the same distance with no other legs
- **THEN** the round is fundable, the charge after delivery is 51,200 kJ and the return reaches zero without intermediate feeding, slow exhaustion travel, duplicate delivery or a stranded worker
- **AND** a subsequent meal can repeat the trip; extra legs before pickup or back to the nest require their own budget

#### Scenario: Refuse an underfunded promise
- **WHEN** an automatic round adds a tile beyond that exact budget, overloads the saddle or has only three pellets and no other available feed
- **THEN** no unfunded pickup occurs, a reachable stocked nest can restore eligibility, and neither an empty nest nor its own shipment is counted as a meal
- **AND** a refused load retained for the return is costed at its actual weight and can refuel on that return

#### Scenario: Resume with a real reserve
- **WHEN** a moving, sleeping, feeding or recovered worker is upgraded, reloaded mid-leg or restored from its carried state after shutdown
- **THEN** existing credit is neither multiplied nor truncated to the former limit, the next real pellet credits the new amount once and the remaining journey is charged once
- **AND** exhaustion, removal and salvage preserve custody and existing recovery rules without re-hatching the worker

### Requirement: Quiet colony inspection
The colony SHALL keep saddle contents and on-demand coverage and journey inspection legible without permanent route or status captions.

#### Scenario: Inspect a suspended link
- **WHEN** a player inspects a colony with one suspended connection and then dismisses inspection
- **THEN** the affected endpoints and suspended journey are distinguishable without color alone, the temporary cue clears and cargo and applicable fault alerts remain available

### Requirement: Overlapping nest coverage
Nests SHALL connect automatically through overlapping coverage on the same surface and force, including chains of overlaps. A station inside that coverage joins the network but never extends it. Players SHALL see reach during placement and on selection. Workers use Factorio's native ground pathfinding, not manual links or waypoints.

#### Scenario: Join and split
- **WHEN** a real nest bridges two isolated networks and is later removed
- **THEN** the joined network can serve both sides without duplicate assignments; after separation no new job crosses the gap and outstanding reservations settle or release once
- **AND** out-of-coverage stations retain local stock and requests; crossing paths, ghosts, other forces and other surfaces never connect networks

#### Scenario: Guided ground travel
- **WHEN** a worker travels from home to a supplier, to a requester and back with walls or water between them
- **THEN** it walks around obstacles, never destroys or passes through them and transfers only on physical arrival at the intended live endpoint
- **AND** a sealed endpoint triggers shared failure handling, not remote transfer or repeated orders to every worker

### Requirement: Reusable dispatch saddles
A nest SHALL issue one available worker and one actual saddle together for a departure. Saddles limit concurrent workers, not births or housing. The worker keeps sole custody of its saddle until return or recovery.

#### Scenario: One saddle and multiple workers
- **WHEN** two workers are ready for independent jobs and only one saddle is available
- **THEN** only one departs; on return the same saddle including quality becomes available once, and another worker may use it
- **AND** a failed departure leaves both worker and saddle available and releases the failed reservation; breeding can continue with no saddle

#### Scenario: Interrupted return
- **WHEN** a home has no free public slot, disappears or a worker dies before docking
- **THEN** retain the worker and equipment for safe docking or local recovery if alive; on death recover one damaged saddle, never also a usable one
- **AND** neither a full inventory nor a reload creates a second worker, loses equipment or credits undelivered cargo

#### Scenario: No nest can accept the pair
- **WHEN** home cannot accept the worker and its saddle together, including a bar or incompatible saddle stack
- **THEN** the worker walks to the nearest reachable nest in its colony that can accept both, rechecking on arrival; if none can, it waits beside the nest with its saddle and a native alert
- **AND** making room even by changing only the bar after a reload automatically resumes the return, preserves tags, health, travel credit less movement costs and saddle quality, and clears the alert without creating overflow storage

### Requirement: Nest feeding and recovery
Workers SHALL spend energy for travel and take time to eat actual feed at reachable stocked nests. Only feed held for consumption pays for travel or breeding. Exhaustion slows travel but MUST NOT cause starvation death, cargo disposal or free ongoing work.

#### Scenario: Remote nest runs dry
- **WHEN** a worker needs food and the nearest nest has none
- **THEN** it can refuel at a reachable stocked nest without changing home or surrendering its saddle; it never consumes cargo or feed already committed to a hatch
- **AND** players can replenish a nest directly or request pellets at an adjacent requester and feed the nest by inserter

#### Scenario: Total outage
- **WHEN** accessible nests have no feed and a worker exhausts its reserve
- **THEN** it takes no new work, retains custody and can finish or seek recovery slowly without repeatedly visiting empty nests
- **AND** directly restocking a reachable nest restores service without replacing workers or resetting the network

### Requirement: Nest breeding control
Breeding SHALL run automatically unless paused by a configured wired condition or missing food. A circuit may stop or permit production, never force a hatch above the cutoff, reset the breeding cycle or prevent dispatch or return. Pauses MUST preserve paid work without consuming additional food.

#### Scenario: Pause and resume
- **WHEN** a condition stops breeding partway through incubation and later permits it with fewer than 50 workers home
- **THEN** the same incubation resumes without a second payment; an enabled condition alone cannot wake a dormant nest above the restart threshold
- **AND** returns still count during a pause; reaching 50 cancels further production without losing the paid inputs or producing an extra worker

#### Scenario: Wire and unwire a colony
- **WHEN** a player wires a nest, configures a breeding condition, changes the signal and removes the last real wire
- **THEN** only real wires expose and activate the condition; connected silence evaluates as zero, disconnect restores automatic breeding and reconnection reuses the saved condition against current signals
- **AND** the player can distinguish dormant, awaiting food, waiting for space and circuit-disabled states on inspection without permanent world text
- **AND** a separate roboport-style Circuit connection frame groups Breed if under Input and inventory readouts under Output, each with its own wire selection

### Requirement: Station and nest controls
Players SHALL use real inventories for workers, feed and saddles at home and eight slots per station. The original loading and receiving mechanisms SHALL have recognizable red passive provider and blue requester chests respectively at ground level beside their ramps, not on top. Use native chest windows, including requester item, quality, quantity, sections and shared groups. No route editor, population target or machine-wide Apply is required.

#### Scenario: One public nest inventory
- **WHEN** the player opens a nest
- **THEN** the home and working counts sit between the preview and one 64-slot inventory shared with inserters and circuit reads; saddles stack to 50 and pellets to 200
- **AND** if the inventory fills during incubation, the paid hatch or its cancelled input refund waits for room and settles only once

#### Scenario: Adjust requests and storage
- **WHEN** a player sets item, quantity and supported quality in the requester chest, then clears one slot by right-click
- **THEN** each complete request takes effect immediately, clearing removes only that request and no requester stock becomes supply
- **AND** Enter or confirmation accepts the exact value without rounding, typing a prefix does not reserve anything, and unsupported quality controls stay hidden

#### Scenario: Shared request groups
- **WHEN** two requesters share a named group and one has a local request for one magazine plus a ×2 multiplier on the group
- **THEN** changing the shared count to six gives targets of six and thirteen; disabling the group on the second leaves its local one without affecting the first
- **AND** group edits, section changes and removals update dispatch even with windows closed and no stock change

#### Scenario: Set requests from circuits
- **WHEN** a wired requester enables Set requests alongside manual groups
- **THEN** positive item signals contribute to the native target by quality; silent or disconnected wires do not erase manual groups, and disabling Set requests removes only its contribution
- **AND** disabling either endpoint by circuit stops new service; a reduced or withdrawn request cannot duplicate bookings or discard loaded cargo

#### Scenario: Independent ground service
- **WHEN** an active roboport covers either station, even after settings paste, robot placement or reload
- **THEN** logistic robots neither collect from the provider nor deliver to the requester; groups still work without robot research and the native buffer option cannot bypass colony coverage

#### Scenario: Preserve ownership
- **WHEN** a player quick-transfers inventory, cancels, enters an invalid value, loses access or another player edits or removes the selected request
- **THEN** native stock reflects actual transfers; a stale or incomplete edit cannot overwrite a valid request, change another row or duplicate a committed trip
- **AND** Escape from the picker returns to the same accessible owner; deployed workers, checked-out saddles and their loads are not public stock

### Requirement: Automatic round settlement
Workers SHALL skip failed drops, finish remaining reachable deliveries and return all leftovers to their own supplying stations, never a different supplier. A worker unable to return a remainder MUST retain it with a locatable alert and allow recovery. Failed stops MUST NOT trap other journeys in repeated empty trips.

#### Scenario: Partial, missing and reachable recipients
- **WHEN** the first station takes only part, a second disappears and a third remains reachable
- **THEN** the third receives its promised share before any returns, neither failed stop is retried in that round, and only actual remainders go back to their respective origins
- **AND** blocked demand becomes dispatchable again after repair or available space, without counting returned cargo as delivery

#### Scenario: Lost origin with mixed leftovers
- **WHEN** different suppliers sent the same item, one origin becomes unavailable and the game reloads during returns
- **THEN** other reachable returns complete once, the lost origin’s portion remains recoverable with its worker, and collection, death or shutdown cannot duplicate any portion or leave stale reservations
