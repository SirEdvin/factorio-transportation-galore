# Spec Delta

## ADDED Requirements

### Requirement: Coil and forecast value pickers
Coil speed and loaded-run sample count SHALL open constant-only arithmetic-combinator-style pickers with synchronized sliders and exact integer input. The predictor SHALL use one inserter-style item slot without adding filters to actual freight.

#### Scenario: Set a safe speed
- **WHEN** a player opens a coil by shortcut and edits its displayed speed
- **THEN** boosts accept 1 through 120 tiles/s and brakes 0 through 120 tiles/s; valid completion takes effect without Apply, and zero cannot be saved as a boost
- **AND** cancellation, lost access or a rejected change keeps the actual and displayed speed consistent and does not redirect an existing trip

#### Scenario: Change the sample without dispatching freight
- **WHEN** the player chooses a sample item and sets a count from one item through four stacks of that item, then changes to an item with a smaller stack size
- **THEN** the forecast validates the count against the current item, rejects oversized samples and shells and never changes stock, reservations or a real launch
- **AND** clearing the sample slot leaves the empty forecast available without an item filter or circuit override
