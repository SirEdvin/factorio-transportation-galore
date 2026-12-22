# Spec Delta

## MODIFIED Requirements

### Requirement: Power and regeneration
Launch and acceleration SHALL consume half the prior electricity for the same work, including powered restarts. Potential regeneration SHALL also halve for equal braking work. Braking SHALL recover only a strictly lossy share of energy actually removed, limited by available storage or demand. Braking MUST still work without a grid or with a full buffer. Unaccepted energy dissipates; impacts, recovery, load changes and reload MUST NOT create credit.

#### Scenario: Supply fails and recovers
- **WHEN** usable stored charge is exhausted during an outage
- **THEN** new launches wait, moving shells coast through unfunded boosters and brakes still work; a stopped shell needing a powered restart waits with its cargo until charge returns or it is recovered

#### Scenario: Repeated cycle cannot generate energy
- **WHEN** a route repeatedly accelerates and brakes to rest with empty, loaded and mixed trips, including a full recovery buffer and a reload after braking
- **THEN** accepted regeneration is positive with room and demand, zero for zero speed loss, and never exceeds the available lost motion energy
- **AND** each powered cycle consumes net energy after accounting for starting and ending buffers, with no second credit on reload

### Requirement: Installation cost and idle behavior
The method SHALL compare installed materials and net energy per useful delivery with dedicated robots at equal distance and throughput, including returns. Lower energy cost than robots is intentional; the half-cost rule takes precedence over parity. It MUST have negligible unused and idle update cost and MUST NOT repeatedly survey the world or idle guideway to operate a small active line.

#### Scenario: Absent and idle installations
- **WHEN** the same factory runs without the feature, with it enabled but unbuilt, and with a fully idle installation
- **THEN** both unused cases show negligible update-time difference against the control, no movement work or passive-track polling, and no station checks when nothing is built

#### Scenario: Sustained service
- **WHEN** a small line completes repeated loaded and empty trips beside dormant track
- **THEN** work follows active traffic and necessary station checks, not passive track length; measured throughput, installed materials and net energy per delivered item can be compared with the matched robot service

## ADDED Requirements

### Requirement: Preserve the physical operating envelope
Electrical repricing SHALL NOT change shell or cargo mass, motion per fully funded pulse, coasting, braking authority, catch tolerance, conflicts, impacts or speed limits. At fixed mechanical work, even lossy rounding MUST NOT over-credit braking or supply unpaid propulsion.

#### Scenario: Charge the same trip at half price
- **WHEN** a normal fully funded station launches in either direction and a coil adds the full 2.4 MJ of motion
- **THEN** the launch costs 162.5 kJ instead of 325 kJ and the coil draws 1.5 MJ instead of 3 MJ
- **AND** removing that motion with available capacity yields at most 300 kJ instead of 600 kJ, with no second payout after a save or removal

#### Scenario: Compare a metered round trip
- **WHEN** one shell takes 50 iron ore across the 60-tile reference route every 12.5 seconds and returns empty with four full boosts and four full brakes per round trip, all regeneration used
- **THEN** net cost is 102.5 kJ per ore, down from 205, accounting for both departures and stored energy changes over complete cycles
- **AND** equal fully funded approaches give the previous stopping positions, including a denied junction; the preview and actual safe and unsafe outcomes agree

#### Scenario: Partially charged coil
- **WHEN** a coil cannot afford a full pulse or a release from rest is limited by the next catch
- **THEN** applied motion is bounded by the available charge at the new price and the same mechanical limits; an unpaid restart waits, and existing stored electricity is not doubled on upgrade
