# quantum-exchange-chambers Specification

## Purpose

Let two factories trade entire loads across a surface by balancing return cargo, electrical cost and independently controlled readiness.

## Requirements

### Requirement: Independent mid-game availability
Quantum Exchange SHALL be independently switchable at startup and available at chemical science after logistic robotics, processing units and accumulators in both Factorio 2.1 base and Space Age, without changing unrelated vanilla behavior.

#### Scenario: Research and build from scratch
- **WHEN** a force completes Quantum Exchange research with the method enabled in either edition
- **THEN** it can craft, place and use chambers and reusable counterweights without off-world ingredients, utility science or expansion-only prerequisites

#### Scenario: Disabled at map creation
- **WHEN** a new map starts with only this method switched off
- **THEN** its research and crafting routes are unavailable and other enabled transport remains usable

### Requirement: Frequency membership
A chamber SHALL start local and untuned at 0000. Only exactly two built members of the same force, mode and nonzero four-digit frequency SHALL pair: locally on one surface, or in interplanetary mode on distinct planets. Neither distance nor separate electric grids SHALL prevent pairing. More than two members SHALL cause interference for every member in that scope.

#### Scenario: Isolated frequencies
- **WHEN** two local chambers on independent grids tune to 0427 and other chambers use 0427 on a different surface or force
- **THEN** only the original two form this pair and no cargo or partner signals cross those boundaries

#### Scenario: Third member during synchronization
- **WHEN** a third chamber joins the pair's frequency before completion
- **THEN** all three report interference, identify the conflict and exchange nothing
- **AND** once exactly two remain they must qualify and synchronize anew before delivery

#### Scenario: Untuning or replacing an endpoint
- **WHEN** a partner is untuned, removed, replaced or moved outside the pairing scope
- **THEN** the old attempt cannot commit or route to a replacement, even at the same coordinates

### Requirement: Blueprint and robot construction
Blueprints and settings paste SHALL preserve requested mode, frequency, selected readiness checks and output settings, never cargo, energy, partner identity or in-progress work. Robot construction SHALL follow the same membership rules as manual construction.

#### Scenario: Blueprint duplicates a tuned chamber
- **WHEN** a blueprint of a loaded local chamber is placed on its existing frequency
- **THEN** the ghost does not interfere, but robot completion creates an empty, freshly initialized member with the copied settings and triggers interference if it is the third

#### Scenario: Paste during operation
- **WHEN** settings paste changes a chamber's mode or frequency
- **THEN** it leaves the old group without moving either inventory or importing the source's charge or pending exchange

### Requirement: Capacity and reciprocal mass
Every building quality SHALL enforce the same finite slot and cargo weight limits. Both inventories MUST have positive native weight and the lighter MUST weigh at least 90% of the heavier before display rounding. All cargo, including identical reusable ballast on both sides, SHALL count toward capacity and equilibrium; weight affects price only through that ratio.

#### Scenario: Refuse unsafe loads
- **WHEN** either load is empty, weight cannot be determined, either limit is exceeded or the true ratio falls below 90% even though the display rounds up
- **THEN** the pair reports the blocking condition and does not exchange or consume a trip payment

#### Scenario: Independent capacity limits
- **WHEN** an insertion requires an extra slot with all slots occupied or would exceed the weight limit despite available slots
- **THEN** no excess is accepted and rejected items remain recoverable by the sender

#### Scenario: Permanent ballast at the threshold
- **WHEN** each side contains 90 kg of ballast, one adds 10 kg of goods and all other gates pass
- **THEN** the pair exchanges the full 100 kg and 90 kg loads, charges the 90% equilibrium rate and returns the ballast intact for reuse

### Requirement: Mutual readiness and rearming
Each chamber SHALL independently combine all enabled built-in item quantity, minimum mass and externally connected optional circuit conditions with logical AND, defaulting to nonempty cargo without conditions. Both requests MUST be true. After success each endpoint MUST observe its own request false and then true before another exchange.

#### Scenario: Local automation without wires
- **WHEN** cargo is balanced but one workshop has not reached its selected item threshold
- **THEN** the pair waits and identifies the unmet threshold; reaching it permits operation without an external circuit

#### Scenario: Held request cannot oscillate
- **WHEN** both circuit requests stay high after delivery, or just one side goes low and returns high
- **THEN** no further delivery occurs, even across a power interruption or reload
- **AND** the other side can rearm later without simultaneous low signals, allowing one new exchange when all checks pass

### Requirement: Independent funding and resonance pricing
Chambers SHALL precharge locally, fund equal shares before local quality bonuses and accumulate paid excess on demand beyond buffer capacity. One fixed base price SHALL apply regardless of distance, total weight, planet or mode. Worsening equilibrium SHALL increase the multiplier. Higher building quality SHALL improve both input power and efficiency at that end only.

#### Scenario: Beyond one buffer
- **WHEN** a valid route costs more than either local capacitor can store and one end loses supply before paying its share
- **THEN** the funded end cannot pay for the other; progress persists and delivery can complete once the deficit is supplied without a range cutoff or duplicate debit

#### Scenario: Pricing and mixed quality
- **WHEN** otherwise identical routes vary distance, total weight, imbalance and building quality separately under adequate power
- **THEN** longer or proportionally heavier loads at the same equilibrium draw the same energy, less balanced loads cost more, and upgrading one end increases its charging rate and lowers only its own bill without changing synchronization duration or capacity

#### Scenario: Change partners with excess credit
- **WHEN** a chamber retunes or loses its partner after funding beyond the capacitor
- **THEN** it keeps its physical charge but cannot spend the old pair's excess with a new partner

### Requirement: Visible synchronization and live validation
Funded, eligible chambers SHALL visibly synchronize before exchanging. Cargo MUST remain available to players and inserters and continue normal spoilage. Both ends SHALL revalidate the live pair, readiness, loads, capacity and payment at completion. An interrupted attempt MUST NOT consume a trip or reset readiness.

#### Scenario: Live load changes
- **WHEN** an inserter changes the shipment during ring acceleration and the new load remains eligible and funded
- **THEN** only the final live cargo is exchanged at the recomputed price and the success flash coincides with delivery

#### Scenario: Eligibility lost before delivery
- **WHEN** spoilage, extraction, extra cargo, a circuit change or insufficient funds invalidate the final check
- **THEN** synchronization winds down without a success flash, pulse or transfer; paid charge remains available for the same pair and eligibility must be restored before synchronizing again

### Requirement: All-or-nothing cargo preservation
A successful exchange MUST transfer both entire inventories exactly once in one simulation update, preserving item quality, spoilage deadline, durability, health, ammunition, tags, equipment and nested contents. A refused exchange MUST leave both loads as they were immediately before the attempt, without loss, duplication, trip debit or completion notification.

#### Scenario: Full dissimilar inventories
- **WHEN** two eligible inventories are full with different stack weight distributions and distinct item metadata, including different building qualities where available
- **THEN** each receives the other's complete load with the original metadata and no observable intermediate inventory, including when a naive slot-by-slot exchange would exceed a weight limit

#### Scenario: Failure partway through movement
- **WHEN** a transfer operation is refused after some stacks have moved
- **THEN** both original loads and their metadata are restored before the update ends, nothing is stranded outside the chambers and a later successful retry accounts for exactly one trip

### Requirement: Circuit observability without signal forwarding
On its connected reporting wire each endpoint SHALL supply local and partner mass, signed local-minus-partner difference, equilibrium, local funding percentage, both readiness states, interference and a one-tick completion pulse. Optional remote item counts SHALL distinguish quality and remain separate from local contents. Arbitrary input signals MUST NOT be relayed.

#### Scenario: Partner reporting is opt-in
- **WHEN** a user connects the partner reporting wire and enables partner contents with the same item on both ends and multiple qualities where available
- **THEN** the chosen partner output reports only the partner's item counts by quality, not local counts or unrelated input signals, and disabling it clears those counts

#### Scenario: Invalid partner and recovery
- **WHEN** a frequency with connected reporting wires loses its unique partner
- **THEN** partner-derived readings clear on the next status update and no success pulse appears
- **AND** after recovery a successful exchange emits one pulse at both ends for one tick only

### Requirement: Safe lifecycle and shutdown
The method SHALL preserve cargo ownership through reload, deconstruction and disablement. A pending exchange MUST NOT run against a marked or invalid endpoint. The startup switch MUST leave existing inventories and counterweights recoverable without operating the method or affecting other transport.

#### Scenario: Save at each transition
- **WHEN** a save is reloaded during excess charging, synchronization or immediately after success
- **THEN** the same valid attempt resumes with its paid energy and timing or the finished pair remains disarmed, with no lost stacks, duplicate payments, deliveries or repeated completion pulses

#### Scenario: Removal before commit
- **WHEN** either chamber is marked for deconstruction, mined by a player or robot, or destroyed before exchange
- **THEN** no exchange commits, the survivor retains its cargo, and the removed end follows normal game recovery or destruction rules without script-caused losses or duplicates

#### Scenario: Disable and re-enable on a populated save
- **WHEN** the feature is switched off on a copy of a working factory
- **THEN** pending trips, power demand and outputs stop while players can recover stored items and unrelated transport continues
- **AND** re-enabling requires fresh readiness and cannot replay a cancelled trip

### Requirement: Bounded simulation cost
The method SHALL have negligible update impact with no units or only idle units against the same factory without the method. Ongoing work MUST be limited to necessary observations, active exchanges and lifecycle events, not repeated world scans.

#### Scenario: Empty and idle workloads
- **WHEN** the same engine and factory are benchmarked repeatedly without the method, with no chambers, then with idle untuned, paired and wired chambers
- **THEN** the empty case has no recurring chamber work and neither unused case shows a repeatable median update-time increase beyond measured baseline variation

#### Scenario: Small active installation
- **WHEN** a small installation repeatedly exchanges and rearms alongside idle chambers with remote reporting enabled
- **THEN** deliveries and status updates continue correctly, completed work retires, and engine version, counts, delivered loads and update time are reported against the matched controls

### Requirement: Preserve the equilibrium curve
Before endpoint discounts, the fixed pair price SHALL be multiplied by 1 at 100%, 1.25 at 97.5%, 1.5 at 95%, 2 at 92.5% and 3 at 90% equilibrium, interpolating linearly between points. The existing per-end discount of 5% per building quality level up to 25% SHALL still apply only at that end.

#### Scenario: Scale both loads or change only one
- **WHEN** an eligible 10 kg against 10 kg exchange is compared with 100 against 100 and then 100 against 90 at normal quality
- **THEN** the first two cost the same and the last costs three times that amount, including across planets; below 90% there is no exchange
- **AND** success still requires both requests to rearm independently before another exchange

### Requirement: Opt-in planetary pairing after Fulgora
Only Space Age forces completing separate research requiring quantum exchange and electromagnetic science SHALL be able to select interplanetary mode on existing chambers. Planetary pairing SHALL be independent of all local networks. Both partners MUST opt in and finish any planetary recharge before synchronization starts. A platform or other nonplanetary surface MUST NOT participate in planetary exchange.

#### Scenario: Continue local service across an upgrade
- **WHEN** old chambers on different planets reuse the same frequency and their force researches the new technology
- **THEN** each old local pair continues independently without a planetary wait; neither the upgrade nor the unlock opts any chamber in, transfers its credit or creates cross-planet interference
- **AND** in base or before the unlock, control, paste and robot placement cannot activate planetary exchange or accidentally join a local pair with a locked planetary setting

#### Scenario: Exchange across planets
- **WHEN** two researched chambers of one force on Nauvis and Vulcanus explicitly select planetary 0427 with eligible funded loads while a local pair also uses 0427
- **THEN** only the two planetary inventories swap with each other after the normal three-second synchronization, charging exactly the corresponding local price, and only the intended partner’s readings and completion pulses are visible at each endpoint
- **AND** the local pair remains independent and a different force cannot join or read either pair

#### Scenario: Reject invalid or changing membership
- **WHEN** both planetary members are on the same planet, a third planetary member joins, a surface is removed or an endpoint changes mode during synchronization
- **THEN** an invalid pair cannot exchange or produce a success pulse; stale partner signals clear, remaining cargo stays owned, and a valid new pair must qualify and synchronize afresh without inheriting another pair’s excess credit

#### Scenario: Cold reload and interrupted exchange
- **WHEN** a planetary trade is saved during funding, after synchronization starts or immediately after success, or one endpoint is removed or disabled before commit
- **THEN** the same lifecycle, native item identity, one-time debit, rollback, recovery and rearming guarantees as a local exchange apply on both planets

### Requirement: Preserve concise pairing information
Alt-mode SHALL show the charge bar without drawing frequency or state text in the world. The chamber panel SHALL show the four-digit frequency including leading zeroes, and the tooltip SHALL explain the state independently of color. Pairing visibility and partner signals MUST retain their existing scope.

#### Scenario: Distinguish a pair from interference
- **WHEN** a player inspects a pair on 0427, adds a third chamber in scope, then removes it and toggles Alt-mode after reload
- **THEN** the owning force can read 0427 in the panel, distinguish interference from normal operation on hover and inspect charging in Alt-mode without old labels returning after an upgrade; ordinary view still shows physical synchronization
- **AND** no new partner, leaked signal, repeated transfer, copied charge or recurring overlay scan results from the presentation change

### Requirement: Safe immediate chamber edits
Chambers SHALL combine native inventory access and vanilla-style controls without Apply. Each completed valid edit SHALL take effect immediately without committing intermediate typing. Only real external red or green wiring SHALL expose and activate the separate circuit gate, content outputs and wire assignment controls. Internal output links and ghosts SHALL NOT count.

#### Scenario: Change frequency safely
- **WHEN** a player types 0427 over another frequency, with partners available for shorter prefixes, then completes the entry
- **THEN** only the completed frequency changes membership and displays as 0427; no prefix initiates a spin, changes a partner or spends energy
- **AND** invalid, stale or unauthorized changes leave the last valid membership intact; planetary research, explicit mutual opt-in and force boundaries still apply

#### Scenario: Use local settings beside real stock
- **WHEN** a player sets an item, quantity or minimum mass and moves stacks by hand or inserter during synchronization
- **THEN** the native eight-slot inventory enforces weight and capacity, updated local thresholds and actual contents govern the final check, and failure cannot swap or charge twice

#### Scenario: Remove and restore external wiring
- **WHEN** a chamber with a gate, wire assignments and partner reporting loses the last real wire, then reconnects to a silent network
- **THEN** while disconnected it hides circuit controls, stops reporting and evaluates only local conditions, defaulting to nonempty stock if none remain; reconnection restores the saved settings with zero input
- **AND** live partner and local readings stay separate on their assigned colors; connection changes cannot fabricate completion pulses, bypass mutual rearming or leak stale partner data

### Requirement: Independent planetary recharge
Each installed chamber SHALL start a five-minute recharge (18,000 simulation ticks) only upon successfully exchanging between planets. Neither end SHALL begin another planetary synchronization until both have finished recharging. Recharge SHALL NOT change energy pricing, quality bonuses, mass and slot limits, electrical charging, request rearming or the three-second synchronization. Local trades MUST neither incur nor be blocked by planetary recharge.

#### Scenario: First and earliest repeat shipment
- **WHEN** a newly built, researched pair has eligible, funded loads on different planets
- **THEN** it starts normally without an initial cooldown and each endpoint starts its own five-minute wait on delivery at tick T
- **WHEN** both sides have rearmed, replenished their loads and paid sufficient charge, and the same pair remains eligible
- **THEN** no new spin starts before T+18,000 and the first eligible sample at T+18,000 starts a fresh 180-tick spin, delivering at T+18,180 with exactly one debit and one one-tick completion pulse per end for that swap
- **AND** expiration alone produces no debit, transfer or pulse

#### Scenario: Interrupted or failed attempt
- **WHEN** a third member, deconstruction, a changed load or lost readiness interrupts a spin, or a swap fails and rolls back
- **THEN** neither endpoint acquires a new cooldown, neither spends a trip payment nor pulses, and after the problem clears another qualified attempt can synchronize immediately

#### Scenario: Retune or replace a partner
- **WHEN** a cooling chamber is retuned, receives pasted settings, changes partners or switches to local mode and back
- **THEN** its own original expiry survives; eligible local transfers work normally and do not shorten or extend it
- **AND** a fresh partner cannot bypass that wait, two cooling partners must wait for the later expiry, and no unrelated pair inherits the wait through a reused frequency
- **AND** a newly constructed chamber, including a robot-built blueprint copy, inherits no cooldown or cargo; removing one end never clears a surviving chamber's deadline

#### Scenario: Rearm while cooling
- **WHEN** a pair is reloaded with fresh goods by hand or inserter while cooling and each wired request is observed low then high independently
- **THEN** inventory access, native spoilage, normal charging, stock readings and request observation continue, including local and partner readiness reflecting their own armed requests, not timer expiry
- **AND** the next spin still requires two eligible funded loads after both waits; a request held high across delivery and expiry without a reset cannot repeat a trade

#### Scenario: Save, lose power or suspend
- **WHEN** a cooling endpoint loses power or its partner, is cold-reloaded, or is disabled and re-enabled on a populated current-version save
- **THEN** elapsed simulation time counts toward the original deadline, not time spent paused or outside the game, and no previous transfer, payment or pulse replays
- **AND** disabling stops operations and outputs, keeps stock recoverable and leaves other methods usable; re-enabling requires fresh readiness and respects any remaining wait

### Requirement: Explain the planetary wait
The chamber panel SHALL show the remaining planetary recharge as localized time distinct from electrical funding and the request reset condition. It MUST distinguish a local endpoint's wait from that of a valid partner without requiring a wire, a color cue or world text.

#### Scenario: Monitor a cooling pair
- **WHEN** an authorized player opens a planetary chamber after a swap, changes wiring and edits a field as time passes
- **THEN** the panel counts down from five minutes, indicates which endpoint limits the next exchange and removes the wait when elapsed without losing focus, committing a partial edit or hiding the native inventory
- **AND** loss of the unique partner removes its countdown and readings on the next update without masking the local wait or the pairing fault
- **AND** local mode displays no planetary restriction; closing and reopening a planetary panel reports the true remaining time without changing it

### Requirement: Chamber threshold pickers
Chambers SHALL open constant-only arithmetic-combinator-style pickers with synchronized sliders and exact integer input for minimum mass and selected item count. The item threshold SHALL use a single inserter-style item slot matching any quality. Frequency SHALL remain a four-digit identifier, not a limit.

#### Scenario: Set two independent local requirements
- **WHEN** a player sets minimum mass from 0 through 1000 kg and chooses an item with a count from 1 through 2147483647
- **THEN** the exact accepted thresholds appear without Apply, zero disables only the mass requirement and all qualities of the selected item contribute to its count
- **AND** clearing the item removes that requirement and disables count entry; no quality comparator, list mode or new signal override appears

#### Scenario: Keep membership stable while editing
- **WHEN** the player cancels a threshold edit, enters invalid digits or loses authority during editing on frequency 0427
- **THEN** the draft cannot change a threshold, pair membership, stock or a live exchange; reopening shows the authoritative values and preserves leading zeros in the frequency
