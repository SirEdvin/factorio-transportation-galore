# Spec Delta

## ADDED Requirements

### Requirement: Optional fish feed
Domesticated cargo biters SHALL unlock a distinct recipe in both editions that converts one raw fish and nothing else into ten of the existing stable feed pellets by hand or in an assembler. Fish SHALL NOT be required to start or sustain a colony.

#### Scenario: Make and spend fish pellets
- **WHEN** a player researches domestication without any expansion research, crafts one batch by hand and runs another in an assembler
- **THEN** each craft consumes exactly one raw fish and yields ten ordinary non-spoiling pellets without productivity or quality bonuses
- **AND** those pellets stack with equivalent synthetic pellets, pay the same hatch and travel costs and work with existing troughs and supply filters; raw fish is not itself a pellet

#### Scenario: Retain every existing source
- **WHEN** fish is unavailable or the player does not select the new recipe
- **THEN** coal, petroleum gas and water still provide synthetic pellets in either edition and only Space Age offers the existing separately researched nutrient route

#### Scenario: Reconcile access without changing colony stock
- **WHEN** a populated save with researched and unresearched forces is upgraded, reloaded, disabled and enabled again
- **THEN** the recipe is available only to forces with domestication while the method is enabled, without requiring repeat research
- **AND** no feed, travel credit or cargo is granted or lost by the recipe change, existing recovery remains available and other methods keep working
