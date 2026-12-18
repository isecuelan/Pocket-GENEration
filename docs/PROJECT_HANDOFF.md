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

Revised scope (owner decision 2026-12-18): 60 professions for the test build, 150 professions at public release. Working counting convention: totals include Mayor and Secretary, so test has 58 discoverable professions, release has 148; confirm only if owner intends a different convention. Expand the existing roster by 90 professions after validating the test baseline. Keep IDs stable and original recipes compatible as the roster grows. The 30 approved functional buildings are the test baseline; the public release building count and additional employment slots are not yet decided. Every added profession should have an appropriate exact workplace slot; do not silently change the approved 30-building roster. 30 test functional buildings, 10 residential designs, a separate proposed Genesis Laboratory, at least 20 decorations, creature cards collection and clone/creature Gallery. Coins remain the ordinary currency. Owner selected Gene Shards as the name of a proposed premium currency; see the premium economy revision below. A separate foundation prototype now exists under prototype/; it is not the complete game.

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

### Premium currency revision — Gene Shards

Owner selected the name **Gene Shards** (2026-12-18); this supersedes the previously suggested name Gene Credits. Owner is considering a premium economy in addition to ordinary coins. Requested uses: instantly finish splicing and construction, 1 shard per 30 minutes of remaining time; spend 10 shards for a 40% expansion price reduction; premium card packs; convert shards into coins. This is a revision to the earlier coin-only design; detailed rules still pending confirmation and balance testing.

Proposed implementation details: round up to the next shard for any nonzero remaining duration, no charge after completion; 40% expansion discount once per purchase, applied multiplicatively after happiness discount (max combined 52% with 20% happiness); shard-to-coin conversion one way, rate TBD; no purchase of shards with coins. Proposed premium packs cost 10 shards and provide five cards with at least one Rare or better; probabilities/guarantees are provisional, display odds for random packs, all creatures obtainable through free methods. Proposed shard sources: achievements, daily rewards, card set exchanges, events, optional rewarded ads and purchases; no forced ads. No paid blank-clone generation under existing time-only rule unless owner explicitly changes it; a separate splicing process timer is not yet defined, so clarify which time can be skipped. No code, monetization integration, store pricing or artwork implemented.

### Proposed population-based clone timers (not playtested)
2–9: 30s; 10–19: 1m; 20–29: 2m; 30–49: 5m; 50–74: 10m; 75–99: 15m; 100–149: 30m; 150–199: 45m; 200–299: 60m; 300–499: 90m; 500+: 120m. No paid blank-clone acquisition or generation timer skips under the established rule; specifically distinguish this from the proposed Gene Shards skip for splicing/construction. Clarify whether discovery can be previewed without a ready clone.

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

### Approved test gene recipes (2026-12-18)
Order-independent pairs, proposed single result per pair, unlocked genes reusable without consuming existing employed clones, discoveries persist in Gallery. Both former collisions have been repaired and the full recipe graph validated programmatically. Owner approved proceeding to decorations; validated recipe baseline accepted, gameplay pacing still requires playtesting. PG002 Secretary and PG001 Mayor are starter genes.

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
|031|Accountant|Cashier|Cashier|
|032|Banker|Accountant|Merchant|
|033|Detective|Police Officer|Librarian|
|034|Electrician|Mechanic|Factory Worker|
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

Validation: 58 recipe rows, 58 unique unordered pairs and 58 distinct nonstarter outputs; all 60 roster professions reachable from Mayor and Secretary (including both starters). No missing/unknown genes, duplicate pairs, self-dependencies or forward dependencies in listed order; longest dependency chain has 12 steps. Original collisions repaired: Accountant now Cashier+Cashier (Receptionist retains Secretary+Cashier); Electrician now Mechanic+Factory Worker (Plumber retains Builder+Mechanic). The remaining 56 draft combinations were preserved. Test roster is 60 total (58 recipes, assuming starters count); release target is 150 total (148 recipes). This is graph validation, not a guarantee of balanced gameplay or intuitive guesses. Early combinations are necessarily abstract with only two starter genes.

Implementation proposal: stable IDs PG001–PG060 (extend to PG150 at release); sorted input gene IDs form the recipe key, including identical inputs. Select discovered genes without requiring currently employed donor clones; show result availability without exposing undiscovered names. A failed combination or cancelled attempt does not consume a blank clone. Confirming a successful splice consumes one ready blank clone and assigns the result to available housing; if no housing or blank is ready, do not mutate state. First successful splice records recipe/profession in Gallery, repeats produce same profession without rediscovery. Validate inputs, housing, capacity, and ready count atomically, persist state in saves; these UI/transaction details are proposals, not implemented. Keep recipes data-driven, append newer jobs without changing existing IDs, and regression-test all existing combinations when expanding to release roster.

## 7. Functional building database — 30/30 design-approved

This table records the approved building roster with revised baseline prices and earlier population/time thresholds. Exact per-slot rates and maintenance details follow below. Each job below specifies its required number of clones. Footprints use the approved base standards; all capacities <=10. Population and prices are provisional, not final/playtested. One copy of each listed building provides 193 total employment slots, not counting any lab or residences.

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

Stages 1–5 each contain six consecutive buildings. Proposed special Genesis Laboratory is separate from the 30 (starter, clone generation/splicing, no final footprint yet). Proposed rate ranges per slot: foundation 2–6/s, community 4–12/s, urban 8–20/s, modern 15–35/s, futuristic 25–50/s. Prior worked example School: Teacher 8/s x2, Librarian 6/s, Janitor 4/s, Security Guard 5/s; 31/s base and 46.5/s full occupancy. Town Hall example Mayor 5/s, Secretary 3/s each, Janitor 2/s. Other examples: Janitor School 4/s, Hospital 8/s, Mall 10/s. The approved numerical baseline is recorded below; values remain adjustable after testing.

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


### Stages 2–5 — Approved under delegated design authority, 2026-12-18

Owner approved the Stage 2 proposal and authorized completion through Stage 5. Stage 3–5 rates and issue types below are assistant-selected baseline values; all prices, rates, durations and population thresholds remain adjustable after testing. Support roles may earn below a stage's typical rate range. The 50 coins/sec maximum base rate is respected. Building slots, prices, materials and requirements in the preceding 30-building table are retained. Engineering Center is the selected duplicate-functional-building unlock (on completion); Town Hall and Genesis Laboratory remain unique; residences may be repeated from the start. Sawmill and Excavation Site are reserved candidates, not added to the 30-building roster. Repair fees use 0.2% of list price per worker at issue onset; the table includes the maximum at full occupancy.

#### Stage 2 — Community Development

| Building | Per-slot rates (coins/sec × slots) | Base / full income per sec | Issues | Repair per worker / max |
|---|---|---:|---|---:|
| Restaurant | Chef 8×2; Waiter 5×2; Cashier 5×1; Janitor 4×1 | 35 / 52.5 | Plumbing, oven malfunction | 60 / 360 |
| Medical Clinic | Doctor 12×1; Nurse 8×2; Receptionist 5×1 | 33 / 49.5 | Medical equipment, fuse | 80 / 320 |
| School | Teacher 8×2; Librarian 6×1; Janitor 4×1; Security Guard 5×1 | 31 / 46.5 | Plumbing, fuse | 100 / 500 |
| Marketplace | Vendor 6×3; Merchant 7×1; Stock Clerk 5×1; Janitor 4×1 | 34 / 51 | Plumbing, electrical | 130 / 780 |
| Beauty Salon | Barber 7×1; Hairstylist 8×2; Receptionist 5×1 | 28 / 42 | Plumbing, equipment | 160 / 640 |
| Post Office | Mail Carrier 7×2; Courier 8×1; Secretary 5×1 | 27 / 40.5 | Equipment, electrical | 200 / 800 |

#### Stage 3 — Urban Expansion

| Building | Per-slot rates (coins/sec × slots) | Base / full income per sec | Issues | Repair per worker / max |
|---|---|---:|---|---:|
| Police Station | Police Officer 12×3; Detective 16×1; Security Guard 9×1; Secretary 7×1 | 68 / 102 | Network, fuse | 300 / 1,800 |
| Fire Station | Firefighter 14×3; Driver 9×1; Mechanic 10×1 | 61 / 91.5 | Equipment, plumbing | 400 / 2,000 |
| Bank | Banker 15×2; Accountant 14×2; Security Guard 10×1; Receptionist 8×1 | 76 / 114 | Network, electrical | 550 / 3,300 |
| Textile Factory | Tailor 14×2; Factory Worker 9×3; Technician 12×1; Janitor 6×1 | 73 / 109.5 | Machinery, fuse | 700 / 4,900 |
| Power Station | Electrician 14×2; Energy Engineer 20×1; Technician 13×2; Security Guard 10×1 | 84 / 126 | Transformer, electrical | 900 / 5,400 |
| Shopping Mall | Merchant 12×2; Cashier 9×2; Stock Clerk 8×2; Janitor 10×2; Security Guard 10×1; Accountant 16×1 | 104 / 156 | Ventilation, plumbing | 1,200 / 12,000 |

#### Stage 4 — Modern Civilization

| Building | Per-slot rates (coins/sec × slots) | Base / full income per sec | Issues | Repair per worker / max |
|---|---|---:|---|---:|
| Hospital | Doctor 25×2; Nurse 18×3; Surgeon 35×1; Pharmacist 22×1; Receptionist 12×1; Janitor 8×1; Security Guard 12×1 | 193 / 289.5 | Medical equipment, ventilation | 1,800 / 18,000 |
| University | Professor 28×3; Teacher 18×2; Librarian 15×1; Researcher 25×2; Janitor 10×1; Security Guard 12×1 | 207 / 310.5 | Network, plumbing | 2,400 / 24,000 |
| Engineering Center | Architect 30×2; Civil Engineer 32×2; Builder 15×1; Technician 18×1; Secretary 12×1 | 169 / 253.5 | Workstation, network | 3,000 / 21,000 |
| Media Center | Journalist 22×2; Photographer 20×2; Musician 20×1; Technician 18×1; Receptionist 12×1 | 134 / 201 | Broadcast equipment, network | 3,600 / 25,200 |
| Game Development Studio | Programmer 25×3; Game Designer 32×2; Musician 18×1; Accountant 20×1 | 177 / 265.5 | Workstation, network | 4,400 / 30,800 |
| Sports Complex | Athlete 20×4; Coach 25×2; Receptionist 14×1; Janitor 10×1 | 154 / 231 | Equipment, ventilation | 6,000 / 48,000 |

#### Stage 5 — Futuristic Civilization

| Building | Per-slot rates (coins/sec × slots) | Base / full income per sec | Issues | Repair per worker / max |
|---|---|---:|---|---:|
| Robotics Factory | Roboticist 40×2; Automation Engineer 42×2; Mechanic 22×1; Factory Worker 16×2; Technician 25×1 | 243 / 364.5 | Robotics equipment, power cell | 10,000 / 80,000 |
| AI Research Center | AI Specialist 50×3; Programmer 35×2; Researcher 32×2; Technician 25×1 | 309 / 463.5 | Server, cooling system | 14,000 / 112,000 |
| Observatory | Astronomer 40×3; Physicist 38×2; Scientist 25×1; Technician 25×1 | 246 / 369 | Telescope, power cell | 18,000 / 126,000 |
| Bioengineering Institute | Bioengineer 45×3; Geneticist 42×2; Scientist 35×2; Researcher 32×1; Pharmacist 30×1 | 351 / 526.5 | Biolab equipment, ventilation | 24,000 / 216,000 |
| Aerospace Center | Aerospace Engineer 48×3; Pilot 35×2; Physicist 38×1; Mechanic 24×1; Energy Engineer 35×1; Technician 25×1 | 336 / 504 | Hangar equipment, power cell | 32,000 / 288,000 |
| Spaceport | Astronaut 50×3; Pilot 38×2; Aerospace Engineer 48×2; Security Guard 20×1; Technician 28×1; Scientist 35×1 | 405 / 607.5 | Launch systems, power cell | 40,000 / 400,000 |

### Building validation and economy baseline

| Stage | Slots | Base coins/sec | Full occupancy coins/sec |
|---|---:|---:|---:|
| 1 — Town Foundation | 24 | 102 | 153 |
| 2 — Community Development | 29 | 188 | 282 |
| 3 — Urban Expansion | 40 | 466 | 699 |
| 4 — Modern Civilization | 49 | 1034 | 1551 |
| 5 — Futuristic Civilization | 51 | 1890 | 2835 |
| Total | 193 | 3,680 | 5,520 |

Arithmetic checks: 30 buildings, 193 slots, all 60 roster professions appear in at least one exact job slot, no unknown profession, no building has more than 10 workers, every slot has an explicit rate, maximum base rate 50/s. One fully staffed copy of each, no housing bonuses or breakdowns, earns 19,872,000 coins per online hour or 139,104,000 coins over 10 offline hours at 70%. These are theoretical figures, NOT gameplay test results; potential inflation is substantial. Future balance values must be centralized in data/config rather than hardcoded, including prices, durations, capacities, unlock thresholds, rates, repairs, discounts and income multipliers. Test early/mid/late progression before treating them as final.

## 8. Decorations, expansion and unresolved progression

### Initial 20-decoration roster — owner approved (2026-12-18)

Decorations consume actual footprint capacity and generate happiness only while placed. No employment, direct income or required road connections. Multiple copies allowed from start; instant placement, free movement and zero refund on removal are proposed. Base textures use existing approved asset materials. Population-only unlocks are proposed so decorations cannot block job discovery. Symmetric decorative objects may reuse one sprite if visually correct; asymmetric objects require true SW/SE directional art, not mirrors. Pricing and happiness are provisional. Higher happiness per tile for some modern/futuristic objects is a progression incentive; large monuments prioritize visual variety. All costs excluded from happiness discounts. The earlier grand monument +8 example is revised to +14 for a 9-tile footprint to improve its value.

| ID | Decoration | Footprint | Base | Happiness | Coins | Population | Visual concept |
|---|---|---|---|---:|---:|---:|---|
| D01 | Flower Bed | 1x1 | grass | 1 | 500 | 2 | low flowers |
| D02 | Park Bench | 1x1 | brick | 1 | 800 | 2 | wood and iron seating |
| D03 | Street Lamp | 1x1 | concrete | 1 | 1200 | 4 | classic lamppost |
| D04 | Small Tree | 1x1 | grass | 2 | 1800 | 4 | round green canopy |
| D05 | Shrub Planter | 1x1 | brick | 2 | 2200 | 6 | trimmed shrub in planter |
| D06 | Sakura Tree | 1x1 | grass | 3 | 8000 | 10 | pink blossoms |
| D07 | Town Statue | 1x1 | brick | 3 | 12000 | 12 | stone civic statue |
| D08 | Fountain | 2x2 | brick | 4 | 18000 | 14 | round water basin |
| D09 | Playground | 2x2 | grass | 5 | 25000 | 16 | swings and slide |
| D10 | Community Garden | 2x2 | grass | 6 | 35000 | 20 | raised flower and vegetable beds |
| D11 | Modern Sculpture | 1x1 | concrete | 3 | 60000 | 24 | abstract metal artwork |
| D12 | Park Clock | 1x1 | brick | 3 | 75000 | 28 | sleek freestanding clock |
| D13 | Garden Pergola | 2x1 | grass | 4 | 95000 | 32 | shaded seating structure |
| D14 | Reflecting Pool | 2x2 | concrete | 7 | 140000 | 40 | geometric shallow pool |
| D15 | Pocket Park | 2x2 | grass | 8 | 200000 | 45 | trees, benches and path |
| D16 | Neon Planter | 1x1 | concrete | 4 | 350000 | 60 | illuminated planter |
| D17 | Solar Sculpture | 1x1 | concrete | 4 | 500000 | 70 | abstract photovoltaic sculpture |
| D18 | Holographic Monument | 2x1 | concrete | 6 | 750000 | 90 | floating geometric hologram |
| D19 | Levitation Fountain | 2x2 | concrete | 10 | 1200000 | 110 | floating droplets and illuminated basin |
| D20 | Grand Monument | 3x3 | brick | 14 | 2000000 | 150 | futuristic civic landmark |

Design groups: D01–05 foundation, D06–10 community, D11–15 urban/modern, D16–20 futuristic. The exact formula remains cap = 0.4 × deployable capacity and discount percent = min(20, 20 × placed happiness / cap). Each capacity expansion +10 raises happiness cap +4; at capacity 50, happiness 20 discounts 20%, at capacity 60 it discounts 16.67%. At capacity 30, a 12-happiness layout reaches 20% but consumes meaningful building space; verify early decoration prices do not make unlimited capacity/economic growth trivial. Prior proposed expansion pricing 150,000 first, +35% each purchase is stale relative to the revised 50,000 starting balance; revisit affordability. Road price similarly TBD. Suggested repair issue types: plumbing, fuse, equipment, roof, ventilation, network, futuristic system/power cell; icons and applicable buildings TBD.

## 8A. Creature discovery and collection — design proposal

Original optional collection activity, separate from clone splicing and employment. Owner approved seven card-acquisition methods (below), explicitly excluded gene-splicing bonuses and a direct card shop. Test target proposed: 12 original creature cards; launch target proposed: 30 cards (18 new after test; owner has not specified count). No separate creature-specific currency, food, eggs, pet care, capture purchases, job effects or creature combat; Gene Shards premium packs are a proposed premium economy revision. Cards are collectibles and do not directly generate income, happiness or discounts; owner explicitly allows duplicate copies and exchanging specified sets/groups for rewards. Creature art and cards remain unproduced.

### Approved acquisition methods (2026-12-18)

| Method | Mechanic | Implementation status |
|---|---|---|
| Wildlife surveys | Target eligible species using habitat conditions and timer | Existing draft |
| Daily rewards | Card or pack rewards on selected login milestones | Approved concept; schedule TBD |
| Mystery packs | Spend in-game coins to open random cards; Basic 3 (common/uncommon), Advanced 3 (common/uncommon/rare), Elite 5 (all rarities) are proposed | Approved concept; coin prices, probabilities, unlocks and guarantees TBD |
| Achievements | One-time card or pack rewards for population, construction, profession and other milestones | Approved concept; milestone table TBD |
| City sightings | Occasionally spawn tappable creatures in eligible visible city locations; collect card on tap | Approved concept; frequency, despawn and cooldown TBD |
| Research facility | Periodically produce creature cards from a later-stage facility; propose using an existing approved building such as Bioengineering Institute rather than silently adding a 31st building | Approved concept; facility, timing, stock limit and selection method TBD |
| Limited-time events | Seasonal/special events offer cards and collection sets | Approved concept; event schedules and release phasing TBD |

Excluded: gene-splicing card rewards and direct card shop/rotating purchase of specific cards. Standard gene-splicing outcomes remain professions only. Standard mystery packs are paid with ordinary coins; owner has proposed premium packs purchasable with Gene Shards (see premium revision). Disclose rarity odds before opening. All card sources feed the same duplicate inventory and permanent discovery ledger; each individual reward can be claimed only once. No separate creature-specific currency or purchasable blank clones; Gene Shards proposal above. Existing survey conditions, rarity definitions and exchange sets are not automatically changed; determine access rules for other sources, reward balance and rarity odds during gameplay design. No feature implementation or art has occurred.

### Proposed discovery system: City Wildlife Surveys

- Unlock survey interface after Farm is constructed; accessible from Gallery or Genesis Laboratory, no new required building or land footprint.
- Creature habitats are determined by actual placed city decorations and built structures, with population thresholds. A clue (habitat and requirements) is shown for undiscovered species, not the full creature illustration.
- Eligible surveys are free, one active survey at a time, and use a real-time timer separate from clone generation. Pick a survey target by its clue; on completion receive one card copy and permanently unlock the species in the Gallery if new. Repeat eligible surveys may produce additional copies of the same card (owner-approved duplicates). Deterministic targeted surveys remain the current proposal: no purchase of clues or paid shortcuts. Other approved sources may be randomized, including mystery packs; odds TBD.
- Surveys progress offline and stop when ready to claim. The 10h/70% restriction applies to coin earnings only, not this timer. During active survey keep requirements satisfied; removing a required decoration pauses progress until restored (with clear UI warning). A finished survey remains ready even if its habitat changes. Claim once per completed survey; repeat surveys to acquire duplicate copies. Maintain a nonnegative inventory count per card ID, independently of permanent discovery records. This is a draft, not implemented.
- Creature cards include ID, name, original portrait, habitat, rarity, short lore, discovery condition, discovered date. Rarity reflects progression/requirement difficulty, not probability. Gallery shows silhouettes and unique-species completion, copy counts, filters by habitat/rarity, new unlock markers, set exchange eligibility and a detail page. No gameplay/stat power attached to rarity.

| ID | Creature | Habitat | Rarity | Population | Survey conditions | Timer | Visual concept |
|---|---|---|---|---:|---|---|---|
| C001 | Sprigtail | Garden | Common | 6 | Small Tree ×1 | 5m | tiny squirrel-like creature with a leaf-shaped tail |
| C002 | Petalwing | Garden | Common | 8 | Flower Bed ×2 | 5m | round moth with petal-shaped wings |
| C003 | Pebblepup | Neighborhood | Common | 10 | Park Bench ×1 | 10m | short-legged stone-coated pup |
| C004 | Lantern Finch | Neighborhood | Common | 12 | Street Lamp ×2 | 10m | small bird with a softly glowing throat |
| C005 | Blossom Hopper | Garden | Uncommon | 16 | Sakura Tree ×1 | 20m | rabbit-like creature with petal ears |
| C006 | Aquadot | Wetland | Uncommon | 20 | Fountain ×1 | 30m | little translucent amphibian with dotted markings |
| C007 | Mossback | Garden | Uncommon | 24 | Community Garden ×1 | 30m | moss-shell creature with tiny sprouts |
| C008 | Clockwhisker | Neighborhood | Uncommon | 32 | Park Clock ×1 | 45m | curious clockwork cat-like creature |
| C009 | Mirrorfin | Wetland | Rare | 45 | Reflecting Pool ×1 | 60m | silvery fish with reflective fan fins |
| C010 | Voltglider | Technological | Rare | 70 | Neon Planter ×1 and Power Station built | 90m | tiny gliding creature with luminous patterned membranes |
| C011 | Prismdrake | Technological | Rare | 110 | Levitation Fountain ×1 | 2h | small crystalline dragon-like creature |
| C012 | Auroracrown | Technological | Legendary | 150 | Grand Monument ×1 and Observatory built | 4h | ethereal crowned creature with flowing aurora-like feathers |

Rarity counts: 4 common, 4 uncommon, 3 rare, 1 legendary. All conditions reference the 20 approved decoration types or prior approved building roster; no new mandatory construction. Population, timers and required decoration quantities are provisional and must be tested, especially high-population species. Card art direction proposal: consistent original retro-futuristic pixel style with a clear creature silhouette, landscape/habitat scene and standardized editable rarity/name frame; portrait ratio TBD. No art generation at this stage.

### Card duplicates and set exchanges (owner revision; reward specifics proposed)

- Cards may be duplicated; each claimed survey grants one inventory copy. The first acquisition permanently registers that species; exchanging even the last copy does not erase its discovery or collection completion.
- A set is a named required multiset of card IDs and quantities. Players may redeem only when all required copies are available. Redeeming consumes exactly those copies and grants the specified reward once per transaction. A copy cannot be used across two exchanges.
- Proposed repeatable exchanges, free to redeem, using ordinary coins for rewards; possible Gene Shard exchange rewards are pending approval. No separate collectible currency, no purchased blank clones or generation timer skips under the existing rule. Optional milestone-only exclusive cosmetic rewards may be designed later. Rewards cannot be exchanged back for cards. Persist counts, survey IDs, and rewards atomically in the save to prevent repeated claims.
- Proposed example starter sets (coin amounts illustrative and replaceable after tests):

| Set | Required copies | Survey time from zero | Reward |
|---|---|---|---:|
| Garden Friends | Sprigtail ×2, Petalwing ×2 | 20m | 5,000 coins |
| Neighborhood Watch | Pebblepup ×1, Lantern Finch ×1, Clockwhisker ×1 | 65m | 25,000 coins |
| Garden Wonders | Sprigtail ×1, Petalwing ×1, Blossom Hopper ×1, Mossback ×1 | 60m | 30,000 coins |
| Waterside Wonders | Aquadot ×2, Mirrorfin ×1 | 120m | 100,000 coins |
| Future Wildlife | Voltglider ×1, Prismdrake ×1, Auroracrown ×1 | 450m | 750,000 coins |

These sample rates and set compositions are provisional; ensure rewards do not dominate city income or grant population outside the time-only clone system. Cards may be stockpiled, and multiple sets may overlap, but inventory copies are consumed only for the exchange selected. UI should show available/required quantities and a confirmation when exchanging scarce cards. No direct player-to-player trading or monetization implied.

## 8B. Gallery system — design approved (2026-12-18)

The Gallery is a persistent encyclopedia and collection-management interface available from the city HUD. Portrait-first Android layout, original retro-futuristic pixel style, clear labels and high-contrast UI; 3 primary tabs: Professions, Creatures, Exchanges. Inventory is a filter/view within Creatures (not a fourth competing main tab). Cards and professions are different systems: professions represent reusable genes, while creature cards are consumable inventory copies with a permanent discovery record. Proposed: regular and premium mystery packs accessible from Creatures via dedicated Packs entry, not a direct card shop. Wildlife surveys accessible through Creatures; daily rewards, achievements, research, events and city sightings also feed the unified inventory. No creature reward for gene splicing.

### Professions tab
- Show discovered/total count (test 60 incl. Mayor and Secretary; release 150), category filter, search discovered names, discovered/undiscovered/all filter.
- Portrait tiles show discovered profession name/icon and optional owned clone count. Undiscovered tiles show silhouettes and question marks, not exact recipes; category may be visible as a hint. Stable IDs PG001–PG150; adding content must not invalidate existing saves.
- Detail: name, primary category, original chibi portrait, unlocked recipe (if discovered), clone count, employed/unemployed count, compatible workplaces and their per-slot rates; show building-specific income (not fixed profession salary). Link to Genesis Laboratory to reproduce gene, not directly grant clone or bypass housing/time. Actual assignment belongs to city/building management.
- Starting Mayor and Secretary marked discovered by default; no recipe required; reproducing them uses a ready blank clone. First-discovery persistence independent of clone count; no duplicates in unique profession count.

### Creatures tab
- Show unique discovered/total count and inventory copies as separate numbers. Grid with portrait, name, rarity (color + text), quantity badge and new indicator. Undiscovered entries are silhouettes with habitat clues.
- Filters: All, Discovered, Undiscovered, Owned; rarity, habitat; search discovered names; sort by ID/rarity/quantity. Creature card detail includes original art, name, stable ID, rarity, habitat, lore, discovery date/known conditions, inventory count, eligible exchange recipes. Discovery and acquisition history may be shown if available; don't reveal unavailable future event details.
- Exchanging the last copy leaves species discovered and visible in Gallery, with quantity 0; it simply becomes unavailable for exchanges. Opening packs or receiving sighting/achievement/daily/event/research rewards does not erase earlier discovery.
- Proposed Packs entry displays coin or Gene Shard cost, card count, actual drop probabilities and any guaranteed rarity before confirmation; no direct card shop. Use premium rules only once approved. Survey entry shows target clue, requirements, timer or ready state; acquisition never consumes clone.

### Exchanges tab
- Named sets grouped by Ready, Incomplete, Redeemed history. Each tile shows required creature portraits/IDs, owned/required quantities and reward. Ready state iff inventory meets all required quantities. Overlapping sets compete for the same individual copies.
- Exchange confirmation shows exact cards to consume, remaining counts and guaranteed rewards; allow cancellation without mutation. Revalidate inventory at confirmation; deduct required counts and award reward atomically, then show updated counts and reward. Repeatable sets remain available after redemption; one-off cosmetic rewards (if later approved) marked claimed. No extra currency beyond ordinary coins and proposed Gene Shards. Disable exchange if any count insufficient.
- Gallery progress tracks unique recorded cards, never total duplicates. Optional completion reward proposals deferred for economy balancing.

### Implementation / verification checklist
- Use stable data IDs, a profession discovery set, clone employment/housing records, creature discovery map, per-card nonnegative quantity, survey/reward transaction IDs, explicit exchange recipes and redemption history. Persist balance and inventory atomically with reward grants; prevent replays/double claims. Keep profession and creature data separate; migrate test saves safely to larger release data.
- Test reverse-order gene recipes, starter visibility, category filters, 0-copy discovered state, repeat card grants, overlapping exchanges, failed redemption with insufficient stock, duplicate claim/restart, offline survey return, accessible text/rarity indicators, and portrait layouts on small Android screens.
- This is a design specification / wireframe plan only, not implemented and not playtested. Exact creature roster/count, art, pack odds, reward values, Gene Shards skip/conversion and optional events remain pending. Do not present prototype visuals as final assets.

## 8C. Tutorial and first-session onboarding — approved (2026-12-18)

Goal: teach placement, roads, timer-only clone acquisition, splicing, compatible employment and earnings before presenting optional collection or premium systems. Target 5–10 minutes subject to final timers and player pace. No forced ad, premium spending, or purchased blank clones in tutorial. Make tutorial event-driven rather than requiring exact timed taps; allow returning players to skip guidance, retain progress on exit, allow contextual help. Do not block play on optional decoration/Gallery prompts. Defer repair issues during tutorial (proposed); teach repairs on first organic issue after tutorial.

### Starting city
- 8x8 terrain, 16 movable road tiles, proposed deployable capacity 30. 50,000 ordinary coins. Starter Town Hall, Basic Residence (2 residents), Genesis Laboratory provided free (lab footprint not set). Mayor and Secretary initially assigned to Town Hall, 8 coins/sec; no full occupancy bonus until both additional required slots filled. Road construction locked; existing roads move/reuse without charge. Ensure all starter entrances connect to actual side-midpoint road edges and all buildings are depth sorted. Never bake roads into their sprites.
- Proposed first ready blank appears through normal population-dependent timer; no automatic purchased clone. At population 2–9 normal timer 30s (proposed), ready queue max 3. Final separate splicing duration TBD; do not silently add a tutorial skip or require Gene Shards.

### Guided sequence

| Step | Player action | Rule demonstrated |
|---|---|---|
| 1 | Arrive at city and inspect HUD and Town Hall | 50,000 coins, population 2, 8/s and 2/4 assigned jobs |
| 2 | Pan/zoom, select a road and move it to a highlighted legal edge | 16 pre-existing roads movable; new roads locked; correct front-door connection and autotiling |
| 3 | Place second Basic Residence for 5,000, orient SW or SE and connect entrance using existing road | Capacity rises 2 to 4 on construction completion (30s proposed) |
| 4 | Open Genesis Laboratory; select Mayor + Mayor; use a ready blank and free housing to produce Builder | New profession discovered; free clone acquisition via time, one blank per successful splice, Gallery record |
| 5 | Construct Construction Office for 5,000 on a legal connected 2x1 dirt base | At completion (30s proposed), roads unlock regardless of staffing |
| 6 | Assign Builder to one Construction Office Builder slot | Income increases by 3/s; show exact profession slot, duplicate staffing and partial income |
| 7 | Generate/splice Janitor: Secretary + Secretary; assign Janitor to Town Hall | Population 4, household capacity full, income increases 2/s; show distinct workplace rates |
| 8 | Place third Basic Residence for 5,000; after timer, produce Farmer (Builder + Janitor) and Merchant (Mayor + Secretary) from ready blanks | Housing capacity 6; new professions unlock Farm and General Store; population reaches 6 |
| 9 | Construct Farm (7,500, 1m proposed) and General Store (10,000, 1m proposed); assign Farmer and Merchant respectively | Income increases 4/s and 5/s; Farm unlocks proposed wildlife surveys |
| 10 | Optional: place Flower Bed (500), inspect happiness/discount and Gallery; introduce ongoing goals | 1 happiness, 1.67% discount at 30 capacity; permanent profession discovery; creature cards and optional acquisition introduced later |

No forced extra road purchases in affordability baseline; arrange the 16 existing roads to provide access, choose valid placement locations. Construction Office road unlock is permanent once completed (proposed). If placement fails, show valid cells and do not consume coins or capacity. A player may complete already-satisfied goals if they explore out of order; never charge twice for a tutorial milestone. If changing population counts or discovering a recipe, re-check housing and blank availability before commit. No reward is necessary to afford the outlined path; optional one-time tutorial rewards remain pending.

### Arithmetic feasibility check, not a playtest
Two additional Basic Residences 10,000 + Construction Office 5,000 + Farm 7,500 + General Store 10,000 = 32,500; optional Flower Bed 500 gives gross spend 33,000 and 17,000 starting coins remaining before earned income or discounts. Starting 2 clones + Builder, Janitor, Farmer, Merchant = 6 clones; three residences supply 6 beds. Foundation assigned job income 5 Mayor + 3 Secretary + 3 Builder + 2 Janitor + 4 Farmer + 5 Merchant = 22 coins/sec, no full occupancy bonus/housing upgrades. Occupied capacity after steps: Town Hall 4 + 3 houses 3 + Construction Office 2 + Farm 9 + General Store 1 + Flower Bed 1 = 20, excluding Lab; at proposed capacity 30, up to 10 remain for Lab/other placements. Physical map has 64 cells; above buildings/decor plus 16 roads occupy 36 before Lab. These counts establish budget and nominal capacity feasibility only, not exact spatial placement or road routing; choose and verify starter Lab footprint and 8x8 map separately in Godot. Four new blanks take at least 2 minutes under the proposed 30s early clone timer if acquired sequentially; separate splicing and construction scheduling TBD.

Post-tutorial prompt: encourage players to discover recipes, complete job slots, build larger houses, expand and decorate; introduce maintenance, wildlife surveys, exchange sets and approved card sources when available. Gene Shards not required; teach their use after a natural wait, once premium rules and acquisition are approved. Explain offline income on first return (70%, max 10h), never imply full-rate offline earnings.

## 8D. Economy simulation pass 1 — numerical model (2026-12-18)

Tutorial owner approval recorded. Model runs in-memory arithmetic and a half-minute step model of blank-clone timers; no Godot game or physical placement test. No economic values changed yet. Business rules, legal employment, building unlocks, building construction and actual player purchases are not simultaneously simulated; stage income figures are upper bounds from fully staffing one copy of all buildings up through each stage, with housing Lv.1 and no breakdowns. Population check-in scenarios assume unlimited housing and all available blanks are deployed during 15-minute visits, no separate splicing time, one serial generator, max three ready, timer fixed when generation starts, no premium acceleration, 6 starting deployed clones immediately after tutorial and no ready blanks. Real progress may be slower.

| Stage | Cost of buildings in stage (excludes free starting Town Hall) | Cumulative full income/s | 10h offline at 70% | Cost of next stage |
|---|---:|---:|---:|---:|
| 1 | 57,500 | 153 | 3,855,600 | 365,000 |
| 2 | 365,000 | 435 | 10,962,000 | 2,025,000 |
| 3 | 2,025,000 | 1,134 | 28,576,800 | 10,600,000 |
| 4 | 10,600,000 | 2,685 | 67,662,000 | 69,000,000 |
| 5 | 69,000,000 | 5,520 | 139,104,000 | — |

Full staffing is not guaranteed when first unlocking a stage. Starting income 8/s yields 201,600 coins over 10 offline hours; after tutorial 22/s yields 554,400. Stage 1 maximum overnight income is 10.56× the whole Stage 2 purchase price; Stage 2 night is 5.41× Stage 3; Stage 3 night is 2.70× Stage 4; Stage 4 night is 0.98× Stage 5. Coin inflation is a likely early/mid-game risk; population and capacity are the true constraints. Avoid blindly increasing all prices because unlock thresholds are earlier than complete staffing. Compare actual income/expenses over sessions in Godot or a dedicated stateful simulator; try Stage 2/3 price multipliers only if progression is too cheap. Preserve approved 70% and 10h offline settings.

| Target population | Continuous theoretical minimum from 2 (minutes) | One 15-min visit/day from 6 (days) | Two visits/day (days) | Four visits/day (days) |
|---|---:|---:|---:|---:|
| 10 | 4 | 0 | 0 | 0 |
| 30 | 34 | 1.01 | 0.51 | 0.26 |
| 60 | 234 | 8 | 4 | 2 |
| 100 | 759 | 20 | 10 | 5 |
| 150 | 2259 | 36 | 18 | 9 |
| 193 | 4194 | 51 | 25.5 | 12.75 |
| 250 | 7509 | 70 | 35 | 17.5 |

At population 150: 37h39m theoretical continuous minimum from 2; after tutorial 36 days with one 15-minute daily visit, 18 days with two, 9 days with four. At 250: 70/35/17.5 days in those check-in patterns. These are theoretical optimistic projections, not retention predictions; three-ready cap dominates casual pace. Keep time-only acquisition unless owner explicitly chooses otherwise; reconsider high population gates or timer bands after observing tests, especially Tier 3 housing unlocks. Avoid requiring a premium skip in progression.

Additional arithmetic checks:
- Tutorial 17,000 coins remaining before accrued income, 22/s at end; old unapproved first expansion 150,000 would take ~101 minutes of online earnings with no other spending. Trial recommendation 25,000 first expansion, ~6.1 minutes under same assumptions; retain +10 capacity. Proposed growth factor 1.25 per purchase as a candidate (not adopted). At 30 capacity, tutorial uses 20 tiles excluding Lab; reserve enough to avoid placement deadlock, test actual 8x8 layout and Lab footprint. All 30 functional buildings require 141 deployable tiles before housing, lab and decor; 193 total slots need at least 49 one-tile Tier 3 residences if unlocked, or 97 basic 2-bed houses if using only those. Expansion is material.
- Basic Residence with 2 employed residents: Lv.2 upgrade 3,000 and +2/sec pays back in 25 online minutes (35.7 minutes at 70%); marginal Lv.8 192,000/+2/sec = 26.67 online hours; cumulative Lv.8 381,000/+14/sec = 7.56 hours (before occupancy multiplier). Full occupancy multiplies housing bonus by 1.5 under draft formula. Early upgrades may be strong but compete with housing/expansion. Preserve values until session-based balancing.
- Full Town Hall issue costs 120 plus minimum 60s income loss 585 (19.5/s healthy rate) = 705 coins; fully staffed Spaceport repair fee 400,000 plus 18,225 minimum downtime loss = 418,225. Recovery from these costs is ~36s and 11.5m of healthy income, respectively. Waiting longer before repair creates additional lost income; issues should remain infrequent and disabled offline as proposed.
- Happiness 20 at capacity 50 = 20%; after expansion to 60 = 16.67%. One cheap Flower Bed at 30 capacity gives 1.67%; buying it at 500 pays back after ~30,000 in eligible spending at current capacity. Test decoration opportunity cost and expansion pricing jointly; no free coin loops. Set rewards/card packs can be optional coin sinks/rewards; premium shard pricing/odds and conversion remain TBD.

Next: owner review of first expansion trial and whether the timer curve is acceptable; implement a more complete scenario/placement model or playable Godot prototype. All numerical findings are model outputs, not gameplay verification. No price or timer changes committed in this pass.

## 9. Progress tracker and next work

| Milestone | State |
|---|---|
| Grid, roads and base standards | Approved; 11 road and 28 base sprites tracked; composited tests reported, Godot validation pending |
| Three traditional house concepts | Approved and tracked; final directional exports pending |
| Profession categories and roster | 60 test roster; public release targets 150 total; 90 additional jobs pending, assuming starters count |
| Starter professions | Approved Mayor and Secretary |
| Gene recipes | 58/58 unique recipes and all 60 reachable; owner approved proceeding, gameplay testing pending |
| Housing | Approved 10 footprints/capacities, Lv.1–8 and resale rules; seven later-tier designs now specified; final artwork pending |
| Core economy and maintenance | Owner-defined mechanics; proposed prices/timers, not simulated |
| 30 functional buildings | All 30 design-approved; 193 exact slots, rates and issue types documented; balance testing pending |
| 20+ decorations | 20 designs approved; prices and happiness provisional pending balance testing; artwork pending |
| Creature collection and Gallery | Seven acquisition methods, duplicates and set exchanges approved; Gallery design accepted; 12 test creature concepts and rewards/odds/implementation pending |
| Tutorial | Owner approved; arithmetic feasibility verified; spatial and timer playtest pending |
| Economy balancing and implementation | First numerical pass complete; foundation prototype implements core online income and timers for six buildings; remaining gameplay and balance testing pending |
| Godot/Android build and testing | Foundation prototype runs under Godot 4.8; 51 automated checks passed; Android/UI visual testing and full implementation pending |

Asset production requirement after planning: 20 house directional sprites (10 designs, including 3 traditional concepts already approved), 60 functional building sprites (30 designs), 2 proposed Laboratory sprites = 82 directional structure sprites across 41 designs; special ∧ base, 20+ decorations, 60 test clone character designs; 150 planned for public release, creatures/cards, reusable UI overlays/icons, sound/audio. No need to generate eight separate sprites per house upgrade. Preserve original art.

### Immediate next milestone: visually test foundation prototype and expand core implementation
1. Review numerical economy pass and trial first expansion price; confirm Lab footprint, splicing duration and premium skip boundaries; remaining creature details stay open.
2. Verify precise starting map layout and road access, then test the tutorial with final timers and road pricing.
3. Extend first numerical pass into stateful in-game or dedicated simulation; test actual early/mid/late purchases, staffing, offline behavior, upgrades, repairs, expansion discounts and deadlocks; finalize balance in centralized configuration.
4. Produce final assets only after design approvals; then Godot core architecture, map/road autotiling and depth sorting, building placement, timers, income, housing, save/load, UI and Android performance testing with the 60-profession build.
5. After test balance is validated, expand to 150 professions for public release: 90 additional original professions, recipes, compatible exact employment slots (new/revised buildings only with approval), character art, Gallery entries and regression tests. Rebalance the larger content set before publication.
6. Update this handoff and commit at each completed milestone.

## 10. Milestone log (append chronological entries)

- **2026-12-17 — Original asset and geometry baseline:** existing commit 8a69dfb0073c85b6ba4639465cd4d7d5196ab0b5 documents standards; commit 3426d7b0e5cddacfc7d9a78dc6bc5d2d0bee0e95 adds 11 roads, 28 base sprites, 3 approved house concepts, manifests and progress documentation. Earlier baseline reports PNG hash/seam checks; no Godot tests.
- **2026-12-18 — Gameplay design consolidation:** capture the approved profession roster/categories, Mayor+Secretary, time-only clones, initial roads, 50,000 starting coins, workplace-specific income, duplicate restriction, 10 residential designs, upgrade/resale rules, 70%/10h offline income, maintenance and capacity-scaled happiness. Preserve provisional building and recipe tables and unresolved decisions. New file docs/PROJECT_HANDOFF.md only; prior files unchanged. No code or artwork created, no playtest performed. Next: finalize 30 functional buildings and exact income rates, starting with six foundation buildings.

- **2026-12-18 — Stage 1 Town Foundation approved:** six functional buildings, 24 exact job slots, per-slot rates, applicable maintenance issues/repair fees, Construction Office road unlock and unique Town Hall. Arithmetic totals checked (102/s base, 153/s fully staffed; no housing bonus). No gameplay code, PNGs, or other files changed. Next: Stage 2 Community Development buildings 07–12; full economy simulation pending.

- **2026-12-18 — All five functional-building stages design-approved:** owner approved Stage 2 and delegated Stage 3–5 completion. Added all remaining 24 buildings' rates, issues, fees and duplicate unlock decision to this document. Programmatic arithmetic/coverage checks: 30 buildings, 193 exact slots, 60/60 roster jobs employed somewhere, maximum 10 workers/building, max base 50/s, 3,680/s base and 5,520/s at full staffing. No artwork or gameplay implementation changed; no gameplay tests yet. All numerical values are adjustable after simulation. Next milestone: gene recipes (two conflicts and discoverable count).

- **2026-12-18 — Test vs public release scope revised:** owner specified 60 professions through testing and 150 at publication. Working assumption is that the two starters count toward both totals (58/148 discoveries); new content expansion is 90 jobs. Existing test roster and approved functional buildings unchanged. Plan data-driven expansion, recipes, employment, character assets and Gallery coverage after testing. No code/assets modified.

- **2026-12-18 — Gene recipe graph validated:** repaired PG031 Accountant (Cashier+Cashier) and PG034 Electrician (Mechanic+Factory Worker); preserved all other 56 combinations. Programmatic check of 58 unordered pairs, unique outputs, 60/60 roster reachability from starters, topological order and absence of self-dependencies; max dependency depth 12. No artwork/game code modified and no gameplay playtest. Validated candidate awaits owner approval; next design phase is decorations and happiness.

- **2026-12-18 — Gene phase accepted; decoration roster drafted:** owner confirmed proceeding to decorations. Documented 20 proposed decorations with footprints, materials, prices, unlock thresholds, happiness and concepts. Happiness rules retained; artwork and gameplay tests pending. No code or assets modified. Next: approve decoration roster, then design creature collection.

- **2026-12-18 — Decoration phase accepted; creature discovery drafted:** owner confirmed proceeding to creatures. All 20 decorations documented as approved, numbers adjustable. Proposed optional habitat-based deterministic surveys, 12 test/30 launch cards, unique collection without extra currency or economy effects; roster and timers awaiting approval. No code or artwork modified. Next: review creature collection and design Gallery.

- **2026-12-18 — Creature collection revision:** owner requires duplicate card copies and exchanging specific sets/groups for rewards. Updated collection/inventory separation and repeat-survey proposal; sample exchange sets and coin rewards documented for review, not approved or tested. No code/assets modified.

- **2026-12-18 — Creature card acquisition methods selected:** owner approved wildlife surveys, daily rewards, mystery packs, achievements, city sightings, research facility and limited-time events. Explicitly excluded gene-splicing card bonuses and direct card shop. Existing coin-only economy and duplicate-card set exchanges retained. Details and balance pending; no code/art modified.

- **2026-12-18 — Premium currency named:** owner selected Gene Shards, replacing the suggested Gene Credits name. Recorded requested uses and provisional details requiring approval (splicing/construction skip behavior, expansion discount stacking, premium packs and coin conversion); previous time-only blank clone acquisition remains unchanged pending explicit decision. No code/assets modified.

- **2026-12-18 — Gallery design drafted:** three-tab portrait Gallery spec (Professions, Creatures with inventory/pack/survey entries, Exchanges), discovery versus inventory separation, stable IDs, filters, detail views, safe reward transactions and save/validation checklist. Owner review pending; no game UI, artwork or code implemented. Only this handoff updated. Next: tutorial and economy simulation.

- **2026-12-18 — Gallery accepted; first-session tutorial drafted:** owner approved moving on to player onboarding. Documented ten-step optional-guidance sequence with approved road, housing, clone, job and progression rules. Arithmetic feasibility: 33,000 total proposed spend including flower bed, 17,000 coins remaining before income, 6 beds/6 clones, 22/s income, 20 deployable tiles before Lab. Lab footprint, exact 8x8 routing and timings not tested. No code, UI or artwork modified. Next: review tutorial and economy simulation.

- **2026-12-18 — Tutorial approved and economy model pass 1 completed:** owner approved tutorial. Ran programmatic stage income/cost arithmetic and half-minute timer/check-in simulation. Documented potential early coin inflation, storage-limited population pacing, first expansion affordability, housing payback and repair cost examples. Proposed 25,000 first expansion as a trial; no prices changed, no Godot tests or artwork/code modified. Next: review balancing findings and build/test playable foundation.

## 11. Foundation prototype v0.1 — implemented and headless-tested

Location: `prototype/project.godot` (standalone Godot 4.8 project); read `prototype/README.md` for controls. Source: `city_model.gd`, `main.gd`, `main.tscn`, `data/recipes.json`, `test_city.gd`. Uses 15 byte-identical copies of approved PNGs (11 roads, standard 1x1 base tiles for 4 materials), checked against original Git blob SHAs. Original `assets/` files untouched. 8x8 isometric grid with 16 starting roads, back-to-front depth ordering, 16 directional mask combinations; 11 approved road sprites and provisional runtime-clipped single ends, default isolated road is straight. Temporary colored footprint/door markers are not approved building artwork. Includes SW/SE placement, road entrance checks, move roads free, new road gate on Construction Office completion, all 58 recipes, 3-ready timer, housing caps, six foundation building construction, exact job assignment, online income/occupancy, trial capacity expansion, reset and test speed. Genesis Lab provisional 2x2; trial new road 250 coins, first expansion 25,000 ×1.25, fixed physical grid (cap alone expands). No saving/offline, happiness, upgrades, maintenance, card acquisition/Gallery, premium currency, full tutorial UI, later-stage workplaces/duplicate support or Android touch implementation yet. Do not assume prototype config equals final values.

Validation: Godot 4.8 headless editor import and main scene startup passed; `godot --headless --path prototype --script res://test_city.gd` produced 51 passed/0 failed, including actual model sequence: 16 roads, starter entrances, 8/s starting rate, road movement/gate, successful construction and splicing, compatible workers, six residents and income 22/s with 23 occupied cells incl lab, three-ready limit, invalid/full-housing preservation of blank, all 16 road masks, all 60 genes reachable, 50% occupancy. No visual display or Android testing performed. Next: open prototype on display, verify road seams and depth visually, test UI interaction/portrait touch, save/load, physical terrain expansion and offline earnings, then remaining core systems. Keep this separate until owner approves full integration.

- **2026-12-18 — Foundation prototype v0.1:** implemented initial test project as new `prototype/` files. 51 automated Godot checks pass; original approved assets preserved. Only handoff documentation modified outside prototype. Full visual/UI, Android and economy testing remain pending.

## 12. Portrait UI foundation v0.2 — implemented and headless-tested

**2026-12-18 — Owner-directed UI milestone.** The standalone prototype now uses a 540×960 logical viewport (9:16 portrait, aspect preserved). Empty grass cells draw diamond grid outlines; approved tile source PNGs and depth sorting are unchanged. Tapping an empty cell opens a contextual construction sheet with all seven existing prototype options (six building types plus road), valid/invalid footprint preview, SW/SE rotation, and confirmation. Existing buildings and roads open their own contextual actions. The previous permanent build sidebar is removed.

Header: first row Shards (left), discovered/total professions (center, 60 test professions), coins (right); second row happiness/current maximum (left, maximum = 40% of capacity) and used/current maximum deployable tiles (right). Upper-left Shop, Daily Rewards and Gallery icons open respective panels below the header. Gallery lists known professions; creature cards and exchanges remain unimplemented. Shop and Daily Rewards are explicit placeholders; Gene Shards and happiness remain zero placeholders until their models are built. Tile capacity remains an expansion entry point. Mouse drag / mouse-emulated single-finger pan, wheel and +/- zoom provided; Android device behavior not verified.

Validation: `test_ui.gd` 20 passed/0 failed, checking viewport, header values and order, shortcut icons, contextual menus, placement preview/confirmation and invalid blocking, lab controls, road movement, and panel bounds. Existing `test_city.gd` remains 51 passed/0 failed; headless main-scene startup passed. No on-display visual review or Android touch-device test was available. No source artwork, recipes, or city model modified. Next: review actual portrait layout on a display/device and iterate styling; then save/load, offline generation, terrain expansion, and remaining systems.

- **2026-12-18 — Header shortcut styling revision:** Owner requires Shop, Daily Rewards and Gallery aligned horizontally at the upper-left directly below the second resource row, without any visible enclosing container or button background. Implemented direct overlay icon-and-label buttons with transparent style boxes in all states, retaining 44px minimum touch height and existing panel actions. 22 UI checks and 51 gameplay checks passed (including no background/container and horizontal layout assertions); visual and Android testing remain pending. No gameplay, art or resource-header changes.

- **2026-12-18 — Shortcut orientation correction:** Owner clarified that the Shop, Daily Rewards and Gallery icons must stack vertically, not horizontally, directly under the header at the upper-left. Direct transparent buttons retained with no enclosing container, backgrounds or borders; clone status shifted right to avoid overlap. Supersedes the preceding horizontal layout. 23 UI checks and 51 gameplay checks passed; visual and Android testing remain pending. No art, header resource order, or gameplay changes.

- **2026-12-18 — Icon-only shortcuts:** Owner requested no text names on the upper-left Shop, Daily Rewards and Gallery shortcuts. Removed visible labels and tooltips; kept accessibility names, centered icons, 44×44 minimum hit areas, vertical ordering, transparent styling and existing actions. 24 UI checks and 51 gameplay checks passed. Visual/device testing pending. No other UI or gameplay modifications.

## 13. Construction selector v0.3 — implemented and headless-tested

**2026-12-18:** Owner approved icon-only vertical shortcuts and proceeding to construction UI. Tapping an empty outlined cell now opens a portrait bottom sheet with fixed All, Housing, Workplaces and Roads category tabs and scrollable two-column cards. The existing seven prototype options are shown (Basic Residence, five workplaces, New road), with coin price, oriented footprint, resident capacity where applicable, and live placement/unlock status. Locked options remain inspectable but cannot be purchased. Preview shows the exact cost, tile use, construction seconds and SW/SE door orientation (roads show zero deployable capacity use); placement can be rotated or relocated, confirmed only when valid, and Back preserves the selected category. Existing profession, population, duplicate, price, capacity, road connection and road gate checks remain authoritative; no changes to city model, original artwork, prices, or progression. No invented structure thumbnail artwork; the selector uses text cards pending final individual sprites. Decorations and future buildings are not yet playable and do not appear. Approved header and icon-only vertical shortcuts unchanged.

Validation: 34 UI checks and original 51 gameplay checks passed in Godot 4.8 headless mode, including filter membership, card details, real locked states, blocked purchases, preview details, category retention, viewport bounds and earlier UI behavior. Scene startup passed. Actual display and mobile touch remain untested. Next: visually review selector on portrait screen/device, then refine construction placement and building-specific menus as directed by owner.

## 14. Catalog and blueprint placement v0.4 — implemented and headless-tested

**2026-12-18 — Owner-directed construction flow revision (supersedes section 13's categories and preview sheet).** Exactly Residential, Workplaces, Terrain, Decorations; no All tab. Residential opens first. Catalog choices are enabled only if unlocked and currently affordable, independent of the initial tile's geometry. Interpreted the owner's ambiguous "Unlocked items are only silhouette" as **locked** items show silhouette only; unlocked but insufficient-coin cards are visibly darkened and disabled. Locked silhouettes are generic UI graphics, not final building art.

Selecting an available structure closes the catalog without spending, shows a translucent footprint blueprint, and lets the player tap the intended tile. Once tapped, rotate, check and X icon buttons appear above the footprint (clamped into the safe viewport); X is available even before tapping. Rotate genuinely changes SW/SE footprint and door configuration; check is enabled only when the authoritative city model permits placement. Retapping relocates the blueprint, dragging pans, and confirming spends once and returns to the map. Cancel exits with no spend or construction. Existing approved road/base artwork and header shortcuts unchanged.

Terrain category: Grass, Plains and Road. Terrain selection closes the catalog and shows only an X action; each valid tap places the active terrain and the mode continues until canceled. Grass/plains are free and use zero deployable capacity (provisional cost and Plains visual using existing approved dirt tile); roads retain the trial 250 coin cost and existing Construction Office unlock, auto connect and recheck balance on each tap. New sparse terrain ground state supports plains and restoring grass. Painting is restricted to empty non-road cells to protect structures and current road connections; no accidental overwrite or double charging. Decorations tab is present but contains no purchasable items pending implementation. No new artwork or unapproved prices for buildings.

Validation: Godot 4.8 startup passed; 43 UI tests and 58 model tests passed (101 total). Checks include exact categories, silhouettes and coin gating, closed catalog before placement, three action icons, retarget and rotation, invalid placement revalidation, no-cost cancel, one-time confirmation, continuous terrain, road affordability, capacity exclusion and protective rules. Phone/display rendering and touch behavior still need manual review. Next: owner review of blueprint and continuous terrain interactions, then building management.

## 15. Residential management v0.5 — implemented and headless-tested

**2026-12-18:** Owner approved moving from construction to residential management. Tapping a Basic Residence opens its own panel: level 1–8, occupied/max beds, per-employed-resident income bonus, actual occupants' professions/workplaces, vacant bed count, next upgrade price, demolition or sale action. Construction-in-progress and max-level/insufficient-coin actions are blocked; completed house labels include a small level indicator without altering artwork. Only Basic Residence is currently playable; additional approved housing tiers and actual structure sprites remain future work.

Model: starter clones have assigned homes; successful splicing/reproduction atomically assigns a vacant bed in a completed house, preserving existing time-only acquisition and population limits. Upgrade prices use prior proposed Basic series 3,000/6,000/12,000/24,000/48,000/96,000/192,000 (trial, unbalanced). Each level adds +1 coin/sec per employed occupant; level 8 = +7. Housing bonuses add to workplace base rates before full-occupancy ×1.5, as previously documented. Unemployed residents generate no bonus. Upgrades are immediate and cumulative actual spend tracked. Lv.1 demolition yields zero; Lv.2+ sale refunds 50% of recorded upgrade spend, excludes purchase price. Explicit confirmation, auto-relocation to other finished vacant beds (implementation choice based on prior relocation safety proposal), and blocking removal if insufficient beds. Employment is preserved, references remapped after array removal, capacity released, no clone or coin loss from cancellation. No existing prices, approved art, header/placement flows changed. Maintenance, offline, stable persistent IDs/save/load and later housing tiers still pending.

Validation: 51 UI checks and 80 model checks passed (131 total); includes real occupants, upgrades to all seven levels, insufficient coins, income with employment and full occupancy, actual spending/refund, relocation, later building index integrity, zero-refund demolition, protected last residence, sale confirmation/cancel and panel bounds. Headless startup passed; device rendering/touch and economy balance remain untested. Next: workplace management UI with job slots and precise worker assignment, then the laboratory.

## 16. Residential grid and six-passenger Shuttle v0.6 — implemented and headless-tested

**2026-12-18 — Owner revision overrides section 15's automatic relocation behavior.** Residential panel now has a centered house name, level at the upper-right, close control at the upper-left, and three-column fixed-size tenant cards in a five-row reservation (15 boxes fit). Only actual housing capacity is shown as occupied/vacant boxes; no fictitious beds. Each resident card shows profession/workplace with temporary generic person icon (final portraits not created). Upgrade and demolish/sell controls are in a separate section below the tenant grid. Residential panel expands vertically while other UI sheets retain their previous layout. Header resources and approved icon shortcuts unchanged.

Houses cannot be demolished or sold with even one tenant, regardless of alternative vacant housing. Click individual tenant to explicitly select another completed residence with vacancy or the six-passenger Shuttle. Direct moves preserve employment; boarding the Shuttle releases the assigned job and stops work/income (also excludes player assignment and occupancy bonus calculations). Passengers can be rehoused, then assigned to work manually; job release is the provisional implementation choice rather than reserving a job during transit. Shuttle is accessible through the map status button even if all residences are removed; six seats shown with occupied/vacant slots. No seventh passenger, no boarding fees, no moving into full/incomplete homes. Shuttle is temporary storage, not housing or extra clone spawn capacity; existing total-population-versus-housing limit remains. Removal confirmation revalidates vacancy and retains existing level-1 zero refund/level-2+ half actual upgrade spending rules. No automatic relocation, no clone deletion, no art changes. Only Basic Residence available in prototype, no physical shuttle art or travel timer yet.

Validation: 58 UI and 97 model checks passed (155 total). Includes actual centered name/right-aligned level, synthetic 15-card layout fitting above action buttons, explicit transfers, direct-move employment preservation, occupied removal gate even with spare beds, six-seat capacity, seventh rejection, no working or earnings in Shuttle, successful rehousing and later manual assignment, zero-housing shuttle access, refund and index remapping. Godot headless startup passed. Display/device testing still pending; final portrait assets and later housing tiers remain unimplemented.

## 17. Residential move controls and shuttle drag tray v0.7 — implemented and tested

**2026-12-18 — Owner clarification:** The two move icons belong in the residential action section with Upgrade and Demolish/Sell, not on individual tenant boxes. Implemented next to Upgrade, with Demolish/Sell immediately below; labels and 15-box reserved three-column layout retained. Tap a tenant box to select one resident and press move-house icon. Residential panel closes, every other completed house with at least one vacancy is outlined and labeled on the map with vacant bed count. Tap that house or its label to transfer the selected resident, preserving employment; full, incomplete, nonresidential and source houses are excluded. Invalid taps do not end relocation. X cancels and restores source residence or shuttle tray. One tenant per map transfer (implementation choice).

The Shuttle icon in the same action section opens a six-seat tray animated from the right, positioned above the house panel to keep all tenant cards reachable. Native Godot drag-forwarding permits tenants to be dragged from individual boxes directly to vacant shuttle seats. Exact seat stored and occupied seats rejected atomically; boarded passenger loses the existing job per v0.6 rule, cannot work/earn, and remains in the seat until rehoused. Tray stays open across boarding and its X closes only the tray. Map Shuttle status button also opens this tray; tapping an occupied seat enters the same map vacancy selection to rehouse the passenger. Previous separate tenant destination list removed. Zero refund at Lv.1, 50% upgrade spending at Lv.2+, occupied removal prohibition, six-passenger cap, construction and header rules unchanged. Generic tenant icons remain placeholders.

Validation: Godot 4.8 startup passed; 69 UI and 100 model tests passed (169 total), including actual Godot GUI mouse event drag start and targeted seat drop using a 540×960 headless viewport, eligible-house labels, invalid relocation rejection, exact seat collision checks, tray animation and X, 15-card bounds, employment and sale safety. Android touch/device display not yet tested.

- **2026-12-18 — Residential compact popup v0.8:** Owner requested housing windows not occupy the entire screen width, with city map visible in the background. Residential management and sale/demolition confirmation now use centered 400px-wide floating popups on the 540×960 logical view (70px side margins; no dimming/fullscreen backdrop). Management height adapts to actual bed rows, 304px for one row through 560px for five rows; fixed 110×58 minimum tenant cells preserve three columns and room for 15 tenants. Close, centered house name, upper-right level, and lower action-section upgrade/relocation/shuttle/sale controls retained. Shuttle tray still slides in from right above the popup; drag/drop remains functional. Other panels retain their original widths. 71 UI + 100 model checks passed (171 total), including small popup bounds, full 15-card layout, compact confirmation, restored normal-panel width and actual GUI drag/drop. Headless startup passed; physical display/Android touch still pending. No gameplay or artwork changes.

## 18. Tenant details and naming v0.9 — implemented and headless-tested

**2026-12-18 — Owner-directed tenant detail:** tapping an occupied residential card now opens a smaller centered overlay above the housing popup, displaying tenant portrait area (generic UI person icon pending original chibi profession/clone portraits), generated personal name with pencil edit icon, actual job and previously approved profession category, current workplace, base coins/sec with combined (+n) and separate home/full-staff bonuses, and Back. Back dismisses only the detail and retains tenant selection for the house move icon; existing drag-to-shuttle and move actions remain intact. Resident cards show personal name and profession; no extra artwork generated.

New names are randomly generated from a first/last-name pool on successful clone generation (including both starting clones); names remain attached to clone records while moving, working and using shuttle. Names may repeat naturally. User explicitly selected **Civil Registry (new proposed building)** as personal name-edit unlock. Renaming is free after Civil Registry completes, then permanently unlocked within the in-memory city; name validation trims whitespace, requires 1–32 single-line characters. The gate and UI are implemented and tested with simulated Registry completion; Civil Registry itself is not buildable until its footprint, cost, profession slots, timing and asset are specified and implemented. No invented building economics.

Added data/profession_categories.json containing all 60 exact approved profession/category associations from the handoff. Refactored actual income calculation to share per-clone earnings breakdown: workplace-specific base + housing level bonus, then full staffing ×1.5 on that subtotal; UI displays the additive amount and components. No housing bonus when unemployed or in the shuttle; no income from disconnected/unfinished workplaces. No economy rates modified. No maintenance/offline/save systems added; names are in-memory pending persistence implementation.

Validation: 79 UI + 111 model checks passed (190 total); all 60 categories, generated names, locked/unlocked validation, permanent completion gate, actual wage breakdown including full staffing and housing, shuttle work exclusion, popup bounds, Back, individual names surviving relocation, earlier real GUI drag/drop, and earlier construction/economy tests. Godot 4.8 headless startup passed. Mobile/visual testing and final portraits remain pending. Next: Civil Registry specification/integration and workplace management UI, as directed by owner.

- **2026-12-18 — Landscape tenant overlay v0.10:** Owner requested landscape detail window at the same width as residential popup, with everything behind lightly darkened. Detail panel now centered at 400px wide × 270px high (320px high while editing), left portrait placeholder and right name/edit, profession/category, workplace and per-second income details, Back below. Modal black dimmer at 30% opacity covers full 540×960 viewport behind detail; it dims map, housing, shuttle and other controls, intercepts background pointer input, disappears on Back or closure, and preserves selected tenant. No change to house popup, naming gate, economics, artwork or move/shuttle behavior. 81 UI + 111 model checks passed (192 total), including same width/landscape bounds, actual modal background-click interception, clearing dimmer, editing layout, and previous drag/drop. Headless startup verified; physical Android display and touch still pending.

## Milestone — prototype v0.11: workplace management, employment vacancies and timed work sessions (2026-12-18)

### User-approved rules and this implementation
- Workplace popup uses the same 400px width as residential in the 540×960 reference canvas, adapts height to staff slot count, with live coin/s at left, centered building name, gold full-staff bonus indicator at right (gray otherwise), exact profession-specific slot rows, silhouette for empty slots, and rotate/sell actions at bottom. Occupied rows have transfer and resign actions; vacancy rows can select an eligible unemployed resident. Genesis Lab keeps its distinct splicing controls.
- Tenant detail displays employment status and a Find Vacancy button. Both this button and the workplace transfer action open the shared matching workplace list. List all built workplaces that require that profession, including current/full/unfinished destinations with disabled actions and reasons. Show capacity and base per-second job income. Unemployed residents may Apply; employed residents may Transfer. A failed transfer must leave the original assignment intact; a successful transfer vacates the previous slot immediately and recalculates the affected buildings' staffing and revenue. Shuttle occupants cannot work. Resigning leaves the resident in their home, available for another job.
- Workplace sale requires all staff to resign/transfer, completed construction, and refunds 50% of the actual construction cost paid. Protect the starting Town Hall and Genesis Lab. Rotation validates footprint and road access; do not mirror artwork.
- Each staffed, completed and road-connected workplace has a finite work session. On expiry it generates nothing until the player taps to restart it; no automatic renewal or premature reset. Starter/basics generally 1–15 minutes, rare later types up to 3 hours, as delegated by user. Trial values: Town Hall 5m, Construction Office 3m, Farm 15m, General Store 8m, Workshop 10m, Bakery 12m; the central WORK_SECONDS table includes planned types, up to 180m for Spaceport. Values are provisional for balance testing.
- Offline earnings retain the 70% rate but stop at each workplace's remaining work-session duration; the old independent 10-hour cap no longer governs. Model advance_offline(elapsed) calculates this and updates timers, with no automatic restart. Persistent save/load timestamps and offline reward settlement remain pending.

### Verification and remaining work
- Godot 4.8: 129 gameplay checks and 100 UI checks passed; headless main scene launches cleanly. Checks cover exact timer boundary, offline stopping independently, staffing bonus, vacancies, application, atomic transfer, resignation, sale, rotation, popup size/header/slots and interaction.
- Placeholder profession silhouettes remain until character art is supplied. Physical Android/touch and visual device QA remain pending. No original art or unrelated repository files modified.
- Changed prototype/main.gd, city_model.gd, test_ui.gd, test_city.gd, README.md; this handoff is append-only.

## Milestone — prototype v0.12: Genesis Lab / clone splicing (2026-12-18)

- Implemented the next owner-approved UI milestone. Centered 400px-wide Genesis Lab popup in 540×960 portrait canvas; three individually labeled Ready/Growing/Empty slots, next blank countdown, housing occupancy and discovered profession counter. Generation pauses at three ready blanks; Genesis Lab map label shows live ready count. 
- Separate Splice and Reproduce tabs. Two discovered reusable profession genes can be selected in either order (including identical inputs); preview a valid new recipe as ??? without leaking the profession name, display known result names, reject incompatible combinations. Reproduce directly selects any known profession, including the two starters. All 58 original recipes and 60 test professions retained; no data edits. 
- A successful action consumes exactly one ready blank, creates a randomly named unemployed resident in available completed housing, and reveals the profession on first discovery; subsequent clones do not increase unique discovery count. Invalid/locked combinations, no ready blank, no housing and cancellation consume nothing. No donor clone is consumed, no coins spent, and no paid blank acquisition. Update the gene selectors on discovery. Generation resumes after consuming from full storage using the updated population tier; already-running intervals are not reset.
- Implementation decision: preserve existing immediate splice from ready blank, no second processing timer. The separately proposed Gene Shard splicing skip awaits rules for a distinct processing timer; do not allow paid blank generation without explicit owner decision. Offline generation/save and persistence remain pending.
- Verification: Godot 4.8 headless main scene launch, 143 gameplay and 115 UI checks passed (258 total, zero failures). Includes hidden results, storage pause/resume, 9→10 clone population timer threshold, duplicate reproduction, invalid attempts, housing gates, countdown formats, UI bounds and existing regression checks. Real device rendering/touch and final character/lab art not yet verified. Existing approved assets untouched.
- Changed only prototype/main.gd, city_model.gd, test_ui.gd, test_city.gd, README.md and appended this handoff.

## Milestone — prototype v0.13: Genesis Lab two-step UI (2026-12-18)

Owner revision: tapping Genesis Lab must show only its three clone slots; open the splicing table only when a ready clone is tapped. Implemented a compact centered 400px-wide three-slot popup. Growing slot shows its countdown in the slot; growing/empty slots are disabled. The separate Splicing Table retains the original Splice and Reproduce tabs, housing gate and recipe previews. Back returns to the slots without consuming a clone; Close returns to the map. Successful splice/reproduction consumes one blank and returns to the slots with updated ready states and result toast. This return-to-slots behavior is an implementation choice to avoid accidental repeat generation. Invalid attempts remain on table and do not spend a blank; guarded callbacks reject stale actions without a selected ready clone. No changes to core gameplay model, art, prices, recipes, timers or prior files beyond the UI, its tests, README and this append-only handoff.

Godot 4.8: 143 gameplay checks and 121 UI checks passed, 264 total, no failures; headless main launch succeeded. Real-device visuals/touch and final artwork remain pending.

## Milestone — prototype v0.14: category-first splicing and recipe hints (2026-12-18)

Owner revision: splice material boxes show categories first; tapping a category replaces its contents with that category's professions in the same box. Highlight categories/professions with available formulas based on currently discovered professions, and darken unavailable entries.

- Both gene boxes start unselected with all 17 existing categories in independently scrollable columns. Tapping opens the discovered professions in that same box (no unknown profession names), Back returns to categories and clears that gene. Tap the selected gene to change it.
- Bright green indicates at least one valid recipe with both ingredients discovered; if the other gene is selected, narrow availability to that exact partner. A category is bright if any of its discovered professions is compatible. Dim categories/professions remain browsable, but invalid combinations cannot confirm. Newly discovered genes expand availability automatically. Reusable same-gene recipes supported. No unknown result names exposed.
- Implementation interpretation: valid formulas include already-discovered outcomes as well as new discoveries; hint availability concerns gene knowledge/recipe compatibility, independent of ready blank and housing. Existing mystery-result and production validation remain. Reproduction tab unchanged, lab retains the three-slot-first flow. No changes to existing recipes, categories, artwork, economy, or timers.

Verification: 149 gameplay and 131 UI checks passed (280 total, zero failures); headless launch succeeded. Tests include category-first hierarchy, same-box navigation, dark empty categories, new discovery, exact-partner filters, clearing selection, incompatible inputs, bounds and previous regressions. Physical device/touch and final artwork remain pending. Modified five prototype text files and appended this handoff only.

## Milestone — prototype v0.15: compatible gene entries first (2026-12-18)

Owner revision: prioritize highlighted categories and professions at the top of both gene lists for faster navigation. Implemented bright-compatible items first, dark-unavailable items second, alphabetical within each group. Sorting follows the existing discovery/partner-specific hints and refreshes when they change. Reorder existing buttons in place; return the changed list to the top so newly compatible options are visible. Ordinary timer refreshes preserve scroll position when order is unchanged. No gameplay, recipe, category, art, or other economy changes.

Verification: 149 gameplay and 136 UI checks passed (285 total, zero failures). Added five UI checks covering initial order, ordinary refresh scroll stability, newly compatible category order, partner-specific profession order and alphabetical return when partner cleared. Physical Android QA and final art still pending. Changed prototype/main.gd, test_ui.gd, README.md and append-only handoff only.

## Milestone — prototype v0.16: Gallery and creature inventory/exchange foundation (2026-12-18)

Owner requested proceeding after the Genesis Lab refinements. Implemented the previously accepted three-tab Gallery, with the existing proposal data explicitly treated as trial content rather than final creature names/rewards or monetization.

- Professions: all 60 stable PG001–PG060 entries (Mayor and Secretary starters), discovery count, hidden names/portraits for undiscovered entries, category/status filters, search discovered names, known recipe, current clone/employment count, playable workplace slots and per-slot pay, link to Genesis Lab without bypassing ready blanks or housing. Existing recipes/category assignments unchanged.
- Creatures: twelve draft cards C001–C012 and four rarities from section 8A; unknown entries show generic silhouette and habitat clue; known entries show name, rarity, lore, local system discovery date and quantity. Separate unique discovery and total copies, new marker until detail viewed, All/Discovered/Undiscovered/Owned filters plus habitat/rarity/search and ID/rarity/quantity sort. Final original creature artwork pending.
- Exchanges: five provisional repeatable sets E001–E005 from section 8A, ready-first list, required/owned copies, trial coin reward, confirmation previews remaining quantities, cancellation, transaction guard and revalidation. Deduct exact copies and increment coins and redemption count atomically in memory, preserve species discovery after last copy spent. Reward grants require unique claim IDs. Repeated confirmation callback cannot spend another set even if inventory has sufficient copies; separate successful confirmations may repeat a set. No card reward from splicing.
- Collection JSON holds draft roster/recipes. For testing only, explicit Test-menu grant of two Sprigtail and two Petalwing cards exercises inventory/exchanges. Actual wildlife surveys, daily rewards, packs, achievements, city sightings, research, events and premium currency remain pending until their supporting systems and balances are implemented. Gallery activity entries explain this rather than granting cards. No direct card shop or actual payments. Only in-memory state, no save/load or persistent idempotency; final workplace catalog and artwork pending.

Verification: Godot 4.8 headless launch passed; 162 gameplay and 157 UI checks passed (319 total, zero failures), including stable IDs, recipe/detail, filters, discovery versus duplicates, inventory and exchange confirmation/cancellation/replay guards, overlapping sets, zero-copy discovery, lab link, bounds and previous regression checks. Physical Android/touch QA remains pending. Existing original assets and unrelated files untouched; modified prototype/main.gd, city_model.gd, test_ui.gd, test_city.gd, README.md; added data/collection.json; appended this handoff.

## Milestone — prototype v0.17: decorations and happiness discounts (2026-12-18)

Implemented all 20 previously approved decoration types D01–D20 with documented population unlocks, exact footprint, base, proposed coin price and happiness. Decoration catalog uses the established Construction → Decorations → blueprint placement flow. Locked choices remain silhouettes, unlocked unaffordable entries disabled, confirm instant placement (no construction wait), multiple copies from start. Actual occupied footprint consumes deployable capacity. Decorations require no road, never add road junctions or block moving adjacent roads due to a fake entrance, and have no employees/income. Free valid move and rotation; confirmed removal gives zero refund. Invalid placement/move, cancellation and locked/insufficient purchases cannot change city state. Habitat system can query placed decoration counts by type. Base textures and green footprint placeholders only; no finished decoration art or other assets generated/changed.

Happiness: compute raw placed total; cap = 40% of current deployable capacity; effective discount = min(20%, 20% × raw happiness / cap). The HUD shows capped count/max (raw and discount in tooltip; decoration detail/expansion shows percent), excess remains counted for future expansions. Eligible functional buildings/houses and expansions use nearest-coin discounted price consistently for UI affordability and transaction. Expansion charges using old capacity then adds 10, diluting discount if appropriate. Actual discounted construction cost recorded for workplace 50% refund. Roads/terrain, decoration purchases, and house upgrades remain undiscounted; future repairs excluded. Approved example capacity 50 and happiness 10 → 10%, 20 → 20%; after expansion to 60, 20 happiness → 16.67%, 24 → 20%. Proposed prices and thresholds remain adjustable, and physical map remains fixed 8×8, so later population unlocks need future map/housing implementation.

Verification: Godot 4.8 183 gameplay and 168 UI checks passed (351 total, zero failures), main headless launch clean. Includes 20 specs, repeatable placement, no-road behavior, capacity, move/remove, happiness cap and dilution, eligible price charging, actual refund and exclusion checks, UI flow and prior regressions. Physical Android/touch testing, final art, saving, actual wildlife surveys and map expansion pending. Modified prototype/main.gd, city_model.gd, test_ui.gd, test_city.gd, README.md; appended handoff only.

## Milestone — prototype v0.18: wildlife surveys (2026-12-18)

Gallery → Creatures → Wildlife surveys is now a real acquisition path, connected to the existing collection inventory rather than debug grants. Genesis Lab remains strictly three clone slots. Completed Farm unlocks surveys. All 12 provisional species use data-driven population, decoration counts, additional completed-building requirements (Power Station and Observatory for specified late species), and existing 5-minute to 4-hour trial durations. One active survey, free to start; names concealed until discovered, eligible-first upon opening, clear unmet requirements and live timer. Removing any required habitat or Farm pauses unfinished work; restoring requirements resumes it. Completed results remain claimable even if habitat is removed. Cancellation is confirmed, gives no reward, and is disallowed after completion. Unique survey token guards claim and cancel, each finished survey grants one card and permanent discovery; repeating allows duplicate copies for existing exchange system. Online ticks and explicit offline elapsed calculation progress eligible surveys at full time rate, independent of offline workplace coin rate. No persistent save or actual reopen-time settlement yet. Late population and workplace requirements depend on future map/housing/workplace expansion. All timers and gates remain tunable; no artwork created or replaced. Other approved acquisition sources and Gene Shards pending.

Verification: Godot 4.8 headless main scene launch clean; 204 gameplay and 179 UI checks passed (383 total, zero failures). Tested normal early-game Farm/tree route, population and habitat gates, online/offline elapsed, pause/resume, move and removal, ready claim, repeat copies, stale tokens, cancellation, Gallery reveal and return, previous regressions. No physical Android or real-display QA. Changed prototype/main.gd, city_model.gd, test_city.gd, test_ui.gd, README.md, data/collection.json; appended this handoff. Approved assets untouched. Next recommended foundation: save/load with offline settlement and reward idempotency before introducing additional timed acquisition systems.

## Milestone — prototype v0.19: local saves and offline settlement (2026-12-18)

Versioned local save store (schema 1) persists all implemented city model fields: exact coin balance, expansion/capacity, roads and terrain, construction/worker timers, buildings/rotation/cost, homes/upgrades, named clones, employment, shuttle seats, known jobs/unlocks, ready blanks/generation timer, wildlife surveys and serial, creature inventory/discovery, exchanges, reward and transaction guards. Gallery seen state and transaction/debug counters persist. Local files user://pocket_generation/city_0.pgsave and city_1.pgsave, two alternating generations, SHA-256 corruption check, schema/geometry/references/occupancy validation, safe non-object variant serialization, checked temporary file before rename. Last good snapshot remains during replacement. Fallback to previous valid generation on corruption, protect originals if both invalid or schema unsupported. First launch, five-second autosave, gameplay action, pause and normal-close checkpointing; manual Save now in Test menu. Explicit reset confirmation replaces saves. Save errors warn rather than silently overwriting. UI viewport, open menus, debug speed and unimplemented Gene Shards not persisted.

Offline settlement advances by construction-completion boundaries (not per-frame loops): 70% underlying productive workplace earnings only until each active work session expires; no global ten-hour cap or auto-restart. Clone blanks progress at 100% up to three, construction completes at full speed and unlocks relevant systems, wildlife progress continues only when habitat requirements satisfied; completed survey still requires manual claim. Reopen/resume uses nonnegative real elapsed time; timestamp watermark cannot go backwards, debug speed not used. Load calculates on separate state and checkpoints before exposing credited balance, preserving claim/transaction guards. Welcome Back shows away time, credited coins, new ready blanks and survey state; Continue dismisses, does not credit again. On pause save failure retain unsaved in-memory city instead of replacing with older state on resume. No cloud/account sync, production anti-cheat or device-clock trust; checksum is corruption detection, not tamper protection. Older fallback may lose recent progress, and force termination between autosaves can lose recent time progression. Android lifecycle / real-device QA remains pending.

Verification: Godot 4.8 editor import and main headless launch passed; 204 game logic, 179 UI, and 44 disk persistence/lifecycle checks passed (427 total, zero failures). Tests include actual full state round-trip, normal office and Farm completion, paused survey boundary, no duplicated income or card claims on reopen, separate work expiry, blank cap, long offline interval, clock rollback, corrupt snapshot fallback, invalid and future schema preservation, explicit reset, scene re-instantiation and simulated application pause/resume. Original art and unrelated files unchanged. Modified prototype/main.gd, city_model.gd, test_ui.gd, README.md; added save_store.gd and test_save.gd with Godot UID files; appended this handoff. Next recommended: playable physical map expansion and later housing tiers to support 60-profession test progression, then maintenance and further acquisition sources.

## Milestone — prototype v0.20: physical city expansion and ten residential types (2026-12-18)

Physical expansion now accompanies existing deployable-capacity purchase: start 8×8, 16 roads, 30 capacity, 50k coins; each purchase adds exactly 10 deployable capacity and increases both positive axes one cell (9×9, 10×10, etc.) without relocating existing city. New grass is automatically usable. Roads, plains and grass do not consume capacity; road purchase cost/gate remains 250 coins/Construction Office. Structures and decorations reserve actual occupied tiles during construction; removal releases them. Existing expansion price trial (25k ×1.25^n) and happiness discount prior to expansion retained; map growth recalculates happiness cap by +4. Popup shows current/next physical dimensions, capacity and price; disables unaffordable/limit purchases. Trial technical max 64×64 (590 deployable capacity in ordinary progression); positive-axis-only growth and limit are implementation choices, not final user-approved balancing rules. Renderer culls offscreen tiles, retains depth-sorted approved base/road tile drawing and interactive grid, pan and zoom.

All 10 housing types from section 5 implemented with approved occupancies and working population gates/prices from existing design table: Tier 1 Basic 2, Family 4, Luxury 6; Tier 2 Modern 3, Modern Family 5, Modern Luxury 7; Tier 3 Neo 4, Neo Family 6, Neo Luxury 8, Neo Residential Complex 10. Straight family footprint 2×1 or 1×2; ∧ luxury exactly three cells (rear apex + SW/SE wings, missing front-center (1,1) cell free), SW/SE door on the correct occupied wing, road mask connects at corresponding edge. 2×2 complex occupies four. Catalog has 10 entries with existing silhouette/affordability gating; blueprint rotation validates actual door road/footprint. All houses repeatable (necessary housing exception, previous Basic behavior extended), construction time before beds available, same level 1–8 bonuses/relocation/Shuttle/occupied demolition limits and refund rules. Trial construction seconds Basic/Family/Luxury 30/60/90; Modern variants 120/180/240; Neo variants 300/420/540/600; advanced upgrade cost proposed as Tier 2 ×5/tile and Tier 3 ×10/tile times basic upgrade table; prior Tier 1 ×1/2/3 retained. Costs, durations and population gates remain balance candidates. Actual approved directional house sprites still pending; existing footprint markers/approved base and road art unchanged. Later-tier test fixtures use synthetic population and/or extra test coins to isolate mechanics; no claim of full economic reachability. A trial-funded normal clone-timer route reaches ten residents and Family unlock.

Save schema 1 unchanged; physical size derived from expansion_count, prior capacity-only saves automatically gain land on reload, no existing coordinates shifted. Validation supports true non-rectangular occupancy, multiple housing copies, >64 structures and enlarged bounded city. Tested 70-structure save and restored V corner occupied by independent decoration. Godot 4.8 headless scene launch passed; 244 gameplay, 192 UI, 50 persistence checks passed (486 total, 0 failures). Tests include exact expansion charge, unchanged coordinates/free terrain, road gate, population gates/ten capacities, family timer path, real SW/SE door connections, missing corner preservation/placement/deletion, UI ten-bed popup, enlarged map and v1 save compatibility. No Android/real-display visual review. Changed prototype/main.gd, city_model.gd, save_store.gd, test_city.gd, test_ui.gd, test_save.gd, README.md; appended handoff. No original art or unrelated files modified. Next recommended: promote full approved 30-workplace catalog into playable progression, starting with early unlocks and occupation slots, then maintenance/duplication unlock and remaining collection systems.

## Milestone — prototype v0.21: complete functional workplace progression (2026-12-18)

All 30 approved functional buildings W01–W30 from section 7 are now playable, with exact stage, gene/population gates, footprint/material, price, construction seconds, count/rate per job, 3-minute to 3-hour existing work session values and two documented maintenance issue labels per building in centralized prototype/building_catalog.gd. The 30 records were parsed from the approved handoff tables and cross-checked against both exact slot counts and stage totals; no rates, roster entries, material/footprint, construction thresholds or session timings changed. Maintenance labels are metadata only, no breakdown behavior yet. Town Hall is the free existing starter; the Workplaces catalog displays 29 constructible roster buildings plus the separate Civil Registry utility. Gene and population gates, locked silhouettes, darkened unaffordable cards, discounted prices, correct SW/SE road-connected footprints, reserved capacity, construction, staffing, transfer/resignation, full bonus, paid-cost sale, rotation, work expiry/restart and offline 70% per-session limit all use the existing model. All 60 professions now have valid workplace associations in Gallery and employment options. Maximum ten slots per functional building, max base rate 50/s. Power Station and Observatory satisfy their late wildlife building requirements after completion.

Engineering Center unlocks duplicate ordinary workplaces on completion, independent of staffing, online/offline, retained even if sold. Unique Town Hall, Genesis Lab and separate Civil Registry remain protected against duplication; house/decor repeat rules unchanged. Duplicates have independent slots, work/construction timers, cost, refund and coordinates; distinguish location in map/tenant labels and vacancy/transfer list. Save version stays 1 with optional duplicate_unlocked flag defaulting false for old saves, validates ordinary duplicate instances only after unlock. Civil Registry was previously chosen by owner as the name-edit unlock, now playable as a distinct non-income civic utility outside the 30 workplace count: trial 1×1 concrete, Secretary discovered + 12 population, 30,000 coins, 5 minutes construction, 0 staff. Completion permanently unlocks name editing; utility may rotate and sell after completion at 50% actual cost, no duplication. Registry specification chosen for prototype only and may be revised after testing. Generic tile footprints/entrance markers remain; original approved artwork untouched.

Validation: 193 exact job slots, all 60 known professions covered, stage slot counts 24/29/40/49/51, stage base rates 102/188/466/1034/1890 = 3,680 coins/s, 5,520/s with full occupancy before housing bonuses. Tested actual validated placement of all 29 new roster buildings and staffing each of 193 slots in a deterministic expanded city with seeded funds, housing and discovered professions; confirmed stage incomes, active offline settlement, duplicate unlock boundary, repeat builds and transfer, sold Center does not revoke unlock, Registry completion/name edit, full model round-trip, and max 10-slot portrait panel. This fixture verifies mechanics and data, not natural economic reachability or final balance. Construction durations extend to 24 hours independently from work sessions max 3 hours. Godot editor import and headless scene launch passed; 702 gameplay, 207 UI and 54 persistence checks passed (963 total, zero failures). Android lifecycle, real display, final directional workplace sprites/portraits, and longer normal progression playtesting remain pending. Modified prototype/main.gd, city_model.gd, save_store.gd, test_city.gd, test_ui.gd, test_save.gd, README.md; added building_catalog.gd and UID; appended handoff. No changes to original assets or unrelated files. Next recommended: implementation of approved building maintenance/repair system, then other card acquisition sources, Gene Shards and full tutorial/economy testing.

## Milestone — prototype v0.22: workplace maintenance and repairs (2026-12-18)

- Implemented occasional equipment/building problems for completed, productive and staffed workplaces with configured issue types. No incidents on housing, terrain, lab or other nonproductive structures. Affected workplaces display unique issue badges above the map structure; no push notification. All 22 configured issue types have distinct original pixel glyphs. Tapping the badge opens the workplace popup.
- Trial cadence: first online incident opportunity after 10 minutes, subsequent rolls 451–900 seconds apart, allowing at most two incidents in any rolling 15-minute interval. If no eligible workplace exists, reschedule. Never start an incident on an already affected workplace. No new incidents offline; the incident clock freezes while away.
- Issue reduces actual coin generation by 50% after applying housing-level and full-staff bonuses. Fee is 0.2% of workplace list construction price per assigned worker at the instant of the incident (rounded to nearest coin), including the otherwise free starting Town Hall. The fee and worker count are snapshotted and do not change with later staffing or happiness changes.
- Paying once starts a 60-second countdown. Income remains halved throughout the countdown, then restores automatically if the work session is still active. Paid repairs progress online and offline; unpaid issues persist. Work-session expiration still requires manual restart. Selling a vacant workplace follows existing sale rules and discards its issue without refunding paid repairs.
- Offline earnings remain 70% of actual eligible production, ending at each building's work-session expiry. Settlement handles the precise boundary when a paid repair finishes. Repair and issue state persists across closing or reopening, with validation and backward compatibility for existing v1 saves.
- Workplace popup shows actual reduced income, issue type, fee, affordability and remaining repair time. The map badge turns blue during paid repairs; tenant income display and job vacancy previews reflect the maintenance reduction. A damaged 10-slot workplace popup stays within the portrait layout bounds.
- Verification: Godot headless editor import and startup; 722 city-model, 217 UI and 64 save checks passed (1,003 total, zero failures). Original approved artwork untouched. No physical Android/device or visual display QA yet; scheduling, fee basis and economy remain tunable prototype decisions.
- Next suggested milestone: implement daily rewards and achievement-based card acquisition, then other approved card sources and Gene Shard features. Continue append-only handoff updates after milestones.

## Milestone — prototype v0.23: daily rewards, achievements and earned Gene Shards (2026-12-18)

- Daily rewards shortcut now opens a real portrait rewards popup with Daily and Achievements tabs. Seven manually claimed rewards per repeatable cycle, one per UTC calendar day. No missed-day penalty, catch-up claims, automatic claims, simulated-speed acceleration or link to blank-clone timers. An old/equal date or stale claim counter cannot grant again; the saved day watermark also restricts clock rollback.
- Trial cycle: day 1 2,000 coins; day 2 1 Gene Shard; day 3 C001; day 4 4,000 coins; day 5 2 Gene Shards; day 6 6,000 coins; day 7 C005 + 2 Gene Shards. Total per seven claims = 12,000 coins, 5 Gene Shards, 2 creature cards. Rewards fixed, no random packs in this milestone. Repeated cycles add duplicate copies to the existing exchange-compatible inventory and retain permanent discovery.
- Twelve fixed one-time achievement rewards in prototype/reward_catalog.gd: population 5/15/50; professions 10/30/60; road unlock; expansions 1/5; five creature discoveries; three completed set exchanges; Engineering Center duplication unlock. Progress derived from existing monotonic city state, including the permanent unlock flags. Ready achievements prioritized on open, live claim availability and locked/claimed states. No direct card bonuses on individual gene splices. Claim rewards include coins, shards and/or catalog cards; full amounts configurable in the table. Undiscovered card names concealed until claim. Successful reward receipt banner fades in; exact art and final reward animation pending.
- Earned Gene Shards now a persistent wallet balance shown in existing resource header. No spending, payments, premium packs, real-money store, instant clone acquisition or construction/splicing skip implemented. Preserve time-only blank acquisition. Future milestones can use the wallet.
- Save schema 1 optional defaults: gene_shards=0, daily_claim_count=0, daily_last_day=-1, achievement_claims={}. All reward mutations and claim guards save together with inventory/discovery ledger and coins. Failed reward checkpoint rolls back only reward changes and allows retry. Validate counts/date consistency, known achievement IDs and corresponding card grants. Local clock and local recovery saves cannot guarantee protection against deliberate forward-clock manipulation or restoring an older backup; trusted server/account rewards would be needed for production-grade enforcement.
- Verified Godot 4.8 headless import/startup and 740 gameplay + 225 UI + 74 persistence checks = 1,039 passed, zero failures. Includes UTC boundary, replay prevention, missed days, full cycle and duplicate inventory, achievement eligibility, panel bounds, wallet HUD, v1 migration, disk round trip and failed-save retry. No physical Android/display QA or economy/retention playtesting. Original artwork and unrelated repository files unchanged. Values and reward schedules are provisional implementation decisions.
- Next suggested milestone: implement standard coin-funded mystery packs and premium Gene Shard packs with disclosed odds, then other approved card sources (city sightings, research and events) and remaining Gene Shard utilities. Continue append-only handoff updates.

## Milestone — prototype v0.24: Max CPS daily rewards and citywide energize (2026-12-18)

- Owner clarified that daily coin rewards depend on Maximum CPS: the potential income of currently employed, housed clones in completed and connected workplaces, including house-level and existing full-staff bonuses, regardless of expired work sessions or temporary maintenance. Unemployed clones, shuttle passengers and unfinished workplaces excluded. Supersedes fixed coin values in v0.23. Day 1 = Max CPS × 300, day 4 × 600, day 6 × 900 coins, rounded to nearest coin at claim time. Preview updates live and displays Max CPS; zero CPS coin claims wait until staffing is available. At constant Max CPS, full cycle gives ×1,800 coins, 5 shards, 2 cards. Non-coin daily and achievement rewards remain unchanged; no retroactive adjustment to previously claimed rewards.
- Owner requested a workplace enabling one-click energize-all with a one-hour cooldown. Trial implementation: Energy Control Center, a new civic utility separate from the 30 approved income workplaces (2×1 concrete, 250,000 list coins before happiness discount, Electrician discovered, population 30, 1,800s construction). Unique even after duplicate unlock, no income or staffing requirements, normal utility placement/road/rotation/sale rules. A completed copy must exist for use; original assets untouched and utility uses a temporary marker.
- Tap completed Center then one Energize all action refills every eligible staffed, completed, connected workplace to its own full configured work-session duration, whether expired or partly depleted. Skips full timers, unfinished, unstaffed, houses, lab and utilities. No fees, instant coins, additional duration, automatic repair or employee changes. No cooldown if action has no eligible target. One global 3,600-second cooldown after successful activation, independent of selling/rebuilding Center. Countdown visible in popup; expires during offline elapsed settlement or real online time (not multiplied by test speed). Expiry does not auto-energize. Paid/unpaid damage still reduces actual production.
- Optional v1 save field energize_cooldown defaults to 0; validation range 0–3600. Energize activation and timer mutations checkpoint together; save failure rolls back all affected timers and allows retry. Existing daily counters, inventory, reward claims and wallet unchanged.
- Godot headless verification: 759 city, 231 UI, 81 save checks passed (1,071 total, zero failures). Tests include Max CPS despite damage/timer expiry, actual reward scaling/staffing, real utility placement and completion, unique copy, unstaffed exclusion, active/expired refill, no repair, exact cooldown boundary, sale/rebuild protection, offline persistence, debug speed and save failure rollback. No Android/display or full economy testing yet. New utility name, dimensions, unlock, cost, no-staff/no-fee and recharge behavior are trial implementation choices for owner review and later balancing. No artwork changes. Next: pack acquisition and remaining approved card/premium features.

## Standing owner requirement — free-tier backend budget (2026-12-18)

Owner wants Pocket GENEration to stay within Supabase Free Plan limits for development, test, and initial release where feasible. Do not provision a paid plan, paid add-on, or additional paid service without explicit owner approval. This is a design constraint, not a guarantee of capacity or perpetual free hosting; reassess actual quotas and load before release. No Supabase account/project was created or connected by this milestone.

- Use offline-first Godot simulation; never send a request per timer tick, coin, clone or tile. Bundle sprites, sounds and static catalog data in the game. Keep normal saves local; synchronize compact changed state/checkpoints on meaningful actions, launch/resume, reconnect, and throttled cloud backup. Coalesce requests and back off on network failures; avoid polling and persistent realtime connections unless demonstrably needed.
- Use monotonic elapsed time while running, trusted server UTC on synchronization, and authoritative idempotent claim/transaction records for protected rewards and premium balances. Device-clock changes cannot be trusted; offline elapsed gains after process death/reboot may require trusted-time verification. Do not automatically ban on clock anomalies. No claim of complete offline anti-cheat: server validation of important mutations, save revisions, account ownership and replay prevention is required, not merely accepting a client-supplied save or timestamp. Preserve local progress safely if the service is unavailable. No service-role secret in the app.
- Planning baseline from Supabase pricing: 500 MB database per project, 1 GB object storage, 5 GB uncached egress, 50,000 monthly active users, 500,000 Edge Function invocations monthly, up to two active free projects; inactive free projects may pause after one week. Organization-wide shared quotas must include the owner's other project where relevant. Verify actual quotas at integration and release. Sources: https://supabase.com/pricing and https://supabase.com/docs/guides/platform/billing-on-supabase.
- Capacity estimate only: 1,000–2,000 daily players at five Edge Function calls per player daily over 30 days consumes 150,000–300,000 calls, before other usage. At an assumed 50 KB per registered player, 2,000 accounts consume ~100 MB before database/index/auth/history overhead. Total registered accounts, payload sizes, peak concurrency and egress can bind earlier. Monthly request/egress limits renew; storage accumulates. Do not promise a player ceiling, retention period, or guaranteed indefinite free use.
- Proposed operational guardrails: review provider usage at 70% of any quota and optimize before 85%; use bounded compact save revisions, carefully scoped queries, avoid unbounded event logs, and retain necessary financial/claim records without purging required audit or security data. Load-test a representative large city and realistic account/returning player scenarios. When approaching limits, throttle nonessential synchronization and preserve local play rather than silently upgrading or dropping paid transaction records. Owner must approve any expense.
- Future backend milestone: implement and test trusted time, authenticated checkpointing, server-side claim validation and protected currency ledger before public monetization. This handoff update records the constraint only; prototype v0.24 code and artwork unchanged.

## Milestone — prototype v0.25: open clickable isometric grid, capacity-only expansion (2026-12-18)

- Owner tested v0.24 and rejected automatic square-shaped map enlargement. Original 8×8 grass starter and all 16 roads remain; unbuilt exterior tiles show clickable diamond outlines across the view in all four directions. Any empty tile opens the same Construction popup. Negative coordinates are valid. Grass/plains may be placed free on open grid, roads moved or built with existing unlock/cost rules, and structures placed directly on eligible exterior cells without first purchasing physical expansion. Entrance, occupancy, footprint, rotation, coin and job gates unchanged.
- Expansion purchases increase only deployable capacity by +10, with no new square land or coordinate shift. Structures and decorations consume occupied cells; terrain and roads do not. Existing trial price, happiness discount and 590-capacity ceiling retained independently of coordinates. Technical coordinate guard ±1,024 per axis; renderer calculates only visible grid cells via inverse projection, not a full allocated map. Empty outlines drawn behind real tiles with depth-sorted soil.
- Save schema remains v1; signed coordinates and sparse exterior grass/dirt supported. Existing roads, structures, explicit plains, population, wallet and capacity preserved. Former implicit square-expansion grass outside the starter becomes open grid, not automatically placed land. Old saves do not require reset. No artwork changes; no new backend usage or paid services.
- Verified 763 city, 237 UI, 84 save checks (1,084 passed, zero failed), headless scene startup. Coverage includes actual mouse click at (-1,-1), continuous exterior terrain, far pan/zoom hit testing and viewport culling, relocating starter roads and constructing outside before expansion, capacity-only purchase, free terrain at capacity, signed save round trip and coordinate guard. Real display/Android QA pending. Technical ceilings remain provisional. Owner's recent Godot project/import metadata commit preserved.
- Next: owner hands-on feedback after pulling main via GitHub Desktop, then planned card/premium features.


## Milestone — prototype v0.26: Build mode and horizontal shortcuts (2026-12-18)

- Owner requested a fourth Build icon alongside Shop, Daily Rewards and Gallery in a horizontal upper-left row. All remain icon-only and flat, with 44px touch targets. Clone status and shuttle moved below. Build activates a highlighted icon, diamond outlines on vacant cells only and a small top-centered “Tap an empty tile to build” message. Normal mode hides synthetic grid outlines and ignores empty taps; existing roads and buildings remain inspectable. No terrain artwork modified.
- Vacant means an unoccupied map cell, including bare exterior/grass/plains; occupied roads, houses, workplaces and decorations cannot open the Construction picker in Build mode. Model checks still validate the entire footprint, door adjacency, capacity, locks and affordability. Invalid blueprints cannot confirm; continuous terrain cannot overwrite occupied cells. Confirmed structure, cancel/close or another panel exits Build mode. Continuous terrain maintains grid until canceled. Build toggle can cancel an unconfirmed placement without spending. Road and decoration relocation temporarily use the same grid and a destination hint. UI state is transient and not stored; no save schema/backend/economy/art modifications.
- Verification: 763 city, 244 UI, 84 save checks, 1,091 total passing with zero failures, Godot 4.8 headless import/startup successful. UI tests cover default hidden mode, horizontal icons, actual exterior click with Build enabled, blocked occupied tiles, toggle off/cancel without spending, and existing construction, movement and management flows. Real display and Android touch testing pending.
- Owner follow-up: newly discovered splice results must not enter the profession selectors until the splicing process completes. Current prototype consumes a ready blank and discovers immediately; distinct persistent splicing countdown and completion handling are not yet implemented. Next milestone: define/test the actual splicing timer, pending clone/slot and housing reservation semantics, offline/save handling, then gate both gene selectors and all downstream unlocks on completion.

## Milestone — prototype v0.27: timed splicing, flexible road access and shuttle return (2026-12-18)

### Splicing
- Owner approved timing according to profession, removed direct Reproduce and requested discovered formulas in Gallery. All 58 original discovery formulas preserved; data/recipes.json now has explicit seconds for every profession and two proposed starter duplication formulas: Mayor + Builder → Mayor (20s), Secretary + Janitor → Secretary (20s). Each new or duplicate profession requires the normal two-gene formula and its full timer. Trial timings range 15s to 30min: Builder/Janitor 15s, Merchant 20s, Astronaut 1,800s. These numbers and starter formulas are provisional, adjustable after balancing. No instant Reproduce UI or model API.
- Three shared lab capsules, including pending splices; ready blank transforms into a splicing capsule with live countdown, reserves a specific completed-home bed and cannot be reused until completion. Multiple simultaneous independent timers supported. No early cloning, discovery count, selector access, employment, population or workplace unlock. Completion creates a randomly named unemployed resident, updates known profession and frees the capsule; blank generation resumes when room exists. Housing transfer/removal guards respect reservations, structure removal remaps home indices, and pending jobs cannot be canceled or rushed in this milestone. Gallery shows discovered Formula: Profession A + Profession B and duration; unknown formula remains concealed. Both selectors refresh on completion even if open, and the Gallery updates when a new profession is discovered.
- Optional v1 pending_splices array saves result, remaining time and reserved home. Validator rejects invalid jobs/ingredients, impossible timers, overfilled capsules, and overbooked or incomplete homes; old saves migrate to no pending jobs. Offline settlement crosses exact splice completion boundaries at full speed and checkpoints before display, preventing repeated completion on unchanged timestamps. Local device-clock anti-cheat limitation unchanged.

### Road access
- Owner revised prior door-adjacency rule: every non-decoration building/residence can be built or remain productive with a road sharing any NW/NE/SW/SE edge of its actual occupied footprint, including the rear or side; diagonal-only contact not sufficient. Front door artwork/orientation remains SW/SE. Auto-road branch occurs only at an actual adjacent door, not an arbitrary wall. Footprints, capacity, population and cost checks still apply. Rotation validates footprint and any shared edge. Road relocation checks final network, may move an old access if another valid shared edge remains (including the new road destination); cannot disconnect any building. Save validator uses same rule. No artwork changes.

### Shuttle return
- Existing tap passenger → labeled vacant house retained, now explicitly explained in tray. With a residence open and shuttle tray visible, drag an occupied shuttle seat into an unreserved vacant tenant box; validates live passenger/seat/home, releases exactly that shuttle seat and immediately updates both panels and durable save. Tenant remains unemployed and must find/accept a workplace. Full, unfinished, reserved and wrong/stale destinations are blocked. The vacant visual box is not a permanent indexed bed. No changes to six-seat limit or existing boarding flow.

- Verification: 779 city, 251 UI, 96 save checks (1,126 passed, zero failed), headless scene startup. Dedicated coverage includes pending lock until exact timer, concurrency and partial offline settlement, same-time replay safety, invalid save/reservation, actual rear-side construction and income, diagonal-only rejection, rotation, last-road move protection, rear-access save validation, both formula selectors and Gallery visibility, and actual GUI pointer drag both directions. Older instant-splice regression fixtures explicitly settle only their splice timer so unrelated simulated income/blank clocks remain unchanged; new timer tests exercise full online/offline paths. Real device/display testing and balance tuning still pending. No additional paid services, save reset or artwork replacement.

## Milestone — prototype v0.28: vertical shortcuts and shuttle sidebar (2026-12-18)

- Owner corrected previous horizontal menu direction. Icon-only Shop, Daily Rewards, Build and Gallery now stack vertically in that order at left, with flat 44px touch targets and no menu container. Build-mode prompt and clone status repositioned below resource header to avoid the buttons. A single icon-only Shuttle shortcut is at upper right; it highlights when occupied and its accessible name includes the occupancy. Tap toggles the sidebar; X closes it as well.
- Shuttle panel enters from offscreen right with existing 0.24s tween and shows exactly six seats in one vertical column. Logical 540×960 layout uses a 128px-wide side panel at x408, y238. While a residential popup is open, it retains its 400px width and shifts to x4 so both tenant boxes and shuttle seats are unobstructed; it recenters when the panel closes. Both actual pointer drags (boarding and disembarking), tap-passenger map transfer, six-seat validation, unemployed status and persistent city state remain unchanged. Opening from the top-right icon closes conflicting nonhousing panels or active construction/transfer, while the house action icon still opens the sidebar directly.
- Verified 779 city, 256 UI, 96 save checks (1,131 passing, zero failures) in Godot 4.8 headless. New tests prove vertical left icon layout, top-right shuttle icon, toggle opening from offscreen, six seats stacked, tray and house fit side by side, X recentering, and both actual GUI drag/drop paths still pass. No model, economy, save schema, road/house artwork or backend changes. Real display/Android visual testing remains pending.

## Milestone — prototype v0.29: compact square shuttle seats (2026-12-18)

- Owner requested a less elongated shuttle menu, square boxes and visible profession labels when occupied. Six exact 52×52 logical-pixel seats stack vertically, centered in an 82×382 sidebar from x450/y174 (ends at y556 instead of y652). Header has compact occupancy count and 44px X control; redundant hint removed; the top-right icon still toggles the slide-in panel. Empty seats show +. Occupied seats display the full job name as wrapped 10px text, with tenant name/job tooltip and accessible label. All 60 profession labels fit the 48×48 content area in Godot text measurement (maximum 42px height).
- Residential popup stays 400px wide, moves only to x42 while open, and recenters on close; zoom controls move clear of the panel and restore afterward. Both actual drag directions, tap-to-map housing destinations, six-seat limit, exact seat accounting and reservation constraints unchanged. No model, save schema, economy, art or backend alteration.
- Godot 4.8 headless verification: 779 city, 262 UI, 96 save checks (1,137 passing, no failures), scene startup successful. New tests measure exact square dimensions, compact panel bounds, all profession label text heights, the actual Secretary label after boarding, the long Automation Engineer label, no overlap and zoom restoration. Real display/Android rendering and touch usability still need owner verification; seat size and typography are implementation choices.

## Milestone — prototype v0.30: independent, identical gene selector availability (2026-12-18)

- Owner corrected cross-picker hints: Gene A and Gene B must always display the same globally available discovered genes/categories, irrespective of the other selected gene. Both use the same known-pool availability and bright-first/alphabetical ordering; selecting a gene in A or B never filters, dims, or reorders the opposite picker. An unavailable formula remains selectable for experimentation but selected incompatible pairs display “No compatible combination” and cannot confirm, spend a blank, reserve a bed, or change progress. Pending professions still do not appear until splicing completes. Existing recipes, timers, economy and save schema unchanged.
- Owner also showed a clipped instruction at bottom of the previous tall shuttle panel; that instruction was removed by v0.29 and is absent in this version, preserving the compact square layout and both drag directions.
- Verified 779 city, 266 UI, 96 save checks (1,141 passed, zero failures), headless scene startup. Tests explicitly cover Mayor, Secretary and Merchant retaining highlights and alphabetical order when the opposite selection changes in either direction, and invalid highlighted pair guard. Shuttle geometry assertion uses 0.01px tolerance for harmless float layout rounding; seat square test remains exact approximate equality. Real device visual verification still pending. No artwork or paid service changes.

## 2026-12-18 — Prototype v0.31: Gene Shard spending, persistent gene selection and workplace relocation
- Both Gene A/B category lists retain every visible profession box when selecting an ingredient; selected border alone is emphasized. Switching directly between boxes does not collapse the list or affect availability ordering in the other picker. Pending professions stay undiscovered until completion; invalid pairs cannot splice.
- Earned Gene Shards now finish one active splice or construction at 1 shard per started 30 minutes, discount a ten-tile expansion by 40% after happiness for 10 shards plus discounted coins, convert to coins and buy premium creature packs. Normal coin expansion remains available. Blank growth is still time-only; no repair, survey or work-session skips. Conversion is one-way; trial rate per shard max(2,000, 300 × Max CPS), choices 1/5/10. Trial premium pack costs 10 shards, grants five cards with duplicates: four independently drawn C/U/R/L 45/35/17/3%, fifth R/L 90/10%, uniform within rarity. Show odds/quote before confirmation and result after save. No real-money payment or coin-priced packs. Pricing/odds provisional for playtesting.
- Confirmations use unique transient tokens, live affordability and timer checks; save failures restore wallet, cards/ledger, pending jobs and building state. Pack count and per-card claim IDs validate on reload; schema stays v1 and earlier saves default to zero packs. No cloud anti-cheat or purchase backend.
- Owner request: workplaces can relocate without vacating slots. Relocate action uses existing blueprint placement (free, optional SW/SE rotation, check and X); valid footprint cannot overlap roads or other structures and must share a road edge, own footprint may overlap. Changes coordinates/facing only; retains building index, staff, income, current work/construction/repair timers, paid cost, capacity and global utility cooldown. Time naturally continues while choosing destination and does not restart on confirmation. Town Hall and civic utilities included; special Genesis Lab has no staffing and retains its capsule interface. Road masks recalculate. No art assets changed.
- Headless Godot 4.8: 799 city, 290 portrait UI, 109 save checks (1,198 passed, zero failures), main startup successful. Tests verify same visible gene boxes and selection border, cancellation/stale confirmation, premium grants and rollback, all staffed Town Hall workers and exact 204-second (3:24) remaining work session preserved by relocation; blocked/roadless moves rejected; repair, coordinates and employee assignments survive reload. Android visual/interaction and economy balancing remain pending.

## 2026-12-18 — Prototype v0.32: repair required before workplace management
- Owner supersedes v0.31's relocation-during-repair behavior: damaged workplaces (unpaid issue or paid countdown) must complete repair before relocation, rotation, sale, changing staffing (assign/resign/transfer in or out), or restarting work. Existing shifts continue at 50% until the repair completes or the work session expires; no timer reset. The repair badge, status and repair action remain available. Lock displayed by disabled controls and enforced in city model, not merely UI. Tenant vacancy search and shuttle boarding cannot indirectly remove staff; moving between homes without changing employment remains allowed. Energize All skips damaged workplaces and does not consume cooldown if no healthy eligible workspaces exist. If an issue appears while an old relocation preview/confirmation is open, the commit is rejected; cancellation returns to workplace/repair controls. Lock auto-clears at the full 60-second repair boundary (online or offline). No economy, repair fee, save schema, artwork or other building changes.
- Verified Godot 4.8 headless main startup; 808 city, 296 portrait UI, 110 save checks (1,214 passed, zero failures). Includes real incident creation, blocked unpaid and paid actions, transfer in/out, stale relocation confirm, locked session restart, citywide energize exclusion, exact repair boundary, reload with paid repair and subsequent relocation after offline repair while keeping timer and staff. Android visual/interaction testing remains pending.

## 2026-12-18 — Prototype v0.33: revised maintenance earnings and energize exception
- Owner changed actual workplace income from the previous flat 50% to 25% for an unpaid issue, 40% immediately on starting the paid 60-second repair, and 100% at completion. Multipliers apply after housing and full-staff bonuses, to tenant and workplace CPS; offline earnings remain 70% of those actual rates, with exact repair and work-expiry boundaries. Max CPS/daily rewards remain based on healthy potential. Workplace, tenant and vacancy labels reflect current maintenance rate.
- Owner approved energizing as a specific exception to v0.32 maintenance management lock, avoiding repair-affordability deadlock. An expired staffed/connected workplace can restart freely even with an unpaid issue, paid repair, or zero coins; its earning rate remains 25% or 40% as appropriate. Energy Control Center includes damaged eligible workplaces and retains one-hour cooldown. Neither action repairs the issue, changes the repair fee/countdown or unlocks relocation, rotation, sale, assignment, resignation or work transfers. Repair completion does not reset energized shift. Other rules, save schema and artwork unchanged.
- Verified Godot 4.8 headless main launch; 811 city, 300 UI and 110 save checks (1,221 passed, zero failures). Includes immediate income increase on payment without work timer reset, exact repair boundary, offline earnings with unpaid/paid damage, expiry during repair, persistence, zero-coin manual energizing at 25% and 40%, citywide energizing with unpaid issue, and normal management lock preservation. Android visual testing remains pending.

## 2026-12-18 — Prototype v0.34: eight population-scaled random phenomena
- 20–40 minutes active simulation between triggers; no events before 10 clones, buffs only at 10–24 (relative 20/15/15/10), 25–99 60/40 (20/15/15/10 and 15/10/10/5), permanent 100+ 50/50 (17/12/12/9 and 18/13/13/6). Timed phenomena do not overlap. Offline existing effects expire at exact boundary, no fresh event and next trigger clock paused. Save tiers/timers are optional schema-v1 additions; debug speed scales gameplay simulation.
- Ordered buffs: Productivity Surge +1 CPS per employed clone 5 min, Genetic Acceleration 1.5× blank/splice timers 5 min, Construction Boom 2× construction 5 min, Wildlife Migration 2× running surveys 10 min. Debuffs: Economic Recession −1 CPS per clone floor zero 10 min, Energy Shortage 1.5× work-timer drain 5 min (not earnings), Genetic Instability freezes only blank production 5 min, Cyberattack immediate persistent issues. Coin effect applied after ordinary housing/staff bonuses and before maintenance; Max CPS unaffected. No blank timer bypass.
- Cyber picks random distinct completed staffed income workplaces with no existing issue, including expired shifts. Rounded count between eligible/15 and eligible/10, minimum one, no fixed cap; if none available redistribute among non-cyber events proportionally. Hacked system special issue uses standard repair fee and 60s countdown, 25%/40% income; cannot be energized manually or citywide until repaired. Ordinary repair rules otherwise unchanged. Separate scheduler from normal random maintenance.
- Owner-requested announcement overlay: original pixel-art phenomenon illustration, title/effect/duration, Confirm button, then compact top-center icon/timer beneath header; effect starts on trigger, not on dismissal. Cyberattack's announcement has 10s internal display window and then persistent hacked-count indicator until repaired rather than a fictional timer. Later timed event takes priority. No artwork files overwritten.
- Verified Godot 4.8 headless: 831 city, 309 UI, 116 save checks (1,256 passed, zero failures), main scene startup, exact timers, rates, tier progression, offline, hack scaling, unique icons and popup bounds. Android validation and gameplay balance remain pending. Owner subsequently requested completed clone capsule/manual house assignment; next milestone, preserving vacant-bed prerequisite.

## 2026-12-18 — Prototype v0.35: completed clones await manual housing
- Owner: after splicing, newly discovered or duplicated clone stays in its selected Genesis Lab capsule until manually assigned a house, then must be manually assigned to a workplace. Owner explicitly selected vacant-bed prerequisite before starting a splice. Existing recipe, timer, discovery-on-completion and shard skip rules unchanged.
- Physical slot identity is retained for active/finished splices, including concurrent jobs finishing in different orders. A finished named clone contributes to population and profession discovery, but does not occupy a house, shuttle seat or workplace; cannot earn or be employed. Its original bed remains reserved from splice start until assignment (cannot demolish that home or take its reserved bed). Tap finished capsule's profession / Assign home to show marked eligible residences; own reserved bed is selectable or choose another genuine vacancy. Cancel returns to lab. Assignment releases reservation, frees capsule, keeps clone unemployed; existing workplace or tenant vacancy controls assign work separately. Full lab includes all ready, pending and waiting clones, so blank production pauses until a slot opens. Timer resumes at updated population tier.
- Save schema remains v1: completed waiting clones have a dedicated lab home sentinel, reserved home index and slot; pending tasks now retain slot identity. Validate reservation capacities, unique slots, occupancy, non-employment and exact remaining timer. Old pending tasks migrate to distinct legacy slots; old housed residents stay unchanged. Housing/structure removal remaps reservation references. Offline completion and shard finish leave clones waiting exactly like online completion. Existing shuttle and workforce logic excludes lab occupants.
- Verified 842 city, 313 portrait UI, 123 save checks (1,278 passed, zero failures); headless Godot scene startup. Tests include physical capsule identity, two concurrent completed results, manual housing to original/alternate vacancy, cancel, full lab pause/resume, manual workplace assignment, legacy pending migration, saved waiting clones and offline completion. Android device visual QA still pending; no artwork changes.

## 2026-12-18 — Prototype v0.36: centered modals and discovery-only splice hints
- Shared modal sizing centers settled popups on the 540×960 logical viewport, including residence, workplace, clone slots, splicing, build, shop, gallery, rewards, expansion, premium confirmations, vacancy, tenant, phenomenon and other contextual panels. Resize events and deferred settling handle minimum-size changes; content fills the available width. Shuttle stays a right-side tray and the residence shifts aside when paired with it.
- Residence header: level left, centered title, X upper right. Workplace header: full-staff indicator at far left, current CPS beside it, centered title and X upper right. Retain existing actions and maintenance restrictions.
- Gene A and B share discovery-only hints independent of current selection: highlight a discovered ingredient/category only if a recipe with another discovered ingredient can yield an undiscovered profession. Unknown inputs remain hidden. Dimmed entries remain selectable for valid reproduction; pair validation, housing requirements, timers, manual housing and employment remain unchanged. Hints update on completed discoveries, not merely starting a splice.
- Verified: 845 city, 343 UI, 123 save checks (1,311 total, zero failures), Godot 4.8 headless import and scene startup. Tests cover actual modal bounds, header order, horizontal margins, both selectors and reproduction even with every profession discovered. Android device visual QA remains pending. No art, economy or save-schema changes.

## 2026-12-18 — Prototype v0.37: responsive Android viewport and true popup centering
- Keep 540×960 as minimum design size, portrait orientation, and canvas-item scaling; set stretch aspect to expand to the actual window. No fixed aspect letterboxing or nonuniform tile scaling.
- Center modal panels on the live root size (not the design resolution), after layout settling and on root resize. Full-screen dimmers use full-rect anchors. Remove the outer scrollbars' asymmetric gutter while retaining scrolling; nested gene pickers retain their scroll controls.
- Header width, right-side shortcuts, footer, phenomenon indicator, map origin, placement actions and shuttle positions adjust to the viewport. The shuttle remains a right-side tray; when open with a house, the house only shifts enough to avoid overlap and centers again when the tray closes.
- Tested Godot window sizes 360×640, 720×1600, 1080×2340, 800×1280 and 1200×1600: actual logical/physical centers of all shared modal cases, equal body margins, tenant/vacancy/phenomenon overlays, dynamic damaged workplace size, resize while open, scrolling and HUD bounds. 845 city + 632 UI + 123 save = 1,600 passed, zero failures; headless scene launched. Android hardware, cutout/system-bar behavior and touch QA remain pending. No art or game balance changes.

## 2026-12-18 — Prototype v0.38: quick map workplace recharge
- Eligible expired, connected, staffed workplaces display a tiny gold lightning badge (22 logical px; modest touch tolerance) above the map structure in inspect mode. Tap the badge to restart just that shift, immediately save, refresh CPS and remove the badge without showing a popup. Tapping the building itself opens details without restarting. Pan/zoom track map badge position; build/placement/tenant transfer modes cannot activate recharge.
- The workplace popup now shows a plain, centered HH:MM:SS countdown below its name. The normal work-time box and restart button are removed. Energy Control Center citywide action/cooldown and construction shard finish remain explicit separate actions. Registry retains status.
- Recharge remains free and uses the original model rules: unpaid ordinary damage at 25%, paid repair at 40%, preserves repair countdown; hacked workplaces must repair before restarting. Separate issue badge still opens the repair popup; ordinary recharge is placed beside that badge when both are present. No economy, game-time, or save schema changes.
- Godot 4.8 headless: 845 city + 644 UI + 124 save = 1,613 passed, zero failures. Test actual map pointer, expiry, successive buildings, pan, build mode, timer layout, issue/hacked handling, citywide cooldown, and immediate saved shift. Prior responsive window tests pass. Physical Android touch/visual QA still pending.

## 2026-12-18 — Prototype v0.39: first-tap recharge, second-tap inspect
- Supersedes the v0.38 body-tap behavior. In normal map inspection, tapping any occupied tile of a workplace that qualifies for the lightning badge recharges the existing session using the same map badge activation path, saves and returns without opening a popup. The next tap opens details normally and never resets an active timer. Direct lightning badge tapping remains supported.
- Hacked, unstaffed, unfinished, disconnected and active workplaces that have no recharge badge open normally; ordinary damaged eligible workplaces recharge at their reduced rate. The separate maintenance badge always opens repair details directly. Build/placement modes remain excluded.
- Verified 845 city + 652 UI + 124 save = 1,621 checks passed, zero failures. Tests include actual pointer first/second tap, unchanged active timer, ordinary damaged and hacked cases, unstaffed inspection and repair badge priority. Android hardware touch and visual QA remain pending. No art, economy or save-schema changes.

## 2026-12-18 — Prototype v0.40: fix clipped premium confirmation
- Reproduced the pending-splice shard confirmation shown in the user's screenshot: after the first layout pass, a long description could temporarily give the scroll/body a width of 871 instead of the intended 376 logical pixels, despite a correctly centered 400px panel.
- Initialize wrapping for direct sheet labels and buttons before they receive text or join the layout. Detach previous menu children before applying new panel geometry; immediately reset scroll/body width to new inner width, and clip transient overflow at panel bounds. Preserve the scroll interaction, modal centering, existing confirmation/cancel actions and premium costs.
- Regression tests use actual splice, construction, expansion, coin conversion and premium pack quote flows with zero shards, transitioning from wider gallery panels. At 360×640, 477×839, 720×1600 and 1200×1600 verify first-frame width, center, wrapped descriptions, both visible actions, and settled disabled-confirm state. 845 city + 715 UI + 124 save = 1,684 passed, zero failures; headless Godot scene started. On-device rendering and touch QA still pending. No gameplay or art changes.
- Splicing result preview now uses two centered lines: 24px profession name (or ???), then 13px Discovered or Undiscovered Profession. Invalid/unselected states keep their plain guidance, and no undiscovered name is revealed. Test both result states, font hierarchy and vertical order.

## 2026-12-18 — Prototype v0.42: Academy, Memorial Park and Gene Therapy Center
- Consolidates the previously local v0.41 clone-services work and the approved revised progression. Academy replaces School (same W09, 2×2 grass, Teacher discovery, population 14, 50,000 coins, 480s construction). Completion permanently enables reproduction through normal Genesis Lab formulas, without staffing. Until completion, known outcomes and parallel copies of pending discoveries are blocked. Existing duplicates remain unchanged; finished legacy School saves migrate and unlock reproduction.
- New profession Caretaker, PG061, Teacher + Farmer, Maintenance category, 120s splice. **Caretaker discovery is locked until Academy completion**, even with both ingredients discovered; locked result name stays hidden and discovery hints exclude it. Academy adds one Caretaker job paying 5 coins/s. 61 reachable professions; dynamic UI totals; 30 staffed workplaces with 194 slots and 3,685 base CPS (5,527.5 full-staffed CPS). Trial balance, not final launch roster.
- Memorial Park replaces Clone Recycling Center: unique 1×1 grass civic utility, Academy completion, Caretaker discovery, population 15, 25,000 coins, 60s construction. No income, no service reward; Retire Clone permanently removes unemployed duplicates from housing or shuttle after a 60s timer. Last clone of every discovered profession protected, including concurrent departures; bed/seat released only on completion; Gallery discoveries remain permanent. Existing recycling-facility saves migrate to Memorial Park.
- Gene Therapy Center: unique 2×1 concrete civic utility, Geneticist discovery, population 40, 250,000 coins, 600s construction; therapy is 1,000 coins and 120s for a different already discovered formula. Name, residence/seat and unemployed status retained. One treatment per facility; unemployed housed/shuttle clones only; no assignment, housing transfer or facility sale during treatments. Pending departures excluded from protective counts. Online/offline timers and save validation, confirmation and stale UI protection. Both facilities use existing placeholder map rendering; no replacement art.
- Tests: 874 city, 729 UI, 134 save checks (1,737 passed, zero failures); verified Caretaker discovery gate, normal splicing before/after Academy, migration, simultaneous clone protection, offline timers, housing and UI. Real Android visual/touch QA and economy playtesting remain pending.
