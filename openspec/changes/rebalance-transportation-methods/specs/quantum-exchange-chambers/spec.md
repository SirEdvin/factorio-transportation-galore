# Spec Delta

## MODIFIED Requirements

### Requirement: Frequency membership
A chamber SHALL start local and untuned at 0000. Only exactly two built members of the same force, mode and nonzero four-digit frequency SHALL pair: locally on one surface, or in interplanetary mode on distinct planets. Neither distance nor separate electric grids SHALL prevent pairing. More than two members SHALL cause interference for every member in that scope.

#### Scenario: Isolated frequencies
- **WHEN** two local chambers on independent grids tune to 0427 and other chambers use 0427 on a different surface or force
- **THEN** only the original two form this pair and no cargo or partner signals cross those boundaries

#### Scenario: Third member during synchronization
- **WHEN** a third chamber joins the pair's frequency before completion
- **THEN** all three report interference, identify the conflict and exchange nothing
- **AND** once exactly two remain they must qualify and synchronize anew before delivery

#### Scenario: Untuning or replacing an endpoint
- **WHEN** a partner is untuned, removed, replaced or moved outside the pairing scope
- **THEN** the old attempt cannot commit or route to a replacement, even at the same coordinates

### Requirement: Blueprint and robot construction
Blueprints and settings paste SHALL preserve requested mode, frequency, selected readiness checks and output settings, never cargo, energy, partner identity or in-progress work. Robot construction SHALL follow the same membership rules as manual construction.

#### Scenario: Blueprint duplicates a tuned chamber
- **WHEN** a blueprint of a loaded local chamber is placed on its existing frequency
- **THEN** the ghost does not interfere, but robot completion creates an empty, freshly initialized member with the copied settings and triggers interference if it is the third

#### Scenario: Paste during operation
- **WHEN** settings paste changes a chamber's mode or frequency
- **THEN** it leaves the old group without moving either inventory or importing the source's charge or pending exchange

### Requirement: Capacity and reciprocal mass
Every building quality SHALL enforce the same finite slot and cargo weight limits. Both inventories MUST have positive native weight and the lighter MUST weigh at least 90% of the heavier before display rounding. All cargo, including identical reusable ballast on both sides, SHALL count toward capacity and equilibrium; weight affects price only through that ratio.

#### Scenario: Refuse unsafe loads
- **WHEN** either load is empty, weight cannot be determined, either limit is exceeded or the true ratio falls below 90% even though the display rounds up
- **THEN** the pair reports the blocking condition and does not exchange or consume a trip payment

#### Scenario: Independent capacity limits
- **WHEN** an insertion requires an extra slot with all slots occupied or would exceed the weight limit despite available slots
- **THEN** no excess is accepted and rejected items remain recoverable by the sender

#### Scenario: Permanent ballast at the threshold
- **WHEN** each side contains 90 kg of ballast, one adds 10 kg of goods and all other gates pass
- **THEN** the pair exchanges the full 100 kg and 90 kg loads, charges the 90% equilibrium rate and returns the ballast intact for reuse

### Requirement: Independent funding and resonance pricing
Chambers SHALL precharge locally, fund equal shares before local quality bonuses and accumulate paid excess on demand beyond buffer capacity. One fixed base price SHALL apply regardless of distance, total weight, planet or mode. Worsening equilibrium SHALL increase the multiplier. Higher building quality SHALL improve both input power and efficiency at that end only.

#### Scenario: Beyond one buffer
- **WHEN** a valid route costs more than either local capacitor can store and one end loses supply before paying its share
- **THEN** the funded end cannot pay for the other; progress persists and delivery can complete once the deficit is supplied without a range cutoff or duplicate debit

#### Scenario: Pricing and mixed quality
- **WHEN** otherwise identical routes vary distance, total weight, imbalance and building quality separately under adequate power
- **THEN** longer or proportionally heavier loads at the same equilibrium draw the same energy, less balanced loads cost more, and upgrading one end increases its charging rate and lowers only its own bill without changing synchronization duration or capacity

#### Scenario: Change partners with excess credit
- **WHEN** a chamber retunes or loses its partner after funding beyond the capacitor
- **THEN** it keeps its physical charge but cannot spend the old pair's excess with a new partner

## ADDED Requirements

### Requirement: Preserve the equilibrium curve
Before endpoint discounts, the fixed pair price SHALL be multiplied by 1 at 100%, 1.25 at 97.5%, 1.5 at 95%, 2 at 92.5% and 3 at 90% equilibrium, interpolating linearly between points. The existing per-end discount of 5% per building quality level up to 25% SHALL still apply only at that end.

#### Scenario: Scale both loads or change only one
- **WHEN** an eligible 10 kg against 10 kg exchange is compared with 100 against 100 and then 100 against 90 at normal quality
- **THEN** the first two cost the same and the last costs three times that amount, including across planets; below 90% there is no exchange
- **AND** success still requires both requests to rearm independently before another exchange

### Requirement: Opt-in planetary pairing after Fulgora
Only Space Age forces completing separate research requiring quantum exchange and electromagnetic science SHALL be able to select interplanetary mode on existing chambers. Planetary pairing SHALL be independent of all local networks. Both partners MUST opt in. A platform or other nonplanetary surface MUST NOT participate in planetary exchange.

#### Scenario: Continue local service across an upgrade
- **WHEN** old chambers on different planets reuse the same frequency and their force researches the new technology
- **THEN** each old local pair continues independently; neither the upgrade nor the unlock opts any chamber in, transfers its credit or creates cross-planet interference
- **AND** in base or before the unlock, control, paste and robot placement cannot activate planetary exchange or accidentally join a local pair with a locked planetary setting

#### Scenario: Exchange across planets
- **WHEN** two researched chambers of one force on Nauvis and Vulcanus explicitly select planetary 0427 with eligible funded loads while a local pair also uses 0427
- **THEN** only the two planetary inventories swap with each other after normal synchronization, charging exactly the corresponding local price, and only the intended partner’s readings and completion pulses are visible at each endpoint
- **AND** the local pair remains independent and a different force cannot join or read either pair

#### Scenario: Reject invalid or changing membership
- **WHEN** both planetary members are on the same planet, a third planetary member joins, a surface is removed or an endpoint changes mode during synchronization
- **THEN** an invalid pair cannot exchange or produce a success pulse; stale partner signals clear, remaining cargo stays owned, and a valid new pair must qualify and synchronize afresh without inheriting another pair’s excess credit

#### Scenario: Cold reload and interrupted exchange
- **WHEN** a planetary trade is saved during funding, after synchronization starts or immediately after success, or one endpoint is removed or disabled before commit
- **THEN** the same lifecycle, native item identity, one-time debit, rollback, recovery and rearming guarantees as a local exchange apply on both planets
