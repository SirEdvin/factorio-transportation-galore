# Factory Organism

## Purpose

Let players cultivate a living supply network through existing storage and production buildings. Moving finished products directly into other machines pays for expansion and further deliveries.

## ADDED Requirements

### Requirement: Independent biological core
The method SHALL be enabled by default and independently switchable at startup in Factorio 2.1 base and Space Age. Research SHALL unlock a single placeable Factory organism core crafted with raw fish, wood and industrial components. A new core SHALL start with 100 growth points and 5,000 transfer points. It SHALL require neither electricity nor ongoing feeding.

#### Scenario: Establish without a grid
- **WHEN** a player crafts and places an unwired core near an ordinary plate chest and a gear assembler with its recipe selected but no electricity
- **THEN** the core can grow and supply requested ingredients from its initial balances without a new port, route, request, wire or power connection
- **AND** delivering plates from storage costs points and earns none, even if the assembler later crafts gears

#### Scenario: Disable before starting a game
- **WHEN** the method alone is disabled on a fresh game in either edition
- **THEN** its research, crafting and operation are unavailable and other logistics remain usable

### Requirement: Single storage-first growing tip
An organism SHALL grow continuously toward one new building at a time, starting from the core or any member within 16 tiles of the target, inclusive, measured straight between centers. At each new choice all reachable public chests and storage tanks SHALL precede crafting machines. Within that class choose the nearest eligible pair, breaking ties deterministically. Each tile begun costs one growth point. Membership starts only on arrival.

#### Scenario: Extend beyond the initial radius
- **WHEN** a chest is 16 tiles from the core, a machine is 3 tiles from the core and another machine is 16 tiles beyond the chest
- **THEN** the chest joins first for 16 points, the nearest remaining eligible pair is considered next, and the distant machine can subsequently join through the chest
- **AND** diagonal spans use the same distance rule; a span just over 16 cannot start and visual curvature cannot increase its cost

#### Scenario: Stall among storage buildings
- **WHEN** six successive storage spans of 16 tiles consume 96 points and the only remaining span is longer than four tiles with no connected producer
- **THEN** the tip advances four tiles and stalls without claiming the target, skipping storage, reserving a first machine or regenerating passively
- **AND** the player can see the shortage and sacrifice the core to start elsewhere

#### Scenario: Resume a paid tip
- **WHEN** a stalled core earns growth through a direct machine handoff, or growth is paused mid-span and later permitted
- **THEN** earned points and permission allow the same valid tip to continue from paid progress without another charge for that progress
- **AND** if either endpoint has disappeared or been claimed elsewhere, no stale tip completes and a fresh choice does not inherit spent points

### Requirement: Exclusive connected territory
Each eligible building SHALL belong to at most one core of its own force and surface. Ownership SHALL exclude rival organisms but not ordinary player or machine access. All members and the core within 16 tiles of one another SHALL be logically adjacent whether or not a tendril is visible. Loss of the final path to the core SHALL immediately release the disconnected component without changing its inventory or fluids.

#### Scenario: Race for a building
- **WHEN** two cores reach an unowned building together
- **THEN** exactly one wins deterministically, only that core can use the building or receive credit from it, and the other resumes searching
- **AND** a ghost, another force's entity or a building on another surface cannot join

#### Scenario: Remove a bridge with and without another path
- **WHEN** a bridge is removed before a redundant tendril has appeared but a second chain of in-range members still connects the branch
- **THEN** the branch remains fully usable with no new growth payment or interruption
- **AND** removing the last path releases every dependent building even with growth paused or the core dormant; another organism can claim them and a rebuild requires fresh growth

#### Scenario: Change identity or authority
- **WHEN** a member moves out of range, changes force, is replaced, or its surface is cleared
- **THEN** old service rights cannot transfer to a replacement or be used across forces or surfaces

### Requirement: Income from direct machine handoffs
Only accepted direct deliveries from machine outputs to another member’s current recipe SHALL earn points. Exclude quantities marked `ignored_by_stats` at either end. Pay 4.4 transfer points gross and one growth point per eligible item or 100 eligible fluid units. Charge all traffic, require reserves for any net cost and credit no storage delivery. Settle once, retain fractions, cap growth at 200 and transfers at 10,000 and discard excess.

#### Scenario: Sustain a science cell
- **WHEN** the organism delivers two iron plates and one copper plate from chests and one gear directly from the gear assembler to the science assembler
- **THEN** the four items spend four points of bandwidth and four transfer points, and only the gear earns 4.4 transfer points and one growth point, netting 0.4 transfer points below the cap
- **AND** extracting science by inserter, crafting extra gears or moving stock outside the organism earns nothing

#### Scenario: Restart from empty reserves
- **WHEN** a core has no transfer points but a connected machine has fully eligible finished output another machine needs
- **THEN** the organism can transfer that output within its available rate, even if produced from external inputs, and spend the settled income on later storage deliveries
- **AND** without such a handoff, storage service stays starved and merely operating the machines restores neither balance

#### Scenario: Circulate one water barrel
- **WHEN** the organism returns a barrel, 50 water and the refilled barrel between the vanilla emptying and filling machines
- **THEN** the round trip spends 2.5 bandwidth and transfer points and earns neither kind of point
- **AND** at zero reserve the machines retain their outputs until the organism can afford a delivery

#### Scenario: Deliver a partly excluded product
- **WHEN** a product counts three quarters of its quantity and the receiver counts half
- **THEN** only half the accepted quantity earns income, whether delivered together or in parts, and the full accepted quantity consumes bandwidth and transfer points
- **AND** a fully ignored product or ingredient earns nothing without suppressing a different product of the same recipe

#### Scenario: Deliver a partial fluid quantity
- **WHEN** a plant accepts only 20 of 50 fluid units offered directly from another plant
- **THEN** the organism spends 0.2 rate and transfer points and earns 0.88 transfer and 0.2 growth points; the returned 30 earn and cost nothing
- **AND** the same accepted 20 from a tank cost 0.2 and earn nothing

#### Scenario: Count goods only when accepted
- **WHEN** a machine has existing or bonus output, changes recipe, or its output is moved to storage before dispatch
- **THEN** only the eligible share actually delivered from a live machine output earns points, regardless of when or how it was made; neither crafting, a later storage withdrawal nor a refusal earns a reward
- **AND** a partial delivery settles once, and spending after a cap or reloading never recovers discarded overflow

### Requirement: Shared throughput and delivery interval
Every member SHALL share its core's researched transfer rate. One accepted item costs 1 transfer point and 100 accepted fluid units cost 1 transfer point, proportionally for smaller amounts. The global runtime interval SHALL default to one simulation second and permit longer intervals but never more frequent delivery. Apply the rate over elapsed enabled time once per pass without an additional batch ceiling or banking unused rate between passes.

#### Scenario: Change batching but not bandwidth
- **WHEN** fully stocked consumers with sufficient demand and capacity run at a constant researched rate and the interval changes from one to five seconds
- **THEN** a full five-second pass can spend five seconds of rate across all consumers combined, limited by available points for storage withdrawals, not five independent allowances per machine
- **AND** no settings edit causes a duplicate pass, deliveries less than one second apart, a change to unit rewards or tip speed, or a burst funded by prior idle passes

#### Scenario: Share payment across cargo types
- **WHEN** the remaining rate allowance or storage budget will cover only one item and 20 fluid units from storage
- **THEN** accepting both spends exactly 1.2 points, never overdraws either limit and refuses further unaffordable cargo without rounding a small pour to zero cost

### Requirement: Live direct ingredient service
The organism SHALL supply only current recipe inputs from public chest stock, storage tanks and compatible finished machine outputs within its territory, without intervening storage. Demand SHALL follow inserter-like item thresholds, quality, speed, existing stock and output backpressure. Respect compatible fluid quantity, direction, temperature and capacity. Never choose or remember a recipe for a machine.

#### Scenario: Produce science without intermediate chests
- **WHEN** an iron chest feeds a gear assembler and a science assembler needs its gears and copper from another chest
- **THEN** the organism feeds both machines, including the direct gear handoff, without a separate route or a per-hop transfer cost
- **AND** no science packs go to a storage chest automatically; a normal output inserter can remove them

#### Scenario: Prime an automatic machine
- **WHEN** an empty furnace has no current recipe even though it processed iron previously
- **THEN** the organism supplies no input until conventional priming establishes a current recipe, and stops supplying again if that recipe is lost
- **AND** compatible finished output remains available independently of input eligibility

#### Scenario: Keep private stock and other roles untouched
- **WHEN** storage has barred slots, automation is prohibited, or a candidate is personal stock, fuel, modules, an ingredient inventory, private freight, a pipe or an ambiguous fluid port
- **THEN** none is used as a source and no products, fuel slots, chests or tanks receive ingredients as destinations
- **AND** restoring legal access to an ordinary source allows service without reconnecting the building

#### Scenario: Respect changing demand
- **WHEN** another inserter satisfies demand despite spare capacity, output backs up or the recipe or required quality changes
- **THEN** the organism does not top up unnecessary or stale ingredients; newly eligible demand resumes even when total stock counts have not changed

### Requirement: Fair turns with output preference
The organism SHALL rotate among eligible consumers, remembering the next turn across passes. Each turn SHALL offer at most one craft's quantity of each needed ingredient across all sources, never exceeding current shortfall. Compatible machine outputs SHALL take precedence over storage, rotating among equivalent sources. Skip blocked choices, allow partial sets, and repeat rounds while useful work and available rate remain.

#### Scenario: Compete for scarce ingredients
- **WHEN** supply runs out during a round and the next consumer lacks a different ingredient needed to finish its craft
- **THEN** the next pass resumes fairly rather than preferring complete sets or restarting with the first consumer
- **AND** an available ingredient can accumulate over successive turns even when the recipe exceeds a whole pass's allowance

#### Scenario: Use production before reserves
- **WHEN** two eligible machines produce the same requested item and a nearer chest also offers it
- **THEN** the two outputs take turns while available, only unmet demand draws from storage and an unavailable output does not block a legal source
- **AND** equivalent storage sources rotate as well, and finished liquid outputs take the same precedence over tanks

#### Scenario: Leave and rejoin the rotation
- **WHEN** one receiver is full and another can accept several crafts before the next dispatch
- **THEN** the second can receive repeated bounded turns, an entirely blocked round terminates without spending, and the first re-enters fairly when room returns

### Requirement: Single-owner handoff
A delivery SHALL recheck live identity, membership, permissions, recipe, source and destination at handoff. Only accepted amounts SHALL change ownership or spend points. Every remainder SHALL stay accessible at its source, preserving native item state, spoilage, fluid quantity and heat within native precision. The core and animations SHALL never hold cargo.

#### Scenario: Interrupt pickup or delivery
- **WHEN** a target is marked for removal, replaced, filled, disconnected or switched to an incompatible recipe before acceptance
- **THEN** no stale delivery or payment occurs, the source retains its cargo and a later valid demand can receive it once
- **AND** cancellation of removal restores otherwise valid service without reviving an obsolete transfer

#### Scenario: Handle partial and shared storage
- **WHEN** a tagged, quality or perishable stack fits only partly, or two linked chests expose the same stock
- **THEN** only the actual accepted count moves and is charged, native attributes and remaining lifetime are preserved and shared stock is never counted or withdrawn twice

#### Scenario: Transfer directly between fluid machines
- **WHEN** a plant offers fluid to another plant with a matching recipe but limited free capacity
- **THEN** only compatible volume enters the correct input with native thermal mixing and the balance stays at the output at its original temperature
- **AND** a wrong temperature, incompatible filter or identical physical fluid system causes no transfer or charge; restoring compatibility allows automatic retry

### Requirement: Automatic operation and circuit-only stops
The core SHALL run and grow automatically without wires. Only circuits SHALL let players pause it. A growth pause SHALL stop expansion and reinforcement but preserve deliveries and income. A core stop SHALL halt growth, transfers and income while retaining territory, balances, progress and turns. The window SHALL offer no exclusions, per-building protection, ingredient filters, routing instructions or priorities.

#### Scenario: Contain expansion without protecting stock
- **WHEN** the Grow if condition fails with a partially grown tip and a claimed chest
- **THEN** the tip freezes, the chest remains a usable source, eligible direct machine deliveries still earn both kinds of points and a new neighboring building cannot join

#### Scenario: Put the organism to sleep
- **WHEN** the Enable if condition fails while conventional production continues and later passes
- **THEN** existing valid members remain exclusive, no sleep-time income or throughput is granted and growth follows the current circuit signal
- **AND** ordinary building inventories and machines remain independently usable

#### Scenario: Read and operate the core
- **WHEN** a player opens an unwired core and then a wired one at normal or compact scale
- **THEN** neither core has manual switches; only the wired core shows circuit settings. Both show balances, membership counts, current growth and reasons for stopping; placement warns about automatic claims and mining loss
- **AND** completed edits apply immediately, Escape cancels only an unfinished picker and stale or unauthorized edits cannot change the core

### Requirement: Optional circuit restrictions and readouts
Only a real external wire SHALL expose or activate optional circuit controls. Both conditions SHALL be opt-in. Growth SHALL require an active core. The core SHALL offer distinct readings for growth points, transfer points, connected machines, connected storage buildings and distinct machines served last pass. Loss of the final wire SHALL restore automatic operation without losing saved circuit choices.

#### Scenario: Restrict the active core
- **WHEN** the enable condition passes but growth fails, then enable fails, then both pass
- **THEN** the organism first transfers without growing, then sleeps, then resumes both transfers and growth

#### Scenario: Silence and disconnect
- **WHEN** an input signal disappears on an attached network and then the last wire is removed and reattached
- **THEN** the wired condition sees zero for the missing signal, the disconnected core immediately resumes automatic delivery and growth and reconnection evaluates current signals rather than cached values

#### Scenario: Observe a mixed territory
- **WHEN** a chest, tank and two machines are connected and one machine receives several deliveries in a pass
- **THEN** the selected network reports two storage buildings, two machines, one served receiver and both whole-point balances without losing internal fractions or counting ports as buildings
- **AND** refused attempts and source-only machines do not count; the served count starts at zero, survives reload and returns to zero after an empty pass or suspension

### Requirement: Independent force upgrades
Separate Accelerated metabolism and Accelerated growth research branches SHALL raise shared points per second and tip speed respectively. Neither SHALL alter the reach, number of active tips, costs, caps or delivery reward formula. Research and its effects SHALL be discoverable in English with distinct hardware imagery.

#### Scenario: Upgrade during service
- **WHEN** one force researches each branch during an unfinished span and ongoing transfers
- **THEN** only its corresponding future rate changes, paid progress and service turns survive, no prior time is repriced and another force remains at its own levels

### Requirement: Living surface artwork
The core SHALL look like an organ in worn industrial restraints. Curved ground tendrils SHALL vary in shape, visibly grip buildings with branching contact marks and pass beneath infrastructure without collision or obstacle routing. Redundant tendrils SHALL grow when no expansion is available and be purely visual, with no cost, bonus or dependency for service.

#### Scenario: Grow in place
- **WHEN** a paid connection or a thin reinforcing vein develops
- **THEN** fine fibres appear progressively in their final positions, branch and thicken without sliding or stretching across the ground
- **AND** growth advances at one tile per second before research, two after Accelerated growth 1 and four after level 2, without changing reach or point cost

#### Scenario: Watch the factory without overlays
- **WHEN** the player watches an idle and working installation among belts, pipes, machines and characters at normal zoom with Alt off
- **THEN** neighboring connections use several distinct silhouettes and fine rootlets around foundations, with stable shapes through reload and activity changes
- **AND** growth and severance remain distinct without concealing machine identity or blocking walking or building
- **AND** placement and selection show reach or membership without permanent arrows, text, IDs or glyphs in the world

#### Scenario: Read activity without tracking shipments
- **WHEN** some branches serve items or fluids while others are idle
- **THEN** working tendrils pulse in place at a steady rate regardless of delivery frequency, quantity or cargo, and idle tendrils remain still
- **AND** no cargo icons, traveling waves, directional highlights or other shipment indicators appear

#### Scenario: Distinguish starvation from idleness
- **WHEN** depleted reserves prevent service that would otherwise succeed
- **THEN** affected tendrils stop pulsing and slowly turn from red to rotten black without losing opacity, changing shape or releasing their buildings
- **AND** renewed service restores the red color and pulse; full inputs and lack of demand alone leave idle tissue red and still

#### Scenario: Return from visual reinforcement to expansion
- **WHEN** a new reachable target appears while a redundant connection is developing
- **THEN** real expansion takes precedence and service is identical before, during and after the cosmetic link, including if its drawing is interrupted

### Requirement: Destructive removal and fresh construction
Mining a core SHALL kill the organism, release all claims and return only partial inorganic salvage, never a reusable core, organic ingredients or stored points. Destruction SHALL likewise end ownership. Blueprints and settings copies SHALL preserve circuit configuration and applicable wires, never living state. New construction SHALL require a fresh core.

#### Scenario: Remove with a player or robot
- **WHEN** a core is marked, unmarked and then mined during growth or a working pulse by a player or construction robot
- **THEN** marking suspends service, cancellation permits safe resumption and mining releases all buildings with their real contents intact and salvage paid exactly once
- **AND** neither destruction nor undo allows a free restart or recovery of an old balance

#### Scenario: Rebuild a wired plan
- **WHEN** robots build a rotated or mirrored plan in either order with a new core, or settings are pasted onto a live core
- **THEN** saved settings and included wiring work without copying territory, signal values, income history, growth progress or turns; new cores start fresh and pasting never resets balances

### Requirement: Persistence and startup suspension
Cold reload SHALL preserve ownership, paid growth, partial earnings, turns and delivery timing without replay. Disabling the method on a populated save SHALL suspend its simulation and circuit effects without confiscating building contents or disrupting other methods. Re-enabling SHALL reconcile surviving territory without credit for disabled time.

#### Scenario: Restart during a busy cycle
- **WHEN** the game is saved and reopened during growth, after a partial handoff, either side of a dispatch or while blocked
- **THEN** the next turn, growth debit, accepted amounts and income match uninterrupted play with the same inputs, including after a multiplayer join

#### Scenario: Disable on a populated save
- **WHEN** startup availability is turned off, a bridge is removed and machines run conventionally before re-enabling
- **THEN** no organism transfer or payment occurs while disabled, normal logistics still work and only the surviving connected component can resume without retroactive payments or stale claims

### Requirement: Local simulation cost
The enabled method SHALL run no recurring simulation without cores. Active work SHALL follow affected territories and due deliveries, without repeated world scans or polling machine production for income or signals. No unrelated idle population SHALL require a cargo visit for another core’s delivery.

#### Scenario: Compare idle and placed factories
- **WHEN** the same 32-machine factory runs disabled, enabled without cores (idle), with a settled core without stock and with blocked endpoints
- **THEN** no recurring organism simulation runs without cores and relevant local changes still wake blocked service
- **AND** with the method enabled but no core placed, mean whole-update time increases by at most 0.01 ms/tick over the matched disabled factory in each edition at both tested delivery intervals
- **AND** report the cost of a placed but inactive core separately from the no-core limit

#### Scenario: Operate a small mixed installation
- **WHEN** an item and fluid chain runs alongside sleeping territories and the global interval increases
- **THEN** dispatch becomes less frequent without waking unrelated networks or losing credit for eligible accepted output, and measured useful deliveries respect the shared rate and live demand
