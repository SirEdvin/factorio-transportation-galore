# transport-research-presentation Specification

## Purpose

Help players recognize each transport system, discover its unlocks and distinguish upgrades in Factorio's research interface.

## Requirements

### Requirement: Complete English research text
Every enabled Transportation Galore technology SHALL expose a readable English name, description and applicable effect text in the native interface. The displayed text SHALL distinguish what becomes available from what changes for an existing installation.

#### Scenario: Find a transport method
- **WHEN** a player searches for each enabled method and opens its research and unlocks in base or Space Age
- **THEN** the name, description, trigger or science cost, recipe names and custom effects are understandable without raw locale keys, missing strings or unresolved substitutions
- **AND** disabled methods and expansion-only research unavailable in that edition do not leave visible dead entries

#### Scenario: Read successive courier upgrades
- **WHEN** the player inspects levels one and two of baskets, winding and range in turn
- **THEN** each level has the correct family name and description, a single native level indication and the correct numerical benefit for that level

### Requirement: Recognizable research compositions
Each root and upgrade SHALL have dedicated 256×256 transparent industrial artwork showing the transport mechanism or upgrade with a supporting element. Silhouettes and functional details SHALL remain legible beside vanilla technologies without relying on color, captions or an enlarged item icon.

#### Scenario: Recognize the seven systems
- **WHEN** the player views the research tree at normal scale
- **THEN** the brigade shows arms exchanging a bucket, couriers a loaded beetle with winding key, flumes a crate on a channel, magnetic freight a capsule in coils and quantum exchange a transfer between chambers
- **AND** railway postal service shows a recognizable wagon with fitted mail equipment, and domesticated cargo biters shows a recognizable biter with legs, mandibles and loaded panniers

#### Scenario: Tell an upgrade from its parent
- **WHEN** the player compares roots, upgrades and successive levels in the tree, details and research queue
- **THEN** basket, drive, spring, hull, pump, lubricant, speed and pannier improvements are distinguishable by their changed component, with level markers unobscured
- **AND** Space Age fermentation and interplanetary exchange show their biological inputs and planetary scope respectively without obscuring the family identity

### Requirement: Presentation stays independent of simulation
Research text and art SHALL NOT introduce recurring simulation work or change transport progress, native controls, recipe access or another method's behavior.

#### Scenario: Compare idle and active factories
- **WHEN** the same factory runs with the method absent, enabled but unbuilt, built and idle, and operating a small route
- **THEN** the unbuilt and idle cases add no reproducible presentation-related update cost beyond baseline variation and active routes continue on their existing schedules without research-screen polling
