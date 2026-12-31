# Factory Organism

## Purpose

Let players cultivate a living supply network through existing storage and production buildings. The factory's own productive work pays for further expansion and ingredient delivery.

## ADDED Requirements

### Requirement: Independent biological core
The method SHALL be enabled by default and independently switchable at startup in Factorio 2.1 base and Space Age. Research SHALL unlock a single placeable Factory organism core crafted with raw fish, wood and industrial components. A new core SHALL start with 100 growth points and 5,000 transfer points. It SHALL require neither electricity nor ongoing feeding.

#### Scenario: Establish without a grid
- **WHEN** a player crafts and places an unwired core near an ordinary plate chest and a gear assembler with its recipe selected but no electricity
- **THEN** the core can grow and supply requested ingredients from its initial balances without a new port, route, request, wire or power connection
- **AND** the stationary assembler provides no income until it works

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
- **WHEN** growth runs out of points with a working member, or growth is paused mid-span and later permitted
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
- **THEN** old rights and production history cannot transfer to a replacement or be used across forces or surfaces

### Requirement: Income from connected production
Each connected machine SHALL earn one growth point per second of actual work while the core is enabled. Every completed recipe SHALL earn 110% of its full ingredient transfer cost, including externally supplied inputs. The core SHALL cap growth at 200 points and transfers at 10,000 points, discarding excess. It SHALL retain fractional earnings and partial working seconds without paying twice for productivity outputs.

#### Scenario: Feed the entire factory conventionally
- **WHEN** a connected chemical plant completes a battery using one iron plate, one copper plate and 20 sulfuric acid from belts and a pipe
- **THEN** the core spends nothing and earns 2.42 transfer points below the cap, even from zero, allowing affordable transfers to resume
- **AND** supplying the same craft entirely through the organism costs 2.2 points and earns the same 2.42, a net gain of 0.22 before capping

#### Scenario: Distinguish work, completion and output quantity
- **WHEN** a machine works for part of a second, stalls during a power failure, resumes, completes several crafts and produces bonus items
- **THEN** only actual working time accumulates toward growth, each finished recipe pays once, and neither idle time, bonus items, output removal nor an aborted craft earns a completion payment

#### Scenario: Change recipe or reach a cap
- **WHEN** production changes recipe between deliveries, a new machine joins with an existing production history, or a full balance later falls below its cap
- **THEN** each eligible completion uses the recipe actually finished, previous production is not imported and discarded income never reappears

### Requirement: Shared throughput and delivery interval
Every member SHALL share its core's researched transfer rate. One accepted item costs 1 transfer point and 100 accepted fluid units cost 1 transfer point, proportionally for smaller amounts. The global runtime interval SHALL default to one simulation second and permit longer intervals but never more frequent delivery. Apply the rate over elapsed enabled time once per pass without an additional batch ceiling or banking unused rate between passes.

#### Scenario: Change batching but not bandwidth
- **WHEN** fully stocked consumers with sufficient demand and capacity run at a constant researched rate and the interval changes from one to five seconds
- **THEN** a full five-second pass can spend five seconds of rate across all consumers combined, limited by available points, not five independent allowances per machine
- **AND** no settings edit causes a duplicate pass, deliveries less than one second apart, a change to growth or earnings, or a burst funded by prior idle passes

#### Scenario: Share payment across cargo types
- **WHEN** the remaining allowance or balance will cover only one item and 20 fluid units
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
The organism SHALL rotate among eligible consumers, remembering the next turn across passes. Each turn SHALL offer at most one craft's quantity of each needed ingredient across all sources, never exceeding current shortfall. Compatible machine outputs SHALL take precedence over storage, rotating among equivalent sources. Skip blocked choices, allow partial sets, and repeat rounds while useful work and both budgets remain.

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

### Requirement: Two manual controls
The core window SHALL default Enable core and Allow growth to on. Pausing growth alone SHALL stop new and ongoing expansion and visual reinforcement but preserve service and income. Disabling the core SHALL stop growth, transfers and income while retaining valid territory, both balances, unfinished progress and turns. No exclusions, per-building protection, ingredient filters, routing instructions or priority controls SHALL be offered.

#### Scenario: Contain expansion without protecting stock
- **WHEN** the player turns off Allow growth with a partially grown tip and a claimed chest
- **THEN** the tip freezes, the chest remains a usable source, production still earns both kinds of points and a new neighboring building cannot join

#### Scenario: Put the organism to sleep
- **WHEN** Enable core is cleared while conventional production continues and later restored
- **THEN** existing valid members remain exclusive, no sleep-time income or throughput is granted and the saved growth choice still applies
- **AND** ordinary building inventories and machines remain independently usable

#### Scenario: Read and operate the core
- **WHEN** a player opens an unwired core and then a wired one at normal or compact scale
- **THEN** settings, balances, membership counts, current growth and reasons for stopping are distinguishable; placement warns about automatic claims and mining loss
- **AND** completed edits apply immediately, Escape cancels only an unfinished picker and stale or unauthorized edits cannot change the core

### Requirement: Optional circuit restrictions and readouts
Only a real external wire SHALL expose or activate optional circuit controls. Independent enable and growth conditions SHALL restrict but never override manual permission. The core SHALL offer distinct readings for growth points, transfer points, connected machines, connected storage buildings and currently working machines. Loss of the final wire SHALL restore manual control without losing saved circuit choices.

#### Scenario: Restrict the active core
- **WHEN** the enable condition passes but growth fails, then enable fails, then both pass with manual growth off
- **THEN** the organism first transfers without growing, then sleeps, then transfers without growing; a true condition never overrides a manual stop

#### Scenario: Silence and disconnect
- **WHEN** an input signal disappears on an attached network and then the last wire is removed and reattached
- **THEN** the wired condition sees zero for the missing signal, the disconnected core immediately follows manual settings and reconnection evaluates current signals rather than cached values

#### Scenario: Observe a mixed territory
- **WHEN** reporting is enabled with a chest, tank, one working machine and one idle machine connected
- **THEN** the selected network reports two storage buildings, two machines, one working machine and the two whole-point balances without losing internal fractions or counting ports as buildings

### Requirement: Independent force upgrades
Separate Accelerated metabolism and Accelerated growth research branches SHALL raise shared points per second and tip speed respectively. Neither SHALL alter the reach, number of active tips, costs, caps or production reward formula. Research and its effects SHALL be discoverable in English with distinct hardware imagery.

#### Scenario: Upgrade during service
- **WHEN** one force researches each branch during an unfinished span and ongoing transfers
- **THEN** only its corresponding future rate changes, paid progress and service turns survive, no prior time is repriced and another force remains at its own levels

### Requirement: Living surface artwork
The core SHALL look like an organ in worn industrial restraints. Curved ground tendrils SHALL pass beneath existing infrastructure without collision or obstacle routing, visibly grip buildings and distinguish growth, item contractions, liquid pulses, dormancy and severance. Redundant tendrils SHALL grow when no expansion is available and be purely visual, with no cost, bonus or dependency for service.

#### Scenario: Watch the factory without overlays
- **WHEN** the player watches an idle and working installation among belts, pipes, machines and characters at normal zoom with Alt off
- **THEN** growth and accepted item and fluid deliveries are legible, stopped tissue quiets and severed tissue retracts without concealing machine identity or blocking walking or building
- **AND** placement and selection show reach or membership without permanent arrows, text, IDs or glyphs in the world

#### Scenario: Return from visual reinforcement to expansion
- **WHEN** a new reachable target appears while a redundant connection is developing
- **THEN** real expansion takes precedence and service is identical before, during and after the cosmetic link, including if its drawing is interrupted

### Requirement: Destructive removal and fresh construction
Mining a core SHALL kill the organism, release all claims and return only partial inorganic salvage, never a reusable core, organic ingredients or stored points. Destruction SHALL likewise end ownership. Blueprints and settings copies SHALL preserve manual and circuit configuration and applicable wires, never living state. New construction SHALL require a fresh core.

#### Scenario: Remove with a player or robot
- **WHEN** a core is marked, unmarked and then mined during growth or a transfer animation by a player or construction robot
- **THEN** marking suspends service, cancellation permits safe resumption and mining releases all buildings with their real contents intact and salvage paid exactly once
- **AND** neither destruction nor undo allows a free restart or recovery of an old balance

#### Scenario: Rebuild a wired plan
- **WHEN** robots build a rotated or mirrored plan in either order with a new core, or settings are pasted onto a live core
- **THEN** saved settings and included wiring work without copying territory, signal values, income history, growth progress or turns; new cores start fresh and pasting never resets balances

### Requirement: Persistence and startup suspension
Cold reload SHALL preserve ownership, paid growth, partial earnings, turns and delivery timing without replay. Disabling the method on a populated save SHALL suspend its simulation and circuit effects without confiscating building contents or disrupting other methods. Re-enabling SHALL reconcile surviving territory without credit for disabled time.

#### Scenario: Restart during a busy cycle
- **WHEN** the game is saved and reopened during growth, after a partial handoff, near a recipe completion or while blocked
- **THEN** the next turn, growth debit, accepted amounts and income match uninterrupted play with the same inputs, including after a multiplayer join

#### Scenario: Disable on a populated save
- **WHEN** startup availability is turned off, a bridge is removed and machines run conventionally before re-enabling
- **THEN** no organism transfer or payment occurs while disabled, normal logistics still work and only the surviving connected component can resume without retroactive payments or stale claims

### Requirement: Local simulation cost
The enabled method SHALL have negligible update-time impact when unbuilt or settled idle against a matched disabled baseline. Active work SHALL follow affected territories, productive machines and due transfers, not repeated world scans. No unrelated idle population SHALL require a cargo visit for another core's delivery.

#### Scenario: Compare idle and unbuilt factories
- **WHEN** the same factory runs disabled, enabled without cores, with settled idle cores and with blocked endpoints
- **THEN** no recurring organism simulation runs without cores, idle update time remains within baseline variation and relevant local changes still wake blocked service

#### Scenario: Operate a small mixed installation
- **WHEN** an item and fluid chain runs alongside sleeping territories and the global interval increases
- **THEN** dispatch becomes less frequent without waking unrelated networks or losing production credit, and measured useful deliveries respect the shared rate and live demand
