# Spec Delta

## ADDED Requirements

### Requirement: Distinct brigade equipment icons
The arm, station and junction SHALL each have a complete, distinct silhouette in inventory, crafting and entity tooltips. Each icon SHALL depict its own equipment without detached fragments, clipping, distortion or dependence on color or text.

#### Scenario: Choose equipment before placement
- **WHEN** a player compares the three icons at ordinary inventory size and follows them to their recipes and entity tooltips
- **THEN** the arm shows a diagonal boom and hanging bucket, the station an open hopper and folded arm, and the junction a branching head
- **AND** the same role is recognizable across views without confusing the inventory icon with either research composition

#### Scenario: Place the selected equipment
- **WHEN** the player or construction robots place the three roles in a working line
- **THEN** their placed appearance, reach, routing, circuit connections and loaded and empty exchange animations remain unchanged
