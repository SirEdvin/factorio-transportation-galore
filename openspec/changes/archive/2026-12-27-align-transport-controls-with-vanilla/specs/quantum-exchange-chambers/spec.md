# Spec Delta

## ADDED Requirements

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

## MODIFIED Requirements

### Requirement: Mutual readiness and rearming
Each chamber SHALL independently combine all enabled built-in item quantity, minimum mass and externally connected optional circuit conditions with logical AND, defaulting to nonempty cargo without conditions. Both requests MUST be true. After success each endpoint MUST observe its own request false and then true before another exchange.

#### Scenario: Local automation without wires
- **WHEN** cargo is balanced but one workshop has not reached its selected item threshold
- **THEN** the pair waits and identifies the unmet threshold; reaching it permits operation without an external circuit

#### Scenario: Held request cannot oscillate
- **WHEN** both circuit requests stay high after delivery, or just one side goes low and returns high
- **THEN** no further delivery occurs, even across a power interruption or reload
- **AND** the other side can rearm later without simultaneous low signals, allowing one new exchange when all checks pass

### Requirement: Circuit observability without signal forwarding
On its connected reporting wire each endpoint SHALL supply local and partner mass, signed local-minus-partner difference, equilibrium, local funding percentage, both readiness states, interference and a one-tick completion pulse. Optional remote item counts SHALL distinguish quality and remain separate from local contents. Arbitrary input signals MUST NOT be relayed.

#### Scenario: Partner reporting is opt-in
- **WHEN** a user connects the partner reporting wire and enables partner contents with the same item on both ends and multiple qualities where available
- **THEN** the chosen partner output reports only the partner's item counts by quality, not local counts or unrelated input signals, and disabling it clears those counts

#### Scenario: Invalid partner and recovery
- **WHEN** a frequency with connected reporting wires loses its unique partner
- **THEN** partner-derived readings clear on the next status update and no success pulse appears
- **AND** after recovery a successful exchange emits one pulse at both ends for one tick only
