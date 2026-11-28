# Charlotte – project context

A small Godot 4.7 2D game (GL Compatibility, 1280×720, `canvas_items` stretch) about Charlotte,
a little girl (nicknamed **Chachoue**: her parents and friends call her that; neighbours and shopkeepers say "Charlotte"), on her street in Montréal (Rosemont): her side of **6e Avenue** between
**Rue Dandurand** (left) and **Rue Holt** (right), in autumn. In-game text is in **French** (Québec).

Current state: a living, side-scrolling street. Charlotte walks with ←/→ or A/D (W = ↑, added to the `ui_*` actions by `PlayerControl`) or by clicking/tapping the street; double-pressing the arrow or double-clicking/tapping makes her run; ↑ in front of a door (any `DoorSpot` whose area, or `up_rect`, spans her x) goes through it (`PlayerControl._door_ahead`)
(`Character.running`, `RUN_SPEED` × walk speed, eased; `Character.speed()` gives the current speed).
Interactions: click (or tap) a stray cat or a passerby's dog and Charlotte walks over and pets it. Click her front door
(ground floor of `duplex_charlotte`, n° 5672) to go inside her flat. In her bedroom, click the dresser's drawers to open her
wardrobe and change clothes. Click her desk and it asks what she wants to do (`ui/choice_card.gd`, `ChoiceCard`): her homework of the week (see
Devoirs), or draw (`ui/drawing_pad.gd`, `DrawingPad`: **brushes** (`BRUSHES`: wax crayon with the paper's grain, felt pen, watercolour, spray, rainbow pen, glitter; each works the pixels its own way in `_dab`, three sizes), eraser, **paint pot** (`_flood`, scanline fill with a tolerance and a one-pixel fringe), **pipette**, a colour **mixer** (`_Mixer`: square + hue strip, beside the 14 crayons), shapes dragged out (circle, square, triangle, heart, star, outlined or filled), writing and **stamps** (about fifty in four boxes, `ui/stamp_art.gd` `StampArt.CATEGORIES`, design sheet `tools/stamps.tscn`; **a new stamp = its id in a category + a case in `StampArt.draw`**). **A stamp or a line of writing is laid on the paper first** (`_float`, `_Float`): drag it, pull the corner to resize, the knob to turn, flip, wheel to scale, then "Poser"/Entrée or click elsewhere (`_commit_float` → `_bake`, a one-off SubViewport over the paper). "Oups !" / "Refaire" (`_undo`/`_redo`), "Mes dessins" = the drawer (`galerie/` in the slot, `GALLERY_MAX` 48: every finished drawing, reopen one to go on (`_from` replaces it), put one on the fridge, throw it; `fridge_ok` false at the service de garde). Finishing always files the drawing in the drawer (`DrawingPad.to_gallery`, skipped in test runs) and then hands it over). "Sur le frigo !" saves the
drawing to the game's `user://slots/<n>/drawings/` (newest 4 kept) and sticks it on the kitchen fridge. Delete that folder after tests.
Click the bookshelf in her bedroom to read (`ui/book_reader.gd`, `BookReader`: six short original stories — two set in the neighbourhood, « La ruelle aux trésors » and « Le hibou de la 5e Avenue ». The six books stand on a wooden shelf (`_Shelf`), each a real book (`_Cover`: boards, a spine with its bands, the page edges, the whole first picture shrunk into a frame and the title under it) at its own height, lifting under the mouse; an open book is a real two-page spread (`_Spread`: cream pages with their grain, the fold, a ribbon bookmark, a turned-up corner, the page number, three stars on the last page) with the picture framed on the left and the words on the right, opening on a big coloured letter and sliding in from the side the page was turned; the pictures (`_Art`) are real picture-book illustrations: a sky in two bands with picture-book clouds and hazy hills (stars and a moon at night), a rolling ground with tufts of grass, little flowers and stones, every shape lit from the upper left (`_blob`) and standing on its own soft shadow (`_shadow`), a vignette and a hand-drawn double frame. The settings are drawn as themselves: the back lane is cracked concrete with weeds in the crack and the plexes' brick backs with their galleries (`_plex_backs`), the night avenue is roofs and lit panes (`_roof_line`, `_lit_pane`), indoors is a papered room with a skirting board, floorboards and a rug (`_room`). **A new scene in a story = one case in `_Art._draw` and, if it needs a new thing, one more little `_…` helper**). After a movie night she may let her friends sleep over (`Sleepover`, `house.gd _movie_over` … `_sleepover_morning`: pyjamas lent for the night, sleeping bags on her floor, flashlight stories, shadow puppets, a pillow fight (`world/pillow_fight.gd`, `PillowFight`: everyone stands up with a pillow held as a tool
(`pillow_node`: `grips`, `rest_rot`, `swing`, behind the shoulder at rest and in front for the blow, `_behind`); a click on a friend
sends her running to whack them, a click on the floor runs there, ← → and space work too; the friends hit and run
(`_think`), each blow that lands bursts feathers (`_Feather`) and a "POF !", the one hit is knocked back and laughs; a score and a
45 s bar on top, "J'arrête", then the feathers snow down and everyone sits back on the bags, `house.gd _sit_on_bags`), the night, breakfast). Click her bed to sleep: night falls, "Bonne nuit, Chachoue…", then "Le lendemain matin…" (no day count shown or kept for now; `Season.day` stays 1).
Click the fridge: it opens (`InteriorArt.fridge_open()`) and she takes a random snack (`InteriorArt.snack(kind)`), "Miam !".
Click the hallway TV to turn it on and change channels, then off. `world/tv_shows.gd` (`TvShows`) is the
catalogue of channels, all original (no copyrighted shows or characters): news, animals, cartoon, hockey (the Canadiens in red with the CH at centre ice, against a team in white; real team, Julien's wish), weather, the
sitcom "Les Ratons", cooking, space, music, game show; `TvShows.draw(id, canvas, t, on_for)`. `world/tv_screen.gd`
(`TvScreen`, a `Control`) is one TV for any house: set its `channels` (TvShows ids) to give it its own lineup. Small quests in a notebook (see Quests).

## Run / verify

- Godot binary: `/Applications/Godot.app/Contents/MacOS/Godot` (not on PATH).
- Main scene: `res://scenes/intro.tscn` (title screen) → "Démarrer" / Enter → `res://scenes/main.tscn` (street)
  ⇄ `res://scenes/house.tscn` (inside, through her front door).
- **Every window run is muted and in the background (Julien)**: launch Godot with `--audio-driver Dummy` (no sound; `Music`
  then plays nothing, `Music._silent`) and through `open -W -g -n -a /Applications/Godot.app --stdout F --stderr F --args …`
  so the window never takes the focus (`-g`), then read F. Headless runs (`--headless`: generator, import) need neither.
  **With `open`, pass `--path "$PWD"`, never `--path .`**: `open` doesn't run Godot in the current folder, so `.` opens the
  project manager and the run hangs with no screenshot (2026-11-28).
- Temporary test scenes and scripts go in `zz_*` files at the project root (ignored by git) and are deleted when done.
- Screenshots (use them to check visual changes). Every window must open on the MacBook's built-in screen, never on Julien's
  external monitor: pass `--screen $(tools/ecran_macbook.sh)` (engine arg, before `--`). Godot numbers the MAIN display 0, and
  which one is main changes with how the screens are plugged in (the MacBook was 1, now 0), so never hard-code the index.
  Below, `--screen 1` stands for that:
  - `Godot --path . res://scenes/intro.tscn -- --screenshot=/path/intro.png`
  - `Godot --path . res://scenes/main.tscn -- --screenshot=/path/main.png [--x=1234] [--wait=6]` (`--x` = Charlotte's start x, `--wait` = seconds before the shot)
  - `Godot --path . res://scenes/house.tscn -- --screenshot=/path/house.png [--x=1234] [--wait=1]` (x ≥ 5000 = bedroom)
  - `Godot --path . res://tools/lineup.tscn -- --screenshot=/path/lineup.png [--seed=1]` (character design sheet)
  - `Godot --path . res://tools/animals.tscn -- --screenshot=/path/animals.png [--focus=x,y --zoom=3]` (cat coats/poses, squirrels,
    dog breeds, Charlotte petting a cat and dogs; use focus/zoom to inspect details)
  - Add `--season=winter` (spring, summer, autumn, winter; or printemps/été/automne/hiver) to any of these to see a season.
  - **Nothing left behind at exit**: a plain run must end with no "leaked" warnings. A node a scene makes but never adds
    to the tree has to be freed with it (`StreetScene._unparented()`, listing the cross-street templates, a lane's
    avenues and its own `_wind`/`_control`, freed on `NOTIFICATION_PREDELETE` — a street is also instantiated with no
    tree at all just to read another street's `layout`), and the `Sfx` / `Music` autoloads drop their players' streams
    in `_exit_tree`. Check with `Godot --screen 1 --path . --quit-after 150 --verbose res://scenes/main.tscn -- --no-save`.
  - **Never overwrite a save**: any run that opens a scene by itself (a test scene, a runner that instantiates `main.tscn`…)
    must pass `-- --no-save`, or its `Saver` writes over the game in progress. `GameState.enabled()` is false for
    `--no-save`, `--screenshot=`, `--x=` and `-s`/`--script` runs, and for nothing else.
  - `tools/fuzz_interact.tscn -- --no-save --scene=res://scenes/x.tscn [--from=N]` calls `interact` on every interactable of a
    scene to flush out script errors (prints `NEXT=i` when one changes the scene: run again from there; `END` when done).
  - Logic tests (clicks, quests, scene changes): headless `extends SceneTree` scripts run with `-s`, with their own quit
    timer; send clicks straight to `scene._control._unhandled_input(event)` (headless window size skews `Input.parse_input_event`).
    Windows only for screenshots, and they must quit by themselves.
  - Add `--quit-after 2000` so a run can never hang; after editing SVGs or adding a new `class_name` script, run `Godot --headless --path . --import` first
    (otherwise the new class is "not declared").

## Layout

- Streets extend `world/street_scene.gd` (`StreetScene`): it builds sky, skyline, houses, cross streets, sidewalk, trees,
  lamps, hydrants, racks, passersby, cats, squirrels, Charlotte and the camera from data the street sets in `_init()`
  (`layout`: ordered house SVG names; `cross_streets`; `trees_after`, `lamps_after`, `hydrants_at`, `racks_at`,
  `squirrels_at`; fractional values = position across a building), plus hooks (`_start_x`, `_walk_bounds`,
  `_build_cross_streets`, `_decorate_house`, `_build_landmarks`, `_build_doors`, `_build_sidewalk_props` (against the
  buildings, behind people), `_build_extra_props` (curbside, in front of people)).
- **A street is ONE scene per side** (Julien, 2026-11-13, for every street and every future addition): all its blocks end to end
  in one `StreetScene`, never a scene per block. Extending a street = adding the block to that side's scene; a street still in
  pieces gets merged. In such a scene every `_add_corner` / `_add_across` names its stretch of sidewalk (`side` / `stretch`
  -1 or 1), since the scene holds several; crossing a cross street inside it is an ordinary crossing. A merge shifts the saved
  x: bump the save `version` and move old positions in `GameState._merged_scene`. The plate names the side by the compass
  ("6e Avenue, côté ouest", "Rue Masson, … (côté nord)"), never "de l'autre côté".
- **Charlotte's side of 6e between the green lane and Holt is drawn from Street View** (`reference/streetview/6e-avenue/5640…–5732…`,
  2026-11-13): brick duplexes on two floors with their outdoor stairs, `six_5640`, `six_5644`, `six_5648`, `six_5652`, `six_5660`
  | her neighbours, her house | `six_5688`, `six_5692`, `six_5700`, `six_5712` | the twins' | `six_5718`, each slot at the 700 px
  of the invented plex it replaced so nothing else moves. **Charlotte's house and the Turcottes' are never touched** (Julien), and
  her two neighbours (`duplex_voisin_gauche` / `_droite`) stay as drawn from Julien's photos. Pistache's owner (5684) lives in
  `duplex_voisin_droite`, which is 5680–5684.
- Charlotte's block, every side a `StreetScene` seen from across the road, walking right goes round it clockwise:
  `scenes/main.gd` (6e Avenue, `street_key` "6e", plate "6e Avenue, côté ouest": its whole west side, Masson left, Dandurand, her
  block, Holt right), `scenes/holt.gd` (Rue Holt: 6e left, 5e right,
  plex_13–16, 28), `scenes/cinquieme.gd` (5e Avenue: Holt left, Dandurand right, the school across it; plex_17–26 and 29–36 and both lane
  entrances), `scenes/dandurand.gd` (Rue Dandurand's north side, 3e left to 7e right, dépanneur Xin-Xin's real front `depanneur_front` on her block; see
  **Rue Dandurand, 3e to 7e** below).
  Cross-street `facing` by Montreal's compass: from 6e they run west (Mount Royal), from Dandurand north, from 5e east,
  from Holt south. New corner/side walls in the generator: `holt_nord`, `holt_sud`, `cinq_holt_ouest`, `coin_5e_holt`,
  `coin_5e_dandurand`, `dandurand_sud` (`VARIANTS` is 36: plex_27 on Dandurand, plex_28 on Holt, plex_29–36 on 5e, counted from the Google map).
- **The school's side on 5e Avenue at Dandurand** (`cinq_ecole`, kind `school_5e`, `_school_5e`, from Julien's picture
  `reference/ecole.png`): orange-red brick on three floors over a pale parged basement, the basket-weave band under a white
  stone water table, red double-hung windows with small panes (`_red_sash`: a flat arch of bricks on end, the reveal's shade, blinds in the lower
  sash, a deep sill and its shadow; spaced as on the picture, half a window of brick between two, a little over half a floor
  tall: Julien found the first ones packed one on the other), two narrow bays between pilasters with brick
  diamonds (a red louvred vent in the first), the stone plaque, the lower right wing, and **the door Charlotte takes to the
  daycare (service de garde)**: black under a grilled transom, in its stone surround and hood, up three steps (`door_x` 820 in
  `doors.json`). In `cinquieme.gd` it has a "SERVICE DE GARDE" plate beside it and a click (`_build_school_door`): for now she
  only says so; the daycare's scene will go through that DoorSpot. The 6e side (`ecole_6e`, `_school_side`) is unchanged.
- **5e Avenue, both sides, drawn from Street View** (`reference/streetview/5e-avenue/`, walk `5e-avenue-massonholt`, 2026-11-14):
  `scenes/cinquieme.gd` (east side, `street_key` "5e": Holt left, her block's back `cinq_5739`…`cinq_5605` at the old slots'
  total widths so the lanes and saves don't move, Rue Dandurand, then the school's block `cinq_ecole`, `cinq_cour`,
  `cinq_appartements`, `cinq_haie`, `cinq_stationnement`, `cinq_annexe`, `cinq_presbytere`, Rue Masson, `masson_2846_cote`) and
  `scenes/cinquieme_ouest.gd` (west side, `street_key` "5e_ouest", plate "5e Avenue, côté ouest": Masson left, `ouest_5400`…
  `ouest_5752`, four lanes that aren't hers `ruelle_cinq_ouest_*` (NOT_OUR_LANE), Holt right). Crossings over 5e at every corner
  (`_add_across`, keys "5e_ouest_from_5e_<corner>" / "5e_from_5e_ouest_<corner>"), Masson's north side round the corners both
  ways ("5e_from_masson", "5e_ouest_from_masson", "masson_impair_from_rue_5e_…"), Masson's REAL_AVENUES up 5e. Generator kinds
  added for it: `walkup` (plain brick walk-up, `cols`, `doors`, `wood_balconies`) and `infill` (charcoal base with garages, white
  top storey), lot styles `hedge`, `church_lot`, `annex`; `presbytere` with `porch: false` for its side. Caramel's home 5679 is
  `cinq_5685`.
- **The east side of 6e Avenue**, the odd numbers (`scenes/sixieme_est.gd`, `street_key` "6e_est"; plate "6e Avenue, côté est"),
  from Holt (left) past Dandurand to Masson (right) in one scene; drawn from the Street View pictures (`reference/streetview/`, `docs/drawing-from-streetview.md`).
  Seen from her own sidewalk across the street, so Holt is on the LEFT and Dandurand on the right; left to right: the corner
  across Holt (`impair_holt_nord`, a side wall), Rue Holt, the corner house with its fenced yard (`impair_coin_holt`, kind
  `corner_yard`: terracotta base, white pickets between brick piers, a gate under two lanterns, a red board fence with a
  lattice top, the yard's big tree, cedars), the lane near Holt (`ruelle_impair_holt`, kind `lane_odd` "holt": gravel, that
  board fence, the yellow children's sign), then 5713, 5707, 5699, 5689 (kind `modern`), 5685, 5679, 5677, 5669, 5661, 5655
  (the mansard), 5649, 5641 (kind `modern`), 5637 (the white bungalow, kind `bungalow`), 5631 (striped awnings), 5621 (cream,
  pressed cornice), 5615, the lane near Dandurand (`ruelle_impair_dandurand`, kind `lane_odd` "dandurand": asphalt, the one-way
  sign, a chain-link fence), 5601 (the gabled block of the 1990s, kind `gables`), Rue Dandurand and the corner across it
  (`impair_dandurand_sud`). Each `impair_*` entry of the generator names its pictures. She gets there by the crosswalk over
  6e Avenue at either corner of `main.tscn` (`_add_across`) and comes back the same way; its corners turn onto Holt and
  Dandurand east of 6e (the stretches of `holt.tscn` and `dandurand.tscn` across 6e from her block, keys "holt_from_6e_est",
  "dandurand_from_6e_est"), and from those stretches back round onto it ("6e_est_from_holt", "6e_est_from_dandurand"):
  `_add_corner(…, side)` takes the stretch left (-1) or right (1) of the gap instead of her block's. Her lanes are on the
  other side, so these two only get a line from her (`NOT_OUR_LANE`). Duplex or triplex was counted on the main pictures
  (5661, 5621, 5615 and 5601 have three floors, the rest two): see the note in the guide about the close-ups. The vistas down 6e from Holt and from Dandurand show these real facades (`_walls_along("res://scenes/sixieme_est.gd", …)`).
  **What the odd side shares is generator options any plex can take** (all off by default, so no other house moves):
  `parapet: "mansard"` (`_mansard`: slate face between two brick fire walls) and `"corbel"` (`_corbel_parapet`: brick
  dentils, raised middle), `canopy` (`_alu_canopy`: the deep white aluminium canopy over a top balcony, on brackets, no
  posts), `stripe_awnings` / `stripe_color` (`_stripe_awning`: red-and-white canvas over each balcony) and `door_awning`
  (one over the street door), `balconies` (one span per flat instead of one gallery), `balcony_floors`, `door_floors`,
  `stair: []` (no outdoor stair), `pilasters` (stone strips up the front), `muntins: "x"` (diagonal lattice in the upper panes),
  `fence: "wood"` / `"chain"` (`_wood_fence`, `_chain_fence`), `frame` (the colour of `_casement` windows), and `door_x`
  (no civic number plates on them: Julien wants numbers only where he asks, Charlotte's and the twins' houses) (any kind of building can name its door for `doors.json`, so it gets its doorbell on Halloween night). Helpers: `_casement`,
  `_glass_rail`, `_hydrangea`, `_cedar`, `_lantern_post`.
- **6e Avenue between Masson and Dandurand** (the left end of `main.tscn` since the merge, and the right end of `sixieme_est`), drawn
  from `reference/streetview/6e-avenue/5360…–5590…` and `5385…–5601…`. West side (main): the side of the Banque Nationale across
  Masson (`masson_2892_cote`), Rue Masson, the long side of Église Saint-Esprit (`six_sud_eglise`, kind `church_side`: rock-faced
  stone bays between buttresses, round-headed windows, red basement doors in pairs, the tower at the Masson end) and its parish
  hall (`six_sud_salle`), the modern apartment block behind its court (`six_sud_appartements`, kind `apartments`), the schoolyard
  (`six_sud_cour`, `lot_style` "court"), the school's gym (`six_sud_gymnase`, kind `gym`) and the school's own side on 6e
  (`ecole_6e`, kind `school_side`: red-brown brick over a tall grey parged basement, a stone water table and a band of basket-weave
  brick, maroon double-hung windows in pairs under flat brick arches, barred basement windows, the copper cornice; its Dandurand
  end is the side of the front's corner pavilion, taller, under the pavilion's own copper cornice and stone band). East side (sixieme_est, Dandurand on the left there): the red-painted 5595, the triplexes 5581–5551 with their
  outdoor stairs, the lane (`ruelle_six_est_sud`, not hers: a line only), the triplexes 5535–5459, two 1960s duplexes (5455,
  5435, kind `modern`), the parking lot and the little square (`masson_lot` "parking" / "plaza"), the side of 2901 Masson, Rue
  Masson, the side of 2902 across it. Keys: "6e_from_masson", "6e_from_6e_est_masson", "6e_from_6e_est_dandurand_sud",
  "6e_est_from_masson", "6e_est_from_6e_masson", "6e_est_from_6e_dandurand_sud"; from `masson_impair` the 6e corner turns into the
  west side from the stretch left of it, the east side from the right. `main.gd` and `sixieme_est.gd` tell the town map where
  Dandurand lies along them (`_dandurand_f`).
- **Rue Masson** (built block by block from `reference/streetview/`, INDEX.md "Rue Masson 2000–3400"): **one scene per side of the
  whole street** (Julien: so she isn't forever crossing into another scene), `scenes/masson.gd` with `@export side`:
  `masson_impair.tscn` (the odd numbers, the NORTH side, seen from the south sidewalk, the 1re on the left) and `masson_pair.tscn`
  (the SOUTH side, the 9e on the left), `street_key` "masson_<side>". Each side is put together at load (`_setup`) from `BLOCKS`
  ("<block>_<side>": layout with the corner across each avenue at both ends, `avenues` [gap, name, width], trees with
  `tree_shift` clear of the signs, lamps…, `signs` = shop names as labels on the sign band (302 above the facade's foot), `logos`
  = the chains' real logos from `art/brands/` (SVGs imported at `svg/scale=4.0`; a 4th value = their own height on the facade),
  `texts` painted on a wall, `panels` = small boards) in the order `ORDER` gives: shared avenues once, the inner corner side walls
  dropped, indices shifted (`_side_data`, `blocks` = where each block's buildings run). **A new block = one BLOCKS entry per
  side, its place in ORDER, its facades in the generator.** The plate names the block she is in (`room_name()`, read by
  PlaceLabel); the map puts her at the sheet's foot between the 1re and the 9e. Every avenue has a crosswalk over Masson at BOTH
  its corners (`_masson_crossing`, each from its own stretch): it loads the other side with her at the same corner (keys
  "masson_<side>_from_<gap>_<block>", the block on that side of the avenue, or "bout" past the last avenue at either end:
  `_corner_name`; also the F1 menu's entries). The avenues aren't turned into yet, and Masson
  isn't reached from her block yet (only the debug menu). Facades: the generator's "Rue Masson" section, kinds `commerce` (`_commerce`: brick or `upper: "frame"`
  flats over a row of `_shopfront`s with sign bands, awnings, gooseneck lamps, fruit crates, a residential door, the lily
  mural; options `upper: "stone"` rusticated grey stone, shop `ribs` a corrugated sign band, `stone_frame` pale stone piers and
  coping, `roof_rail` a terrace's wooden rail) and `bank` (stone), `church` (`_church`: Église Saint-Esprit, its tower, three
  doors, buttresses, the flight of steps, the grounds; the tower's top isn't in any picture), `presbytere` (over `_building`:
  buff zigzag friezes, copper band, the columned porch), `masson_lot` (the gap at 2876: backs, a painted shed, a tree), plus
  `*_cote` side walls of the corners across the avenues; `_back_row` draws hazy buildings behind open ground so the distant
  city doesn't show as a grey slab. Built: the whole street from Rue D'Iberville to Boulevard Saint-Michel, both sides (gaps `rue_iberville`, `rue_molson`, `rue_1re` …
  `rue_9e`, `rue_10e`, `rue_stmichel`; `AVENUE_NAMES` gives each its article for the plate). **D'Iberville–1re** (blocks
  `iberville_molson`, `molson_1re`, from `rue-masson/2421…–2593…`): north side the site hoarding papered with posters
  (`lot_style` "hoarding"), a little bakery, a long low beige building, the Maxi set back behind its lot and red hedge
  ("supermarket"), shops up to 1re; south side the park ("park") between 1re and Molson, the gas station ("gas") and the McDonald's
  with the condos behind ("fastfood"). **9e–Saint-Michel** (`9e_10e`, `10e_stmichel`, from `3151…–3245…`): Postes Canada,
  Tabagie Impériale, Boulangerie Ange, Pastero / Juste Nouilles, Ongles Sunny, Le Lunetier at 10e, a parking lot, the long block of
  Alimentation Poivre & Sel and Jean Coutu; south: Renaissance fripe at Saint-Michel, Econofitness, Subway, a black modern front at
  10e, the new block with the brasserie, the red-brick row with Yellow / Sports Uptown / Mystik to 9e. Saves from before carry
  their x over (`GameState` version 4, `MASSON_NORTH_GAINED` / `MASSON_SOUTH_GAINED`). 1re to 9e was **revised 2026-11-12 from front pictures only** (the first
  drawing used pictures taken from the avenues, i.e. the corner buildings' sides: lots, murals and setbacks that aren't on
  Masson). 1re–2e (north: Boni-soir, Domino's in black brick under `parapet: "crenel"`, Le Jardin de Mathilde and Les Cœurs de Jupons under the same white brick, the
  Yoga D.N.A. / Phở / juice bar block at 2e; south: the TELUS block at the sidewalk with Koodo, white balconies at its 2e corner,
  a small parking lot, and the fire station Caserne 29 at 1re, its glass garage doors a shopfront `front: "garage"`, `_garage_bay`),
  2e–3e (north: the Paulines block at 2e, then one condo building to 3e with balconies set into the wall, `loggias` and
  `upper_piers`, the SAQ at the corner; south: Place Dollar at 3e, "Les fleurs poussent encore" over dark granite, Monteiro,
  the charcoal brick building, Pista at 2e), 3e–4e (north: the old bank at 3e as a `bank`, the green-framed building running on
  to its neighbour, the boulangerie, Service Comptant in brown brick at 4e (its mural is on its side); south: the scroll parapet
  and yellow canopy at 4e, Jean Coutu, the red brick yoga studio at 3e, "Yoga chaud | Pilates" in `texts`), 4e–5e (north:
  BANCO/La Corvette, Pattes & Griffes under `parapet: "stepped"`, Pizza Pizza on two floors, the café Trou. in cream siding, BMO; south: Dollarama, the
  Fruiterie au Melon Miel in the same buff building, the corner at 4e), 5e–6e (north: the presbytery and the church; south:
  the Banque Nationale, one narrow brick building with set-back balconies, the grey stone row with L'Oeufrier and the Tabagie),
  6e–7e (north: Fraîchement Bon at the 6e corner, Poulet Rouge, the Aquarium row, the old bank at 7e; south: the Tim Hortons
  building with its shops, the RONA in grey stone with its brick panel (`metal_panels` [x0, x1, colour]), Fido at 6e), 7e–8e
  (north: Première Moisson, the two-floor sandwich shop, the brick row, the Brûlerie St-Denis in stucco with `quoins` at 8e;
  south: the restaurant at 8e, Milot and Raposo, the `scroll` parapet, Tandoori Masson, the Couche-Tard in grey stone brick)
  and 8e–9e (north: Méga Vrac in cream brick at 8e, the Lalonde hardware store with its SICO sign, grey stone, the pub's
  `upper: "rubble"`, the café at 9e; south: the corner at 8e, a little square at 3102 (`lot_style` "plaza"), the scroll
  building, Poke Monster under `upper: "siding"`, the cream building with its crenellated parapet, Chic!, Bossa, the corner at 9e).
  `TownMap._here` reads
  the block from the key and puts her at the sheet's foot between its avenues. **Masson has a crowd of pedestrians** (Julien, 2026-11-23: there were none): `masson.gd _build_passersby` adds one person about every `CROWD_EVERY` (520) px, spread along the street, with a random generator of their own (adults, teens, seniors, some with a dog; none on Halloween night). **Halloween won't be played on Masson
  (Julien): don't spend time checking it there**; it is only kept from breaking (`StreetScene.gives_candy = false`, and
  `StreetScene._moon_x()` so the moon isn't drawn over a tall facade).
- **Parc du Pélican** (Julien, 2026-11-21: the park of the playground, swimming pool and sliding activities to come; the city's real park, 2590 rue Masson, between 1re Avenue and Molson, montreal.ca/lieux/parc-du-pelican): `scenes/parc_pelican.tscn`, `parc_pelican.gd` (a StreetScene with its own `_ready`, like the schoolyard), art in `world/park_art.gd` (`ParkArt`). Entered from the gate in the lawn of `masson_2560` on Masson's south side (the generator leaves a gap in the fence between two stone pillars; `masson.gd` SHOP_DOORS' 4th value "park": no bell, `flags.park_from_x` remembers the gate for the way back). What the city lists is there, left to right: the gate and sign, the wading pool (pataugeoire, under-tens, a water mushroom in summer), the dog park (two dogs running), the chalet (grey block, dark roof, green doors, hedge), the big outdoor pool (lifeguard's chair, ladders, parasols), the playground (big structure with slide, swings, sandbox, spring riders, rubber surface), the basketball court and a ping-pong table, the sliding hill; the city's coordinates only fix the wading pool west of the dog park and the chalet, the rest of the order is ours. Seasons: pools open in summer, tarped in autumn, drained in spring; in winter the big pool is the free-skating rink, the court the hockey rink with boards and nets, the hill white with children climbing and sliding down it. Ground features lie FLAT behind the line she walks on (`ParkArt.flat`), tall ones stand. Each place is a `SPOTS` entry (id, x, half width, where she stands, [summer line, winter line]) where she only says what she will do; **things to play with come first** (`_play_spot`, the first interactable under a click wins): she rides the swings (the middle one, driven by `_Piece.ride_k/ride_a`), bounces on a spring rider, climbs the little tower's ladder and slides down the slide, builds a sandcastle (kept in `flags.park_castle`), wades into the wading pool and splashes (summer), drinks at the fountains, shoots a basket (summer) or a puck into the net (winter) and rallies at ping-pong; the dogs bark when clicked, the sign carries a little pelican. (`seat_h` of a seated `Character` is in WORLD px, not character units.) **Quest "luge"** (`world/luge.gd` `Luge`, after "anniversaire", winter; Julien: sledging with Papa on the small mountain of the park): Papa asks in the salon and waits at the front door (`house.gd`), which takes them to the park ("Papa t'amène glisser…", `Luge.PARK_START_X`); Papa stands at the hill's foot (`_build_luge`), hands her the sled, and the hill's "!" runs `_luge_run` three times: alone, then both on one big sled, then a race on two sleds (she wins); the gate is shut meanwhile; then home for a hot chocolate, quest done. A new piece = a static function in `ParkArt` + a line in `_build_park_pieces` and a case in `_Piece._draw`.
- **Masson's fronts are aged and given depth by a layer of their own** (generator section "Rue Masson: age, depth and small
  fittings", 2026-11-14), which never touches what other streets share: `_masson_wear` (the coping's shade, soot run down from
  under it, single bricks fired darker or paler on the wall's own courses, a repointed patch), `_window_under` (the sill's
  shade and the rain's dirt under every window, drawn before it), `_masson_coping` (joints in the metal coping and, by the
  building, a soldier course, a stone string course or nothing), `_brick_patch` (real courses in the stepped, crenellated and
  scrolled parapets), a moulded belt, plinths and pier caps, sign boards with their fixings, the sky in the top of the glass
  (`skyrefl`), real shop doors (leaf frame, closer, pull, drawn over the bulkhead), sewn awnings, panelled flats' doors, bevelled
  ashlar. **Rules**: its random numbers come from `_wr` (seeded per building), never `rng`; the gradients `grime`, `skyrefl`,
  `castr` exist only in facades named `masson_*` (`_svg`), so use them nowhere else; shared helpers (`_bricks`, `_window`,
  `_flat_parapet`, `_cornice`…) stay as they are and Masson draws over them.
  **The wall's age is shared with the whole game** (Julien, 2026-11-14): `_building()` (every plex and side wall) and `_walkup`
  call `_masson_wear`, `_window_under` and `_masson_coping` too, since those only need the shared `drop` / `shade` gradients.
  The four houses in `UNTOUCHED` (Charlotte's, the twins', her two neighbours) are skipped: after a regeneration
  `git status --short | grep duplex_` must be empty, and so must `grep decor/over` (the wear is on the wall, under the night's
  "over" layer). The school's four drawn sides and the gym are aged too (2026-11-18): `_masson_wear(y0, y1, brick, xa, xb)` takes
  an optional x range for a front made of blocks of different heights. Other kinds with a drawing of their own (`modern`,
  `infill`, `gables`, the dépanneurs…) are not aged yet.
- **Rue Dandurand, 3e to 7e, both sides** (2026-11-19, from `reference/streetview/`: INDEX.md "Rue Dandurand 2650–3050 (impairs / pairs)",
  ranges with close-ups, and the walk "Rue Dandurand 3e–7e" for the corners; both are in `utils/streetview/places.json`). One scene per side:
  `scenes/dandurand.gd` (north side, odd numbers, `street_key` "dandurand", plate "Rue Dandurand, côté nord": the corner across 3e,
  3e, the dépanneur 7 jours at the corner (`dand_2701`, `shop_span`, its words a label), buff and salmon triplexes with pale quoined
  window surrounds, two duplexes of the 1970s over their garages, 4e, the grey stone triplex with the blue stair, the red rows with
  their crests, the tan triplexes, 5e, her block: 2851 (the Dandurand face of `cinq_5605`), 2853, 2865, 2879 (they replaced the
  invented plex_11, 12, 10, 27) and Xin-Xin **(never touched)**, 6e, the walk-ups and the 1970s block to 7e, the corner across 7e) and
  `scenes/dandurand_sud.gd` (south side, even numbers, `street_key` "dandurand_sud", plate "côté sud", 7e on the LEFT since it is seen
  from the north sidewalk: the corner across 7e, the triplexes to the painted red corner at 6e, 6e, **the school's front `ecole`, the
  whole block**, 5e, the long side of 5594 5e Av. (`dand_2828`, `dand_2820`), the duplexes to 4e, 4e, the triplexes to 3e, the corner
  across 3e). Facades `dand_*` are the generator's `const DANDURAND` (appended to the configs in `_init`). Generator options added for
  them (off by default): `lintel_style: "quoin"` (the pale quoined surround), `shop_span: [x0, x1]` on a plex (`_corner_shop`), and the
  kind `garage_plex` (`_garage_plex`: two flats over a parged garage level; `windows`, `doors`, `garages`, `porches`, `balconies`,
  `stone_panels`, `awnings`, `quoins`). The spiral stairs some of them have are drawn as curved stairs (spirals are the lanes').
  Corners: she turns onto 5e and 6e from both sides (keys "5e_from_dandurand_sud", "6e_est_from_dandurand_sud"…; the avenue scenes
  turn into the south side with "dandurand_sud_from_rue_5e_e" etc.); **every corner's crosswalk over Dandurand goes to the other side
  at the same corner** (`_add_across`; keys "dandurand_sud_from_nord_<gap>_<o|e>" and "dandurand_from_sud_<gap>_<o|e>", o = the corner
  west of that avenue). 3e, 4e and 7e have no scene yet: generic vistas, crossings only. On the south side the school's front door
  only gets a line from her (`SCHOOL_DOOR`: the pupils go in by the yard), its name board stands on the lawn (`SchoolBoard`), two young
  trees on the lawn (`tree_shift`). The town map places her by the avenues round her (`TownMap.DAND_GAPS`, `_street_map_x`, shared with
  Masson) and opens Dandurand 3e–7e from 8 years old. Saves from before (version < 5) in `dandurand.tscn` start again in front of
  Xin-Xin. Pistache's `found_at` is 18.6 (`dand_2853`).
- The 6e/Holt corner follows `reference/coin_holt/6eme_coin_holt.png`, `reference/coin_holt/holt_coin_6eme.png` and `reference/ruelle/entree_ruelle_6eme_coin_holt.png`:
  generator kinds `corner_holt` (`coin_holt`: long brown three-storey, stepped white lintels, diamonds, the beige
  corrugated annex with its shingle awning, the red corner window), `ohbon` (dépanneur Oh Bon! on Holt: red storefront,
  checkerboard under the white stairs, canopy with red fascia, light-box sign; "OH BON!" / "DÉPANNEUR" as labels and
  the red "OH / BON!" neon in the big window, a generic "BIÈRE" neon, in `holt.gd`, no real logos on it yet; `world/neon_sign.gd`,
  `NeonSign`: glowing, flickering window neon) and the Holt-side
  `ruelle` entrance (iron stair, conduits, tags, garage door, one-way sign, the post for the "RALENTISSEZ" sign).
- **Generic plexes down a vista are volumes, not paint** (Julien, 2026-11-18, twice: "drastically better", then "the textures
  aren't pretty and the balconies are right in front of the windows"): a wall of kind "plex" is drawn whole by
  `CrossStreet._plex_row` on ONE floor height (`fh`): each storey has its floor line, two windows (`_plex_window`: stone lintel,
  frame in the building's colour, sky or lit glass, the reveal's shade, muntins up close, sill) and a door (`_plex_door`: the
  street door at the foot, an upper flat's glazed door onto its balcony); the balcony of an upper storey sits ON its floor in
  front of that door, so its railing hides the bottom of the windows as on a real plex, **with no posts under it** (Julien),
  its underside shaded with joists when above the horizon (`_balcony`); the outdoor stair comes down from the first one, the
  door's steps (`_steps`), a bracketed cornice (`_cornice`). Each building has its own brick (`PLEX_BRICKS`, the first one keeps
  the corner's colour), frames (`PLEX_FRAMES`) and door (`PLEX_DOORS`), real brick courses with staggered joints and darker
  bricks up close (`_brick_courses`, its own RNG), and a stone base (`PLEX_BASE`). Snow on ledges in winter. Other kinds (shop,
  school, garages…) keep `_wall_details`. The vista is drawn once, so this costs nothing per frame.
  Each plex also has its material (`w.material`: "brick", "stone" or "siding"; `_wall_texture` draws brick courses, stone blocks,
  or boards with white corner boards), a sun-to-shade gradient along its face, curtains in some windows and window boxes in
  others, and a little front yard (`_front_yard`: season shrubs, a mound of snow in winter, a low iron fence).
- Vista detail (`CrossStreet`): street trees drawn from two `PropArt.tree` textures (`_tree_tex`, own RNG) in their pits at the curb (`TREES_LEFT`/`TREES_RIGHT`, between the poles and lamps, `TREE_FROM_CURB`; never mid-sidewalk),
  hazier with distance; utility poles and wires down the left curb (`_poles`); sidewalk joints, gutters, a manhole
  (`_street_details`); walls with brick courses, cornice lip, building edges, window lintels/sills/mullions; plex walls
  with doors and steps, iron balconies on the upper floors and the outdoor stair; lanes as a board fence and a tree.
  A building taller than the one before it shows its end wall above that one's roof (`_end_wall`, drawn first, far to
  near, so nearer facades hide the rest); street lamps down the right curb (`_lamps`); the next
  street down the vista is a "cross" gap (from `_walls_along`) with crosswalks painted across our road.
- Église Saint-Esprit (from Julien's `scenes/eglise-masson-1/2.png` and Street View): ONE great pale tower in the middle of its
  Masson front (`_se_tower`: shaft, belfry with pinnacles, no spire), the right aisle's pale block running to the 6e corner on
  rough grey stone (`_rough_stone`); on 6e (`six_sud_eglise`) the same corner block, then the grey nave, and that tower rising
  over the roof at the Masson end. Up 6e from Masson the side wall is cut at its roof (`crop` on a vista wall) and the tower is a
  volume of its own, its east face running back from the Masson front (`CrossStreet.towers`, `_tower_face`, set by
  `masson.gd _church_tower`). Textured vista walls are drawn in strips about 6 px wide on screen, or their level lines saw.
- **Lines on a vista wall are straight** (Julien, 2026-11-21: bricks, roof lines and floor lines of a vista were sawtoothed): a picture laid on a receding wall is drawn ONLY by `CrossStreet._wall_grid` (a mesh of columns down the depth and as many rows as it takes, `draw_mesh`; never `draw_polygon` with a texture, whose two triangles bend every level line into a V; the mesh is kept in `_wall_meshes` or the canvas loses it). `_wall_grid` measures the bend of each cell (`CrossStreet.worst_bend`) and refines rows, then strips, until it is under `MAX_BEND` (0.75 px). **Run `tools/check_walls.tscn` after touching any vista or wall** (a muted background window: `open -W -g -n -a /Applications/Godot.app --stdout F --stderr F --args --path . --screen $(tools/ecran_macbook.sh) --audio-driver Dummy --quit-after 30000 res://tools/check_walls.tscn -- --no-save`, read F for "OK"): it loads every street, fails above the limit, and fails if `cross_street.gd` gains another textured `draw_polygon`.
- Vista walls built from a real street carry that building's own facade texture (`w.tex`, `w.flip` from `_walls_along`)
  laid in perspective in thin strips (`CrossStreet._textured_wall`): its doors, stairs, balconies, bricks, season decor.
  Drawn walls (the corner building's side, the other blocks across) get exposed brick courses and staggered joints
  (`_bricks`). Planted curb extensions on both curbs past the corner and either side of the next crossing
  (`_curb_gardens`).
- **A vista shows the real buildings of the street it looks down, whenever that street is drawn** (Julien, 2026-11-13, for every
  scene and every future street): build its walls with `_walls_along`, never generic plexes, and when a new street is drawn,
  revisit the scenes whose vistas look down it. `_walls_along(script, gap, direction, ours, setup)` now runs on past the next cross
  street (a "cross" gap of its real width) block after block, up to `VISTA_REAL` deep, then generic plexes; `setup` sets
  properties on the scene before reading its layout (Masson: `{"side": "pair"}`). Masson's avenues that are drawn are listed in
  `masson.gd` `REAL_AVENUES` (6e from the north side); 6e Avenue's two scenes look down Masson at its real facades.
- Cross-street vistas show the real street that runs there: `StreetScene._walls_along(script, from_gap, direction)`
  reads that street's `layout` (its scene script's `_init`) from our corner to its next cross street, giving each wall
  its building's width, height, kind (`_wall_kind`: ohbon, corner_holt, shop = Xin-Xin, garage, school, gap = lane,
  plex) and its wall's colour and material read off its facade (`_wall_look(tex)`, cached per texture: a dense grid over the
  wall's middle rows, skipping glass, the most common colour wins; pale and grey = "siding" / "stone", else "brick";
  `_wall_color` returns its colour); generic plexes beyond.
  The first wall is the corner building's side, so it takes our own corner facade's height and brick (`ours`). Only the side across the street
  (another block) is still hand-written.
- **Every corner building shows its side down the vista, at every intersection, present and future, and it is THE SAME
  building seen from either street** (Julien, 2026-11-18 and 2026-11-19: a three-storey corner over a two-storey first wall
  looked flat; then the corner of Dandurand and 5e showed down 5e a grey clapboard plex with balconies instead of its own brick,
  charcoal and white face): `StreetScene._join_corners()` runs after every street's `_build_cross_streets` and settles the first
  wall on each side of each cross street, finding our corner building in our own `layout` (never name it by hand: `_walls_along`
  has no `ours` any more, a stale hand-written name gave a corner the look of a building since replaced):
  - when the cross street is drawn, that wall is the other street's own picture of the building (its first facade from the
    corner) and it is ALWAYS kept, its roof fitted to ours (`fit_top`: `CrossStreet._textured_wall` stretches the picture a little);
  - when it isn't (a generic vista), it is the building's flank (`kind` "side", `CrossStreet._side_wall`: our front's colour and
    material, a few windows, never a door, a balcony or a stair) for `SIDE_DEPTH`, then the plexes beyond;
  - open ground at the corner (no roof line) becomes a "lot".
  **The two faces of a corner building must agree** (height, materials): when a building at a corner is drawn or changed, run
  `Godot --headless --path . -s res://tools/check_corners.gd -- --no-save`, which loads every street and lists the corners whose
  two pictures differ by more than `CORNER_FIT` (`StreetScene.corner_mismatches`; a debug run of a street warns too), and fix the
  generator until it prints "OK" (exceptions with a reason in `CORNER_FIT_EXEMPT`: the church). Fixed that way on 2026-11-19:
  `six_est_sud_5595` (3 floors, the side of `dand_2902`), `holt_nord` (2 floors, the Holt side of `impair_coin_holt`),
  `masson_2892_cote` (2 floors, the Banque Nationale's side).
- Before 8 (`StreetScene.CROSS_AGE`, `GameState.age`) Charlotte can't cross a street ("Je n'ai pas le droit de traverser
  toute seule !"), so her world is the block: its four corners and the lane. It goes through `DebugMenu.blocked()` like
  every other limit (see **Limits on where she may go** under the debug menu).
- The back lanes, `scenes/ruelle.gd` (extends `StreetScene` but builds its own `_ready`; art in `world/lane_art.gd`,
  `LaneArt`, from `reference/ruelle/`). The block's lanes make an H (map): one script, three scenes by `@export lane`:
  `ruelle_dandurand.tscn` (the green cross lane, 6e → 5e, parallel to Dandurand, seen looking north: 5e left, 6e right),
  `ruelle_holt.tscn` (the cross lane near Holt, seen looking south: 6e left, 5e right) and `ruelle.tscn` ("middle", behind
  the 6e plexes, Holt's end left). A cross lane has the avenues at both ends (`_build_avenues`, see below: click the vista to come out)
  and the middle lane opening half way ("↑ Ruelle", `LaneArt.junction`); the middle lane ends on the two cross lanes in a T (`LaneArt.tee`, see below). `_plan()` lays out lots and `_openings` ({kind, scene, arrive, label, here}); `Transition.arrive` keys are
  "<street_key>_from_<where>" (street_key "ruelle", "ruelle_dandurand", "ruelle_holt"; streets come in with
  `_add_lane(art)` and go back out to "<street>_from_<art>", `StreetScene._from_lane()`).
  Lots of `LOT_W` 365: backs (siding/brick with staggered joints and bricks of their own tone, a downpipe with its brackets, a meter box and a vent cap, wooden galleries, zigzag or spiral stairs, clothesline pulleys) and fronts
  along the lane (board, cedar, picket, chain-link fences, tôle garages, roll-up garages, sheds, planters and bench),
  Virginia creeper by season, poles and wires (no recycling or compost bins, Julien took them out), clotheslines across the lane (`_Clotheslines`), the black cat, yard
  trees, a croque-livre in each lane (`LaneArt.croque_livre`, `_open_croque_livre`: ready for a quest). Charlotte's
  yard is the middle lane's lot `OWN_LOT` (swing, chalk hopscotch; nothing in front of her gate). The two houses we know from photographs are drawn
  as themselves from the lane (`LaneArt.back(..., style)`, `ruelle.gd _house_style`): **hers** (`_back_charlotte`, from
  `reference/ruelle/Maison_charlotte_ruelle.jpg`: red brick, the white balcony with its lattice panels, the white spiral stair
  curling down in front of the louvred panel, the air conditioner, the raw beam under the balcony, the two white doors) behind her
  green slatted fence with its gate (fence kind "slats"), and the **twins'** (`_back_twins`, from `maison_jumelles_ruelle.jpg`:
  grey horizontal boards under a charcoal band, big black-framed windows and glass doors, the closed parasol) behind cedar boards.
  Her gate works both ways: "↑ Chez moi" leads into her kitchen (`ruelle.gd _build_home_gate`), and the kitchen's back door comes
  out at the gate (`house.gd` → `Transition.arrive = "ruelle_from_maison"`, `ruelle.gd _start_x`).
- Turning corners: `StreetScene._add_corner(cross_street, scene, key)` makes the cross street clickable: Charlotte walks to
  the curb, the other street loads with `Transition.arrive = key`, and that street's `_start_x()` checks `_arriving(key)`
  to put her at the matching corner (keys "<street_key>_from_<other>"). All four corners of the block work both ways. A
  corner only works from the sidewalk Charlotte started on, and its click area is the vista above the crosswalk; the arrow keys
  never turn it (walking into the curb does nothing): ↑ at the curb does, through `DoorSpot.up_rect` read by `PlayerControl._door_ahead`.
- Crossing streets: the sidewalk is split into stretches at each cross street's curbs (`StreetScene._segments`); Charlotte
  walks one stretch at a time. Every crosswalk is clickable (`_add_crossing`, automatic): she goes to the curb on her side,
  says "Je regarde des deux côtés !" and looks both ways, then walks across on her own (`PlayerControl.hands_off`) to the
  other stretch. **A corner has two crosswalks and both work (Julien)**: the one over the cross street (above), and the
  one over the street she is on, which leaves toward the camera so this view cannot show her walking it. **Every corner she
  can stand on has that second one, on BOTH sides of every cross street** (Julien, 2026-11-18, for every intersection and every
  future one): `CrossStreet.own_sides` (-1 the gap's left corner, 1 its right; `add_own(side)`, `has_own`,
  `own_crosswalk_rect(side)`), set on the GROUND part kept in `StreetScene._grounds`. A debug run warns about any corner left
  without one (`StreetScene._check_corners`), so a new street or corner can't forget it; always pass the stretch (`side` /
  `stretch` -1 or 1) to `_add_corner` / `_add_across`, never rely on the stretch she started on. It is painted:
  a dropped curb with its warning dots, **in line with the cross street's sidewalk** (Julien: `_own_ends`, from that sidewalk's
  curb outward), then bars lying along the curb, each thicker and further from the last as the road comes toward us, its
  edges the cross street's curb and sidewalk lines carried on toward the vanishing point (`_own_edge`); the planted curb
  extension on that side starts beyond it (`own_clear`, read by `_build_curb_gardens`) and no utility pole stands on its
  dropped curb (`_build_utility_poles`), yellow in the school zone and made clickable by `_add_corner` (`own_crosswalk_rect(side)`): a
  click takes her round into the cross street's scene with `Transition.crossing` = the arrive key, and that scene walks
  her straight over its gap for our street (`_cross_on_arrival`, looking both ways as usual) — one click for what used
  to be "turn the corner, then cross". Same age rule as any crosswalk (`CANT_CROSS`, through `DebugMenu.blocked`).
  Where another scene shows the far side of our own street (6e Avenue and `sixieme_est`), that second crosswalk leads there
  instead: `_add_corner(cs, scene, key, false)` (the turn only) plus `_add_across(cs, scene, key)` — she looks both ways at the
  curb and the far side loads with her at its matching corner (keys "6e_est_from_6e_holt", "6e_from_6e_est_dandurand", …).
  Those crosswalks are click-only (`DoorSpot.click_only`): ↑ at the curb always turns the corner.
  `CrossStreet.guard = true` (the school's crosswalk on Dandurand) adds a `CrossingGuard`
  (`world/crossing_guard.gd`, neon-yellow coat and cap) who steps out with her ARRÊT paddle while Charlotte crosses.
  A left click during a scripted dialogue (her control off) fast-forwards time ×6 until the bubbles up at that moment are gone (`Bubble._Skipper`, in the root; free roaming keeps the click for walking). `Bubble.say(parent, at, text)` shows a speech bubble anywhere (same speaker = replaces, others stack above; it stays at least its `seconds` but always long enough to be read, `Bubble.reading_time`: about twelve letters a second, up to 10 s, because Charlotte's age reads slowly); `DoorSpot` takes an optional `approach` and `condition`.
- Real-world rules (from the Google Maps view): back lanes (ruelles) only open onto the north-south avenues like 6e
  Avenue, never onto Dandurand or Holt (no "gap" walls or `ruelle` buildings there). Every intersection has a street-name
  post at both corners (`CrossStreet` SIGNS): the plate of the street we're on faces us, the cross street's plate is
  slanted along that street toward its vanishing point. Overhead wires run pole to pole across the whole view:
  `world/utility_poles.gd` (`UtilityPoles`, one `_draw` node) draws the wooden poles (crossarms, insulators, transformers,
  staples and torn posters) and all wires; `StreetScene._build_utility_poles()` (in `_build_props`) puts them at the curb
  (foot y 662, in front of people, like the lamps; the lane's stand at its fences), every 650-780 px clear of cross streets, trees, lamps, hydrants, racks (own RNG); the lane
  uses them too. Lost-cat posters are stapled to the pole nearest the street's second lamp (`_poster_spot`).
  **École Saint-Jean-de-Brébeuf, all round** (2026-11-18): its front on Dandurand (`ecole`, `_school`, from `reference/coin_dandurand/School_on_dandurand.jpg`) stands in `dandurand_sud.gd`'s layout, the whole block from 6e to 5e, at its real length (3000 px), and the Dandurand vistas of `main.gd`, `cinquieme.gd`, `sixieme_est.gd` and `cinquieme_ouest.gd` lay it (and the real buildings past it) through `_walls_along("res://scenes/dandurand_sud.gd", …)`. Two tall pavilions with the diamond lattice in relief in a sunk panel, brick piers with stone caps, lower links set back, the centre's bays between pilasters (nine wide ones and a narrow one at each end, as on the Street View fronts 2846…–2870…: `edges`) (white sashes `_front_sash`, brick panels `_spandrel`, children's drawings in the ground floor `_kid_art`), copper cornices (`_school_copper`, shared by every side and the yard), the parapet's copper balustrade, cartouche and cross, the entrance up its flight of steps with the flag at the window over it (`_school_entrance`), the stone basement (`_school_basement`) with its low openings painted red under the centre only (the pavilions stand on plain stone), the iron fence. The 6e side (`ecole_6e`), the 5e side (`cinq_ecole`), the yard's back wall (`SchoolYardArt.back_wall`) and the gym (`_gym`) share its copper, its stone and its age. `layout` runs: `rue_dandurand`, Charlotte's block (`depanneur`: the
  side of dépanneur Xin-Xin, which fronts Dandurand; `garages`; `ruelle_verte`, the green lane with its sign; … `ruelle`, `coin_holt`),
  `rue_holt`, `coin_holt_est`. The Holt-side lane entrance on 6e has the neighbours' yellow "RALENTISSEZ ! ENFANTS EN
  LIBERTÉ !" sign (`PropArt.slow_sign`, words as labels). The first three buildings of the block are drawn from the photos in `reference/` (the user wants
  every detail as close to the pictures as possible). The cross-street vistas run to the horizon with Mount Royal at the end. Entries in `cross_streets` are gaps (width in px), not SVGs: `CrossStreet`
  (`world/cross_street.gd`) draws them in one-point perspective as three nodes in the draw order: `VISTA` (before the houses:
  receding street, walls along it from `left_walls`/`right_walls`, street trees), `GROUND` (after `Street`: asphalt through the
  sidewalk, curb ramps, crosswalk, yellow in the school zone, and the gutter's line of dead leaves carried on across the gap — thinner
  in the middle where the cars sweep it — so it is not cut dead at the corner) and `SIGNS` (with the props: plates, stop/school sign). Charlotte's bounds stop at the curbs (`CrossStreet.road_x`). Passersby already walk across on the crosswalks. `reference/` has photos of the Dandurand corner and `google_map_immediate_area.png`.
- `scenes/intro.gd` builds a shorter copy of the same street (5 houses around Charlotte's duplex), plus the logo and start button.
  Its geometry helpers mirror `main.gd`, so a layout/geometry change in one may need the same change in the other.
- Interiors are built from reusable parts, meant for future house insides too:
  - `world/interior.gd` (`Interior`, base class): Charlotte + `PlayerControl` + camera (`_spawn_charlotte`), areas
    (`_enter_area`, `_go_through` with a fade), furniture `_put(tex, x, bottom, scale, shadow)` (`"wall"` for hung things,
    `"floor"` for standing furniture, adds a contact shadow; add pieces back to front), `_plate`, light (`_daylight` beams with
    dust motes, additive `_glow`, `_ceiling_light`, swaying `_pendant`, flickering `_candle`), `_fairy_lights`,
    `_switchable(area, stand_x, lights, room)` (wall switches/lamps that toggle lights and dim the room), and `_finish()`
    (foreground, colour grade, fade-in, `--screenshot=`).
  - `world/room_shell.gd` (`RoomShell`): walls/ceiling/crown moulding/baseboards and a glossy narrow-strip hardwood floor, all from
    data (`rooms`, `chair_rails`, `posts`, `casings`, `gleams` = x of lights mirrored on the floor). Per-room wallpaper
    options: `pattern` ("stars", "dots", "stripes", "diamonds"), `pattern_color`, `pattern_alpha`, `wainscot` (Color) +
    `wainscot_height` (panelled lower wall); shops use `tile_colors`.
  - In winter the snow falls past the windows (`Interior._window_snow(window, w, h)`, called right after putting the window: soft
    round flakes clipped to the glass, `InteriorArt.window_glass`, and the frame, bars and curtains laid again over them,
    `InteriorArt.window_frame`); the view out is under snow too (the yard, the gallery's edge, the fence's top). The house shows
    it the morning after Halloween as well (`_window_snows`).
  - `InteriorArt.window(w, h)` is a sash window with a real view out over the back lane (`_view`, `_view_tree`): the
    season's sky with its clouds, and across the lane the neighbours' back, which must plainly be a **brick duplex**
    (Julien) — staggered brick courses with their heads, a cornice, a flat under each roof, and **one flat over the
    other, each with its own door** (`_view_door`) and window (`_view_pane`); the upper one opens onto the **gallery**
    (slab, iron rail, wooden posts, the shade it throws on the ground floor) and the **stair** comes down from it into
    the yard (sloped beam, treads, handrail and balusters); plus the corner downpipe, the yard
    tree (tapering trunk, three limbs, clumps of real leaves; bare and snowy in winter), the board fence and birds on
    the wire over their roof. On Halloween night (`Halloween.night()`) it is the evening out there instead — deep blue sky, stars,
    the moon, a bat, the tree in silhouette, their windows warm and a jack-o'-lantern on their gallery — and the
    shared `outside` gradient (the kitchen's back door) turns night-blue with it.
  - `world/interior_art.gd` (`InteriorArt`): one SVG function per piece of furniture; `world/fairy_lights.gd` (`FairyLights`).
    Decor pieces for any bedroom/house: `moon_decal`, `mobile` (sways, tweened in the scene), `wall_clock`, `house_plant`; kitchen/entrance: `wall_calendar`, `kitchen_toppers` (things on the fridge and cabinet), `kitchen_curtain`, `kitchen_mat`, `umbrella_stand`. SVG `<pattern>` does not render in these textures: draw checks/stripes as plain shapes.
- Sitting (`world/seat.gd`, `Seat`, an interactable like a `DoorSpot`): `Seat.make(rect, x_span, height, facing)` anywhere (set `floor_y` when the seat is further back than where she walks); click it and she walks over and sits where she arrives, click it again, press an arrow/↑ or click elsewhere and she gets up (`PlayerControl` waits until `Character.is_seated()` is false before walking). `Character.sitting` / `seat_h` / `seat_floor` / `_sit` (eased): thighs forward, lower legs hanging and swinging when the seat is high (`_sit_legs`, `_sit_lift`: the hips are held `seat_h` above the floor, so a kid on a grown-up sofa dangles her feet), and `Seat.sit(character)` seats any character (parents). The salon sofa has one (`house.gd` `_build_salon`) plus a copy of its front drawn over her (`front`, z_index 3) so she sits in it.
- `scenes/house.gd` (extends `Interior`): Charlotte's flat, from the photos in `reference/maison_charlotte/interieur`:
  vestibule (0–640) → oak glass doorway → salon (–2260) → hallway → kitchen (3400–3960); Charlotte's bedroom is a separate
  area (5000–6650) reached through the "chacha" door (fade, camera limits switch). Charlotte is at scale 0.5 inside.
  **Her bedroom is turquoise** (Julien, 2026-11-25: "almost everything turquoise, except my books"): plain turquoise walls and
  wainscot (no stars anywhere on them), no fairy lights or bunting (a `_ceiling_light` on her switch), the upholstered bed
  (`InteriorArt.bed`, `_cloud_board`: tufted headboard and footboard, quilted duvet with white hearts, ruffled skirt, knitted
  throw), the dresser, rug, sherpa chair, desk drawers and chair, kid table, basket, clock (`wall_clock(true)`), the
  checkerboard pictures and the peace lily's glazed pot (`_glazed_pot`). Keep new things in her room turquoise.
- `scenes/depanneur.gd` (extends `Interior`): inside dépanneur Xin-Xin, entered from its door on Rue Dandurand (bell). A
  crammed corner store: cash machine, newspapers, counter (till, scratch tickets) with the shopkeeper (an Asian man: short
  black hair, warm light skin, dark eyes; on a raised floor behind the counter) and a wall of shelves behind her, a real-time
  clock, a specials board, the candy wall, low gondolas mid-floor, bread rack, coffee/hot chocolate corner, the sloche
  machine (animated swirls; Québec word "sloche", not "barbotine"), freezer, drinks fridges, dairy cooler with 4 L milk
  bags, stockroom door, security mirror. Furniture from `world/shop_art.gd` (`ShopArt`): drawn artwork with the **real
  logos** stamped on it (`ShopArt._stamped`, files in `art/brands/`: Québon on the milk cartons, Ruffles and Lay's on the
  chip bags, Loto-Québec on the poster, Slush Puppie on the machine). Checkered floor
  and suspended ceiling (`RoomShell.floor_style = "tiles"`, `ceiling_style = "drop"`); blurred "shelf" foreground. Click
  the shopkeeper to say hello; candy, sloche, coffee corner, freezer, fridges or dairy to buy something.
  `Interior._say(who, text)` (speech bubble) and `Interior._treat(picture, text)` (what Charlotte gets) are reusable.
  Its art (`ShopArt`) is built from product helpers (`_can`, `_bottle`, `_bag`, `_box`, `_jar`, `_carton`, `_tag`, `_lip`) and
  shared gradients (`_defs()`: cylinders, brushed metal, glass, laminate), light from the upper left. Chips: `ShopArt.CHIPS`
  (the six classic flavours: crème sure et oignons, ketchup, barbecue, nature, sel et vinaigre, fromage) on a gondola
  (`chips_gondola`, flavour names as labels in the header; click it to buy a random bag, 1,75 $). Also: a red frieze under the
  ceiling, stock on high shelves, hanging aisle signs, exit sign, extinguisher, bulletin board (with the lost-cat poster),
  security cameras (blinking light), baskets, wet-floor sign, floor wear, recessed ceiling panels (one flickers) with light
  cones and pools on the floor, cold glow before the fridges, daylight through the door, the neon OUVERT (`NeonSign`) and a
  lucky cat on the counter that waves only when clicked (`_LuckyCat.wave()`); the blurred foreground is a red shopping basket (`"basket"`).
- `world/shop.gd` (`Shop`, extends `Interior`): what the corner stores share (the **bubly** sparkling-water display on each counter, `_bubly_display`, `ShopArt.bubly_display` / `bubly_can`, six flavours, `PRICES.bubly`; the clerk, `_wall_label`, `_hang` aisle signs, `_buy`,
  `_buy_chips`, `_buy_milk`, `_thanks`, the clock, a blinking camera light, a stuttering panel). `scenes/depanneur.gd` (Xin-Xin) and
  `scenes/ohbon.gd` extend it.
- `scenes/ohbon.gd` (dépanneur **Oh Bon!**, rue Holt: its black glass door on the 6e corner, `holt.gd` `_build_doors`): the opposite
  of Xin-Xin, bright and tidy. White walls with a red-and-white checkerboard frieze, a pale floor (`RoomShell.tile_colors`),
  everything in straight rows with room to walk (`ShopArt.modern_counter`, `tidy_back_shelves`, candy wall, chips gondola,
  fridges, dairy, coffee, a fruit stand, flowers, a card rack, a gumball machine, a water cooler). A BIG TV mounted high above
  the counter plays the shows by itself (`TvScreen.auto_cycle`, `turn_on`; click it for the next channel). Shopkeeper: a bald,
  slightly heavy man with Cambodian features (`look.build`, `eyes = "almond"`). Xin-Xin is made crowded on purpose
  (`_build_clutter`: boxes on top of the fridges, a pallet, a hand truck, a ladder, a cart, a mop, a full bin, crooked price cards; the floor
  is kept clear of small items; the crowding also shows in a long row of blurred foreground shelves, `Interior._build_foreground` kind
  "shelves" [x, "shelves", seed], one every ~340 px) so the two feel different.
- A dépanneur's window seen from the street is never a dark pane (generator `_shop_glass_glow`, `_shop_glass_goods`, `_shop_glass_shine`,
  own RNG): the shop's warm light behind the glass, shelves of tins, bottles and boxes against it, a poster taped up, and the street
  reflected in broad diagonal streaks. Used by Xin-Xin's front (`_depanneur_front`, its fridge dropped lower so the shelves show),
  by Xin-Xin's side (`_depanneur_side`) and by Oh Bon! (`_ohbon`).
- Xin-Xin's side on 6e Avenue, at the Dandurand corner (`_depanneur_side`, from `reference/coin_dandurand/coin_dépanneur_sur_6eme_coin_dandurand.jpg`),
  is the first thing Charlotte sees of her block: old brick worn by a century (`_brick_wear`: single headers fired almost black on the
  real brick grid, patches of fresher mortar, pale washes, soot run down from under the parapet, weep holes), the parged concrete base
  (`_depanneur_base`: drip course, trowel marks, stains, a crack, the hose bib, the barred vent), the big shop window
  (`_depanneur_window`: speckled granite lintel, white painted wood frame and mullion with its peeling paint, the lit shop behind the
  glass — dropped ceiling, fluorescent tubes, shelves, blue packs — the security grid over the lower two thirds, the three posters
  taped along the bottom, the street in the pane, a projecting sill), the meter on its board with its mast and the service cable
  (`_depanneur_fittings`), and the Dandurand balcony poking round the corner with its green corrugated awning (`_depanneur_corner`).
- `scenes/dollarama.gd` (the Dollarama, Rue Masson 2836 south side by 5e; its door is `masson.gd _build_shop_doors`): a big bright
  store of SIX aisles (Julien). The front of the store (`FRONT`): the glass door, the storefront window with Masson outside in the
  season and the store's stickers (`DollarArt.storefront`, the logo and "5 $" as sprite and labels), carts and baskets, the wall of
  stocked shelves behind the checkouts under the big logo (`wall_shelves`), two checkout lanes (`checkout`: candy rack, belt,
  scanner, card terminal, screen, bag carousel, the lane light with its number, lane 1 lit) and the cashier behind the belt, a
  bobbing helium balloon bouquet (`balloon_bouquet`), yellow promo cards swaying from the ceiling over the front (`PROMOS`,
  `promo_card`), then each aisle's stocked end (`DollarArt.endcap`, its price on the yellow card) and its mouth running back in
  perspective (products in facings, the far end hazy)
  (`DollarArt.aisle_mouth`) under a green sign with its number in a yellow disc (`_aisle_sign`). Click a mouth or ↑ to go in: each
  aisle is its own area (`_aisle_area`) with one long gondola of its department (`DollarArt.gondola`, 540 tall: overstock cartons
  on top, a pegboard back, yellow price flags whose prices are labels, `talkers`; an employee restocking aisle 3 with a carton
  and a hand truck, `_build_stocker`; fête, cuisine, entretien,
  bonbons et collations, jouets et école, saison by `Season.current`), "SORTIE" at both ends, the near gondola as the blurred
  foreground; clicking the gondola buys one of its things (`BUYS`, at most 5 $; candy, chocolate and chips go to her stash).
  `world/dollar_art.gd` draws it all (`_product` kinds). `--x=` in an aisle's range starts there (screenshots).
- `scenes/jean_coutu.gd` (the Jean Coutu, Rue Masson 2716 between 3e and 4e, south side; its door is in `masson.gd SHOP_DOORS`),
  built like the Dollarama (Julien: several aisles, the products of a real one). What the chain's own pages say (2023 concept):
  cosmetics at the heart of the store, warm and upscale; the pharmacy's laboratory in plain sight; dermo-cosmetics apart;
  "Personnelle" its own brand. From the door: the window on Masson (`DollarArt.storefront` with a palette), two checkouts in
  navy and red (`DollarArt.checkout` with a palette) under "Jean Coutu", the photo counter (`CoutuArt.photo_kiosk`); the
  cosmetics on warm wood (`wood_floor`, three `beauty_wall` bays under Lise Watier / Annabelle / L'Oréal Paris, the
  `beauty_island` with its lit mirror, an advisor in black, warm pendants where the bays meet); the `dermo_wall` and the
  `perfume_case`; six aisle ends and mouths (`CoutuArt.endcap`, `DollarArt.aisle_mouth` in navy) with navy hanging signs, each
  aisle its own area with a `CoutuArt.gondola` (soins capillaires, soins personnels, rhume grippe et douleur, vitamines et
  produits naturels, bébé, collations et boissons; red price flags `talkers`); at the back the pharmacy (`lab_wall`,
  `pharmacy_counter` with "DÉPÔT DES ORDONNANCES" / "CUEILLETTE", the pharmacist in a white coat, `consult_door`, the
  `bp_machine` she can try, the "Personnelle" display). `BUYS` per aisle (vitamins are left to her parents, `HANDS_OFF`), gloss
  and polish at the cosmetics. `world/coutu_art.gd` draws it all (`_item` kinds). `DollarArt.checkout`, `storefront` and
  `aisle_mouth` take a palette (default the Dollarama's green and yellow).
- `scenes/fraichement_bon.gd` (Fraîchement Bon, Rue Masson 2903 north side at 6e): the fruiterie and fine grocery, warm wood and
  green under pendant lamps: flowers, the till and its cashier in a green apron, three tiered stands of crates of the season's
  produce under chalk price cards (`FreshArt.produce_stand`, `produce()` by `Season.current`), the misted wall rack, the bread
  basket, bulk bins of nuts, the fine grocery shelves (jams, oils, pasta, sauces, fine chocolate), the cheese and charcuterie
  counter; each one sells something. `world/fresh_art.gd`. **Shops on Masson** are entered through `masson.gd SHOP_DOORS`
  ([facade, scene, door x]); a new shop = one line there + its scene (whose door goes back to that side's scene). SVG `<text>`
  doesn't render in these textures: words go in as scene labels.
- Shop walls get advertising posters, never house picture frames: `ShopArt.ad_poster(kind)` (`AD_POSTERS`: coffee, ice cream, slush, hot dogs, cold drinks), hung with `Shop._ad(kind, x, bottom, scale)` (title label over the strip).
- `tools/shop_objects.tscn` is the catalogue of every `ShopArt` object, twelve to a page, to judge their drawing: `Godot --path . --screen 1 res://tools/shop_objects.tscn -- --screenshot=/path/p.png --page=0` (pages 0–5; wait for `RenderingServer.frame_post_draw` before capturing in a tool scene, or the shot comes out transparent).
- More shop objects in `ShopArt` (shopping cart, old cash register, spinner rack, produce crates, flower buckets, gumball machine,
  box stacks, pallet of cases, hand truck, mop and bucket, broom, step ladder, A-frame sign, open sign, bin, newspapers, vending
  machine, egg tray, water cooler, toy rack, salt bag, tin pyramid, CCTV monitor, `floor_junk`): pick from these
  when a new shop or street scene needs props.
- Papa wears a sporty ski jacket in winter, no logo (`CharacterLook.winter_coat` "parka", `CharacterArt._parka`; `Season.dress_for_weather` puts on `look.winter_coat`). The mug the parents drink from is smaller (`HELD_SCALE` × 0.78) and the drink cycle is two sips (`Character` "drink"). A "yum" mouth keeps the tongue inside. **Leaving a building must put her at its own door**: an outing that sets `Transition.street_x` but never reads it (the party's Jean Coutu leg) must clear it, as `house.gd`'s front door and `fete_alyzee.gd`'s end do.
- The parents go about chores and their own passions (Julien: Papa cycles, plays the piano and jogs; Maman throws pots, cooks and
  drinks coffee): `world/family_routine.gd` (`FamilyRoutine`) walks one character between tasks
  (`MOM_TASKS` / `DAD_TASKS` in house.gd: dicts {x, facing, task, prop, secs, say} plus `work` ([front hand, back hand] points,
  x from where they stand, + to the right, y in the world, so the hands really land on the keys, the pot, the bike),
  `prop_at` (a prop that stays put instead of in the hand), `sit` + `floor` (they sit down, see `Seat`), `jog` (the run cycle on
  the spot) and `done_say` (a word as they finish: Papa coming out of the clouds says "Oups ! J'étais encore dans la lune !");
  props are bigger now (`HELD_SCALE`) and include the clay on the wheel, music notes, his bike, a rag and drops of sweat.
  `InteriorArt.piano` / `piano_bench` / `pottery_station` stand against the corridor wall (`PIANO_X`, `POTTERY_X`); `Character.task` poses (the mug of coffee comes up to the lips, not in front of the eyes: `_sip` eases the hand to a point under the head by IK and the mug tips with it, `Character.sip_amount()`; "stir", "read", "phone",
  "type", "wash", "drink", "fridge", "exercise", "skip" (a skipping rope: the hands go to `work`, knees tuck in the hop; the schoolyard's "rope" kid, whose rope loops over her head in front coming down and behind going up, its handles at `Character.hand_at(i)`), "piano", "pottery", "bike", "jog", "watch", "daydream" (Dad in the clouds, sometimes: a blank stare (the "blank" expression), head up, a little crescent moon floating before his eyes, the `moon` prop), set in `_task_pose()`), props are drawn by `FamilyRoutine._Prop`; their click
  spot and "!" mark follow them, and `pause(secs, toward_x)` stops them when Charlotte talks to them. Shops have walking customers
  (`world/shop_customer.gd`, `ShopCustomer`, `Shop._add_customers`).
- Charlotte's parents, from `reference/personnages/mere_charlotte.jpg` / `pere_charlotte.jpg`: `CharacterLook.mom()` (long wavy light-brown
  hair, brown eyes, teal floral dress, tights, boots) in the kitchen, `CharacterLook.dad()` (short brown hair, no cap,
  clean-shaven, blue eyes, navy T-shirt with the "bike" top pattern) in the salon; both stand at 1.18× Charlotte's scale. Click them and they say a line (`MOM_LINES` / `DAD_LINES`
  in house.gd).
- By her bedroom door, her height in pencil straight on the wall (`world/growth_marks.gd`, `GrowthMarks`): a line and "N ans" from 3 up to `GameState.age`.
- Her hiding place for junk food (Julien): `world/stash.gd` (`Stash`), a shoebox half pulled out from under her bed
  (`InteriorArt.stash_box`, `house.gd _open_stash`, the clickable part being only what shows below the bed, or a click
  would send her to sleep). `ui/stash_box.gd` (`StashBox`) opens it: every kind with its drawing (`ui/candy_icon.gd`,
  `CandyIcon`, shared with the Halloween count sheet), how many are left, and a "Miam !" to eat one (`STASH_MIAM`
  whispers a line per kind). Kept in `GameState.flags.stash` as {kind: how many}, the kinds being `Halloween.KINDS`.
  **Everything sweet or salty ends up in it**: the whole Halloween haul once Maman has counted it
  (`Stash.from_halloween`), and the candy, lollipops and bags of chips she buys at either dépanneur (`Shop._buy`'s
  `keep` argument — a sloche or a hot chocolate is drunk on the spot and keeps it empty).
- Charlotte's hamster (`world/hamster.gd`, `Hamster`) lives in the terrarium on her bedroom dresser. The terrarium art is two
  layers, `InteriorArt.terrarium(false)` behind and `terrarium(true)` in front (glass glare, things on the dresser); the
  hamster node shares its position/scale and works in its canvas units. It wanders, grooms, runs its wheel, naps in the
  hideout, and stands up with hearts when clicked; with an empty bowl, a click feeds it (seeds fall in, it runs over and
  eats with stuffed cheeks).
- `ui/wardrobe.gd` (`Wardrobe`, CanvasLayer 60): the dressing window (mirror preview + tabs of clothes, colours, patterns,
  hairstyle and hair colour, hats, accessories; "Au hasard", "Comme d'habitude"). On "C'est parfait !" the house calls `CharacterLook.dress_charlotte()`,
  which keeps the look for every scene and saves it in the game's slot folder; `CharacterLook.charlotte()` returns it
  (else `usual()`, the yellow dress). Delete that file after tests that press "C'est parfait !". Picking a clothing colour drops
  Charlotte's exact-colour `overrides` for clothes (`cloth_*`, `accent_*`, `shoe_*`). Design sheets use `CharacterLook.usual()`.
- Outdoors in winter Charlotte wears a copy of her look dressed by `CharacterLook.charlotte_for_winter` (`Season.dress_for_weather`: coat, boots, tuque, scarf; a red tuque unless she chose a hat; everyone else gets a tuque colour from `Season.TUQUES` picked from their look, so not all black):
  `StreetScene._spawn_charlotte` and the title screen; her saved outfit is unchanged.
- Arms have an elbow and hands with fingers: each arm is three sprites, upper arm (shoulder pivot; `_arm_front`/`_arm_back`, whose
  `rotation` is the shoulder angle), forearm (child, `rotation = -elbow flex`) and hand (child of the forearm, one of four pictures
  `relaxed` / `open` / `flat` / `grip`, chosen by `_hand_goal`). `CharacterArt._upper_arm_svg/_forearm_svg/_hand_svg` draw them (long sleeves
  carry on over the elbow; hand size by age, `HAND_SCALE`, bigger since the hand redraw; the hand is one clean outlined silhouette, no lines on the back of the hand (Julien disliked them)); the rig has `upper_len`, `fore_len`, `hand_center`, `arm_len` (shoulder to the middle of
  the palm, as before: `hand_position()` is that point). Poses set shoulder angles and elbow goals in `Character._apply_pose`: `_arms_rest` (swing),
  `_ik`/`_reach_blend` (two-bone reach: carrying, pouring, handlebars), `_aim(i, old_degrees, reach)` (chores: a hand where a straight arm at that angle
  would put it, the elbow slightly bent), `_finish_arms` (eases the elbow, picks the hand). Carried things may set meta `hands` (the hand shape; a cat:
  "open") and `keep_upright` (not mirrored); `hand_mode` forces the front hand's shape (a dog walker's "grip"). Riding: each shoulder slides forward along the chest (and the arm stretches a little if needed) so both hands land on the grip. Design sheet: `tools/arms.tscn`
  (`--set=0..3`, `--only=N`, `--zoom=`: standing/walking/running, gestures/pet/carry, chores, ages and sleeves).
- Legs have knees: each leg is a thigh (hip pivot; `_leg_front`/`_leg_back`, `rotation` = hip angle) and a shin with its shoe (child at the knee,
  `_shin_front`/`_shin_back`, `rotation` = knee flex, the lower leg folding back). `CharacterArt._leg_body` draws the whole leg once and
  `_thigh_svg` / `_shin_svg` cut it at `rig.knee_y` (half the leg); the shin has a round cap with a knee crease so the bend stays clean (boots
  start below the knee). `Character._knees` bends the swinging leg when walking (more when running), `_stance_drop` lowers the hips so the
  lower foot stays on the ground; a lunge (petting) keeps both legs straight and symmetrical so both feet stay down; hop and exercise tuck the
  knees; on a bike `_pedal_legs` solves thigh and shin to the pedal (IK).
- Bodies and clothes have a shape, not a tube: `TOP_BODY`, `DRESS_BODICE`, `COAT_BODY` give sloping shoulders, a waist and hips
  (the coat flares from the waist to its hem), and the bare limbs taper — a fuller shoulder and elbow narrowing to the wrist
  (`_upper_arm_svg`, `_forearm_svg`), thighs narrowing to the ankle (`_leg_body`, all legwear).
- **Her bedroom door, decorated** (Julien, 2026-11-27): her desk's "Décorer ma porte" opens the `CraftStudio` straight on the
  bench (`start_with = "porte"`, `who = "moi"`: titles, phrases "Entrez !", "Toc toc !"… and the end card speak to her) with her
  corridor door on it (`CraftArt` base "porte": `DOOR_RECT` is the door's 150 × 430 at `DOOR_K`, `_door` draws the oak door,
  `_chacha` the paper sign over the paint). It prints cut to the door's edges, `porte_chambre.png` in the slot
  (`house.gd door_path`), laid over the corridor's door (`_show_door`, the paper sign hidden since the print carries it), and she
  goes out to see it. The decorations got a "Fête" box (fanions, accroche-porte, arc-en-ciel, ampoules) for every craft.
- **Friendship bracelets** (Julien, 2026-11-27): her desk's "Un bracelet d'amitié" opens `ui/bracelet_studio.gd`
  (`BraceletStudio`, art `world/bracelet_art.gd` `BraceletArt`): the threads pinned to her jeans with a safety pin; she picks 2 to
  6 colours, a pattern (`PATTERNS`: chevrons, rayures, losanges, damier; `knot_index`), ties `ROWS` rows of knots by clicking
  (or holding), adds letter beads (a word or a friend's name, capitals without accents) and a charm (`CHARMS`), then chooses who
  it is for among the friends she has met, or herself. `world/friend_bracelet.gd` (`FriendBracelet`): it waits in her pocket
  (`flags.bracelets_a_donner`) until she clicks that friend (`give`, first thing in `Twins`, `BillieAuguste`, `Alyzee`, `Emilia`
  and the service de garde's talks; their "!" shows while one waits), who puts it on and keeps wearing it (`flags.bracelets`,
  `FriendBracelet.dress` in each friend's `CharacterLook` constructor). The first friend to get one gives her one back
  (`flags.bracelet_a_moi`, `dress_mine` in `CharacterLook.charlotte()`). Worn on the front wrist: `look.bracelet` (its colours)
  makes `CharacterArt` draw a second forearm, `fore_front` (`_bracelet_svg`, high enough that the hand doesn't hide it), used by
  `Character._make_arm(…, front)`. **A new friend = a line in `FriendBracelet.FRIENDS`, `dress` in their look, `give` in their click.**
  Each row tied clicks ("knot"); before "Pour qui ?" she ties the two ends (`_tie_ends`: the strip lifts off her knee and curls
  into the bracelet, sparkles); the notebook's friends page says who wears hers (`Notebook.FRIENDS` have an `id`).
- **Her own drawing on her clothes** (Julien, 2026-11-27: "dessiner son propre chandail"): her desk's "Dessiner mon chandail", or
  "Dessiner mon motif" under the wardrobe's Motif row, opens the `DrawingPad` ("Sur mon chandail !"); `CharacterArt.save_motif`
  takes the paper out (only what she drew stays), cuts it to its edges and keeps it as `mon_motif.png` in the slot. Patterns
  `"mine"` (one big print on the front; higher on a hoodie, over its pocket) and `"mine_all"` (small ones all over), `"mine_small"` (a little crest over the heart), on tops,
  pyjamas and dresses (`CharacterArt._mine_svg`: the PNG embedded in the garment's SVG, base64, clipped to its outline; ThorVG
  draws it). The wardrobe lists them once she has a print (`Wardrobe._patterns`); a new game forgets it (`forget_outfit`).
- A wide everyday wardrobe, worn by Charlotte and by the neighbours alike (`CharacterLook.random` picks from the same lists, with
  the same number of random draws so the street keeps its people): outfits dress, T-shirt, sweater, hoodie, **cardigan** (open, over
  the top), coat, **raincoat** (hood, big buttons, a shine) and overalls; patterns dots, flowers, hearts, stars, stripes, zigzag,
  big heart, big star, bike, birds, **checks**, **rainbow**, **cats**, **cherries**, **clouds**, plus the costumes' bones and
  bandages; legwear socks, tights, trousers and **shorts** (bare legs); shoes mary-jane, sneakers, boots, rain boots and
  **sandals**; hats bow, headband, tuque, cap, beret, crown, **flower crown**, **sun hat**, **earmuffs**, bike helmet, witch and
  cat ears. **A new garment = its case in `CharacterArt` + one line in the matching `ui/wardrobe.gd` list (+ `CharacterLook.random`
  if the neighbours may wear it).**
- Clothes carry light and detail: `CharacterArt.CLOTH_DEFS` (a sheen from the upper left, shade toward the hem; `_sheen(path)` lays it over any garment
  outline: `TOP_BODY`, `DRESS_SKIRT`, `DRESS_BODICE`, `COAT_BODY`), `LEG_DEFS` (light across a leg). Tops have a slight waist and a curved hem;
  T-shirts a ribbed collar and a stitched hem; sweaters and hoodies knitted ribbing, a rolled neck and (hoodie) a stitched kangaroo pocket; dresses
  darts, panel seams and piping along the hem; coats pockets with flaps, belt and buckle, epaulettes, two buttons rows and a sewn hem; overalls a
  bib pocket, denim texture and stitching; trousers a stitched cuff and an outer seam; socks a ribbed cuff with a stripe; shoes laces and eyelets,
  a buckled strap, a tread on the sole; caps seams, tuques a sheen, scarves knitted rows. Charlotte's own `overrides` (exact colours) still win over
  the derived palette, so her usual dress keeps its colours (a design sheet that changes `outfit_color` must clear `look.overrides`).
- Faces have expressions: the head picture is only the bare face (skin, ears, blush, nose, beard); the eyes, brows, mouth and glasses are layers of their
  own (`CharacterArt.face_texture(layer, kind)`, made when first wanted from `FACE_CROPS`; kinds `EYE_KINDS` / `BROW_KINDS` / `MOUTH_KINDS`, round or
  almond eyes, lashes, beard and moustache handled) between the head and the hair. `Character.EXPRESSIONS` maps a name (normal, happy, grin, yum, laugh,
  focus, effort, surprised, wonder, sad, worry, sleep, yawn, talk, sip) to [eyes, brows, mouth]. `_auto_expression()` chooses from what she is
  doing (running: grin, petting or waving: happy, stretching: yawn, pouring: focus, holding a cat: happy via meta `face`, chores by `TASK_FACES`),
  `expression` forces one, `express(name, seconds)` shows one for a moment. `Bubble.say` makes whoever stands under the bubble "talk" (mouth
  cycling `talk_a/b/c`), `Interior._treat` gives "yum", the house tidy quest "worry" / "laugh", a petted dog's owner "happy". Closed or smiling eyes
  suppress the blink. The open smiles ("grin", which the happy face uses, and "laugh") are `CharacterArt._open_smile`: a round lower lip, the teeth and tongue clipped inside the mouth (they used to spill onto the chin), a small crease at each corner. `tools/arms.tscn --set=5` and `--set=6` show every expression.
- Eye colours must read at game size: the iris is a dark rim (`iris_dark`) round the flat colour (`iris`), lighter low down (`iris_light`), with a small pupil. `CharacterLook.EYES` (hazel, blue, green, two browns) for passersby; keep its size so the random draws don't move. Dad is bright blue, the twins a paler grey-blue, Mom and Charlotte brown.
- `characters/`: `Character` (paper-cutout puppet: walk cycle, blink, hair follow-through, breathing, soft shading by
  `shaders/character_shade.gdshader` (lit from the left, follows `facing`), hair strands clipped to each hairstyle (`CharacterArt._strands`), clothing folds
  (dress gathers and hem, top creases, elbow and knee creases), idle gestures when `fidgets` (wave, hop,
  stretch, look round, and for Charlotte **daydream** — `Character.CHARLOTTE_FIDGETS`, set by `StreetScene._spawn_charlotte`
  and `Interior._spawn_charlotte`: standing still `Character.DAYDREAM_AFTER` (25) seconds or more she may fall "dans la lune" like her father, blank face,
  head up, the loose-armed pose, and the little crescent moon of `world/dream_moon.gd` (`DreamMoon`, shared with
  `FamilyRoutine`'s "daydream" task) floating in front of her for about five seconds); `set_look()` rebuilds it), `PlayerControl` (keys and
  click/tap-to-walk, walks to interactables and calls them; used by the street and the house), `CharacterArt` (generates the
  body-part SVGs from a look), `CharacterLook` (Resource; `CharacterLook.charlotte()` and `CharacterLook.random(rng, age)`).
- `world/`: one `class_name` per element (`SkyBackdrop`, `Skyline`, `Cloud`, `Birds` (a flock in a V: each bird seen from the side with a beak, a tail and wings that beat, drawn as triangles so nothing fails to triangulate), `Street`, `Squirrel`, `Passerby`, `PropArt`),
  plus `StrayCat` (procedural sidewalk cats: 8 coats, walk/sit/loaf/pet), `Dog` (9 breeds on a leash, attached to a passerby's
  `Character.hand_position()`), `WindowCats` (cats that pop up behind window panes near the camera), `Wind` (periodic gusts:
  drives the `gust` uniform of every sway material + a leaf flurry), `LeafKick` (leaves kicked by Charlotte's feet),
  `Foreground` (blurred near-camera layer, `Parallax2D` scroll 1.35), `Squirrel` (flees Charlotte, from further away when she
  runs, often up the nearest street tree; climbs the trunk's side, hides in the canopy and pokes its head out at the
  canopy outline, found from the tree texture's alpha. Squirrels are added before the trees so the tree hides them;
  `squirrel.trees` shares the scene's `_tree_sprites` array, filled later). Squirrels also climb the utility poles now and then (`squirrel.poles` shares the scene's `_pole_xs`, filled later; states `to_pole`, `pole_up`, `wire`, `wire_sit`, `pole_down`): they step onto the thick cable (`UtilityPoles.CABLE_Y`, sag `WireBirds.SAG`), walk and sit along the spans, go on to the next pole or back down, and are drawn above the poles (z_index 1) while up there, `CritterDraw` (shared static drawing helpers for the
  animals: shaded outlined bodies, tapered limbs/tails built from convex quads, glossy eyes, hearts).
  `PropArt` generates trees, lamp posts, hydrants, bikes, leaves as textures. `PropArt.car()`/`wheel()` still exist but
  cars were removed from both scenes on purpose (2026-10-31); see git history to bring them back.
- Cyclists ride by in the traffic lane now and then, drawn over everything at the curb (lamps, hydrants, racks, poles, curb gardens: `_traffic` is added last in `_build_props`) (`world/cyclist.gd`, `Cyclist.random`: the bike is drawn, the rider is
  a `Character` with `riding = true`: each leg split at the knee (`_pedal_legs`, two-bone IK, foot on the turning pedal); `StreetScene._spawn_cyclists`,
  `_traffic`, own RNG, rarer in winter, sometimes ringing).
- Squirrels in the lanes (`ruelle.gd` `_build_lane_squirrels`, `SQUIRRELS_MIDDLE` 6, `SQUIRRELS_CROSS` 2, own RNG): along the foot of the fences (`SQUIRREL_Y`), up the poles and the yard trees. They are drawn over the lane's ground, in front of the trees, so `Squirrel.slips_behind` moves one just behind the tree it climbs (`_home_index`) and back when it lands.
- Background life: `WireBirds` (`world/wire_birds.gd`: pigeons and sparrows on the poles' cable, fly off when
  Charlotte comes close or runs, others land later; streets and lanes), no children playing in the lanes on their own any more (Julien: only the twins, when the quests bring them; the old `JumpRopeKid` and `BallKid` are in the git history); few passersby on the streets (`passerby_ages`: 2 on the avenues, 1 on Dandurand/Holt). **No chimneys anywhere** (Julien, 2026-11-12: not on the
  facades, the distant rooftops, the vistas or in the books' pictures), so no chimney smoke in winter either.
- The greenery in the front gardens is leaves, never balls (generator `_shrub`, `_plant_leaf`, `_bloom`, `_greenery`): a dark mass with
  leaves of the same pointed shape as the trees' turned outward over it and lit from the upper left, five-petal flowers here and there,
  and in winter bare twigs under a cap of snow. The same random draws in every season.
- Every corner has planted curb extensions (`world/curb_garden.gd`, `CurbGarden`, `StreetScene._build_curb_gardens`, from
  `reference/rue/terre_plein_01.png et 02`): the curb bulges into the parking lane on both sides of each cross street, perennials
  by season, striped flexible bollards; drawn in front of people.
- Tree limbs (`PropArt.tree`, `LIMB_TIPS`): the trunk outline's two limb ends are flat cuts that random foliage may not hide, so both limbs go on as thinner rounded branches with a fork (also in winter, before `_bare_crown`), and in leaf seasons a small tuft (own RNG, seed 5, so the tree's draws don't change) sits at each tip. Never end a branch in a flat cut.
- Seniors lean forward only 1.5° (`rig.lean`); 5° made the head hang well ahead of the feet.
- Garbage bag with a squirrel (`world/trash_bag.gd`, `TrashBag`; `StreetScene._build_trash_bag`, about one street visit in three, global random numbers, clear of cross streets/trees/lamps/hydrants/racks and Charlotte's start): a black bag with a knot; its own `Squirrel` (`bag` set) sits beside it in state "gnaw" (`_draw_gnaw`), the hole (`TrashBag.hole` 0..1, ~20 s) grows and scraps spill out (chip bag, crust, apple core, crumbs). Charlotte inside `SCARE` (or `SCARE_RUNNING`) makes it flee as usual; the torn bag stays, and once she is far off (`_bag_is_quiet`) the squirrel may come back (`to_bag`) and carry on.
- Charlotte's mouth is always the closed smile (`CharacterLook.usual()` and `charlotte()` force `mouth = "smile"`, also for old saved outfits); other characters keep a random smile or open smile.
- Tree shadows (`_build_tree_shadows`): the canopy's copy is sheared (`TREE_SHADOW_LEAN`) about the trunk's foot, so the shadow starts at the foot of the tree and leans right up the wall; it is no longer an offset copy floating beside it.
- Street furniture after Montréal's (Julien): `PropArt.hydrant()` is the city's tall red hydrant with black caps, chipped
  paint, rusting flanges and the yellow snow-marker rod (foot at `PropArt.HYDRANT_FOOT`); `Street._catch_basin` the curb inlet over
  the cast-iron gutter grate, `Street._manhole` the round "ÉGOUT" lid with its raised grid. **No puddles** anywhere in the street
  or the lane mouths (their random draws are kept).
- Nothing overlaps on the sidewalk (`StreetScene._separate_props`, run after the tree sizes are known; lamps, hydrants and racks
  also keep clear of the crosswalk over our own street at both corners of every cross street, `CrossStreet.own_clear`): lamps (`_lamp_x`, also clear of canopies), hydrants and bike racks (their fractional `hydrants_at` / `racks_at` are moved to the nearest free spot) keep clear of cross streets, tree pits (`TRUNK_CLEAR`) and each other; the utility poles keep clear of whole canopies, lamps, hydrants, racks and the bag (`_bag_range`); the bag clears all of them. Anything new on the sidewalk must be added to these footprints.
- Where the middle lane ends on a cross lane (Julien's logic: a true T; `LaneArt.tee`, `ruelle.gd` `_build_tee`, `TEE_END`, `TEE_HALF`): there is no lot past the opening. We look toward 6e, the cross lane comes past us and runs on, one-point perspective, a short way to the avenue close by (its sidewalks, road and plexes). Across the avenue the plexes leave the next block's lane entrance, and `LaneArt._lanes_beyond` draws the lanes carrying on in line, avenue after avenue, to the vanishing point (Julien's logic, from the map; own RNG). On the middle lane's side: its first lot's plex, whose side wall starts at that lot's back (`back(rng, w, own, brick)`, roof height from its third result) over the yard fence, in the real plex's brick (`_walls_along`). On the far side: the real corner building, then the yards of the buildings behind seen along their backs, and a board fence going off past the camera at the left of the view. Two sprites: the far part under the ground, the near part (`_tee_near`, slabs, weeds, that fence) over it. `_Ground`: `mouths` (no edge, grass or drift across an opening), `stems` (a cross lane's crack joined by the middle lane's), `crack` (how far it runs). Lot indices in the middle lane start at the first real lot (`OWN_LOT` 7; `LostCats` found_at).
- Where a cross lane meets an avenue (Julien's logic, by the camera's compass): the Holt lane looks south, the green lane north, so the avenues run the way we look, not across the view. Each end of a cross lane (`ruelle.gd` `_build_avenues`) is a `CrossStreet` vista (`from_lane`: no planted curb extensions before us, a long sky fade that leaves the sun) with that street's real facades on our block's side (`_walls_along(script, gap, ∓1)`: right wall at a lane's left end, left wall at its right end; `_walls_along` adds the school past Dandurand), plain plexes across; `Part.MOUTH` carries its sidewalks and road on past the lane's mouth to the bottom of the view (dropped curb on the lane's side). Walking in from the avenue we face the corner plex's side wall (`LaneArt.side_wall`, lot kind "wall", the first facade's height and brick), then its one yard (`SIDE_LOTS`), the middle lane going off ("↑ Ruelle", `LaneArt.junction`), one more yard or garage and the other corner's side wall, then the other avenue. No lane has blurred leaf piles or shrubs: the near side's fence always runs along the bottom of the view, blurred (`LaneArt.near_fence`, `_build_foreground`, top at `NEAR_FENCE_TOP`, in a parallax layer, its ends lined up for when the camera stops at the ends; creeper with `_vine` on `NEAR_FENCE_VINES` of its stretches, bare stems in winter), stopping only where a cross lane or an avenue opens toward us. She stands on the avenue's sidewalk at the lane's end (`_sidewalk_spot`, `o.x`, the bounds), never on the road; click the vista or ↑ there to come out on that street, where she can go either way.
- The trees behind the buildings (`Skyline._backyard_trees`, streets and lanes): `LaneArt._distant_tree` too, hazy, four pictures per season cached in `Skyline._trees`; never plain circles.
- Trees seen from afar in the lanes (`LaneArt._distant_tree`, down `junction` and `tee`): never a ball on a stick. The trunk tapers, each limb leaves it at its own height and carries a clump (`_foliage`), the clumps fanned out wider than tall with sky between them, upper-left ones lit and drawn last; bare limbs and twigs in winter.
- Lane vegetation (`LaneArt`, section "Vegetation", from `reference/ruelle/`): real leaves (`_leaf`, broad and pointed) massed over a dark shade and lit from the upper left. `_foliage(rng, c, r, colors, leaf, count)` is the mass for hedges, shrubs, tree crowns and creeper patches; it adds enough leaves to cover its size, and draws bare twigs (`_twigs`, red berries on some) when `colors` is empty, i.e. in winter. `_vine` hangs over a fence's top with trailing strands, `_climber` covers a stretch of wall in a sheet (not drawn as a shape with an outline: leaves show at its edge), `_grass`, `_bloom`, `shrub_colors()`, `grass_colors()`. Every one of them consumes the same random numbers in every season, as the seasons rule asks. On the ground (`_Ground`, one `Street._Batch` mesh): grass clumps along the fences (`_clump`), wild flowers or seed heads, the crack's strip of weeds with rosettes, leaf drifts along the fences. Don't go back to ellipses or triangles.
- The lane running away from us (`LaneArt.junction(rng, w)`): one-point perspective on `CrossStreet.HORIZON_Y` (`at(p, d)`, like `CrossStreet._at`). Far to near: the sky down the gap (a gradient in strips, fading in at the top and at both sides, hiding the distant city), what closes the far end (the far lane's fence), the plex backs with windows and galleries, yard trees arching over, the cracked concrete with the central strip of weeds and drifted leaves, then, sorted by depth (`near`): stretches of board, green chain-link, picket, tôle and shed, creeper, shrubs spilling onto the concrete, grass, poles and wires.
- Tree foliage (`PropArt.tree`, `_tree_leaves`, streets, vistas and lanes alike): the scalloped clumps are only the shaded shape now; about 1400 leaves, each a real leaf shape (`LaneArt.LEAF_SHAPE`: narrow base, widest low down, a drawn-out tip — the old rounded octagon read as confetti) (`LaneArt._leaf`, own random numbers) lie over them, each taking its clump's colour most of the time, turned outward and lit from the upper left. The shared `rng` still draws exactly what it used to, including for the old ellipse leaves (a loop that only consumes them), so the rest of the street doesn't move; winter's `_bare_crown` is unchanged.
- Clotheslines (`_Clotheslines`): the laundry hangs near the gallery's pulley (t 0.06–0.3 along the line, smaller scale), not out in the sky over the lane.
- Street trees come in sizes (`StreetScene.TREE_SIZES` 0.38–0.72, `_tree_scales`, own RNG; lane yard trees 0.45–0.78).
  Squirrels work from each sprite's position, scale and texture alpha, so any size is climbable.
- Street trees stand in a `TreePit` (`world/tree_pit.gd`, added in `StreetScene._build_trees`): grass, a neighbour's
  garden of perennials (seasonal tulips/mums), or mulch; granite edging, sometimes iron hoops; snow in winter.
- Depth of field: `world/depth_blur.gd` (`DepthBlur`, `shaders/depth_blur.gdshader`): `DepthBlur.far(self)` right after
  the skyline (before the houses) softens the distant roofs and steeples; `DepthBlur.vista(self, cs)` after each cross
  street's VISTA blurs round its vanishing point (a BackBufferCopy refreshes the screen copy first). Streets and lanes.
  **Neither runs on Halloween night**: the blur reads the screen back through its mipmaps, and with everything far away
  almost black the higher mips mixed the brighter surroundings in, so the gap came out as a flat paler rectangle with a
  hard edge down the street. At that hour the distance is a silhouette anyway.
- `shaders/`: `grade.gdshader` (full-screen colour grade on CanvasLayer 50), `sway.gdshader` (tree sway).
- `art/decor/windows.json`: window panes per house, written by the generator, read by `WindowCats`. It is not a resource:
  an export preset needs `*.json` in its include filter.
- Street doors and stairs follow `reference/rue/portes.jpg` and `reference/rue/escaliers.jpg`: generator `DOOR_STYLES` (double,
  panel, oval, leaded stained glass, diamond, 1950s slots, slit, planks, slats, fan_top, grid, sunburst, porthole, grille,
  horizontal, arched_panels, double_leaded), optional stained-glass `sidelights`, and `door_surround` (lintel, cornice on brackets, pediment,
  arch with fanlight), door lights by `lamp_style` (lantern, globe, coach, cylinder, box, a single one hung over the
  door, or one on the left; `_door_lamps`), `ornate` stair railings (spades, scrolled newel), `stair_kind` "landing" (L with a landing on
  posts) or "curve"; drawn last in `_variant` so other draws don't move. Spiral staircases only in the lane
  (`LaneArt._spiral`), never on the street side.
- Lane entrances are wide (generator widths: `ruelle` 560, `ruelle_verte` 640, about a plex); and every block's lanes are in line (Julien's logic): `_lane_through` draws, far to near under an open sky hiding the skyline (`_lane_sky`, colours copied from `Season.sky()` since a `--script` run can't load `Season`), this lane's yards, the next avenue (`_lane_avenue`), then the next blocks' lane entrances (`_lane_stretch`: facades, corner sides, fences, plex backs, trees), four blocks down to the vanishing point. Labels on them go by the texture's width.
- Lane entrances seen from the street get three shared layers over their own art (`_lane_ground_detail`, `_lane_wall_detail`,
  `_lane_air_detail`, own RNG, same draws in every season): the crack of weeds down the concrete with tyre tracks, patches and a
  puddle; windows up both side walls with their sills, creeper down the right one, the low sun on the left wall and the shade of
  the right one thrown across the lane; wires wall to wall and the neighbours' clothesline with its washing (bare in winter).
- Lane entrances seen from the street (generator `_ruelle_verte`, `_ruelle`) use `_fine_tree` (trunk, limbs split three
  times, hundreds of small leaves in this season's colours, bare and snowy in winter) instead of round blobs; the Holt-side
  entrance is drawn in perspective (fences, tôle garage, creeper, clothesline, weeds, bin, bunting).
- `art/decor/*.svg`: house façades, **generated**. Edit `tools/generate_houses.gd` and regenerate instead of hand-editing:
  `Godot --headless --path . --script res://tools/generate_houses.gd`
- `art/logo.png` is cut out of `art/logo.jpg` by `tools/cutout_logo.gd` (same headless invocation).
- `reference/` holds real-world reference photos, sorted (see `reference/LISEZMOI.md`): `personnages/`, `maison_charlotte/` (with `interieur/`), `coin_dandurand/`, `coin_holt/`, `ruelle/`, `rue/` (doors, stairs, curb gardens, example houses), `cartes/`, `logo/`. It is gitignored; new pictures go in the matching folder.
- `reference/streetview/` (once `utils/streetview/capture.py` has run; see its README): Street View pictures of the four streets round the block, about every 10 m. **Start from its `INDEX.md`**: one table per street with each picture's civic number, position and file, Charlotte's side listed in the order the scene's `layout` runs (left to right), `maps/quartier.png` / `quartier_detail.png` show the whole neighbourhood (D'Iberville to Saint-Michel, Bellechasse to Saint-Joseph, Montréal north up as in the game), the other `maps/*.png` locate each building in its street (open the map first: camera dots, lines to the facades, civic numbers, north up), and `index.html` is the same on a clickable map. Reference only, never shipped in the game.
  Each row's **view** says whether the picture really shows the building's front (bold = a side or back seen from a cross
  street or a lane: never draw a facade from it).
  **To draw a building or its surroundings from them, follow `docs/drawing-from-streetview.md`** (find it on the map, what to read off the photo, which generator entry to edit, regenerate, screenshot and compare in every season).

## Interactions and scene changes

- Anything clickable (a `Node2D`, or a `Control` like `TvScreen`) joins the `interactable` group and implements `can_interact()`, `hit_test(point)`, `approach_x(from_x)`,
  `reserve()`, `release()` and `interact(charlotte)` (see `StrayCat`), and optionally `focus_x()` (where Charlotte should look). `main.gd` walks Charlotte to `approach_x`, then calls `interact`.
- Input is mouse-based with event positions converted to world space, so touch works through emulated mouse events.
- Doors are `DoorSpot.make(rect, action)` interactables. `Transition` fades (`fade_in`, `through_black`, `change_scene`; the
  scene-change black lives on the tree root, group "scene_change_black", until the new scene's `fade_in`, so every scene
  calls `Transition.fade_in(self)`; the clear colour is the same dark brown) and
  holds cross-scene state as static vars (`Transition.street_x`: where Charlotte reappears on the street).
- To test click flows, write a temporary `extends SceneTree` script and run it with `-s` (a scene-based test node gets freed
  by `change_scene_to_file`); send clicks with `Input.parse_input_event`, then delete the script.
- Petting: `Character.pet(seconds, low)` lunges (low 1 = deep, for cats/small dogs; 0 = standing, arm out, for big dogs) and
  strokes with the front hand. The animal is drawn just in front of Charlotte so her hand lands on its head: stray cats walk at
  y 646 (she is at 638); a dog being petted steps 32 px toward the camera and gets z_index 1, while its walker `hold()`s.

## The map

- `ui/town_map.gd` is the `TownMap` autoload (CanvasLayer 76): button left of the notebook's, or the **C** or **M** key (Shift+M now mutes), opens "Mon quartier",
  a big sheet of drawing paper drawn like a child (wax crayon, `CuteArt._shape/_stroke/_crayon_line`, wobbly lettering): north up,
  Rue Holt (north, on top) and Rue Dandurand (south), 5e Avenue (west) and 6e (east), 4e and 7e faded, her block washed in yellow with the
  houses in rows, the lanes as an H, her house (`HOUSE_X`), Oh Bon!, Xin-Xin, the school across Dandurand (below it), a compass (N, S, O, E), and a stop sign "Pas le droit d'aller plus loin toute seule !" while `GameState.age < StreetScene.CROSS_AGE`.
  A little Charlotte (`_You`) shows "Je suis ici !" where she is: `TownMap._here()` maps each scene (street scenes by how far along
  far along she is, lanes, the house, the shops) onto the sheet. The game pauses while it is open; Esc, C or a click outside closes it; the
  notebook (N) and the menu (Esc) ignore their keys while it is open. The roads keep the real proportions measured on `reference/cartes/google_map_immediate_area.png`: a block is about 3× as long (Holt to Dandurand) as wide (5e to 6e), the lanes about 18 % in from each street; the title, compass and stop sign sit in the paper margin left of `SIDE`. Geometry constants (`HOLT_Y`, `DAND_Y`, `SIX_X`, lanes…) are at the
  top of the file: a new place on the block = a drawing in `_Sheet` + a case in `_here()`.
- Whatever she can't reach is coloured over in grey crayon (`_Sheet._reachable`, `_grey_out`, names, title and doodles on top): before `CROSS_AGE` all but her block and the streets round it; from then on the corners across them and the school come back, and 7e, 4e and the houses farther west stay grey (no scene goes there). A new place she can reach = widen `_reachable`.
- **The map is bigger than the sheet and slides to her** (Julien: no zooming out, the drawing must stay readable): it reaches south
  to Rue Masson (`MASSON_Y`) and along Masson from D'Iberville to Saint-Michel (`WORLD`, `MASSON_GAPS`), with the church, the park
  and the shops in rows. Three layers (`_Sheet.layer`): "paper" under, "map" (a Node2D, since a Control's drawing is cut off left of
  its origin) seen through a window right of the margin, "top" (frame, tape, title, compass, stop sign) over it. On opening it shows
  her block, then slides by itself (`_pan_for`, `_set_pan`, a tween that runs while the game is paused) to put her in the middle
  when she is elsewhere. On Masson her place comes from the crossings round her (`_masson_x`), each block on its own stretch.
  She can also look round: drag it with the mouse or a finger (`_drag`), or the arrow keys / WASD while it is open; it stops at
  the edges of `WORLD`. The "map" layer is drawn once into a SubViewport (`_bake`, `BAKE` 2×, `_rebake_if_needed()`: only when `_bake_key()` changes — her age past `CROSS_AGE`, "Sans limites", or her zone (block, 6e south of Dandurand, Masson) — and ahead of time 2 s after launch)
  and only that picture (`_map`, premultiplied blend) slides, or dragging thousands of crayon strokes stuttered. 6e's west side below the school is drawn too (gym, schoolyard, apartments, parish hall, church).
  The street she is on is never greyed, even past where she may go alone (`_Sheet.here`). **A new place on the map** = its drawing in
  the "map" layer (anywhere in `WORLD`, widen it if needed) + its case in `_here()`.
- `--map` (a user arg, after `--`) opens it one second after the scene starts, for screenshots: `Godot --path . --screen 1 res://scenes/holt.tscn -- --screenshot=/path/map.png --wait=2.5 --map`.

## Where she is

- `ui/place_label.gd` is the `PlaceLabel` autoload (CanvasLayer 52: above the grade, under the bedtime night and every window; clicks go through it): a plate at the top middle of the screen naming the place, from `NAMES` (key: the scene file's name; a scene not listed, like the title screen or `tools/`, shows no plate) or the scene's own `room_name()` (the house: "Chez moi : le salon", "Ma chambre"; it follows her as she walks). **A new place = one line in `NAMES`** (or `room_name()` for a scene with rooms).

## Quests and growing up

- Vision (Julien): Charlotte starts at 7 (`GameState.age`, saved). As she completes quests and makes friends she grows up,
  may go farther in the neighbourhood and gets more advanced quests. A year is slow: all four seasons must pass and dozens
  of quests be done (the ageing rule isn't implemented yet). Gate new quests and places by age.
- `world/quests.gd` (`Quests`): the catalogue (`ORDER`, `ALL`: `title`, `hint` = where to go, `find` = clue shown before it
  starts, `age`, optional `after` = quest it waits for, `reward` in $). Several quests can be on at once, except the **heavy** ones (`"exclusive": true` in `Quests.ALL`: ecole, fete, sapin, luge, cinema, noel, jourdelan), which wait until no other heavy quest is active (`Quests.available`, `Quests.heavy_active`); the small ones stay free. State in
  `GameState.quests` (absent / "active" / "done"); `available`, `start`, `complete` (adds the reward), `stars`, `money_text`.
- `ui/notebook.gd` is the `Notebook` autoload (CanvasLayer 75): button left of the mute button (N key), "Mon carnet" with
  three pages behind coloured tabs on its edge (`Notebook.TABS`, click or ←/→): Missions (En cours + hint, Réussies with yellow stars, À découvrir with clues), Mes devoirs (the week's homework, part by part) and Mes amis (`Notebook.FRIENDS`: name, note, story flag; **a new friend = one line there, and a call to `Notebook.new_friend(flag)` at the moment she meets them**: a pink note "Nouvel ami !" / "Nouveaux amis !" slides down, the notebook button and the tab wear a pink heart and the name is tagged "♥ Nouveau !" until she has opened the page; `flags.friends_new`); age and pocket money; crayon doodles, ribbon bookmark, elastic,
  washi tape on the page; pauses the game while open. Hidden
  on the title and `tools/` scenes. `Notebook.announce()` (called by `Quests`) pops "Nouvelle quête" / "Quête réussie !".
- `QuestMark.make(at, condition, scale)` (`world/quest_mark.gd`): a bobbing yellow "!" over a quest giver, or over where
  to go next, while `condition` is true.
- The quests so far:
  - milk: Mom gives it, buy the pint of milk (a one-litre carton, `ShopArt.milk_pint`, its name "Québon" a plain label) at the
    dépanneur (free, `flags.has_milk`); Charlotte carries it in her arms (`Carry.milk()`, restored in every scene) to Mom;
  - everything she holds in her arms goes through `world/carry.gd` (`Carry`): ONE saved flag `flags.carried` ("milk", "can" or
    "cat:<id>"), one thing at a time. `Carry.take(who, kind, id)` is the only way to put something in her arms and returns
    false when her hands are full (say `Carry.FULL_HANDS`); `put_down`, `has(kind)`, `busy()`, `cat_id()`; scenes call
    `Carry.restore` as they open, so it follows her through doors and saves (old saves are migrated). A thing listed in `Carry.OWNERS` is dropped at the next scene when its quest isn't active (the movie snacks are left out: movie nights are replayed after the quest is done); a sled never comes into the flat. A NEW thing to carry =
    one more case in `Carry._build()`, then `Carry.take` / `Carry.put_down` in the quest: nothing else to remember;
  - amies: Mom gives it, the very first one she gives: go and make friends in the middle lane, where the twins Turcotte play; meeting them (`Twins._meet`, flag `met_twins`) completes it, and if she met them first Mom just congratulates her; the notebook's friends page lists them from that flag;
  - cachette: the twins' first quest, after "amies" (`Twins._play_hide_and_seek`): they ask, Charlotte counts with her eyes shut, then each sister (`Twins._Hider`) peeks over a solid fence (`ruelle.gd` `_hide_spots`: boards or cedar, `HIDE_FROM` lots or more away, drawn just behind that fence's sprite, one each side when it can), giggles when Charlotte comes close, and a click finds her; `flags.cachette_found` keeps who has been found across scenes; both found completes it. **Once done, she can ask for another game** (Julien): clicking the twins with nothing else on opens a `ChoiceCard` (cachette / jaser, `Twins._ask_what_to_do`); a replay sets `cachette_again` and bumps `cachette_round`, which reseeds `ruelle.gd _hide_spots(round)` (tôle fences too, both may hide on one side) so they hide somewhere else;
  - livre: Constance's quest, after "cachette" (`Twins._ask_for_book` / `_take_book_back`, `ASKING` / `GIVING`): she left her favourite
    book, « Minou et la lune », in a croque-livre and can't remember which one. It waits in the green lane's
    (`ruelle.gd` `BOOK_LANE` = "dandurand", a "!" over the box while she looks); opening the others says so. She carries it
    in her arms (`Carry` kind "book", `LaneArt.lost_book`, `flags.book_found`) and hands it to Constance, who takes it back,
    finishes the quest and reads it with her: the `BookReader` opens straight on that book (`start_book`, `Twins.HER_BOOK`);
  - hamster: Dad gives it; feeding it completes the quest at once (it sets `flags.hamster_fed`, cleared at bedtime; bedtime asks nothing);
  - lost cats, `world/lost_cats.gd` (`LostCats.ALL`, ids = quest ids cat, cat2, cat3, chained by `after`): Pistache
    (found on Dandurand, home 5684 6e Av.), Caramel (in the lane, home 5679 5e Av.), Bijou (in the lane, home 2655 rue
    Holt). `StreetScene._build_lost_cats()` (streets and the lane): the "PERDU" `LostCats.Poster` on the street's pole (taken down once the cat is found, `poster_up`)
    starts it; the collared cat waits at `found_at` (`_found_x`; lane = lot index); petting it, Charlotte picks it up
    (`GameState.flags.carrying`, `Character.carry(node)` / `is_holding()`, `LostCats.held(id)`, kept across scenes and
    indoors); at the owner's front door (`_door_x(art)` from `art/decor/doors.json`, written by the generator; "!" and
    house number) the owner comes out (`_bring_home`), takes the cat in her arms (`Character.carry`, `LostCats.held`), thanks Charlotte, quest done, and goes back in through her door with it. Owners are always at a front
    door on a street, never in the lane.
  - menage (Mom gives it, after the milk; the toys can't be picked up before): 11 things on the bedroom floor (`MESS`,
    `InteriorArt.mess`). Charlotte picks each one up IN HER ARMS (`Carry` kind "toy:<item>", so only one at a time), says
    where it goes ("Mon toutou va sur mon lit !", from `ITEMS` / `DESTS`: bed, laundry basket, toy corner, shelf, desk, by
    the door) and a "!" marks that spot; the child clicks the right place to put it away (a wrong one: "Pas ici !" and
    she says it again); `flags.tidied` lists what is put away; the last one completes the quest;
  - plants (Dad gives it): five thirsty plants (`_plant(id, kind, …)`, `InteriorArt.house_plant(kind, thirsty)`:
    monstera and a pothos on a stool by the window in the salon, a fern on a low stool and a fiddle-leaf fig in the corridor, a peace lily
    in the bedroom; thirsty = drooping, yellowed, brown tips, dry soil, dead leaves; the sprite swaps to the healthy
    picture when watered; she stands beside the pot (`POUR_REACH`), steps up toward the wall (`POUR_STEP`, the plants stand
    against it), lifts the can with her hands on its handle (`Character.carry_lift`, `carry_grip`), tips it, and drops arc
    from the spout (`CAN_SPOUT`) onto the soil (`InteriorArt.plant_soil`)) and the watering can in the kitchen (`InteriorArt.watering_can`, carried with
    `Character.carry`, `flags.has_can`); `flags.watered`; the can goes back when all have drunk.
  - **After Halloween (winter)**: a quest whose `after` is "halloween" (directly or through another) opens the morning after it,
    and the Halloween evening doesn't wait for it (`Quests.after_halloween`, read by `Halloween.ready`). So far:
  - chips (Papa gives it, with 3 $): buy his Ruffles crème sure et oignons at a dépanneur (`Shop._buy_chips` gives that bag,
    `Shop.PAPAS_CHIPS`, while the errand is on; `Carry` kind "chips") and bring it to him: he puts the hockey on the hallway TV;
  - cinema, the movie night (`world/cinema.gd`, `Cinema`, steps in `flags.cinema_step`): the twins suggest it in the lane
    (`Twins.MOVIE`); Maman gives 5 $ (`Cinema.MONEY`); she buys chips and candy at either dépanneur (`Shop._buy_for_movie`,
    `Cinema.needs/bought`, `flags.cinema_snacks`, nothing goes to the stash) into a paper bag in her arms (`Carry` "snacks",
    `ShopArt.paper_bag`); then the twins wait at her place in front of the hallway TV (not in the lane), on a blanket with
    three cushions (`house.gd _build_movie_night`, `_Nest`); clicking them starts the film: everyone on the cushions, the hall
    dimmed, the TV on `TvShows` "film" (« Le petit renard des neiges », an original cartoon, `FILM_LENGTH`, not in `ALL`),
    a few lines (`MOVIE_LINES`, per film), then the quest is done and the twins go home. **Once it is done she can ask Maman for
    another one** (Julien): Maman's `ChoiceCard` (`house.gd _ask_mom`: soirée cinéma / école if not yet today / câlin) runs the
    same evening again from step 2 (`Cinema.start_again`, flag `cinema_again`) with the friends she ticks (`GuestPicker`,
    `Cinema.FRIENDS` she has met, **all six at once** since 2026-11-25: `Cinema.MAX_GUESTS` 6, seven `MOVIE_SEATS` and cushions on the
    `_Nest`'s wider blanket, six `MOVIE_WAIT` spots, six sleeping bags, seven `Sleepover.COLORS`), and in front of the TV she picks the film
    (`Cinema.FILMS`: « Le Grinch », « Maman, j'ai raté l'avion », « Ratatouille », « La Reine des neiges » and the fox; the real
    titles, but the pictures are scenes of our own, `TvShows._grinch` …, no character of theirs). `Shop._errand_marks` puts the "!" over the
    chips and the candy while an errand needs them. `Shop._buy(…, then)` runs `then` instead of the stash for quest purchases.
  - ecole, the first day at school, then school every day (`world/school.gd`, `School`; the day's step in `flags.ecole_step`):
    1. Maman gives it, then waits at the front door; on step 1 the vestibule's door leads to the schoolyard instead of the
       street (`Transition.change_scene_saying`: "Maman t'accompagne à l'école…" on the black), since at 7 she may not cross
       Dandurand alone; 2. the yard (`scenes/cour_ecole.gd`): Maman says goodbye and leaves by the gate; the first day Alyzée
       sits alone on the bench ("!"), they meet and play tag (`world/alyzee.gd`, `Alyzee`, `flags.met_alyzee`), and that rings
       the bell (`Sfx` "school_bell"); on later days the bell rings after `RECESS` seconds; the classmates line up and go in,
       and the pupils' door takes her in; 3. the class (`scenes/classe.gd`): Madame Nadia (invented: bun, round glasses,
       mustard cardigan) at the board with today's date in chalk; Charlotte sits at her desk beside Alyzée's (`Seat`, "!") and
       the lesson starts: the first day the class welcomes Alyzée. **The maths change every day** (Julien: a 3e année's: rounding to the ten or hundred, bigger/smaller, calculations, geometry…): the first lesson is the welcome mix, then each lesson has a THEME, one after the other round `SchoolMath.CYCLE` (`world/school_math.gd`: arrondir, addition, géométrie, comparer, soustraction, multiplication, valeur des chiffres, fractions (a pizza drawn in chalk, `draw_shape` "pie:N:M"), suites, argent, temps et mesures, problèmes), counted by `flags.ecole_lessons` (`School.lesson_done`); Madame Nadia announces it and writes its title on the board, then asks three questions on it with numbers made up on the spot (the wrong answers are real slips) and one review of the day before's theme. **A new theme = its id in `CYCLE`, its words in `INFO`, a case in `SchoolMath.make`.** The welcome lesson is four questions (Julien: shapes, then sums): two on shapes from `School.SHAPE_QUESTIONS` (carré, rectangle, triangle,
       losange, trapèze, parallélogramme; not seen yet, `flags.ecole_seen`), the shape drawn in chalk on the board and on a slate
       on the card (`School.draw_shape`, `ChoiceCard.ask(…, picture)`), then an addition and a subtraction made up for the day
       (`School._sum`, 3e-année level: carrying and borrowing, up to `SUM_MAX`; the wrong answers are the usual slips), read out
       by `Voice` (`say`: "plus" / "moins"), answered on a `ChoiceCard` ("Presque ! Essaie encore." when wrong), a sticker (`flags.ecole_stickers`), the bell;
       At the fifth sticker Madame Nadia opens her treasure box (`classe.gd _surprise`, `SURPRISE_AT`): 3 $, three lollipops in the stash or a gold medal (`flags.ecole_medal`, not shown anywhere yet).
    The yard never strands her: loaded at step 3 (closed on the way through the pupils' door, or the debug menu) it goes
    back to step 2, recess and bell; at step 4 the pupils' door leads straight to the garde (`cour_ecole.gd`).
    4. the service de garde (`scenes/service_de_garde.gd`): Jade the educator asks for **a drawing for her parents** (Julien):
       the craft table ("!") opens the `DrawingPad` (`done_text` "Pour Papa et Maman !"), the drawing is kept apart
       (`DrawingPad.pending`, `slot_dir()/dessin_a_rapporter.png`) and carried home in her arms (`Carry` "drawing"), she shows
       it to Papa, and at home a click on the fridge ("!") puts it up (`house.gd _drawing_on_fridge`, `put_pending_on_fridge`);
       then, from the same table, **a bricolage for Maman or Papa** (Julien: "a very elaborate making interface": `ui/craft_studio.gd` `CraftStudio`, art in `world/craft_art.gd` `CraftArt`; `service_de_garde.gd _ask_craft` / `_craft_for`): she chooses what to make (a card with an inside, a paper-plate face, a pencil pot, a frame for one of her drawings from the drawer, a pasta necklace) and works at the bench: tempera paint (brush, sponge, roller, pot, eraser), paper she CUTS OUT with scissors by following the dotted line (`_Cutter`; 17 shapes, 6 papers, any colour), decorations (googly eyes, noses, mouths, pompoms, buttons, bows, gems, feathers, felt, plus every `StampArt` sticker), wool / felt pen / glitter glue / wax over everything, writing (label, bubble, banner); every item can be moved, turned, resized, copied, flipped, sent forward or back, deleted; Oups / Refaire; the necklace is its own bench (beads and pasta she paints, letter beads for a word). The bench is a green self-healing cutting mat (`CraftStudio.paint_mat`, only on screen, never in the printed piece); the necklace's bench is a stitched felt mat with twine (twist marks, brass rings) and its beads are centred on the string (`_bead_spots`); every bead (`CraftArt.bead`: `_ball`, `_bevel`, `_tube`, `_tile`) is lit from the upper left with its shine, ridges and the dark hole of the string; the choice cards have a pastel backdrop per thing (`CARD_TONES`). **A new decoration = its id in `CraftArt.DECO_GROUPS` + a case in `CraftArt.deco`; a new shape = `SHAPES` + `shape_points`; a new thing to make = `BASES` + `base_rect`/`inside`/`draw_base`.** The result is carried home (`Carry` "bricolage", `CraftStudio.hold_pending`, in her bag if her hands are full); at home the right parent receives it (`house.gd _hand_craft`: `CraftStudio.reveal`, lines per kind in `CRAFT_LINES`, the wrong parent sends her to the other) and the newest four stand on the dining table (`_show_crafts`, `CraftStudio.keep_pending` / `kept`, `bricolages/` in the slot). Then blocks that grow and tumble, a snack, a chat with Alyzée (no more snakes and ladders); **the drawing table (left, "DESSIN") and the craft table (right, "BRICOLAGE") are two tables**, the craft one opening a choice Maman / Papa and then the whole craft studio; Papa comes
       `PAPA_AFTER` seconds after the drawing is done (Jade reminds her every `REMIND_EVERY` s), she tells him about her day (the first day: her new friend, and the quest is done) and "Papa te ramène
       à la maison…". After the first day the front door asks once a day "À l'école" / "Jouer dehors" (`School.available_today`,
       `flags.ecole_today_done`, cleared at bedtime). Art: `world/class_art.gd` (`ClassArt`).
  - A step of a long quest announces itself with `Notebook.announce("step", words, heading)`: the heading names its quest
    ("🍿  Soirée cinéma", "🏫  L'école"; Halloween's when none is given).
  - emilia, a second school day (after "ecole"; `world/emilia.gd`, `Emilia`, `CharacterLook.emilia()`): started by the front door's
    "À l'école" (`house.gd _school_or_play`, `Quests.start`) the first morning after the first day; Maman's line hints at "une nouvelle
    élève". It runs on the school's own steps (`School.step()`), `Emilia.day()` = the quest is active and she is at school: 2. in the yard
    Emilia (seven, Mexican heritage, braids, turquoise flowered dress, a mamá from Puebla and an abuela in Mexico) sits on the asphalt
    drawing a monarch butterfly in chalk (`Emilia._Chalk`, half done), a "!" over her; the meeting (`MEETING`: "mariposa", the
    monarchs flying to Mexico, Charlotte draws the other wing, "amigas") sets `flags.met_emilia` (the notebook's friends page) and rings
    the bell (`played`); the recess's own timer waits for the meeting; 3. in class she has the second desk (`classe.gd EMILIA`, there
    every day once met), Madame Nadia welcomes her, she says « ¡Buenos días, la clase ! », and the lesson ends with a fifth question
    on the Spanish word (`Emilia.word_question`: papillon = mariposa); 4. at the garde she shares a concha, her mamá's sweet bread
    (`ClassArt.concha`, `service_de_garde.gd _talk_to_emilia`, `flags.emilia_shared`): Papa doesn't come before; she tells him and the
    quest is done. After that she is in the yard, the class and the garde with her `Emilia.LINES`. Not yet a guest in
    `Birthday.GUESTS` (it needs a gift picture of its own).
  - fete, Alyzée's birthday (after "ecole"; `world/party.gd`, `Party`, step in `flags.fete_step`, the present in `flags.fete_gift`):
    1. Maman finds the invitation in her school bag (`house.gd _invitation`, `PartyArt.invitation`) and waits at the front door;
    2. the front door takes them to the Jean Coutu ("Maman t'amène au Jean Coutu…"; `jean_coutu.gd _build_party_errand`): Maman
       with her, the "IDÉES CADEAUX" stand by the carts (`PartyArt.gift_stand`, a `ChoiceCard` of `Party.GIFTS`: licorne,
       bricolage, casse-tête de minous, vernis), Maman pays at the till and the cashier wraps it (`Carry` "gift",
       `PartyArt.wrapped`); the shop's door won't let them out before; then "Maman t'amène chez Alyzée…";
    3. the party (`scenes/fete_alyzee.tscn`, `fete_alyzee.gd`, art `world/party_art.gd`): Maman drops her off; stages with a "!"
       each: the present (Alyzée opens it and answers to which one), pin the horn on the unicorn blindfolded (`_Blindfold`: all
       dark but a circle round the wandering horn, a click pins it, a line for where it landed), the piñata (`_Pinata`: a
       crêpe-paper star swinging on its rope, cracks with each of `HITS` hits, bursts into candy that rains and stays on the
       floor; 3 candies to her stash), the cake (lights down, eight lit candles, « Bonne fête à toi », Alyzée blows, a slice),
       the film on the cushions (« La Reine des neiges », `FILM_LINES`); the table's junk food any time (`_at_table`); then
       Maman comes back, a goody bag (3 more to the stash), goodbyes, the quest is done and "Maman te ramène à la maison…".
  - bonhomme, the snowman (winter, after "halloween"; `world/snowman.gd`, `Snowman`, parts in `flags.bonhomme_parts`): Billie
    and Auguste's first quest. Once met, in winter, they ask her and roll its three balls beside them in the middle lane (the
    `Snowman` sprite is a child of `BillieAuguste`, in their units, at `SNOWMAN_X`); it lacks a carrot (the kitchen fridge gives
    it instead of a snack), buttons (Maman's blue cookie tin) and a tuque (Papa's old Canadiens one), each carried one at a time
    (`Carry` "bonhomme:<part>", "!" over the fridge, Maman or Papa while needed: `Snowman.needs`); each one she hands them goes on
    it, and the last finishes it ("Monsieur Carotte"). It stays in the lane all winter (`Snowman.standing`).
  - glissade, the sliding (after "ecole", winter; `world/sledding.gd`, `Sledding`, step in `flags.glissade_step`, slides in
    `flags.glissade_count`): on a school day, at the service de garde, Jade asks first thing (before the drawing) and lends her
    a red plastic sled (`Carry` "traineau", `Sledding.sled()`); the garde's door takes her out to the schoolyard, which then runs
    in its "garde" mode (`cour_ecole.gd _garde`: Jade (`CharacterLook.jade()`) instead of the supervisor, no bell, no Alyzée,
    the hill's sliding kid watching from its foot). A click on the snow hill: she climbs it, sits in the sled
    (`Character.sit_on_ground`: hips down to the ground, legs out in front; the recess's sliding kid uses it too) and slides
    down `SLIDE_PATH`, `Sledding.RUNS` (3) times; Jade takes the sled back, the quest is done and they go back in
    (`Sledding.just_back`: Jade then asks for the drawing).
  - souffleuse, the storm and the snow blower (after "halloween", winter; `world/snowstorm.gd`, `Snowstorm`, step in
    `flags.souffleuse_step`, heaps in `flags.souffleuse_cleared`): the first bedtime it can, a storm blows all night ("Le
    lendemain matin… quelle tempête !", `house.gd _go_to_sleep`); Papa ("!") asks her to help shovel and goes out (gone from the
    flat while `Snowstorm.dad_outside()`). On 6e Avenue (`world/snow_removal.gd`, `SnowRemoval`, added by `main.gd
    _build_props`): Papa shovelling at the foot of her steps gives her a little shovel (`Carry` "pelle"), four heaps on her porch
    and steps (`PILE_SPOTS`, drawn behind her) to clear one click each, a windrow along the curb and the city's orange signs
    "ENLÈVEMENT DE LA NEIGE", no cyclists; then the snow removal comes by right to left: the blower (`Snowstorm.blower()`)
    eating the windrow, its jet of snow arcing into the dump truck beside it (`Snowstorm.truck()`), turning beacons, the
    "snowblower" rumble (`Sfx`; "shovel" too); once it is gone Papa thanks her, takes the shovel and goes in: done.
  - sapin, the Christmas tree (after "halloween", winter; `world/xmas_tree.gd`, `XmasTree`, step in `flags.sapin_step`, the tree
    chosen `flags.sapin_tree`, the decorations on it `flags.sapin_decos`): Papa gives it and waits at the front door, which takes
    them to the school's tree sale in the schoolyard ("Papa t'amène à la vente de sapins de l'école…"; `cour_ecole.gd` builds
    `world/tree_sale.gd`, `TreeSale`, instead of the pupils: the volunteer's table and banner "VENTE DE SAPINS", the rack of
    netted trees under a string of lights, four trees for sale (`XmasTree.SHAPES`) with their tags; the pupils' door and the gate
    stay shut). She picks one (`ChoiceCard`), it is wrapped, Papa pays and carries it home on his shoulder. In the salon it stands
    in front of the window (`house.gd XMAS_X`) with the box of decorations; she takes them one at a time (`Carry` "deco:<id>",
    in the order of `XmasTree.DECOS`: lights, garland, balls, candy canes) and clicks the tree to put each on
    (`XmasTree.picture(shape, wears)` redraws it); then Papa lifts her up to put the star on top, the lights come on (`_glow` on
    each of `XmasTree.bulbs`), Maman admires it: done. It stays, lit, until New Year's Day is done, then it goes out
    (`XmasTree.in_salon`).
  - noel, Christmas (after "sapin", winter; `world/christmas.gd`, `Christmas`, step in `flags.noel_step`), the winter's long
    quest, all at home: 1. Maman asks for the letter to Santa: her desk opens the drawing pad on it ("Pour le père Noël !"), the
    envelope in her arms (`Carry` "lettre") to Maman, who posts it to H0H 0H0; 2. the cookies with Maman at the kitchen counter,
    a whole studio of seven steps (`ui/cookie_studio.gd` `CookieStudio`, art in `world/cookie_art.gd` `CookieArt`; Julien: "extraordinary,
    many steps"): the seven ingredients go into the bowl, she stirs by turning the mouse, rolls the dough with the pin, cuts it with eight
    cutters (`CookieArt.SHAPES`, wheel to turn, 3 to 10 cookies), bakes it (the oven's gauge: pale / golden / dark / burnt, a burnt tray can
    be redone), decorates each cookie big on a board (icing pen in eight colours and three widths, pouring icing, eleven candies
    `CookieArt.CANDIES`, seven sprinkles `CookieArt.SPRINKLES`, Oups / Refaire, Au hasard) and chooses the plate and what Santa drinks. The
    plate drawn with HER cookies is baked to two PNGs in the slot (`Christmas.save_plate`: `biscuits_pere_noel.png`, `biscuits_manges.png`,
    flag `noel_plate`), which `Christmas.cookies(eaten)` returns (the old SVG plate is the fallback); then the plate and the glass (`Carry`
    "biscuits") go under the tree. **A new cutter = its id in `SHAPES` + `RADIUS` + a case in `_make_shape`; a new candy = `CANDIES` + a
    case in `candy`.** Test with a temporary scene calling the studio's `stage_input` / `_click_ingredient` / `_next` (`speed` runs the
    oven faster), `--no-save`, and `Christmas.clear()` after (it deletes the PNGs);
    3. the réveillon at the dining table (`NOEL_TABLE`): the salon under a night-blue veil slipped just under the tree's glows
    (`_xmas_glow_from`), candles, the tourtière, the family round the table, `Christmas.REVEILLON`, a slice of bûche;
    4. bed: "Bonne nuit… le père Noël s'en vient !", then a little film of Santa's flight (`world/santa_flight.gd` `SantaFlight`, `DURATION` 9.6 s, drawn by hand: moon, stars, soft clouds, her neighbourhood's roofs with lit windows, nine galloping reindeer with Rudolph's glowing nose, the sleigh with Santa waving, a sack of presents, a glitter trail, bells in step with the gallop, a « Ho ! Ho ! Ho ! »);
    5. "Le matin de Noël !": crumbs, the empty glass and Santa's note on the plate, two presents under the tree
    (`Christmas.PRESENTS`: six, each with its wrapping `Christmas.present(kind, open)` and its contents `Christmas.gift_picture(id)`: the capybara plush with its orange, a box of crayons, a picture book, a board game, mittens and a tuque, ice skates; **a new present = a line in `PRESENTS`, a wrapping case in `present` and a picture in `gift_picture`**); opening them all finishes it, and the plush sits on
    her bed from then on (`flags.noel_capybara`).
  - jourdelan, New Year's Eve and Day (after "noel"; `world/new_year.gd`, `NewYear`, step in `flags.jourdelan_step`): Maman
    lets her stay up till midnight; the hallway TV (its click taken over through `TvScreen.before_click`) plays the year-end
    show (`TvShows` "byebye": the real title "Bye Bye" over a stage of our own, not in `ALL`), the hall dimmed (`_movie_dark`),
    the family's lines (`NewYear.SHOW`), the countdown 10 to "BONNE ANNÉE !" in big letters, the wishes, then the salon at
    midnight (a `CanvasModulate`) and the fireworks in its window, behind the tree (`NewYear.Fireworks`, painted through the
    night's inverse so they stay bright); bed ("Bonne nuit… pis bonne année !"); in the morning she tells Maman or Papa her
    resolution (`NewYear.RESOLUTIONS`, a `ChoiceCard`, kept in `flags.jourdelan_resolution`): done.
  - fort, the snow fort (after "jourdelan", winter, once she knows the twins; `world/snow_fort.gd`, `SnowFort`, step in
    `flags.fort_step`, blocks in `flags.fort_blocks`): the twins ask (`Twins.FORT`), the fort stands in the lot next to theirs
    (`ruelle.gd _build_snow_fort`); she packs it block by block (`SnowFort.BUILD` clicks, the twins cheering through
    `Twins.cheer`), then Billie and Auguste come round behind their own pile of snow (their own Characters, children of the fort)
    and the snowball fight begins, the camera looking ahead (`LOOK_AHEAD`): they pop up to throw at the fort, a click on one
    who is up is a hit (`HITS` win, a miss lands in their pile); they give up laughing and go home: done. The fort stays all
    winter.
  - dent, the wobbly tooth (after "fort", winter; `world/tooth.gd`, `Tooth`, step in `flags.dent_step`): Maman sees her front
    tooth wobble and says to bite an apple; the fridge gives one ("Crounch !") and the tooth comes out; at bedtime the bed puts it
    under her pillow (`house.gd _bed_clicked`), the night's words wish the tooth fairy a good visit and she flies across the dark
    (`Tooth.Fairy`, little bells); in the morning the bed ("!") has a toonie under the pillow: done.
  - anniversaire, her birthday on the 1st of February (after "dent", winter; `world/birthday.gd`, `Birthday`, step in
    `flags.anniv_step`; Julien: she invites whom SHE wants, five at most, and she stays 7 for now): Maman tells her, the
    invitation card (`Birthday.InviteCard`: one ticket per friend she has met, `Birthday.friends()`, at most `Birthday.MAX`,
    kept in `flags.anniv_invites`); she decorates the salon (`Birthday.DECOR`: the pink banner "BONNE FÊTE CHACHOUE !" over
    the sofa, balloons, the party table from `PartyArt`); the doorbell and her guests line up in front of the sofa
    (`GUEST_XS`), each hands her a present (`Birthday.GUESTS`: the line, a `PartyArt.gift` kind or Auguste's ball, what she
    says), then the cake with eight lit candles (`PartyArt.cake`), everyone sings `Birthday.SONG`, she blows, a slice, the
    guests go home: done. **A new friend she can invite = one line in `Birthday.GUESTS` (and `Birthday.look`).**
  - valentin, Saint-Valentin (after "luge", winter; `world/valentine.gd`, `Valentine`, step in `flags.valentin_step`; Julien: "une
    dernière mission… après, Charlotte va se coucher et c'est le printemps"): 1. Maman tells her; her desk opens the `CraftStudio`
    on a paper heart over a lace doily (`CraftArt` base "valentin", `HEART_C`, `heart_points`; `who` "amis"), kept as
    `valentin.png` in the slot; 2. a valentine for each friend she has met (`Valentine.friends()`, the same list as the
    bracelets): `Valentine.give` first thing in each friend's click (twins and Billie/Auguste in the lane, Alyzée and Emilia at
    school or the garde), a line from them and a candy for her stash (`THANKS`), the card floating up over them (`Valentine._show_card`), `flags.valentin_donnes`; 3. at home, Maman then
    Papa (`house.gd _valentine_to`: the card held up, a hug, then a heart of chocolates, three to the stash); 4. bed ("Bonne nuit…
    pis bonne Saint-Valentin !"), and the morning is "Quelques semaines plus tard… c'est le printemps !": the quest is done,
    `Season.current` turns to "spring", and her first step outside she says so (`StreetScene._winter_hello`, `SPRING_WORDS`,
    `flags.spring_greeting`).
  - cocos, decorating Easter eggs with Maman (after "valentin", spring; Julien, 2026-11-27): Maman ("!") opens `ui/egg_studio.gd`
    (`EggStudio`) at once; also on her card afterwards ("On décore des cocos ?", in spring). **The egg is 3D and turns**
    (`shaders/egg.gdshader`: the whole shell is one 512 × 256 map `_surf`, longitude × latitude; `_uv_at` finds where a click
    lands, `_radii` keeps a dab round on the curve; the arrows, "Faire tourner" or dragging beside the egg turn it), and it is
    decorated the real way: dye baths (`DYES`, all / half / the tip, the shell MULTIPLIED by the dye so colours mix: yellow then
    blue makes green; a wavering line where it stops; it comes out wet and dripping, `_apply_dye` on the raw bytes), a white wax
    crayon that resists the dye (`_wax`, which shines in the shader), rubber bands that make stripes (Maman takes them off after
    the bath), a brush, Easter stickers (`StampArt` baked in a SubViewport and laid undistorted on the map), glitter that
    twinkles (`_glit`); "Oups !"; "Encore un coco !". Her eggs (fronts, `render_front`) are kept in `cocos/` (`EggStudio.keep`,
    `kept`), sit in a wicker bowl on the dining table in spring (`house.gd _show_eggs`, `InteriorArt.egg_bowl`), and done, that
    night is Easter eve ("Bonne nuit… le lapin de Pâques s'en vient !", `flags.paques_matin`): the hunt starts the next
    morning, and **the eggs hidden in the lane are hers** (`Easter.mine`, newest first; the golden one stays the bunny's).
    New sounds for it in `Sfx`: "bloop", "drip" (also "knot", "whirr").
  - paques, the Easter egg hunt (after "cocos", the morning after it, spring; `world/easter.gd`, `Easter`, step in `flags.paques_step`; Julien: "les
    parents cachent des cocos de Pâques dans la ruelle"): 1. Maman (or Papa) hands her a basket (`Carry` "panier", `Easter.basket`
    fills with what she finds) and both go out (hidden from the flat while `Easter.parents_outside()`, `house.gd _parents_out`);
    2. the middle lane (`ruelle.gd _build_easter`): `Easter.SPOTS` eggs (`Easter.Egg`, an interactable that twinkles now and
    then) half hidden along the fences behind grass, a flower pot, a rubber boot, bricks, a bucket, dandelions, and a golden one
    on the croque-livre's roof; found ones in `flags.paques_trouves`; Maman and Papa by her gate call "Tu chauffes !" / "Tu
    gèles !" (`Easter.warmth`, toward Holt or Dandurand); 3. all found: a chocolate bunny (`Easter.bunny`), six chocolates to
    her stash, the quest done, and they all go in by her gate. The twins and Billie and Auguste are hunting too (a line each while it is on). **A new hiding place = a line in `SPOTS` (+ a case in
    `Easter._cover` for a new cover).**
- The twins' house, `duplex_jumelles` (generator entry, 5716 6e Avenue, `reference/maison_jumelles/`, replaces `plex_08` in `main.gd`'s layout, the second house before the Holt lane): warm brown brick with dark mortar, black-framed windows under brick arches, a glass door (door style `glass`), white concrete balcony, black open-tread stair curving to the right, low black fence; Halloween decorations kept.
- Charlotte's own house, `duplex_charlotte`, follows `reference/maison_charlotte/` as closely as can be (no Halloween decorations): red-brown brick with dark headers and grey mortar; double-hung windows (`window_style` "hung", `_hung_window`: black frame, one meeting rail, the same glass as the other houses (Julien), thick stone sill); varnished wood doors (`wood_glass`, `_wood_door`: stone lintel with a fleur-de-lis, dark transom, smoky pane; wide with sidelights downstairs, single upstairs), little lanterns (`_wall_lantern`) and small BLUE number plates under them (`_small_plaque`, `number_up`), a black mailbox; a thick white balcony slab (`slab_h`) with thin widely spaced iron railings and a scroll over each door (`iron_rail`, `_iron_balcony`), twin iron posts with scrolls (`iron_posts`, `_iron_post`), thin awning posts (`awning_posts`); a straight stair, pale treads on a black beam (`stair_beam`); the porch's steps at the LEFT (`steps_side`, `_side_steps`); a low fence of thin bars wide apart (`fence_style` "wide"); iron hearts (`_iron_heart`) along that fence, low on the porch railing and on the two curved rails of the steps; thin grey posts under the porch; leafy plants on the soil behind the fence in summer and autumn (`_greenery`); in winter a string of big old-style bulbs along the hand rail of her porch, the 5672, not the 5674's balcony, and up the two posts holding up that balcony (`_vintage_lights`, `_vintage_post`). Its door is at SVG x 348: the game reads it from `doors.json` (`StreetScene._door_x`). The tree in front of it stands toward its Holt end, past the window to the right of the door, so as not to hide the house (Julien; `StreetScene.tree_shift`, `tree_size`, `_tree_x`), big, its crown over the upper floor.
- Alphée and Constance Turcotte, twins (spelling: **Alphée**), from `reference/personnages/alfée-et-constance-turcotte.jpg`, nearly identical, a little under a head taller than Charlotte (age `"tween"`, a rig in `CharacterArt.RIGS`, not in `CharacterLook.AGES` so no random passerby gets it), who are her best friends and give her quests (the hide-and-seek and the lost book so far). `CharacterLook.alphee()` (hair down, teal T-shirt with a heart, `look.necklace`), `constance()` (ponytail, beige sweater with the `"birds"` pattern, `look.earring`); which is which was my guess from the photo. `world/twins.gd` (`Twins`): in the middle lane at `TWINS_LOT` (1: their house is the second lot from the Holt end of the lane, as `duplex_jumelles` is the second house before the Holt lane on 6e — lot index = 14 − its rank from the Dandurand end, which is how `OWN_LOT` 7 matches her own house), only once the "amies" quest is active or done (or they were met); "!" until the first click, the meeting (`MEETING`, Charlotte hands off, `flags.met_twins`, cleared by the debug menu's "Tout effacer"); then the one clicked says one of her `LINES`. **Their quests go in `Twins.interact`.**
- Billie (7) and Auguste (5) (`world/billie_auguste.gd`, `BillieAuguste`, `CharacterLook.billie()` / `auguste()`, from `reference/personnages/billie_et_auguste.jpg`; rigs `kid7` and `kid5` in `CharacterArt.RIGS`, smaller than Charlotte, not in `AGES`): Billie light-brown wavy hair, pale blue flowered dress; Auguste ginger bob, freckles, red basketball jersey. They are sister and brother (Julien). Their lines are in Québécois ("chu", "tsé", "gosser"). They stand well apart (`BillieAuguste.XS`, Billie left, Auguste right; the snowman further right at `SNOWMAN_X`) and Auguste bounces his orange ball all the time (`_Ball`, `ball_position()`, the `pet` stroke on each bounce). They stand in the middle lane at `KIDS_LOT` (`OWN_LOT + 3`, three houses on toward Dandurand) when the twins are there (the "amies" quest active or done): "!" until the first click (the meeting, `flags.met_billie_auguste`), then lines; they join the notebook's friends page; **their quests, once friends, go in `BillieAuguste.interact`**. The hiding twins never choose `KIDS_LOT`.
- **The schoolyard** (`scenes/cour_ecole.tscn`, `cour_ecole.gd`, extends `StreetScene` with its own `_ready` like the lanes;
  art in `world/school_yard_art.gd`, `SchoolYardArt`): école Saint-Jean-de-Brébeuf's back wall seen from the yard (the brick,
  parged base, water table and maroon windows of `ecole_6e`, the children's paper cut-outs of the season in the ground-floor
  windows, the red pupils' door under its canopy, "ENTRÉE DES ÉLÈVES" as a label, the bell), chain-link fences at both ends
  with the street beyond (the gate on the left), the asphalt with its hopscotch, big circle and basketball key (under packed
  snow in winter, with one long snowbank along the wall shovelled clear at the door), the climbing frame and slide, the hoop
  (or in winter the plough's snow hill with a child sliding down it), the bench. Classmates (`_Kid`: "tag" pair, "rope",
  "ball", "slide", "idle", each with two lines) and a supervisor by the door. Reached only through the quest (and the debug
  menu, "Cour d'école"); the map puts her on the "cour d'école". Its gate only lets her out when it isn't a school day. **The games shed (le cabanon, `SHED_X`, `SchoolYardArt.shed`, "JEUX" label)**: a click opens a `ChoiceCard` (`_shed`, `_shed_pick`): in winter a sled (`Carry` "traineau": the hill's click then slides her any number of times, `_slide` without the quest), skipping rope (`_MyRope`), a bouncing ball (`_MyBall`), chalk drawings (`_MyChalk`); not while the glissade quest is on.
- Alyzée (`CharacterLook.alyzee()`, no photo: Julien asked for black hair, Charlotte's height, very pale skin and long hair,
  rig "child"; long straight black hair, plum star dress, purple tights, red sneakers), new at school; on the notebook's friends page once met. **Her later quests go
  in `Alyzee.interact`.**
- Julien's list of quest ideas for later is in `docs/idees-de-quetes.md` (pizza hidden by a squirrel, jogging with Dad,
  buying sour-cream-and-onion chips at the dépanneur…): read it before inventing new quests, and tick them off there.
- The dépanneurs have real Montréal prices (2026), in `Shop.PRICES` (candy 1,25 $, lollipop 0,75 $, chips 2,99 $, sloche 2,75 $, hot chocolate 2,25 $, popsicle 1,75 $, juice 2,25 $, pint of milk 3,29 $, bread 3,99 $, coffee 2,00 $; the specials board and the "CAFÉ 2 $" poster use them). `Shop._buy(picture, text, price)` first opens `ui/buy_dialog.gd` (`BuyDialog`, CanvasLayer 62, group "modal": item, price, pocket money and what is left, "Acheter" / "Non merci"; when short, how much is missing and only "D'accord"), then pays from `GameState.money`. Start money is 5,00 $ and quest rewards are 1–3 $ so a snack costs one or two quests.

## Devoirs de la semaine (homework)

- A mode of its own, nothing to do with the quests: it is **always on**, whatever she has or hasn't finished.
- `world/homework.gd` (`Homework`): the catalogue. **Julien gives the week's homework and it goes in `WEEKS`**, one entry
  per week: `{"from": "<the Monday, ISO>", "title": …, "exercises": […]}`. The week in force is the LAST one whose Monday
  has come (`week()`, the week starting Monday, `monday()`), so a week nobody gave keeps the one before it and nothing
  ever has to be removed. An exercise is `{kind, show, say, answer, options, hint, part}`: `kind` is "nombre" (the number
  pad), "mot" (the keyboard) or "choix" (one of the answers); `show` is what is written, `say` what the voice reads (a
  dictée writes "Écris le mot que tu entends." and says the word — with no voice on the computer the page writes `say`
  instead); `answer` is the right answer or an array of them; `part` groups the questions into the week's parts.
  `check()` forgives the case, the spaces and the punctuation, and answers "presque" for a word right but for its accents
  (which still counts). Her progress is saved in `GameState.flags.devoirs` ({week: {done: [...], paid: bool}}); the finished
  week pays `Homework.REWARD` once (`pay()`), and "Les refaire pour pratiquer" (`forget()`) clears the stars but not the pay.
- `ui/homework_pad.gd` (`HomeworkPad`, CanvasLayer 62, group "modal"): the cahier, opened from her desk. A page of ruled
  school paper with a red margin, the week and the part at the top, one star per question across the page (they shrink so
  thirty-five still fit), the question on its card with the loudspeaker that says it again, and below it the number pad, the
  writing line or the answers to pick. Right: a star lights up and it moves on; wrong: "Essaie encore", the page shakes.
  The finished week gets a real page of congratulations (`_Party`): confetti, "Bravo Chachoue !", her own crayon drawings
  (`CuteArt`), the reward and a note in the notebook.
- `audio/voice.gd` is the `Voice` autoload: the questions are **read out loud** by the computer's own voice (Godot's
  `DisplayServer.tts_*`, which needs `audio/general/text_to_speech=true` in project.godot), so there is no sound file and no
  licence and any sentence we write can be read. It picks a Québec French voice (Amélie on a Mac, `PREFERRED`), reads a
  little slowly (`RATE`), and says nothing while the sound is muted or "Voix des devoirs" is unticked in the options.
  `Voice.say(text)`, `stop()`, `available()`.
- `ui/choice_card.gd` (`ChoiceCard`): the little card that asks what to do where there is more than one thing (her desk:
  homework or drawing). `ChoiceCard.ask(parent, question, [{text, note, color}, …])` then `chose(i)`.

## Halloween (the long quest)

- Once every other quest is done (`Quests` `after_all`) the evening **opens by itself**: every scene calls
  `Halloween.start_if_ready()` as it loads, which starts the quest and puts her straight on step 1 (go and get
  dressed) — she no longer has to go and find Maman first (Maman still reminds her where the costume is). `world/halloween.gd` (`Halloween`)
  holds the whole evening — the step she is on (`GameState.flags.halloween_step`), the candy (`candy()`, `counted()` by kind),
  the doors already knocked (`knocked()`), whether it is night out (`night()`) and what the notebook says next (`hint()`,
  through `Quests.hint(id)`).
  1. **Se déguiser**: the dresser opens the wardrobe. **All through the quest the drawers hold nothing but costumes**
     (`Wardrobe.costumes_only`, set from `Quests.active("halloween")`): one tab, "Au hasard" picks a costume and
     "Comme d'habitude" becomes "Sans déguisement". A costume is one
     `look.costume` id: `characters/costume_art.gd` (`CostumeArt.ALL`, 22 of them) dresses a *copy* of her look (clothes,
     colours, headwear through `CharacterArt._hat()`) and adds its own pieces — cape, wings, tail and face paint
     (over her eyes). A **tail always trails behind her**: the whole body is flipped by `facing`, so the shapes are
     drawn curling right in `CostumeArt._tail_shape` and `CostumeArt.tail` mirrors the lot (`TAIL_PIVOT` on the right
     of the canvas), its root set a little behind her hip in `Character._apply_look`. **A new costume = one line in `CostumeArt.ALL`**; new patterns ("bones", "bandages") live in `_top()`.
     `tools/costumes.tscn --page=0|1` is the design sheet. A costume's hat and its face paint share one space (the
     head's: forehead y 96, eyes (94, 130) and (149, 130), nose tip 152, mouth 170, chin 196), and the hat is drawn
     over the hair and the face — which is how the ghost's sheet, the robot's box and the astronaut's bubble really
     go over her head instead of sitting on top of it.
  2. **Passer l'Halloween**: `world/halloween_night.gd` (`HalloweenNight`, built by `StreetScene._build_halloween`) turns the
     street to night. **How the night is drawn** (no grey veil: that washed everything out): a `CanvasModulate` (`NIGHT`)
     multiplies the whole canvas down to a deep blue, so every drawing keeps its shape and contrast; one additive pass
     (`_Lights`, all its glows drawn from one soft radial texture, `HalloweenNight.glow_texture()`) puts the light back —
     stars, the moon's halo, the street lamps with a cone down to the sidewalk, the spill round the lit windows, porch
     lights, the flicker of the jack-o'-lanterns, the lantern each child carries and a low mist; `_Moon` and the lit panes
     are painted through the inverse of `NIGHT` so they really shine instead of going blue; `_Bats` cross the sky as
     silhouettes. The colour grade switches to night too (`StreetScene._build_grade`: no sun bloom or rays, cool tint,
     deep vignette, a low glow threshold so every light blooms).
     **Each house is a little stack that night**, in this order among the street's children: its facade, its glass
     (`_Shutters`: cold dark panes for a house that sleeps; for one that gives, the warm room behind the glass with its
     curtains, the window bars redrawn from `windows.json` and, one window in three, a jack-o'-lantern, a pot plant or a
     cat on the sill), its garden and porch decorations, then **its "over" layer** — everything the generator draws in
     front of its windows (doors, balconies, porch, outdoor stair, railings, fence, garden), written on its own
     transparent sheet to `art/decor/over/<name>.svg` by a fifth pass of `tools/generate_houses.gd` (`night`/`split`,
     read back by `StreetScene.over_tex`). That is what keeps the stairs and the railings passing IN FRONT of the lit
     windows and the fence in front of the tombstones, instead of the light being painted over them.
     The houses that give (`HalloweenNight.gives`, two in three, never her own house, the shops or the school) light
     their windows and put their decorations out (`world/halloween_art.gd`, `HalloweenArt.PIECES`, 3 to 5 per house:
     carved and whole pumpkins, a bowl of sweets, candle lanterns, a broom, a bubbling cauldron, tombstones with RIP, a
     little graveyard, **skeleton hands clawing out of the lawn**, a skeleton, a scarecrow, a black cat, a bale of straw
     with mums and corn stalks, lit path stakes, cobwebs, a hung ghost, a spider, bats, a garland).
     **Nothing is ever put on the sidewalk**: a piece stands in the garden behind the fence ("yard") or at the foot of
     the front steps ("step") — both drawn under the over layer — or hangs on the facade ("wall", "corner", "hang",
     "rail"). Each canvas is drawn with its feet on the bottom edge ("anchor": "foot"), or from the top for what hangs.
     `tools/halloween_props.tscn` is the design sheet of all of them
     (`Godot --path . --screen 1 res://tools/halloween_props.tscn -- --screenshot=/path/p.png`).
     The other children never go round alone (Julien): they walk in **little groups of two to five**
     (`HalloweenNight._trick_or_treaters`, `CHILDREN_OUT` 16 children at most, fewer on a short street), each group **one grown-up, sometimes
     two**, walking behind the children at the same pace and the same way so the troop stays a troop; the children
     are in costume, each with a light of their own, and
     **every one of them carries a bag** — as does Charlotte (`world/candy_bag.gd`, `CandyBag`: it hangs from the hand
     (`Character.hand_position()`, `hand_mode` "grip"), swings as they walk, and is a child node of the character so it
     follows them and is drawn over them). Eight sorts (`CandyBag.KINDS`, drawn by `HalloweenArt.bag_texture`, canvases
     in `HalloweenArt.BAGS` with the handle at (48, 6)): the orange pumpkin pail, the plastic sack, a pillowcase, a cat
     tote, a little cauldron, a spider-web tote, a ghost bag and a monster bag; Charlotte's is picked once and kept
     (`GameState.flags.candy_bag_kind`). **A new bag = one case in `HalloweenArt._bag` + its canvas in `BAGS` + its name
     in `CandyBag.KINDS`.** That night the street belongs to the children: no cyclists (`StreetScene._spawn_cyclists`)
     and only one grown-up passerby (`_build_passersby` makes them all as usual and only then frees the extra ones, so
     the random draws — and the whole street — don't move with the evening). A doorbell (`StreetScene._ring`) at every front door: a lit house gives 1–3
     sweets once (a note beside her shows each one drawn and named, "+1 suçon", on a layer over the night: `_candy_pop`,
     `Halloween.ONE` / `MANY`), a dark one is asleep. `Halloween.ENOUGH` houses (16, so a good two streets) fill her bag. **The back
     lanes are closed that night** (Julien: far too dark for a little girl to venture in): their mouths stay unlit, and a
     click or ↑ there only gets a line from her (`StreetScene.DARK_LANE`), so the evening happens on the four streets.
     **Her kitchen's back door is shut the same way** (`house.gd _build_doors`), or she slipped out to the lane
     **The two dépanneurs are shut that evening too** (Julien): their doors answer with `StreetScene.SHOP_SHUT`
     through `StreetScene._shop_shut()`, used by `dandurand.gd` (Xin-Xin) and `holt.gd` (Oh Bon!).
     through her own yard.
  3. **Rentrer**: the counting is Maman's, and the game says so three times over — the notebook's hint names her and the
     kitchen, the notice when the bag fills says to go and show her, a "!" sits over Charlotte's own front door on 6e
     and over Maman indoors, and Maman calls out from the kitchen the moment Charlotte comes in. She comes in with her bag still in her hand (`Interior._spawn_charlotte` gives it back
     until `halloween_counted`; she puts it down when the count is done). Then Maman counts the
     haul (`ui/candy_count.gd`, `CandyCount`: each kind drawn as a real little object — twisted wrapper, swirl lollipop,
     bar half out of its wrapper, stick of gum sliding out of its paper, crimped bag of chips — and the total), then bed.
     Her own little lantern lights the few steps around her all evening, the back lanes go dark too
     (`HalloweenNight.darken`), the notebook counts her sweets, the street asks for a `halloween` music track if there is one,
     and the debug menu's "Effacer" wipes the whole evening.
     The morning after, the quest is done, the costume goes away and **the season is winter** (`_end_halloween`); the first time
     she steps outside, she says so (`StreetScene._winter_hello`).

## Saving

- `world/game_state.gd` (`GameState`): the game in progress (pocket `money`, `quests`, story `flags`, plus `Season.day` /
  `Season.current`). Several games side by side: `GameState.SLOTS` (10) slots, `GameState.slot` the current one, each with a name the
  player gives it (`GameState.game_name`, saved as "name" in its save.json; `title(n, name)` = the name or "Partie n";
  `rename(n, name)`, `NAME_MAX`; the game menu's info line shows it); each
  keeps `save.json` (scene path + Charlotte's x), her outfit (`CharacterLook.outfit_path()`) and her fridge drawings
  (`DrawingPad.folder()`) in `user://slots/<n>/` (`slot_dir()`); the last one played is in `user://settings.cfg`
  [game] last_slot. `migrate()` moves an old single `user://save.json` into slot 1. `world/saver.gd` (`Saver`), added by
  `StreetScene` and `Interior`, autosaves 1 s after a scene opens, every 10 s, on leaving it and on window close.
- Title screen: "Continuer" (`GameState.load_game(last_slot())`) and "Mes parties" (a scrolling list, a card per slot: its
  name, season, age, stars, money, "Jouer" / ✎ (rename, in place) / "Effacer" with a confirmation, or "Nouvelle partie" in a
  free slot, which first asks the game's name, `_open_games(n)`, then `GameState.new_game(n, name)`); with no save at all, just
  "Nouvelle partie" (slot 1, named the same way).
- `GameState.enabled()` is false for test runs (`--screenshot=`, `--x=`, `-s` scripts), so they never write or wipe the save.
  A plain scene run (no such args) does save: back up `user://` first if you must test that way.

## Backing up the games

- The games in progress live in Godot's `user://` (`~/Library/Application Support/Godot/app_userdata/Charlotte/`), outside
  the repo. A copy is kept in git in `sauvegardes/` (slots, outfits, drawings, `settings.cfg`): `tools/sauvegarder.sh`
  copies the games into it (then commit), `tools/restaurer.sh` puts them back into the game. Run `sauvegarder.sh` after
  Julien has played, and never run anything without `--no-save` (see "Run / verify").


## Sound

- `audio/sfx.gd` is the `Sfx` autoload: every sound effect is synthesised in code on first use (no audio files, no
  licences): `Sfx.play(name, world_position = Vector2.INF, volume_db, pitch)`; names include steps (`Sfx.step_for(outside)`
  picks wood / street / leaves / snow by season), door, click, tv, fridge, miam, meow, purr, bark, squeak, nibble, page,
  swoosh, pop, chime, goodnight, bird, wind. `Sfx.ambience(scene)` adds birdsong outdoors (not in winter).
- Spoken words (the homework's questions) are not sound effects: see `Voice` under Devoirs de la semaine.
- `ui/cute_art.gd` (`CuteArt`): little drawings on any CanvasItem (cat, dog, hamster heads, `capybara` / `capybara_head` with an orange on its head: Julien wants some in the children's doodles on the menu, the map and the notebook, flower, heart, star, sun,
  house, Charlotte's self-portrait), clean or `crayon` (hatched fill clipped to the shape, wobbly double outline). The
  notebook's doodles use the crayon style, the menu card the clean one.
- `ui/game_menu.gd` (`GameMenu` autoload, CanvasLayer 78): the ☰ button top-left (drawn by hand, `_draw_menu_icon`: a round sheet of cream paper with a shadow, a blue ring, and three crayon strokes in blue, yellow and pink that grow and spread under the mouse) or Escape (unless the notebook is open)
  pauses and opens Reprendre / Options (Musique and Effets sonores volume sliders on those buses, Plein écran) /
  Écran titre / Quitter le jeu (both save through the scene's `Saver` first). Options in `user://settings.cfg` [options]. The card is notebook paper like the notebook and the map (grain, ruled lines, washi tape, the pets peeking): crayon-lettered titles (`_CrayonTitle`), sticker-style coloured buttons with a little drawing (`_big_button(text, action, colour, icon)`), coloured sliders with a round handle and a percentage, a drawn check box; the card pops up when opened, sits on two crooked sheets (`_Pages`), the pets on it bob, crayon doodles drift round it (`_Doodles`), buttons shine and grow a little under the mouse, and a line gives her age, pocket money and the season.
- `ui/mute_button.gd` (`MuteButton` autoload): speaker button top-right on every screen, or Shift+M, mutes the Master bus;
  remembered in `user://settings.cfg`.
- Buses "Effets" (effects) and "Musique". Music is the user's own tracks (made with Suno), never generated in code:
  `audio/music/<name>.mp3|.ogg|.wav`, played by the `Music` autoload (`audio/music.gd`): looping, crossfading.
  `Music.play([names…])` plays the first that exists, else the `title` theme (never a shop's or the flat's music left over in the street); `keep_if_missing` leaves the current track instead (bedtime). Names: `title` (intro, followed by `title-02`, the two loop as a set: `Music.PLAYLISTS`, the next fades in under the end of the first; present), `street` / `street_<season>` (streets, `StreetScene._music()`), `maison-charlotte` (her flat; present), `house`
  (other interiors, `Interior._music()`), `depanneur` (present),
  `night` (bedtime). Missing tracks are fine: the title theme plays instead.
- `Character.step_sound` (empty for passersby) plays footsteps; scripts run with `--check-only` report "Sfx not found"
  because autoloads aren't loaded there; run the scene instead to check.

## Seasons

- `world/season.gd` (`Season`): `Season.current` (default `"autumn"`, the original Halloween look) and every seasonal
  palette: tree canopies (`tree_palettes`, empty in winter = bare snowy trees), `foliage`, ground `litter` + `litter_amount`,
  `falling_colors`/`falling_texture`/`falling_amount` (leaves, petals, snow), `sky`, `sun`, grade `tint`,
  `dress_for_weather` (passersby), `add_weather` (winter snowfall, in the world and not on the screen: a layer that follows the
  camera, flakes with `local_coords` off let go over the whole view by emitters that follow it (`_SnowFollow`, restarted on its
  first frame), fading in, so it no longer runs along with Charlotte) and `decor(art)` (facade SVG path).
- Elements read the season when they're built; switching reloads the scene. Seasonal code must keep **the same random draws
  in the same order** in every season (only colours/visibility change), so the street stays the same people and places.
- Facades: the generator writes autumn to `art/decor/*.svg` and the other seasons to `art/decor/<season>/*.svg` (snow on
  ledges, wreaths on 17 % of the doors (`WREATH_PERCENT`), Christmas lights in winter; tulips/geraniums instead of pumpkins; ghosts/cobwebs/bats autumn only).
- **Limits on where she may go** (crossing a street before 8, the back lanes and the two dépanneurs on Halloween night,
  and whatever we gate next) **all go through one call**, `DebugMenu.blocked(rule)`:

  ```gdscript
  if DebugMenu.blocked(GameState.age < CROSS_AGE):
      Bubble.say(...)   # she says why, and stays where she is
      return
  ```

  It is `rule` as usual, except that the debug menu's **"Sans limites"** switch (`DebugMenu.no_limits`, top of the
  "Aller à…" column, this session only, never saved) turns it off and opens the whole neighbourhood. **Write every new
  limit this way** and that switch covers it without anyone remembering to wire it.
  Beside it, **"Traverser sans regarder"** (`DebugMenu.skip_look`, session only) lets her cross without stopping to look both
  ways, and the sidewalk then runs on over the cross streets (`StreetScene._open_street`: she walks straight across, no click): every crossing (crosswalks, the crosswalk over our own street, `_cross_to`, Masson's) goes through
  `StreetScene._look_both_ways(tween, dir)`, so a new crossing must call it too. A limit that is not a yes-or-no
  refusal — the grey crayon over `TownMap._reachable` — reads `DebugMenu.no_limits` instead.
- `ui/debug_menu.gd` is the `DebugMenu` autoload: reads `--season=` and `--halloween` (the evening of the Halloween
  quest, step 2, for a screenshot or a test run), and in debug builds F1 opens a "Saisons" menu that
  switches season while playing (reloads the scene; Charlotte keeps her x via `Transition.street_x` / `Transition.inside_x`),
  teleports to any place (`DebugMenu.PLACES`, sorted like the map: categories "Mon bloc", "Autour du bloc", "Rue Masson",
  "Magasins", "Autres" that fold open and shut (`{"group": …}`, the one she is in opens by itself), each street side, building
  or lane a `{"sub": …}` heading, the avenues' corners north to south, Masson's blocks west to east, "au nord" / "au sud" when a
  cross street has a corner on both sides; a search box filters them all; `INTERIORS` lists the indoor scenes, where `x` is
  `Transition.inside_x`; **when you add a new place, add its line in its place in `PLACES`** — a scene missing from the list
  shows under "Autres lieux" anyway),
  and lists every quest with "Effacer" (not started, its flags in `QUEST_FLAGS` cleared) / "Activer" / "Finir" (done, reward paid) / "Tout effacer" to test them again, plus a "devoirs n/n" row for the week's homework ("Effacer" = `Homework.reset()`, reward and all; "Tout finir" = `finish_all()`).
- Nothing stands behind Mount Royal: the cross-street vista paints open sky over the distant city first. Mount Royal (`CrossStreet._mountain_picture`, cached per season: ridge, woods in clumps, mist at its foot, cross and tower) shows only when the street runs west (`CrossStreet.facing = "west"`, Montreal compass); other ways end in sky and clouds.

## Conventions

- Art is made procedurally in code: SVG strings or `_draw()`. There are no hand-drawn sprites except the logo.
- A tool in someone's hands (the snow shovel: `Snowstorm.shovel_node`): the held node carries meta `grips` (where the back and the front hand go, in its own space), `rest_rot` and `swing`; `Character` keeps both hands on those points and dips the tool with `pet` (see `_apply_pose`). A new tool = the same three metas.
- Framed pictures of the flat (`InteriorArt.poster`, `flower_painting`, `strawberry_poster`, `photo_row`) all go through `InteriorArt._framed` (mitred frame in wood / black / gold / white, bevelled mat, the picture clipped in it, a reflection on the glass, a soft shadow on the wall); the radiators are cast-iron columns (`radiator(w, h)`). A new framed picture = its inner drawing handed to `_framed`.
- **Activities on demand with the parents** (Julien, 2026-11-23; nothing else on: their click ends in a card, `house.gd _ask_mom` / `_ask_dad`): **Maman: cooking** (`_cook_with_mom`: a pizza, or a dessert from `_cook_dessert`: chocolate cake `gateau`, `cupcakes`, blueberry `muffins`, chocolate-chip `pepites`, ginger `biscuits`; each recipe has a `raw` word for the oven's text) runs the cookie studio as a recipe studio: `CookieStudio.recipe` picks an entry of `CookieArt.RECIPES` (ingredients, the recipe card, `order` of the seven screens: cookies 0-6, pizza 0,1,2,5,4,6 (sauce, toppings and cheese go on before baking, the knife cuts it in slices when served), muffins 0,1,4,5,6 (six muffins in their cups); the toppings, sprinkles, icings, plates and drinks of each; `says` Maman's words). The meal she makes is tasted afterwards (`CookieArt.table_scene` is the serving picture, `RECIPES[...].eat` what Maman says). **Papa: the park** (`world/park_outing.gd` `ParkOuting`, flag `park_outing`): he walks her to the Parc du Pélican and stays with her (`parc_pelican.gd _build_outing_papa`, he follows, cheers after games, says lines when clicked); the gate asks "On rentre ?" and he walks her home; the flag is cleared whenever the flat opens. **In winter Papa brings the sled and the skates**: the hill takes any number of free slides (`_luge_run` without the quest: alone, two on a sled, a race, round again; `_free_runs`), the big pool is the rink (`_skate`: laps, a pirouette, `Character.task` "skate", Papa gliding behind her), the swing is pushed by Papa, Papa catches her at the bottom of the slide, and a click on the lawn starts a snowball fight (a catch with a ball when it is not winter: `_play_with_papa`).
- **Her blanket fort** (Julien, 2026-11-28: "une cabane de couvertures dans le salon"): the wicker basket of blankets by the sofa
  (`house.gd FORT_BASKET_X`, `FortArt.Basket`) or "On fait une cabane ?" on Maman's or Papa's card opens `ui/fort_studio.gd`
  (`FortStudio`, Papa's tips along the side): where it stands (`FortArt.FRAMES`: in front of the sofa, a rope between two kitchen
  chairs and the roof back to the sofa's back; or under the dining table), nine blankets (`FortArt.BLANKETS`, each pattern a
  repeating tile made once, `FortArt.tile`) thrown on the roof, either front panel (tied back either side of the door) or the
  floor, clothespins on the rope or the sofa's back (a front panel without one slides off at "C'est fini !"), what she brings in
  (`FortArt.INSIDE`) and the lights' colours, her sign in her own words. Kept in `flags.cabane` and standing in the salon
  (`FortArt.Fort`, drawn once; its lights and sign twinkle in a child) until she takes it down; the sofa's seat is off while it
  is in front of it, the table cleared while it is under it (`InteriorArt.dining_table(true)`: no chairs, nothing on it; its
  shadow swapped too; her crafts and eggs hidden), and the whole fort is put away while a heavy
  quest is on (`Quests.heavy_active`). Its click spots are moved to the end of the scene (`house.gd _ready`; a group runs in tree order), so Papa, the lamp's
  switch or a plant in front of it win the click, and stop above the floor so a click there still walks. A click on it: go in, change it, take it down. Inside (`ui/fort_inside.gd`,
  `FortInside`, layer 58): seen from the back looking out through the door, the blankets lit from behind; read (`BookReader`),
  the flashlight (`shaders/flashlight.gdshader`, its round of light follows the mouse) and shadow puppets on the blankets
  (`Sleepover.ShadowShow`), lights and lantern on and off, a snack, a hug for the plush, Maman or Papa crawling in ("Viens
  dans ma cabane !" on their card brings them in), a nap. The cloth is a grid of quads (`FortArt._cloth`: the pattern in UVs,
  the folds in vertex colours), so whatever draws it needs `texture_repeat` on. **A new blanket = a line in `BLANKETS` +
  `ORDER` (+ a case in `_pattern` for a new pattern); a new thing to bring = `INSIDE` + its drawing in `FortArt._inside` and
  `FortInside._things`.**
- **Sidewalk chalk** (Julien, 2026-11-28: "des craies sur le trottoir"): her bucket of chalk against the fence left of her steps
  on 6e Avenue (`main.gd _build_sidewalk_props`, `ChalkArt.Bucket`; not in winter) opens `ui/chalk_studio.gd` (`ChalkStudio`): three
  slabs of the sidewalk seen from above (`ChalkArt.CANVAS` 720 × 320, `ChalkArt.concrete()`), twelve pastel chalks in their box;
  the chalk catches the bumps of the concrete (`ChalkArt.grain`), the stick laid flat, a rainbow streak, the finger that smudges
  (`_smudge`, a carried patch), water that washes it off (wet patches drying), templates (a hopscotch, sun, heart, star, flower, a
  little person) and her words in chalk letters (a SubViewport draws them, then they are laid on as chalk). The drawing stays on
  those slabs (`ChalkArt.zone_x` from her door, `ChalkArt.Sidewalk`: the picture laid on the slabs' parallelogram, mipmapped, its
  alpha raised by a little shader since the perspective squashes it) until "Tout laver"; kept as `craies.png` in the slot (a test
  run keeps it for the session only), hopscotches in `flags.craies_marelles`; hidden under the snow in winter. Once there is a
  drawing, the bucket asks: draw again, play hopscotch (`main.gd _hopscotch`: the pebble, hop by hop to the sky and back), or wash
  it all. **A new template = its id in `ChalkStudio.TEMPLATES` + a case in `_draw_template`.**
- **Pottery with Maman** (Julien, 2026-11-27): a click on her wheel in the corridor (`house.gd _pottery_with_mom`) or "On fait de
  la poterie ?" on Maman's card opens `ui/pottery_studio.gd` (`PotteryStudio`, art `world/pottery_art.gd` `PotteryArt`), six steps
  with Maman's words along the bottom: the shape (`PotteryArt.KINDS`: bol, tasse, vase, pot à fleurs, assiette), centring (hold
  the button down until the wobble gauge is empty), throwing (click the middle to open the ball, then drag: up/down for the
  height, out/in for the width where she grabs; the clay dries, "Éponge" wets it, "Maman m'aide" eases it to the kind's shape),
  finishing (a handle or two ears, a straight/wavy/spouted lip, carved lines/waves/dots/zigzag), glazing (`GLAZES`: each has a raw
  colour, pale and chalky, and a fired one, copper red is grey-green raw; dip all/¾/½, the inside, bands, brush, stamps, drips;
  "Oups !") and the kiln (door, the needle to 1 240 °C, the glow, then the pot big on a board). A pot is a Dictionary
  (`PotteryArt.new_pot`), drawn as a lathe body: ten radii eased by Catmull-Rom (`radius`), one vertex-coloured mesh
  (`canvas_item_add_triangle_array`, never a polygon: a wavy lip makes polygons cross themselves), lit from the upper left.
  The newest four stand on a shelf on the corridor wall right of the TV (`POT_SHELF_X`, `_show_pots`, `poteries/` in the slot,
  `PotteryStudio.keep` / `kept` / `forget_all`), and Maman has a word for each kind (`POTTERY_LINES`). **A new shape = `KINDS` +
  `KIND_INFO`; a new glaze = a line in `GLAZES`; a new stamp = `STAMPS` + a case in `PotteryArt.stamp`.**
  The second pass (2026-11-27): the wheel hums (`Sfx` "whirr") and wet slip flies off her hands as she throws; a dotted guide shows
  the kind's shape to aim for (`_paint_guide`); in the finishing and glazing steps **the pot turns on the wheel** (`pot.turn`,
  read by every drawing: marks and strokes are kept in the pot's own angles, `PotteryArt.to_pot` turns a click back, `_shown`
  turns them for display; the handle and the spout go round behind it); the arrows, "Faire tourner le tour" or dragging beside
  the pot turn it, and **the brush held still on a turning pot bands a line all the way round**, as potters do.
- The wardrobe (`ui/wardrobe.gd`) also has: eight more hairstyles (`high_ponytail`, `side_ponytail`, `half_up`, `long_curly`, `pixie`, `afro_puffs`, `side_braid`, `bob_bangs`, in `CharacterArt._hair_back` / `_hair_front`), a pyjama outfit (`_pyjama`: collar with piping, buttons, pocket; choosing it sets long trousers in the same colour and long sleeves) and three kinds of big fluffy slippers (`shoes`: `slipper`, `bunny_slipper`, `bear_slipper`).
- **People who talk face each other** (Julien, 2026-11-22): `Interior._say` calls `_face_talk` (whoever speaks turns to Charlotte or the nearest person, everyone standing within `TALK_RANGE` turns to the speaker; seated, walking and riding people are left alone), and `Character.GAZE` slides the eyes, brows and mouth toward the side she faces (the puppets are drawn front-on). A scene that stages people at a table or in a row sets `facing` toward the centre, never all toward the camera.
- **Real brands and their logos are allowed** (Julien's decision, 2026-11-01; it replaces the old "original artwork, never real
  logos" rule). Put the logo file in `art/brands/` (a transparent PNG or SVG, cropped from the brand's site, Wikimedia Commons
  or a product photo such as Open Food Facts), write where it comes from in `art/brands/SOURCES.md`, and lay it over the drawn
  art with `ShopArt._stamped(w, h, svg, [[file, Rect2i]])` (or as a Sprite/label in a scene). Chips: crème sure et oignons is
  always **Ruffles**. Not covered by this: TV shows and characters stay original (see the TV catalogue). The movie nights' films are `audio/film_sound.gd` (`FilmSound`: while a film plays the music is put away and the film has its own synthesised ambience per scene, a music-box score and effects on the picture's moments, `CUES`; the choice of film is `ui/film_menu.gd` `FilmMenu`, a scrolling menu of posters), `world/film_art.gd` (`FilmArt`: nine films of 96 s, a title card, four scenes melting through black, "FIN"; gradient skies, glows, letterbox, vignette, grain; **a new film = an entry in `FilmArt.FILMS`/`IDS`, a `_<id>` function with a `match s` over four scenes, `TvShows.INFO`, `Cinema.FILMS` and its lines in `house.gd MOVIE_LINES`**; draw them with `draw_set_transform` freely but test in a `Control` scaled by `scale`, not a Node2D scale, which `draw_set_transform` replaces).
- **Nothing animated off screen is redrawn or posed** (2026-11-18: the streets went from about 45 to 66 fps, Masson from 30 to
  42, on the M1 Pro): `OnScreen.near(item, margin)` (`world/on_screen.gd`) says whether something is in or near the view;
  stray cats, dogs, squirrels, cyclists, the window neighbour, the sky birds only `queue_redraw()` when it is true, the wire
  birds skip the birds away from the view in `_draw`, `Character` skips `_apply_pose` far off screen (its walking and timers go
  on), the dream moon and the crossing guard's paddle only when shown. **A new animated thing does the same.** Still to do if
  needed: cache the runtime-built textures between scenes (load times 0.5–2.7 s) and cut Masson's draw calls (about 4,500).
- Performance: a `_draw()` node spanning the whole street is never culled and redraws every command each frame, and every
  `draw_set_transform` breaks batching. Thousands of small shapes (leaves, grit) therefore go into one vertex-coloured mesh
  (`Street._Batch`); before that the street ran at about 35 fps on an M1. Check with
  `RenderingServer.get_rendering_info(RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)` (the street is about 700).
- The world uses a fixed RNG seed (`2026`) so the street looks the same on every run.
- Shared y-coordinates (`HOUSE_BASE_Y 592`, `CHARLOTTE_Y 638`, `CURB_Y 664`) and scales (`HOUSE_SCALE 0.57`,
  `CHAR_SCALE 0.38`, `TREE_SCALE 0.55`) are duplicated as constants in `main.gd` and `intro.gd`. Keep them in sync.
- UI above the grade goes on a CanvasLayer > 50 so it keeps its true colours.
- Font: Fredoka (rounded, SIL OFL, `ui/fonts/Fredoka.ttf` + `OFL.txt`), weight 520 via `ui/fonts/fredoka.tres`, set as
  the project's `gui/theme/custom_font` (so Controls and `ThemeDB.fallback_font` draw_string() use it).
- Palette: warm autumn street; UI blue `#1D4F91`, yellow `#FFD23F`, cream `#E8DDD0`.
- GDScript style: static typing, `:=`, tabs, short section-banner comments.
- Light comes from the low sun on the upper left: highlights on the left, shadows thrown to the right.
- In the shell, `rm` is aliased to `rm -i` (it hangs waiting for input); use `/bin/rm -f`.

## Repo

- The git repo root is the parent folder `jeux/`. It also contains `bebe-scutigere/`, a separate web game.
- The repo uses `~/.ssh/githubkey` via the repo-local `core.sshCommand`. The remote is `git@github-personal:jullmg/jeux.git`.
