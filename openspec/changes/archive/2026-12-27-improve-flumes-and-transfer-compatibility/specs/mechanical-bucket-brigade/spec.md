# Spec Delta

## MODIFIED Requirements

### Requirement: Independent direct crane contacts
An ordinary arm SHALL support a player-selected pickup tile and drop tile independently within a six-tile radius of its pivot, including diagonals. Each configured end SHALL replace only that peer connection. No endpoint station SHALL be needed. Selection and transfer MUST identify compatible external storage, product outputs and ingredient inputs by capability, not entity type. Respect force, surface, authorization, live target, direction and capacity.

#### Scenario: Reach two machines
- **WHEN** the player selects a diagonal machine output and a legal recipe input within reach, with other buildings under the swing
- **THEN** the powered arm visibly reaches those tiles, takes at most 30 compatible items within native limits and supplies only the chosen input, repeating without a relay
- **AND** out-of-range points, its own footprint, ambiguous or stale contacts, ghosts, marked or foreign buildings and incompatible inventories cause no transfer

#### Scenario: Connect a direct end to a relay
- **WHEN** a selected source feeds a peer line ending at a selected building, or either direct setting is cleared
- **THEN** each active end has just one role, clearing restores normal peer discovery, nearby buildings never intercept default links and existing station-fed routes retain their timing
- **AND** a direct stroke needs the arm's normal energy and time, no debit from the building, and no new stroke while blocked without useful work

#### Scenario: Destination changes during a swing
- **WHEN** the recipe, target identity, usable space or settings change after departure
- **THEN** only an actual compatible acceptance by the intended live endpoint counts, a partial transfer retains its remainder and no replacement receives a stale delivery
- **AND** a save during the swing or after acceptance resumes with one owner, one payment and no replay

#### Scenario: Serve a compatible building not listed by type
- **WHEN** a player selects ordinary, logistic, infinity, linked or compatible modded storage or a working machine at a valid tile
- **THEN** selection and operation agree about available port roles; a temporarily empty or full endpoint remains selectable but pays for no futile new swing
- **AND** legal deposits and removals preserve native metadata and shared inventory counts; neither an overlapping character nor an unrelated helper becomes a contact

#### Scenario: Protect other inventory roles
- **WHEN** another inventory has the same numeric position as a storage or machine slot, automation is forbidden in one direction, or a target becomes inoperable during a swing
- **THEN** the arm never touches personal stock, private freight, modules or fuel, takes no ingredients, never fills a product slot and respects each automation prohibition separately
- **AND** restoring a legal port allows a new booking without replaying the refused swing

### Requirement: Universal item and liquid buckets
Each bucket SHALL carry at most one compatible stack or one finite batch of one fluid. The same arm, relay, splitter and merger SHALL handle successive loads of either kind without barrels or specialization. Direct ends SHALL use port capabilities, not entity types: draw only from storage or outputs and pour only into compatible storage or inputs. Manual recovery SHALL require compatible storage. Buffered item stations SHALL NOT accept liquid.

#### Scenario: Alternate kinds across a shared line
- **WHEN** a source continuously offers both products and a filtered line has suitable receiving buildings
- **THEN** neither kind starves, each physically traverses every handoff, the visible bucket distinguishes solids, liquid and empty state, and no item is manufactured to represent the fluid
- **AND** only a compatible output is drained, never a recipe ingredient, and the same bucket can carry solids after emptying

#### Scenario: Preserve heat and quantity
- **WHEN** a hot batch reaches a wrong-fluid, temperature-incompatible, full or partially available input
- **THEN** refusal leaves the destination and load unchanged, partial acceptance transfers only what fits, remaining fluid retains its temperature and accepted contents mix under normal rules
- **AND** repeated partial acceptance and cold reload conserve amount and thermal content within native precision

#### Scenario: Recover a suspended fluid load
- **WHEN** a contact fails, the line loses power, a participant is mined or destroyed on either side of coupling, or the method is switched off mid-transfer
- **THEN** exactly one owner retains the liquid or provides visible, force-local recovery into compatible storage even without power, free site space or re-enablement
- **AND** a partial recovery, reload and reactivation cannot replay a pour, duplicate a payment or retire the remaining liquid

#### Scenario: Losing a fluid provider or clearing a surface
- **WHEN** a mod that defines a carried fluid is removed and the save is reopened
- **THEN** the batch remains in custody without a pour, including if the arm is mined; restoring the fluid allows the original amount and temperature to be delivered or recovered once
- **AND** clearing or deleting the surface removes its recovery records without accessing destroyed buckets or affecting other surfaces

#### Scenario: Identify a real storage port
- **WHEN** a compatible modded storage building, ordinary pipe, unverified mixed-direction port and a machine with filtered inputs and outputs are considered for direct contact or recovery
- **THEN** verified storage works in both directions and for authorized recovery; a mere fluid connection or uncertain role is not storage, and machines accept only legal direct operations for the current recipe
- **AND** a changed port, recipe, filter or temperature constraint at contact cannot divert, discard or duplicate the load; a partial recovery retains the exact balance for a reachable authorized retry

## ADDED Requirements

### Requirement: Capability checks across the brigade lifecycle
Direct contact selection SHALL preserve relative blueprint positions and existing circuit routing without copying live ownership. Capability checks SHALL be local to selection, endpoint demand, contact or recovery, never a recurring scan of all buildings or sleeping relays.

#### Scenario: Rebuild and interrupt a mixed route
- **WHEN** robots rebuild a rotated or mirrored plan beside different eligible storage and a wired splitter, then a booked target is marked, replaced or disabled across a reload
- **THEN** only the selected live ports and allowed branch receive new loads, the replacement cannot inherit an old swing, and any outstanding batch remains with one owner
- **AND** disabling the brigade suspends transfer without preventing recovery or stopping flumes; re-enabling permits a safe retry

#### Scenario: Compare idle and active contacts
- **WHEN** a matched factory is measured with the brigade disabled, unbuilt, built idle and operating against storage and machines
- **THEN** unbuilt and idle cost stays within baseline variation and active contacts maintain the normal stroke cadence without polling unrelated entities
