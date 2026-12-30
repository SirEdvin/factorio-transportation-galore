# Spec Delta

## ADDED Requirements

### Requirement: Chamber threshold pickers
Chambers SHALL open constant-only arithmetic-combinator-style pickers with synchronized sliders and exact integer input for minimum mass and selected item count. The item threshold SHALL use a single inserter-style item slot matching any quality. Frequency SHALL remain a four-digit identifier, not a limit.

#### Scenario: Set two independent local requirements
- **WHEN** a player sets minimum mass from 0 through 1000 kg and chooses an item with a count from 1 through 2147483647
- **THEN** the exact accepted thresholds appear without Apply, zero disables only the mass requirement and all qualities of the selected item contribute to its count
- **AND** clearing the item removes that requirement and disables count entry; no quality comparator, list mode or new signal override appears

#### Scenario: Keep membership stable while editing
- **WHEN** the player cancels a threshold edit, enters invalid digits or loses authority during editing on frequency 0427
- **THEN** the draft cannot change a threshold, pair membership, stock or a live exchange; reopening shows the authoritative values and preserves leading zeros in the frequency
