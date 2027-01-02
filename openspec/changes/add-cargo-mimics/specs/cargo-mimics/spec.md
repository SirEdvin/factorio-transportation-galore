# Cargo Mimics

## Purpose

Let players route an entire walking chest between shared named resting bays using its contents or factory signals, with ordinary inserters doing the loading and unloading.

## ADDED Requirements

### Requirement: Independent unlock
Cargo Mimics SHALL operate independently in Factorio 2.1 base and Space Age. One technology after Steel processing, Advanced circuit and Circuit network SHALL use only automation and logistic science packs and unlock the Cargo Mimic and Mimic resting bay together, with all controls available immediately. The carrier SHALL cost several steel chests and substantial quantities of both electronic and advanced circuits. There SHALL be no upgrade tiers or arbitrary program length limit.

#### Scenario: Start without other transport methods
- **WHEN** a force researches Cargo Mimics with the other methods disabled
- **THEN** it can craft both items, program a multi-stop route, use every circuit option and complete repeat trips without later research or another mod
- **AND** English names, descriptions, recipe ingredients, effects and a distinct research icon are visible in the native interfaces

### Requirement: One tile and one real inventory
A Mimic SHALL be placed only on a free, unreserved friendly 1×1 resting bay. While docked it SHALL behave as a 1×1 chest with 48 ordinary slots and the native restriction bar, without individual slot filters. Inserters on any side and players SHALL access the same inventory. An empty bay SHALL supply no cargo storage. The method SHALL NOT move goods directly between buildings.

#### Scenario: Placement and loading
- **WHEN** a player tries bare ground, an occupied bay, an incoming reservation and then a free bay
- **THEN** only the last placement consumes a Mimic, starting empty in Manual, with no second footprint or orientation setting
- **AND** native transfers, mixed stacks, barred slots, inserter filters and a full receiving machine behave as with ordinary storage

#### Scenario: The chest leaves during a swing
- **WHEN** a Mimic leaves a supplied inserter behind and later another visitor arrives
- **THEN** only goods actually deposited before departure travel with it; the hand retains any unaccepted load until a valid handoff
- **AND** the empty bay neither accumulates goods nor causes deposits on the ground, and the next visitor can receive items without resetting the arm

### Requirement: Manual and Automatic operation
New placements SHALL start in Manual. A player SHALL be able to dispatch a Manual visitor to a named bay without editing its program. Automatic SHALL evaluate committed instructions while docked, including with a window open. Returning to Manual SHALL stop pending automatic departures but allow an underway trip to finish. Both modes SHALL respect the same destination and reservation rules.

#### Scenario: Program and test before starting
- **WHEN** a player enters a true rule in Manual, sends the Mimic to another station manually and then selects Automatic there
- **THEN** editing alone causes no departure, the manual trip ends parked and the first automatic decision uses the saved rules and current station inputs

#### Scenario: Stop during travel
- **WHEN** a player switches to Manual during a loaded journey
- **THEN** the Mimic finishes at the booked name, remains usable as a chest and ignores further matching instructions until Automatic resumes

### Requirement: First true instruction wins
The Mimic SHALL evaluate rows in player order with AND before OR. Conditions SHALL include At station and Not at station by shared name, and signal comparisons with another signal or signed constant using <, ≤, =, ≠, ≥ and >. Missing values count as zero. The first true row alone determines the requested name. No match or the current name SHALL mean stay. Reevaluate immediately on arrival and relevant changes while docked, without a dwell timer, departure threshold or separate schedule.

#### Scenario: Overlapping comparisons
- **WHEN** the ordered rules are `iron < 200 → A`, `iron > copper → B`, `iron > 400 → C` at a different station
- **THEN** iron/copper values 199/0 select A, 200/0 select B, 450/100 still select B, 450/450 select C and 400/450 select no destination
- **AND** at A with 199/0 the visitor stays even if another A or B is free

#### Scenario: Repeated unwired mixed supply
- **WHEN** the rules are `At Iron AND iron >= 100 → Cable`, `At Cable AND copper cable >= 300 → Circuits`, `iron = 0 AND copper cable = 0 → Iron` with ordinary loading and filtered unloading arms
- **THEN** an empty visitor at Iron loads, collects cable, feeds circuit production and leaves Circuits only after both ingredients are gone, regardless of unloading order
- **AND** the same program repeats without a wire, a special inventory predicate or a manual reset; a hand crossing a threshold carries its actual accepted quantity

#### Scenario: Logical grouping and live changes
- **WHEN** a rule tests `A > 0 OR B > 0 AND Not at Mill` at Mill
- **THEN** a positive A alone matches, a positive B alone does not, and changing the station name or swapping signal counts at equal total can change the winner without reopening the window

### Requirement: Bay chooses the input source
Without external circuit wires the visitor SHALL compare its own item counts. With any real external red or green connection it SHALL use the combined network values instead, including item quality where available. A silent connected network SHALL NOT fall back to cargo. Last disconnection SHALL restore inventory evaluation immediately. Helpers and ghosts SHALL NOT select network mode. Station predicates SHALL remain local in both cases.

#### Scenario: Disconnect versus signal loss
- **WHEN** a docked chest holding 200 iron is compared with Read contents off, first unwired, then on a silent wire, then with red 120 and green 30 iron, then with signals removed and finally with both wires removed
- **THEN** the successive values are 200, 0, 150, 0 and 200 without editing the instruction, changing cargo or requiring the window to be open
- **AND** reconnecting uses saved circuit settings, not the last numeric reading

#### Scenario: Quality is part of the reading
- **WHEN** same-item stacks differ only by quality and quality is available
- **THEN** a selected item-quality signal sees its own count, not the sum of unrelated qualities, and the base game needs no quality selection

### Requirement: Independent station circuit controls
A wired bay SHALL independently offer Read contents, Read stopped Mimic on a configurable signal, and Enable/disable for new reservations. With no settings selected it SHALL admit reservations and publish no visitor data. The stopped ID SHALL uniquely identify a live Mimic and survive trips and reload. An unoccupied bay SHALL emit neither visitor reading. Disconnecting SHALL suspend these controls and admit new reservations without erasing the settings.

#### Scenario: Visitor reports without double counting
- **WHEN** a single wire carries 30 external iron and the visitor has 200 iron
- **THEN** enabling Read contents makes the network and the instruction see 230, not 430; disabling it restores 30
- **AND** the ID can be enabled and remapped independently, and both visitor contributions disappear on departure without affecting the external 30

#### Scenario: Closed admission is not a recall
- **WHEN** an enabled bay accepts a reservation and its admission condition then goes false
- **THEN** the booked visitor may arrive, publish its readings and leave normally; after departure no fresh reservation is accepted until reopening or disconnection
- **AND** a gate wired to an unchanged cargo count responds to independent signal changes

### Requirement: Exclusive reservations by shared name
Only bays of the same force and surface SHALL participate. Before leaving, a Mimic SHALL reserve the nearest enabled, vacant, unreserved bay of the winning name, with deterministic ties and one visitor or incoming claim per bay. If no such bay exists it SHALL remain a functional chest, reevaluate live inputs and retry when availability changes. A busy, missing or disabled winner SHALL NOT authorize a lower row.

#### Scenario: Competing trips and availability
- **WHEN** two visitors request the same nearest bay simultaneously with a farther eligible bay of that name
- **THEN** only one books the nearer bay and the other can book the farther one; neither can select a closer foreign or other-surface station
- **AND** identical ties and reloads never give two claims to one site

#### Scenario: Mutable wait, committed trip
- **WHEN** all matching bays are occupied, reserved or closed, but a later matching row has a free destination
- **THEN** the Mimic waits without congestion alerts; a change to the winning expression can redirect it before departure, otherwise freeing a matching bay wakes it
- **AND** once it departs, later signal or program changes cannot redirect that trip to a different name

#### Scenario: Missing station and circular wait
- **WHEN** the last matching bay is renamed away, or every destination in a loop is occupied by a waiting visitor
- **THEN** the player can distinguish a missing name from occupancy, the order remains intact and adding an available correctly named bay resumes service without swapping inventories or rewriting the program

### Requirement: Ground travel and automatic recovery
A Mimic SHALL walk around obstacles at approximately unmodified player speed (nominally 9 tiles per simulation second on clear normal ground), independent of cargo, with no range limit, road, fuel or electricity requirement. It SHALL settle only on the exact authorized destination tile. It SHALL retry the booked path first, then seek alternatives of the same name if unreachable, retaining the load and retrying automatically even after prolonged blockage.

#### Scenario: Real path, not proximity
- **WHEN** empty and full visitors traverse the same clear lane and then a walled detour
- **THEN** both travel at comparable player speed on the lane, follow walkable ground around walls, water and cliffs, and become accessible to inserters only on the correct tile
- **AND** a passing obstruction causes waiting, not a new order, theft of another reservation or a breakdown alert

#### Scenario: Sealed or invalidated target
- **WHEN** a booked bay becomes unreachable after a fresh path attempt, is destroyed, renamed or transferred to another force
- **THEN** its stale claim is released and a reachable eligible alternative with the original name can be reserved without repeatedly selecting the failed nearer candidate
- **AND** the replacement cannot inherit the invalidated booking simply by occupying the same tile

#### Scenario: All alternatives fail
- **WHEN** the travelling visitor has exhausted reachable alternatives
- **THEN** it stops visibly with recoverable cargo, reports No path without alert spam and retries periodically without a permanent cutoff
- **AND** opening a passage or building a reachable bay of the locked name clears the fault and completes the journey once, including after reload

### Requirement: Accessible operation and visible motion
Opening an occupied tile SHALL expose the visitor, native inventory and access to bay settings; opening an empty tile SHALL expose the bay. Players SHALL see mode, current name, effective inputs, first winning instruction, destination and wait reason separately from edits. Only connected bays SHALL show circuit controls. The chest, platform and travelling mechanism SHALL be distinguishable without overlays.

#### Scenario: Edit and inspect a live route
- **WHEN** a player selects a named destination, reorders conditions, confirms a number, cancels a subsequent picker with Escape and accesses the bay
- **THEN** only completed edits take effect, without Apply or intermediate typed values, and the player retains unrelated edits and native inventory access
- **AND** replacing the visitor or losing permission prevents stale actions from editing another unit

#### Scenario: Recognize the handoff
- **WHEN** the player watches a loaded departure, a turn, arrival, unloading and empty return beside vanilla equipment at normal zoom with Alt off
- **THEN** a steel-chest-like shell unfolds visible legs, carries a readable load cue, leaves a low terminal platform and folds back onto the correct tile without clipping or disappearing cargo
- **AND** status, names and identifiers never appear as text or glyphs drawn in the world, even in previews or Alt-mode

### Requirement: Copy configuration, not a trip
Settings paste between Mimics SHALL copy independent instructions without moving goods, changing mode or diverting a booked trip. Blueprints SHALL include bay names, circuit settings, wiring and parked visitors with their programs, not travellers, inventories, IDs, live readings or claims. Real construction SHALL require an item for each built entity and preserve the bay-only placement rule regardless of supply order.

#### Scenario: Blueprint an active line
- **WHEN** a blueprint includes a wired bay with a loaded Automatic visitor, a vacant bay and a walking Mimic
- **THEN** robots reproduce the bay settings and connections and exactly one empty Manual visitor with a fresh ID and matching instructions, without cloning cargo or incoming reservations
- **AND** editing a copied program does not change the original, and settings paste to a loaded visitor leaves its stock and mode intact

#### Scenario: Missing host or cancelled plan
- **WHEN** the visitor item is available before its bay, a partial build is reloaded or a ghost is cancelled
- **THEN** no active visitor appears off a bay, no surviving occupant is displaced and each item remains recoverable or pays for one completed placement; supplying missing parts finishes a valid plan without manual reconstruction

### Requirement: Exact cargo custody through interruption
Each stack SHALL have one owner at every transfer, preserving native attributes, quality, slot restrictions and continuing spoilage. Interruption SHALL leave every unaccepted remainder recoverable once. Occupied or reserved bays SHALL resist unsafe removal. Removal, destruction and cancellation SHALL retire only the affected visitor and claims, never strand a character or silently discard cargo.

#### Scenario: Save at each boundary
- **WHEN** a save is cold-loaded while waiting for a reservation, walking with mixed special stacks, stalled by an obstacle or unloading a partial batch
- **THEN** mode, instructions, identity, actual remaining stacks, bar, location, destination and claim ownership agree with an uninterrupted trip, including elapsed spoilage and any already removed items
- **AND** failed departure or landing never leaves two inventories available, invents a delivery or restarts an already settled trip

#### Scenario: Recover without capacity
- **WHEN** a player or robot attempts to remove a loaded visitor with insufficient room, or a bay is marked for removal while occupied or booked
- **THEN** unsafe removal waits or is refused, accepted items are accounted for once and the remaining visitor and stock can be recovered when room is available
- **AND** cancellation allows normal service; collecting a stranded visitor releases its claim and prevents a later retry

#### Scenario: Destruction during service
- **WHEN** a bay is forcibly lost under a visitor or a loaded walker is destroyed on crowded ground
- **THEN** the surviving visitor or local recovery holds exactly the remaining goods, obstruction cannot make recovery invisible, and clearing space permits recovery without a duplicate carrier, cargo payout or stale claim

### Requirement: Independent suspension
A dedicated startup setting SHALL disable new Mimic production, dispatch, walking and reports on a populated save while preserving safe access to existing cargo and equipment. Re-enabling SHALL resume only surviving valid work. Other transport methods and vanilla machinery SHALL continue independently.

#### Scenario: Drain a disabled installation
- **WHEN** a copy containing occupied and reserved bays, a travelling load and another transport route is opened disabled, partially drained and reopened enabled
- **THEN** the other route continues throughout, no disabled visitor travels or reports, and only surviving Mimics with actual remaining stock can reclaim eligible bays and resume without replay

### Requirement: Local simulation cost
With no equipment or an idle installation, Mimic overhead SHALL be negligible against the same factory with the method disabled. Active work SHALL follow relevant input changes, visits, journeys and retries rather than repeated world or fleet scans.

#### Scenario: Matched measurements
- **WHEN** the same engine, factory and measurement interval are compared with the method disabled, enabled but absent, installed idle and serving a small working route
- **THEN** absent and idle cases stay within baseline variation, no route processing runs without participants and the active case reports update time, unit counts and correct useful production
- **AND** unchanged subscribed inputs and blocked retries are measured separately from parked Manual units; removing the last participant retires unnecessary work
