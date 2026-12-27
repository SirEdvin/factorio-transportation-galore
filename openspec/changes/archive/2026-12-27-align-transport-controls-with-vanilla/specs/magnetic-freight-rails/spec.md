# Spec Delta

## ADDED Requirements

### Requirement: Immediate magnetic freight controls
Station, address switch and coil settings SHALL use vanilla-style controls with no Apply. Each completed valid edit SHALL take effect immediately without overriding live safety checks. The eight public station slots SHALL use the native inventory. Native circuit reading SHALL remain distinct from routing, with circuit options only when externally wired.

#### Scenario: Edit a station while a shell is approaching
- **WHEN** a player moves stock, changes a target and tries to change the role or address of a locked or docked station
- **THEN** native inventory restrictions apply, safe edits persist immediately, refused edits leave visible and actual settings consistent, and no committed transfer is redirected or duplicated
- **AND** wiring reports only the accessible buffer, never a sealed hold; removing the last wire leaves manual operation and routes intact

#### Scenario: Inspect a switch, coil and forecast
- **WHEN** the player opens a switch or coil with the configuration shortcut, changes a route or speed, then predicts a loaded and empty trip from the station
- **THEN** legal changes govern future movement, incomplete input does not affect a trip and predictions remain hypothetical until an actual launch
- **AND** close returns control to the game, recovery remains accessible without a selected station and an unauthorized or stale recovery cannot transfer stock
