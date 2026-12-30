# Spec Delta

## ADDED Requirements

### Requirement: Postal receive filter slot
The post window SHALL use a single inserter-style item slot for its optional receive filter. It SHALL preserve item-only matching, without adding a quality restriction, list mode or extra receive slots.

#### Scenario: Restrict and restore receiving
- **WHEN** a player selects an item, cancels a replacement, reopens the post and clears the slot using the inserter gesture
- **THEN** the selected item restricts receipt immediately and persists through cancellation and reopening; clearing permits any otherwise eligible item without Apply
- **AND** neither gesture changes sending behavior, address, rail layer, wiring, route membership or actual stock; closing the picker returns to the same accessible post
