# Spec Delta

## ADDED Requirements

### Requirement: Readable postal roles without duplicate captions
A post SHALL distinguish sending from receiving without relying on color alone. Alt-mode MUST NOT repeat the post's status as floating prose. Inspection and alerts SHALL still explain missing rail, spring reset, disabled service and missing destinations where applicable.

#### Scenario: Watch two posts exchange mail
- **WHEN** a player observes a sender and receiver through a catch, reset, track removal and reload with Alt-mode toggled
- **THEN** the role and hook occupancy remain readable, the bag changes hands once, detailed status remains available on inspection and no obsolete caption returns
- **AND** the existing route manager, rack operations, blueprint settings and circuit gates work unchanged without new periodic checks on idle posts
