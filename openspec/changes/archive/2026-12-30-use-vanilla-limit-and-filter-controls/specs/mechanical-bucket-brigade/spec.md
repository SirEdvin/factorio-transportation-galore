# Spec Delta

## ADDED Requirements

### Requirement: Brigade arm operand and filter slots
The arm SHALL use one arithmetic-combinator-style right operand for its wired comparison, without a separate Constant/Signal switch. Its manual filters SHALL use the inserter layout: Use filters, allowlist or denylist and five adjacent slots for the whole arm. The slot picker SHALL keep item quality selection where supported and accept fluids but not virtual signals as cargo.

#### Scenario: Change a whole-arm comparison
- **WHEN** a player opens the right slot and selects another signal or uses the synchronized slider and exact entry to set a signed integer from -2147483648 through 2147483647
- **THEN** the slot shows the choice and the completed comparison takes effect immediately, keeping the left signal and comparator, without revoking a paid stroke
- **AND** invalid typing, Escape, lost access, a stale window or loss of the final wire cannot replace the accepted comparison

#### Scenario: Filter items and liquids together
- **WHEN** a player picks an item and a fluid, clears one by the inserter gesture and returns from world targeting
- **THEN** the other choice remains visible and governs eligible pickups and peer receipts across all links; no per-link filters or separate quality checkboxes appear

#### Scenario: Separate live control from saved slots
- **WHEN** the player enables Set filters with more than five positive distinct cargo signals while a manual denylist is configured
- **THEN** the window indicates circuit control, prevents manual slot edits and does not present five slots as the limit of accepted signals
- **AND** turning it off or cutting the last wire restores the saved manual mode and slots, including after reload
