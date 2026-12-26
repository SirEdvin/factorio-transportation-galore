# Spec Delta

## MODIFIED Requirements

### Requirement: Invest in stations rather than path length
A standard water loop with wooden crates SHALL cost 30% of the iron in a red belt spanning the same reference distance. Pumps and stations together SHALL account for more than half that bill, with open channels cheaper per tile than before. The separately researched advanced pump SHALL cost more than the standard one and require electric engine units and other components.

#### Scenario: Price a complete ore circuit
- **WHEN** pricing the 100-tile trip with 205 channels, one standard pump, one loader, one collector, 52 wooden crates, five pipes and an offshore pump at whole crafts without productivity
- **THEN** the bill contains 345 iron plates versus 1,150 for 100 red belts; report wood, copper and initial fill separately

### Requirement: Independent pump and fluid progression
With wooden crates, the base system SHALL move larger batches than the old 30-item crates at less than 4 tiles/s while maintaining throughput. Advanced pumps and lubricant SHALL unlock through independent research in either edition. With wooden crates, installing either alone SHALL provide blue-belt throughput; installing both SHALL provide 60 items/s without stacking.

#### Scenario: Measure all four combinations
- **WHEN** the wooden-crate reference loop is continuously supplied with ore in full attainable batches and drained after warm-up over complete laps
- **THEN** standard water delivers 30 items/s, advanced water 45, standard lubricant 45 and advanced lubricant 60, counting only collected ore
- **AND** fresh launches and circulating empties obey the same service limit, including after clearing a queue; no second pump, added crate supply or continuous makeup fluid is needed

#### Scenario: Unlock either first
- **WHEN** only one of the pump and lubricant upgrades is researched with wooden crates in service
- **THEN** its 45 items/s configuration works without the other unlock; research alone neither replaces the pump nor changes retained fluid
- **AND** copying settings or using construction robots cannot enable an unresearched tier

## ADDED Requirements

### Requirement: Separate steel crate research
Steel flume crates SHALL be a separate research after Hydraulic flumes and Steel processing in base and Space Age. It SHALL unlock an all-metal, wood-free reusable crate without requiring lubricant or pump engineering, removing the wooden recipe or converting existing stock.

#### Scenario: Manufacture a steel fleet
- **WHEN** a force with both prerequisites completes Steel flume crates and another force knows only the prerequisites
- **THEN** only the first can automate the new recipe from metal alone and both can still make wooden crates
- **AND** neither force gains a pump, a fill, a speed increase or free crates from research, blueprints or robot construction

### Requirement: Capacity belongs to the physical crate
Wooden and steel crates SHALL circulate together with distinct silhouettes and limits of 48 and 96 items respectively, capped at one native stack of one item and quality. Both types SHALL count as carriers, never as loader freight. Loading, timing and routing rules SHALL otherwise be the same.

#### Scenario: Load a mixed fleet
- **WHEN** both types are present alongside compatible cargo in multiple slots and a returning empty arrives
- **THEN** the returning empty loads first up to its own limit; for a new dispatch the first available empty in inventory order sets the limit regardless of where the cargo sits
- **AND** with sufficient supply wood takes 48 plates and steel takes 96, a 50-stack of ore fills steel only to 50, partial loads leave as before and crates alone never launch

#### Scenario: Keep one safe native stack
- **WHEN** a prospective load could spoil into a stack too small for the batch or includes incompatible qualities or aging deadlines
- **THEN** the loader refuses unsafe batches without spending a crate, does not combine incompatible stacks and can still ship safe cargo

#### Scenario: Follow both types through a working route
- **WHEN** empty and loaded hulls alternate through bends, a circuit-directed sluice, a covered crossing and a collector
- **THEN** the exposed hulls are distinguishable without color or overlays, cargo remains visible, and the same hulls return with their original quality and capacity
- **AND** movement deadlines, launch spacing, pump power, sluice decisions and queue positions do not depend on material

### Requirement: Mixed fleet continuity
Upgrading, interrupting or removing a loop SHALL preserve each physical crate and its undelivered contents exactly once. Capacity selection SHALL add no recurring work for absent or idle loops.

#### Scenario: Interrupt a partially delivered steel load
- **WHEN** a collector takes only part of a 96-item load, backs up the wooden crate behind it and the save is reopened after a power cut or startup disablement
- **THEN** no transfer occurs while stopped, crafting is unavailable while disabled, and unrelated methods continue
- **AND** restoring service and collector space delivers only the outstanding balance before releasing each original empty once
- **AND** deconstructing the occupied section instead recovers the actual crate and remaining contents once, with no later delivery

#### Scenario: Upgrade an old loop and compare operating states
- **WHEN** an existing wooden loop is upgraded and compared with disabled, unbuilt, idle and small active mixed installations
- **THEN** the old load, progress and wooden return survive without granting steel research, unbuilt and idle update cost stays within baseline variation and active service does not repeatedly visit blocked or inactive carriers
