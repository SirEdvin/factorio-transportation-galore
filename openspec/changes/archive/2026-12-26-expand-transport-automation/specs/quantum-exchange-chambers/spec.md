# Spec Delta

## ADDED Requirements

### Requirement: Preserve concise pairing information
Alt-mode SHALL show the charge bar without drawing frequency or state text in the world. The chamber panel SHALL show the four-digit frequency including leading zeroes, and the tooltip SHALL explain the state independently of color. Pairing visibility and partner signals MUST retain their existing scope.

#### Scenario: Distinguish a pair from interference
- **WHEN** a player inspects a pair on 0427, adds a third chamber in scope, then removes it and toggles Alt-mode after reload
- **THEN** the owning force can read 0427 in the panel, distinguish interference from normal operation on hover and inspect charging in Alt-mode without old labels returning after an upgrade; ordinary view still shows physical synchronization
- **AND** no new partner, leaked signal, repeated transfer, copied charge or recurring overlay scan results from the presentation change
