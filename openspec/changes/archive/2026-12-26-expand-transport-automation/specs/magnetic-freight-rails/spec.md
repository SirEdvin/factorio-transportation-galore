# Spec Delta

## ADDED Requirements

### Requirement: Compact guideway markings
Guideway outlets SHALL show direction by shape. Machine panels or tooltips SHALL expose station addresses, destinations, outgoing headings, branch choices, coil modes and speed targets. Magnetic freight MUST NOT draw text in the world, including in Alt-mode or safety previews. The owning force SHALL still be able to identify a fault and its recovery location without relying on color.

#### Scenario: Diagnose a blocked or wrecked shell
- **WHEN** a player toggles Alt-mode on a switched line with a blocked shell or wreck, opens the safety preview and then recovers the freight
- **THEN** inspection shows routing and braking details, the station lists forecast speeds and stopping distances, alerts or inspection identify the cause and location, and recovery clears obsolete warnings even after reload or upgrade
- **AND** normal view retains visible cargo, the on-demand preview still works and no new passive-track polling, switch change or automatic dispatch veto is introduced
