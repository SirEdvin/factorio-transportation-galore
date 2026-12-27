# Spec Delta

## ADDED Requirements

### Requirement: Live colony controls
Colony buildings SHALL keep actual public inventories alongside vanilla-style settings. Valid settings and complete ordered route edits SHALL take effect without Apply. Only an external red or green connection SHALL show and activate relevant circuit options, including the gate and loader emergency command. The manual disable option SHALL remain independent.

#### Scenario: Edit a repeat route without losing a round
- **WHEN** a player uses the colony linking shortcut, opens the nest, completes a legal stop list, enables repetition, reorders stops during a round and later disables repetition
- **THEN** each valid change persists immediately, future dispatch sees the new order or mode and the committed round settles once under its accepted instructions
- **AND** an incomplete stop, lost access, changed link or stale concurrent edit cannot replace the last valid route or discard existing reservations; closing abandons only unfinished input

#### Scenario: Adjust requests and storage
- **WHEN** a player sets population, loader wait, requested item, quality or stock and quick-transfers items in a nest, loader, unloader or trough
- **THEN** completed settings affect eligible work without reopening, native inventory counts reflect actual stock and visitors' saddles and reserved loads do not become public slots

#### Scenario: Wire and unwire a colony
- **WHEN** a gate and emergency command are configured, both signals disappear on connected wires and the last real wire is then removed
- **THEN** connected silence leaves a positive gate closed, but disconnect hides the circuit group and restores local operation without an emergency override; manual disable still prevents new work
- **AND** a ghost alone cannot activate automation; reconnection restores saved settings with current signals, never bypasses a gate and never replays paid incubation or dispatch
