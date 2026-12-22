# Spec Delta

## MODIFIED Requirements

### Requirement: Reciprocal movement and visible rhythm
Each machine SHALL have one intrinsic bucket. A handoff SHALL exchange a loaded bucket for an empty one with exactly one neighbor on a shared beat. The sender SHALL spend the following beat resetting before receiving again. Independent pairs SHALL move concurrently without a line-wide barrier.

#### Scenario: Follow a loaded bucket
- **WHEN** a supplied chain runs through several free arms
- **THEN** each relay receives, passes and resets in sequence, loads advance at most one span per beat and empty buckets return at the same contacts
- **AND** articulated arms approach smoothly, visibly exchange distinguishable loaded and empty suspended buckets with a localized latch sound, and retract in a traveling wave without wrapping to the opposite pose at contact or return

#### Scenario: Compare sustained plate delivery
- **WHEN** the powered 48-tile reference line is continuously supplied with stackable iron plates and drained after warm-up
- **THEN** it sustains 15 plates/s before the speed upgrade and 30 plates/s (one unstacked red belt) after it over complete cycles without counting empty returns or initial stock as extra deliveries

## ADDED Requirements

### Requirement: Price the installed line for researched throughput
The standard line SHALL cost 75% of the iron in an equal-length red belt before productivity, independent of research. The price covers both stations and every relay, not shared power or external handling. Non-iron inputs SHALL be reported separately.

#### Scenario: Buy one reference line
- **WHEN** a player crafts stations for positions 0 and 48 and arms for 12, 24 and 36, expanding gears, circuits and other intermediates to plates
- **THEN** the bill contains 414 iron plates versus 552 for 48 red belts and the upgrade needs no additional machines

### Requirement: Research a faster shared beat
A second technology after the initial unlock SHALL cost the same 50 automation and 50 logistic science packs at 20 seconds per unit. It SHALL double the existing force’s handoff cadence without changing the 30-item bucket limit, energy per stroke, link geometry or distribution rules.

#### Scenario: Research during a stroke
- **WHEN** research completes during an exchange and the game is saved and reloaded before the next handoff
- **THEN** the paid pair completes once, its reset is respected, and the same line settles into the faster rhythm with no second charge or extra cargo
- **AND** unresearched forces retain the slower rhythm even when building a researched force’s blueprint by robot

#### Scenario: Upgraded line stalls safely
- **WHEN** a branch is circuit-closed and the remaining output fills or is deconstructed at the higher rate
- **THEN** the original gate, recovery and backpressure rules still apply; disabling the method suspends new work and re-enabling does not replay a stroke
