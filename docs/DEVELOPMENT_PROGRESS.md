# Pocket GENEration — Development baseline
Status: 2026-12-17. Design approvals are not implementation completion.

## Release scope
Godot Android isometric city-building and gene-splicing simulation, retro pixel art and chibi clones. Target: 60 discoverable jobs, 30 functional buildings, 3 houses, at least 20 decoration tiles, creature card collection and clone/creature gallery.

## Tile standard
128×64 diamond surface, 12 px vertical soil thickness, 128×76 transparent PNG; 2:1 projection. Double resolution 256×152. Neighbor offsets NW(-64,-32), NE(64,-32), SW(-64,32), SE(64,32). Front tiles hide shared soil; only exposed boundaries visible. Godot integration pending.

## Roads
11 approved designs: 2 straight, 4 curves, 4 T-junctions, 1 four-way. Connections at edge midpoints, never vertices. 30–40–30 grass/road/grass rule along each 71.55 px diagonal edge: road 28.62 px including curbs. Dark asphalt, dashed white center lines extending into junctions, yellow edge markings, gray curbs. No decorations. Adjacent entrance acts as reciprocal connection: straight road becomes T-junction, T becomes four-way where appropriate; removal and rotation recalculate neighbors. Implementation and handling of isolated/dead-end roads pending.

## Building bases
Seven rectangular footprints: 1×1, 2×1, 1×2, 2×2, 3×2, 2×3, 3×3. Grass, concrete, brick pavement, dirt: 28 approved standard base sprites prepared previously. Surface dimensions (a+b)*64 by (a+b)*32, plus 12 px soil. Special three-tile ∧ footprint: rear tile plus SW and SE neighbors; front-center fourth tile empty. Special base export pending.

## Universal building rules
Separate building and ground assets. SW and SE entrance orientations, true 90-degree rotation, not mirroring. Fixed lighting and consistent scale. Entrance centered on a single front tile's SW or SE edge, never a corner or seam. Concrete path aligned to edge midpoint, 30–40–30 rule; adjacent road connects directly to door/gate, never windows or walls. No external road baked into house sprites. Transparent background, no fog or external glow.

## Approved residential concepts
- Basic Residence: 1 tile, 2 clones, 1 floor; cream walls, red pitched tile roof, wooden door, blue windows.
- Family Residence: straight 2 tiles, 4 clones, 1 floor; elongated traditional house, entrance on one individual tile edge, not combined center.
- Luxury Residence: 3 tiles in ∧ formation, 6 clones, 2 floors; symmetrical wings, central upper gable and balcony, red roof, cream walls, landscaped gardens, entrance on front-left tile SW edge. Empty fourth tile remains unoccupied.
All three concepts approved. Final transparent exports, exact geometry and both orientations pending.

## Progress and next steps
Road sprites 11/11 and rectangular bases 28/28 are uploaded as original transparent PNGs. Residential concepts 3/3 are uploaded as original reference PNGs, not game-ready building sprites. All 42 PNG files were checked against the original Git blob hashes; no regenerated artwork was used. The approved road and base tile layouts were tested with PNG compositing, but not in Godot. Functional buildings 0/30, jobs 0/60, decorations 0/20 in current tracked design baseline. Creature collection, gallery, UI, Godot integration and testing pending.
Next: finalize the three-tile ∧ base and six directional residential sprites, then define 30 functional buildings, footprints and jobs; design gene combinations, clones, decorations, creatures and UI.

## Repository asset inventory
- `assets/roads/`: original 11 marked road PNGs; standalone grass is available as `assets/bases/PG_base_grass_1x1.png`.
- `assets/bases/`: 28 original base PNGs, plus the approved footprint and origin manifest.
- `assets/concepts/houses/`: original approved Basic, Family, and Luxury Residence concept images. Concept sheets may contain labels, composed grounds, or multiple views; do not import them as final in-game sprites.
- `docs/ASSET_INDEX.json`: dimensions, byte sizes and Git blob SHAs for the 42 PNGs.

## AI handoff
Four Claude accounts share this repository. Before work, pull latest changes and read this baseline and existing project files. Preserve approved standards and existing work; avoid overlapping edits. Use focused commits and document files changed, tests performed, unresolved issues and next steps after each segment. Do not claim assets or features are complete without verification. Obtain owner approval before changing approved designs.
