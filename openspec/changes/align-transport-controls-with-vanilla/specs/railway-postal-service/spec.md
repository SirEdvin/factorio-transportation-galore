# Spec Delta

## ADDED Requirements

### Requirement: Immediate postal settings and external gates
Post, vehicle and manager windows SHALL use vanilla-style controls with immediate valid settings, including individual shared route membership changes, without Apply or a separate settings Save. Only externally connected posts SHALL show and evaluate their circuit controls. Postal station stock SHALL remain a native public slot; fitted racks SHALL remain separate and retrieval-only for players.

#### Scenario: Edit coverage from either entry point
- **WHEN** a player opens the manager by shortcut or from an equipped vehicle, selects a surface, changes address coverage and returns to a vehicle or post
- **THEN** the relevant assignments, receiver counts and coverage reflect each committed change across the correct force and surface without overwriting concurrent edits or readdressing carried mail
- **AND** completed valid post mode, address, rail layer, filter and vehicle route changes persist without reopening; creation and renaming still require a complete valid unique name

#### Scenario: Keep public and private slots distinct
- **WHEN** a player quick-transfers station stock and inspects a locomotive, cargo wagon or fluid wagon carrying mail
- **THEN** only the station exposes its public mail slot; each fitted side shows its actual hooks with no manual loading, retaining authorized retrieval and stopped empty-rack removal

#### Scenario: Disconnect a post requiring green
- **WHEN** positive green is required and a connected network falls silent, loses the final external wire, then reconnects
- **THEN** silence blocks a new catch, disconnection hides the circuit group and restores local service, and reconnection restores the saved green requirement and red veto using live signals
- **AND** power, ghosts and helper connections alone cannot activate the gate, and a wire change never repeats an accepted catch

## MODIFIED Requirements

### Requirement: Readable postal roles without duplicate captions
A post SHALL distinguish sending from receiving without relying on color alone. Alt-mode MUST NOT repeat the post's status as floating prose. Inspection and alerts SHALL still explain missing rail, spring reset, disabled service and missing destinations where applicable.

#### Scenario: Watch two posts exchange mail
- **WHEN** a player observes a sender and receiver through a catch, reset, track removal and reload with Alt-mode toggled
- **THEN** the role and hook occupancy remain readable, the bag changes hands once, detailed status remains available on inspection and no obsolete caption returns
- **AND** route management, rack operations, blueprint settings and externally connected gates remain usable without new periodic checks on idle posts
