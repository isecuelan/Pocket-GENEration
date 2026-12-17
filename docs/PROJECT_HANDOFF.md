# Pocket GENEration — Living Project Handoff

**Last updated:** 2026-12-18 (Asia/Taipei)  
**Owner:** Israel Secuelan (isecuelan)  
**Repository:** isecuelan/Pocket-GENEration  
**Purpose:** Single living handoff for ChatGPT, Claude, and other authorized collaborators. This is documentation only; it does not change assets, game code, or the existing design baseline.

## 1. Read first / collaboration contract

Before beginning a task, pull the latest main branch, read this file, docs/DEVELOPMENT_PROGRESS.md, docs/ASSET_INDEX.json, and any relevant project files. The older baseline records the original asset approvals; this handoff records subsequent design revisions. Where gameplay decisions differ, follow the latest explicitly approved owner decision. Distinguish **approved**, **proposed**, **implemented**, and **verified**; never treat design approval as working software. Do not replace original approved artwork or mirror building sprites. Do not overwrite unrelated files or undo another collaborator's work. Keep commits focused; coordinate overlapping work. Do not invent missing approvals.

After every completed phase or meaningful milestone (design approval, finished asset batch, implementation, test pass, bug fix), update this same file in a small documentation commit (or alongside the milestone's own changes). Verify the commit and add a dated log entry including: milestone, decisions changed, exact files/commit references, validation performed and limitations, remaining blockers, and next action. Update current-state sections when decisions change, preserving meaningful milestone history. If work is incomplete, label it accurately and record the next action. Any collaborator continuing work should do this before handing off. No periodic background process or automatic detection of external changes is implied; the document is updated by the collaborator completing the milestone.

## 2. Project overview and release scope

Original Android city-building and gene-discovery simulation in Godot, with retro-futuristic isometric pixel art and chibi clones. Players acquire clones over time, discover professions through gene combinations, build a city, assign clones to exact employment slots, earn coins, upgrade housing, decorate and expand. Gradual architectural progression from traditional to modern to futuristic.

Release target: 60 discoverable jobs originally requested; current approved roster is 60 total including the two starters (58 discoverable; resolve this distinction with owner before finalizing). 30 functional buildings, 10 residential designs, a separate proposed Genesis Laboratory, at least 20 decorations, creature cards collection and clone/creature Gallery. Coins are the only currency. No completed Godot implementation has been established by this handoff.

## 3. Verified repository baseline / artwork

Previous asset commit: 3426d7b0e5cddacfc7d9a78dc6bc5d2d0bee0e95 (Add approved road and base sprites and residential concepts). Earlier design baseline commit: 8a69dfb0073c85b6ba4639465cd4d7d5196ab0b5.
- assets/roads/: 11 original approved road PNGs (2 straight, 4 curves, 4 T-junctions, 1 crossroad). Standalone grass: assets/bases/PG_base_grass_1x1.png.
- assets/bases/: 28 original base PNGs plus manifest.json; seven footprints × four materials. Footprints 1x1, 2x1, 1x2, 2x2, 3x2, 2x3, 3x3; grass, concrete, brick pavement, dirt.
- assets/concepts/houses/: 01_Basic_Residence.png, 02_Family_Residence.png, 03_Luxury_Residence.png; approved concept images, NOT final transparent directional game sprites.
- docs/ASSET_INDEX.json and docs/DEVELOPMENT_PROGRESS.md remain unchanged and authoritative for original asset details. Earlier baseline reports original PNG blob-hash checks and composited seam tests, not Godot tests. Current repository comparison confirms those paths exist in the prior commit. No new artwork uploaded in this handoff.

### Locked geometry and asset rules
128x64 diamond surface, 12 px soil thickness, 128x76 total transparent PNG, 2:1 isometric projection. Neighbor offsets NW(-64,-32), NE(64,-32), SW(-64,32), SE(64,32). Front neighbors (SW/SE) hide the rear tile's shared soil; only exposed boundaries are visible. Road endpoints at SIDE midpoints, never corners; each edge length sqrt(64^2+32^2) = 71.55 px, and 30-40-30 grass/road/grass means central road width along the edge = 28.62 px including curbs. All road widths and endpoints match. Use uploaded approved roads; earlier light-gray concept was superseded by approved road art. Road markings extend into junctions. A building entrance acts as a reciprocal road connection, so adjacent roads auto-update to curves/T/crossroads as required. Recalculate both sides when placing, removing or rotating. Isolated and dead-end handling remains to be finalized.

Rectangular base surface = (a+b)*64 by (a+b)*32 px, plus 12 px soil. Special three-tile ∧ footprint: rear tile plus its SW and SE neighbors; front-center fourth tile empty. Special base export remains pending. Structure artwork separate from base. Only SW and SE orientations, true rotation with correct perspective and lighting, NOT mirrored. Door/gate centered on exactly one front tile's SW or SE edge, not center seam or corner. Road always connects to door/gate, with path aligned to road edge. No extra road baked into sprite; transparent background, no fog, no bushes/flowers on basic road tiles.

Tier 1 concept approvals: Basic 1x1, single floor, cream walls/red pitched tile roof/wooden door/blue windows; Family straight 2 tiles, single floor, entrance on one front tile edge; Luxury 3-tile ∧, symmetrical wings, central gable/balcony, red roof and cream walls, no external road. Final directional transparent exports and exact alignment still pending.

## 4. Owner-approved gameplay rules (latest)

- Jobs unlock buildings, with population requirements also used. A profession is not exclusive to a single type of workplace. Duplicate clones of a job may work in different compatible buildings.
- Genesis Laboratory stores up to three ready, unassigned clones. Clone acquisition is time-only; acquisition time increases with city population; no purchasing clones. Proposed: sequential generation, pause when all three ready slots filled, continues offline, housing required before deployment, failed splicing is free and does not consume a clone.
- Starting jobs: Mayor and Secretary; starting coins 50,000; initial terrain 8x8 with at least 16 movable road tiles. Roads cannot be newly purchased until an early building is constructed. Proposed: Construction Office unlocks roads; initial roads reusable via inventory; starter residence/Town Hall/Laboratory and two employed starting clones provided free.
- Initially one copy per functional building; later building unlocks duplicates. Houses can be repeated to support growth; proposed Engineering Center unlocks duplicates, Town Hall and Laboratory remain unique. Max 10 job slots per functional building; each slot requires the exact specified profession. One employee per slot, one workplace per clone, compatible transfers allowed.
- Income is per employed clone per SECOND, specific to its assigned building/job slot (not a fixed rate per profession). Owner examples Mayor in Town Hall 5/s, Builder in Sawmill 3/s, Builder in Excavation Site 4/s. Futuristic base income target max 50/s. Sawmill/Excavation Site not yet included in the 30-building draft; decide whether examples or actual additions.
- Fully occupied functional building earns +50%. An unresolved issue reduces income to half. Unique issue icon badge above structure, not notification; after repair payment a visible 60-second countdown; income remains half until fixed. Issues infrequent, maximum two new citywide issues per rolling 15 active minutes. Repair fee = 0.2% of building price for each employee assigned when issue occurred (snapshot count). Proposed baseline price is undiscounted list price, max two simultaneous issues, min 5-minute separation, average interval 15–25 minutes, no new offline issues; confirm scheduler details. Repairs continue offline (proposal).
- Offline income = 70% of actual online earning rate, maximum 10 hours accumulation. Include applicable occupancy, housing and maintenance multipliers; account for repairs finishing mid-period.
- Proposed income calculation: (sum of assigned job rates + sum of resident housing bonuses) × (1.5 if fully occupied, else 1) × (0.5 if broken/repairing, else 1). Offline then × 0.7. Display whole coins; retain fractional accrual internally.
- Deployable tile capacity system: grass, plains, roads do NOT consume capacity. Buildings, residences, decorations consume footprint tiles. Expansion purchases add 10 capacity. Proposed starting 30 capacity, physical terrain grows as needed within technical limits; terrain chunking/culling in Godot; construction reserves capacity; demolition releases capacity.
- Happiness from deployed decorations. Cap = 40% of deployable capacity. Discount % = min(20, 20 × actual happiness / cap). E.g. capacity 50: cap 20; happiness 10 = 10%, 20 = 20%; capacity 60: cap 24, happiness 20 = 16.67%, 24 = 20%. Discounts apply to functional buildings, houses and expansions only. Use pre-expansion capacity for expansion purchase; removing decoration reduces happiness. Excess happiness allowed but discount capped (proposed). No discount for upgrades, roads, repairs or decorations.

### Proposed population-based clone timers (not playtested)
2–9: 30s; 10–19: 1m; 20–29: 2m; 30–49: 5m; 50–74: 10m; 75–99: 15m; 100–149: 30m; 150–199: 45m; 200–299: 60m; 300–499: 90m; 500+: 120m. No paid clone acquisition or timer skips proposed. Clarify whether discovery can be previewed without a ready clone.

## 5. Residential system (footprints and capacities approved)

All residences can be upgraded from Lv.1 through Lv.8; + (level minus 1) coins/sec per employed resident. No extra visuals per level; small level indicator overlay. Level 1 residence can only be demolished with zero refund. Upgraded residence can be sold for 50% of actual cumulative upgrade spending, excluding purchase price. Relocate occupants before sale/demolition (proposed). All residences maintain road access and correct SW/SE orientations. The user's Tier 2 family footprint correction to 2x1 supersedes earlier 2x2 draft.

| Tier | Residence (working name) | Footprint | Occupants | Proposed price | Proposed pop unlock |
|---|---|---|---:|---:|---:|
| 1 | Basic | 1x1 | 2 | 5,000 | Starter |
| 1 | Family | 2x1 | 4 | 12,000 | 10 |
| 1 | Luxury | 3-tile ∧ | 6 | 22,000 | 30 |
| 2 | Modern | 1x1 | 3 | 75,000 | 50 |
| 2 | Modern Family | 2x1 | 5 | 180,000 | 80 |
| 2 | Modern Luxury | 3-tile ∧ | 7 | 350,000 | 120 |
| 3 | Neo | 1x1 | 4 | 750,000 | 150 |
| 3 | Neo Family | 2x1 | 6 | 1,500,000 | 180 |
| 3 | Neo Luxury | 3-tile ∧ | 8 | 2,500,000 | 220 |
| 3 | Neo Residential Complex | 2x2 | 10 | 4,000,000 | 250 |

Proposed traditional upgrade prices at levels 2–8: Basic 3k/6k/12k/24k/48k/96k/192k; Family ×2, Luxury ×3. Advanced house upgrade prices TBD. Prices and thresholds untested. Larger Tier 2/3 houses are less tile-efficient than small houses; consider cheaper cost/occupant or upgrade economics for larger houses. Total housing designs 10, directional sprites 20.

## 6. Profession roster

Owner approved revised 60 roster, then selected Mayor + Secretary as starters. Secretary replaces Administrator provisionally to keep total 60. Janitor is included. Categories use familiar occupation groupings as an organizational reference only; create original recipes, assets and gameplay.

| Category | Professions |
|---|---|
| Academic | Teacher, Librarian, Professor |
| Administration | Mayor, Secretary, Receptionist |
| Business | Merchant, Cashier, Vendor, Stock Clerk, Banker, Accountant |
| Creative | Architect, Game Designer |
| Explorers | Astronaut |
| Hospitality | Baker, Chef, Waiter |
| Law | Police Officer, Detective, Firefighter, Security Guard |
| Maintenance | Builder, Carpenter, Mechanic, Technician, Electrician, Janitor, Plumber |
| Medical | Doctor, Nurse, Surgeon, Pharmacist |
| Media | Journalist, Photographer |
| Performers | Musician |
| Production | Farmer, Tailor, Factory Worker |
| Research | Geneticist, Scientist, Researcher, Physicist, Astronomer |
| Services | Barber, Hairstylist |
| Sports | Athlete, Coach |
| Technical | Energy Engineer, Civil Engineer, Programmer, Roboticist, Automation Engineer, Bioengineer, Aerospace Engineer, AI Specialist |
| Transport | Mail Carrier, Courier, Driver, Pilot |

Curious, Enchanted, Evil, Resident, Special unused; may reserve for future expansions. Previous eight candidates reserved for later: Harvester, Weaver, Pastry Chef, Fire Inspector, Quantum Engineer, Astrophysicist, Cyberneticist, Biotechnologist.

### Draft gene recipes (not final)
Order-independent pairs, proposed single result per pair, unlocked genes reusable without consuming existing employed clones, discoveries persist in Gallery. The existing draft has two known pair collisions; DO NOT implement until corrected and validated. PG002 Secretary and PG001 Mayor are starter genes.

| ID | Result | Gene A | Gene B |
|---|---|---|---|
|003|Builder|Mayor|Mayor|
|004|Merchant|Mayor|Secretary|
|005|Janitor|Secretary|Secretary|
|006|Carpenter|Builder|Builder|
|007|Farmer|Builder|Janitor|
|008|Cashier|Merchant|Secretary|
|009|Receptionist|Secretary|Cashier|
|010|Security Guard|Mayor|Janitor|
|011|Vendor|Farmer|Merchant|
|012|Stock Clerk|Janitor|Merchant|
|013|Factory Worker|Builder|Stock Clerk|
|014|Mechanic|Builder|Factory Worker|
|015|Plumber|Builder|Mechanic|
|016|Baker|Farmer|Farmer|
|017|Chef|Farmer|Baker|
|018|Waiter|Chef|Receptionist|
|019|Teacher|Mayor|Receptionist|
|020|Librarian|Teacher|Secretary|
|021|Nurse|Teacher|Janitor|
|022|Doctor|Nurse|Teacher|
|023|Barber|Carpenter|Receptionist|
|024|Hairstylist|Barber|Barber|
|025|Tailor|Carpenter|Factory Worker|
|026|Police Officer|Security Guard|Mayor|
|027|Firefighter|Security Guard|Plumber|
|028|Driver|Mechanic|Mechanic|
|029|Mail Carrier|Driver|Secretary|
|030|Courier|Mail Carrier|Driver|
|031|Accountant|Cashier|Secretary|
|032|Banker|Accountant|Merchant|
|033|Detective|Police Officer|Librarian|
|034|Electrician|Mechanic|Builder|
|035|Technician|Electrician|Mechanic|
|036|Scientist|Doctor|Teacher|
|037|Researcher|Scientist|Librarian|
|038|Pharmacist|Doctor|Scientist|
|039|Surgeon|Doctor|Doctor|
|040|Professor|Teacher|Researcher|
|041|Journalist|Librarian|Detective|
|042|Photographer|Journalist|Technician|
|043|Musician|Carpenter|Teacher|
|044|Athlete|Firefighter|Firefighter|
|045|Coach|Athlete|Teacher|
|046|Architect|Builder|Professor|
|047|Civil Engineer|Architect|Builder|
|048|Programmer|Technician|Scientist|
|049|Game Designer|Programmer|Musician|
|050|Physicist|Scientist|Professor|
|051|Astronomer|Physicist|Researcher|
|052|Geneticist|Scientist|Surgeon|
|053|Energy Engineer|Electrician|Physicist|
|054|Pilot|Driver|Technician|
|055|Roboticist|Mechanic|Programmer|
|056|Automation Engineer|Roboticist|Factory Worker|
|057|AI Specialist|Programmer|Researcher|
|058|Bioengineer|Geneticist|Scientist|
|059|Aerospace Engineer|Pilot|Physicist|
|060|Astronaut|Pilot|Astronomer|

Collisions: PG009 vs PG031 (Secretary+Cashier); PG015 vs PG034 (Builder+Mechanic). Resolve logically, verify unordered uniqueness, reachability from starters, absence of circular dependency and all outputs. Exact discoverable count remains an owner decision.

## 7. Current 30-building draft — NEXT design phase

This is the prior proposed building database with the most recent revised prices and earlier population/time thresholds. Rates per individual slot still pending. Each job below specifies its required number of clones. Footprints use the approved base standards; all capacities <=10. Population and prices are provisional, not final/playtested. One copy of each listed building provides 193 total employment slots, not counting any lab or residences.

| # | Building | Base | Unlock gene / pop | Coins | Build time | Exact job slots |
|---|---|---|---|---:|---|---|
|01|Town Hall|2x2 concrete|Mayor / 2|15,000 (starter free)|1m|Mayor×1, Secretary×2, Janitor×1|
|02|Construction Office|2x1 dirt|Builder / 2|5,000|30s|Builder×2, Carpenter×1, Secretary×1|
|03|Farm|3x3 dirt|Farmer / 4|7,500|1m|Farmer×4, Driver×1|
|04|General Store|1x1 brick|Merchant / 4|10,000|1m|Merchant×1, Cashier×1, Stock Clerk×1|
|05|Workshop|2x1 concrete|Mechanic / 6|15,000|2m|Mechanic×2, Carpenter×1, Plumber×1, Technician×1|
|06|Bakery|1x1 brick|Baker / 8|20,000|3m|Baker×2, Cashier×1|
|07|Restaurant|2x1 brick|Chef / 10|30,000|5m|Chef×2, Waiter×2, Cashier×1, Janitor×1|
|08|Medical Clinic|2x1 concrete|Nurse / 12|40,000|6m|Doctor×1, Nurse×2, Receptionist×1|
|09|School|2x2 grass|Teacher / 14|50,000|8m|Teacher×2, Librarian×1, Janitor×1, Security Guard×1|
|10|Marketplace|2x2 brick|Vendor / 16|65,000|10m|Vendor×3, Merchant×1, Stock Clerk×1, Janitor×1|
|11|Beauty Salon|1x1 brick|Barber / 18|80,000|12m|Barber×1, Hairstylist×2, Receptionist×1|
|12|Post Office|1x1 concrete|Mail Carrier / 20|100,000|15m|Mail Carrier×2, Courier×1, Secretary×1|
|13|Police Station|2x2 concrete|Police Officer / 24|150,000|20m|Police Officer×3, Detective×1, Security Guard×1, Secretary×1|
|14|Fire Station|2x2 concrete|Firefighter / 28|200,000|25m|Firefighter×3, Driver×1, Mechanic×1|
|15|Bank|2x1 brick|Banker / 32|275,000|30m|Banker×2, Accountant×2, Security Guard×1, Receptionist×1|
|16|Textile Factory|3x2 concrete|Tailor / 36|350,000|40m|Tailor×2, Factory Worker×3, Technician×1, Janitor×1|
|17|Power Station|3x2 concrete|Electrician / 40|450,000|45m|Electrician×2, Energy Engineer×1, Technician×2, Security Guard×1|
|18|Shopping Mall|3x3 brick|Accountant / 45|600,000|1h|Merchant×2, Cashier×2, Stock Clerk×2, Janitor×2, Security Guard×1, Accountant×1|
|19|Hospital|3x3 concrete|Surgeon / 50|900,000|1.5h|Doctor×2, Nurse×3, Surgeon×1, Pharmacist×1, Receptionist×1, Janitor×1, Security Guard×1|
|20|University|3x3 grass|Professor / 55|1,200,000|2h|Professor×3, Teacher×2, Librarian×1, Researcher×2, Janitor×1, Security Guard×1|
|21|Engineering Center|2x2 concrete|Architect / 60|1,500,000|2.5h|Architect×2, Civil Engineer×2, Builder×1, Technician×1, Secretary×1|
|22|Media Center|2x2 concrete|Journalist / 65|1,800,000|3h|Journalist×2, Photographer×2, Musician×1, Technician×1, Receptionist×1|
|23|Game Development Studio|2x2 brick|Game Designer / 70|2,200,000|4h|Programmer×3, Game Designer×2, Musician×1, Accountant×1|
|24|Sports Complex|3x3 grass|Athlete / 80|3,000,000|5h|Athlete×4, Coach×2, Receptionist×1, Janitor×1|
|25|Robotics Factory|3x2 concrete|Roboticist / 90|5,000,000|6h|Roboticist×2, Automation Engineer×2, Mechanic×1, Factory Worker×2, Technician×1|
|26|AI Research Center|2x2 concrete|AI Specialist / 100|7,000,000|8h|AI Specialist×3, Programmer×2, Researcher×2, Technician×1|
|27|Observatory|2x2 grass|Astronomer / 110|9,000,000|10h|Astronomer×3, Physicist×2, Scientist×1, Technician×1|
|28|Bioengineering Institute|3x2 concrete|Bioengineer / 120|12,000,000|12h|Bioengineer×3, Geneticist×2, Scientist×2, Researcher×1, Pharmacist×1|
|29|Aerospace Center|3x3 concrete|Aerospace Engineer / 135|16,000,000|18h|Aerospace Engineer×3, Pilot×2, Physicist×1, Mechanic×1, Energy Engineer×1, Technician×1|
|30|Spaceport|3x3 concrete|Astronaut / 150|20,000,000|24h|Astronaut×3, Pilot×2, Aerospace Engineer×2, Security Guard×1, Technician×1, Scientist×1|

Stages 1–5 each contain six consecutive buildings. Proposed special Genesis Laboratory is separate from the 30 (starter, clone generation/splicing, no final footprint yet). Proposed rate ranges per slot: foundation 2–6/s, community 4–12/s, urban 8–20/s, modern 15–35/s, futuristic 25–50/s. Prior worked example School: Teacher 8/s x2, Librarian 6/s, Janitor 4/s, Security Guard 5/s; 31/s base and 46.5/s full occupancy. Town Hall example Mayor 5/s, Secretary 3/s each, Janitor 2/s. Other examples: Janitor School 4/s, Hospital 8/s, Mall 10/s. Do not treat examples as locked rates until complete table approved.

### Stage 1 — Town Foundation: approved 2026-12-18

Owner approved the six buildings, their prior table specifications, and the following building-specific income rates and applicable issues. Income is coins/sec per assigned clone before housing/occupancy/maintenance multipliers. Stage 1 approval does not imply playtesting or final economy balance. First Town Hall is free, its list price 15,000 is used for repair calculations; Town Hall remains unique. Construction Office unlocks road construction on completion, regardless of staffing.

| Building | Per-slot rates | Base/full income per sec | Issues | Repair per worker / max |
|---|---|---:|---|---:|
| Town Hall | Mayor 5×1; Secretary 3×2; Janitor 2×1 | 13 / 19.5 | Plumbing, fuse | 30 / 120 |
| Construction Office | Builder 3×2; Carpenter 4×1; Secretary 4×1 | 14 / 21 | Equipment, fuse | 10 / 40 |
| Farm | Farmer 4×4; Driver 5×1 | 21 / 31.5 | Irrigation, equipment | 15 / 75 |
| General Store | Merchant 5×1; Cashier 4×1; Stock Clerk 3×1 | 12 / 18 | Plumbing, fuse | 20 / 60 |
| Workshop | Mechanic 6×2; Carpenter 5×1; Plumber 5×1; Technician 6×1 | 28 / 42 | Equipment, fuse | 30 / 150 |
| Bakery | Baker 5×2; Cashier 4×1 | 14 / 21 | Oven, fuse | 40 / 120 |

Totals: 24 employment slots, 102 coins/sec base, 153 coins/sec fully staffed without housing upgrades (550,800/hour online, 3,855,600 coins at 70% over 10h offline). Rates and repair costs checked by arithmetic only; the full economy requires simulation. Decision on Sawmill and Excavation Site remains pending.

## 8. Decorations, expansion and unresolved progression

20+ decorative assets required; only preliminary happiness examples exist: Flower bed +1, Street lamp +1, Bench +1, Small tree +2, Sakura +3, Statue +3, Fountain +4, Playground +5, Community garden +6, Grand monument +8. Values/prices/footprints need balancing against capacity and 20% discount. Prior proposed expansion pricing 150,000 first, +35% each purchase is stale relative to the revised 50,000 starting balance; revisit affordability. Road price similarly TBD. Suggested repair issue types: plumbing, fuse, equipment, roof, ventilation, network, futuristic system/power cell; icons and applicable buildings TBD.

## 9. Progress tracker and next work

| Milestone | State |
|---|---|
| Grid, roads and base standards | Approved; 11 road and 28 base sprites tracked; composited tests reported, Godot validation pending |
| Three traditional house concepts | Approved and tracked; final directional exports pending |
| Profession categories and roster | Approved roster; Secretary substitution and 60-total vs discoverable distinction to reconcile |
| Starter professions | Approved Mayor and Secretary |
| Gene recipes | Draft; two pair collisions; validate and obtain approval |
| Housing | Approved 10 footprints/capacities, Lv.1–8 and resale rules; seven later-tier designs now specified; final artwork pending |
| Core economy and maintenance | Owner-defined mechanics; proposed prices/timers, not simulated |
| 30 functional buildings | Stage 1 (6/30) approved with exact rates and issues; stages 2–5 pending |
| 20+ decorations | Pending full roster, prices, happiness |
| Creature collection and Gallery | Pending design |
| Tutorial, balancing, implementation | Pending |
| Godot/Android build and testing | Pending; no implementation or testing claimed |

Asset production requirement after planning: 20 house directional sprites (10 designs, including 3 traditional concepts already approved), 60 functional building sprites (30 designs), 2 proposed Laboratory sprites = 82 directional structure sprites across 41 designs; special ∧ base, 20+ decorations, 60 or revised clone character designs, creatures/cards, reusable UI overlays/icons, sound/audio. No need to generate eight separate sprites per house upgrade. Preserve original art.

### Immediate next milestone: functional building database
1. Stage 1 approved; next finalize six Stage 2 Community Development buildings. Resolve whether Sawmill/Excavation Site are future replacements or examples; Construction Office now unlocks roads.
2. Confirm per-building footprint, material, entrance edge, required gene, population, price, build time, specific job counts and **coins/sec per slot**, repairs and special unlocks; no building above 10 workers. Verify every profession has at least one compatible workplace.
3. Complete all 30; verify startup has enough housing, jobs, capacity and coins; test progression before finalizing. Decide duplicates milestone and unique exceptions.
4. Correct gene pair collisions and reconcile profession count; verify all genes reachable; then approve recipes.
5. Complete decorations, creatures, Gallery, tutorial; simulate economy (online/offline, upgrades, full occupancy, repairs, expansion discounts), validate no deadlocks/exploits; finalize prices.
6. Produce final assets only after design approvals; then Godot core architecture, map/road autotiling and depth sorting, building placement, timers, income, housing, save/load, UI, Android performance and release testing.
7. Update this handoff and commit at each completed milestone.

## 10. Milestone log (append chronological entries)

- **2026-12-17 — Original asset and geometry baseline:** existing commit 8a69dfb0073c85b6ba4639465cd4d7d5196ab0b5 documents standards; commit 3426d7b0e5cddacfc7d9a78dc6bc5d2d0bee0e95 adds 11 roads, 28 base sprites, 3 approved house concepts, manifests and progress documentation. Earlier baseline reports PNG hash/seam checks; no Godot tests.
- **2026-12-18 — Gameplay design consolidation:** capture the approved profession roster/categories, Mayor+Secretary, time-only clones, initial roads, 50,000 starting coins, workplace-specific income, duplicate restriction, 10 residential designs, upgrade/resale rules, 70%/10h offline income, maintenance and capacity-scaled happiness. Preserve provisional building and recipe tables and unresolved decisions. New file docs/PROJECT_HANDOFF.md only; prior files unchanged. No code or artwork created, no playtest performed. Next: finalize 30 functional buildings and exact income rates, starting with six foundation buildings.

- **2026-12-18 — Stage 1 Town Foundation approved:** six functional buildings, 24 exact job slots, per-slot rates, applicable maintenance issues/repair fees, Construction Office road unlock and unique Town Hall. Arithmetic totals checked (102/s base, 153/s fully staffed; no housing bonus). No gameplay code, PNGs, or other files changed. Next: Stage 2 Community Development buildings 07–12; full economy simulation pending.
