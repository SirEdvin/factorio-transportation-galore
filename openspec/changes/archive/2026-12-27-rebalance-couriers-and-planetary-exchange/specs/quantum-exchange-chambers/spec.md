# Spec Delta

## MODIFIED Requirements

### Requirement: Opt-in planetary pairing after Fulgora
Only Space Age forces completing separate research requiring quantum exchange and electromagnetic science SHALL be able to select interplanetary mode on existing chambers. Planetary pairing SHALL be independent of all local networks. Both partners MUST opt in and finish any planetary recharge before synchronization starts. A platform or other nonplanetary surface MUST NOT participate in planetary exchange.

#### Scenario: Continue local service across an upgrade
- **WHEN** old chambers on different planets reuse the same frequency and their force researches the new technology
- **THEN** each old local pair continues independently without a planetary wait; neither the upgrade nor the unlock opts any chamber in, transfers its credit or creates cross-planet interference
- **AND** in base or before the unlock, control, paste and robot placement cannot activate planetary exchange or accidentally join a local pair with a locked planetary setting

#### Scenario: Exchange across planets
- **WHEN** two researched chambers of one force on Nauvis and Vulcanus explicitly select planetary 0427 with eligible funded loads while a local pair also uses 0427
- **THEN** only the two planetary inventories swap with each other after the normal three-second synchronization, charging exactly the corresponding local price, and only the intended partner’s readings and completion pulses are visible at each endpoint
- **AND** the local pair remains independent and a different force cannot join or read either pair

#### Scenario: Reject invalid or changing membership
- **WHEN** both planetary members are on the same planet, a third planetary member joins, a surface is removed or an endpoint changes mode during synchronization
- **THEN** an invalid pair cannot exchange or produce a success pulse; stale partner signals clear, remaining cargo stays owned, and a valid new pair must qualify and synchronize afresh without inheriting another pair’s excess credit

#### Scenario: Cold reload and interrupted exchange
- **WHEN** a planetary trade is saved during funding, after synchronization starts or immediately after success, or one endpoint is removed or disabled before commit
- **THEN** the same lifecycle, native item identity, one-time debit, rollback, recovery and rearming guarantees as a local exchange apply on both planets

## ADDED Requirements

### Requirement: Independent planetary recharge
Each installed chamber SHALL start a five-minute recharge (18,000 simulation ticks) only upon successfully exchanging between planets. Neither end SHALL begin another planetary synchronization until both have finished recharging. Recharge SHALL NOT change energy pricing, quality bonuses, mass and slot limits, electrical charging, request rearming or the three-second synchronization. Local trades MUST neither incur nor be blocked by planetary recharge.

#### Scenario: First and earliest repeat shipment
- **WHEN** a newly built, researched pair has eligible, funded loads on different planets
- **THEN** it starts normally without an initial cooldown and each endpoint starts its own five-minute wait on delivery at tick T
- **WHEN** both sides have rearmed, replenished their loads and paid sufficient charge, and the same pair remains eligible
- **THEN** no new spin starts before T+18,000 and the first eligible sample at T+18,000 starts a fresh 180-tick spin, delivering at T+18,180 with exactly one debit and one one-tick completion pulse per end for that swap
- **AND** expiration alone produces no debit, transfer or pulse

#### Scenario: Interrupted or failed attempt
- **WHEN** a third member, deconstruction, a changed load or lost readiness interrupts a spin, or a swap fails and rolls back
- **THEN** neither endpoint acquires a new cooldown, neither spends a trip payment nor pulses, and after the problem clears another qualified attempt can synchronize immediately

#### Scenario: Retune or replace a partner
- **WHEN** a cooling chamber is retuned, receives pasted settings, changes partners or switches to local mode and back
- **THEN** its own original expiry survives; eligible local transfers work normally and do not shorten or extend it
- **AND** a fresh partner cannot bypass that wait, two cooling partners must wait for the later expiry, and no unrelated pair inherits the wait through a reused frequency
- **AND** a newly constructed chamber, including a robot-built blueprint copy, inherits no cooldown or cargo; removing one end never clears a surviving chamber's deadline

#### Scenario: Rearm while cooling
- **WHEN** a pair is reloaded with fresh goods by hand or inserter while cooling and each wired request is observed low then high independently
- **THEN** inventory access, native spoilage, normal charging, stock readings and request observation continue, including local and partner readiness reflecting their own armed requests, not timer expiry
- **AND** the next spin still requires two eligible funded loads after both waits; a request held high across delivery and expiry without a reset cannot repeat a trade

#### Scenario: Save, lose power or suspend
- **WHEN** a cooling endpoint loses power or its partner, is cold-reloaded, or is disabled and re-enabled on a populated current-version save
- **THEN** elapsed simulation time counts toward the original deadline, not time spent paused or outside the game, and no previous transfer, payment or pulse replays
- **AND** disabling stops operations and outputs, keeps stock recoverable and leaves other methods usable; re-enabling requires fresh readiness and respects any remaining wait

### Requirement: Explain the planetary wait
The chamber panel SHALL show the remaining planetary recharge as localized time distinct from electrical funding and the request reset condition. It MUST distinguish a local endpoint's wait from that of a valid partner without requiring a wire, a color cue or world text.

#### Scenario: Monitor a cooling pair
- **WHEN** an authorized player opens a planetary chamber after a swap, changes wiring and edits a field as time passes
- **THEN** the panel counts down from five minutes, indicates which endpoint limits the next exchange and removes the wait when elapsed without losing focus, committing a partial edit or hiding the native inventory
- **AND** loss of the unique partner removes its countdown and readings on the next update without masking the local wait or the pairing fault
- **AND** local mode displays no planetary restriction; closing and reopening a planetary panel reports the true remaining time without changing it
