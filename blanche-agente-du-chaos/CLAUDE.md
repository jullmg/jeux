# Blanche Pronovost agente du Chaos – contexte du projet

Jeu 3D Godot 4.7 (Forward+ sur Mac, 1920×1080) : la chienne Blanche vole de la nourriture pendant que Maman cuisine.
Texte en français du Québec. Cahier des charges : `PROMPT.md` ; avancement et décisions : `docs/etat.md` ; revues :
`docs/revues.md` ; refonte graphique : `PROMPT-GRAPHIQUES.md` ; salle à manger et salon (missions 9 à 15) :
`PROMPT-PIECES.md`, photos dans `reference/photos-8/` ; la chambre de Charlotte d'après les photos du jeu Charlotte
(`../Charlotte/reference/maison_charlotte/interieur/`) et `reference/20261126_200025.jpg`. Version 1.3.0-rc1 : Mac
d'abord, iPad et Android ensuite.

## Vérifier

- `tools/test.sh` (`--complet` pour 1000 parties de robots) : compilation, règles (`tests/run_tests.gd`), vraies entrées
  (`tests/integration.tscn`), parcours complet (`--autotest`), équilibrage (`tools/check_balance.py`). Doit finir par
  « TOUS LES TESTS PASSENT ». Chaque bogue corrigé reçoit un test.
- `tools/check_scripts.sh` : compile et démarre le jeu, rapide.
- `tools/shots.sh DOSSIER [1600x900] [--seulement=menus,jeu,cachette,niveaux,situations,fin,poses] [--pics]` ou
  `--seulement=perf` : captures et mesures. Assembler des images : `tools/montage.sh sortie.png colonnes largeur …`.
- `tools/export.sh` : application macOS dans `build/`, vérifiée (signature, aucune photo, autotest, sauvegarde).
- Fenêtres : toujours muettes, en arrière-plan, sur l'écran du MacBook (`tools/ecran_macbook.sh`), `--no-save`.
  Tout essai sans sauvegarde voulue passe `--no-save`. Fichiers temporaires `zz_*`. `rm` et `cp` demandent une
  confirmation dans ce shell : `/bin/rm -f`, `/bin/cp -f`.
- Après un nouveau `class_name` ou un modèle régénéré : `Godot --headless --path . --import`.

## Organisation

- `game/` : les règles, sans affichage. `sim.gd` (`Sim.step(dt, move, grab)` + liste d'événements, graine fixe),
  `room_map.gd` (`RoomMap` : collisions, cachettes et ligne de vue d'une pièce), `nav.gd` (A*), `follower.gd`,
  `bot.gd` (robots), `levels.gd`, `save_data.gd`, `texts.gd` (**tout le texte**).
- `data/pieces/<pièce>.json` : **le plan de chaque pièce** (meubles, cachettes, endroits à nourriture, postes, places
  assises, caméra), lu par Godot et par Blender : `cuisine`, `salle_a_manger`, `salon`, `fetes` (les deux réunies).
  Mètres, x vers l'est, z vers le sud. Les cachettes sont une liste : `"bloc"` (l'îlot, le divan : l'ombre derrière) ou
  `"dessous"` (la table : personne debout ne voit dessous ; assis, on voit sa moitié). Un poste peut être `"assis"`,
  `"dehors"` (Maman à la cuisine : son retour est un indice « retour », puis elle apparaît dans `mom_door`) ou regarder
  `"devant"`. Sans modèle 3D, la pièce est montrée en gris (`kitchen/maquette.gd`). `chambre` : la soirée pyjama.
- `levels/niveau_N.json` : les missions. Chaque niveau dit sa pièce (`"piece"`, la cuisine par défaut), qui surveille
  (`"watcher"`, Maman, Papa ou Charlotte), ses personnes assises (`"seated"` : `complice`, `temoin`, `decor`), sa visite qui
  circule (`"walkers"`), le noir (`"dark"`). Étoiles recalculées par `tools/calibrate.py --write-stars`.
- **Les missions 1 à 8 doivent jouer exactement comme avant** : `tests/regression.gd` rejoue 144 parties de robots et
  les compare à `tests/regression_cuisine.json` (dans `tools/test.sh`). Une nouvelle règle ne touche pas au hasard de
  la cuisine.
- Le double salon (salle à manger et salon) est **un seul modèle**, `art/models/double_salon.glb` (script
  `tools/blender/double_salon.py`, aides partagées dans `tools/blender/decor.py`) : chaque plan dit ce que sa caméra
  doit cacher (`"cache"`), l'objet `Noel` n'est montré qu'au moment « noel », un seul `Ecran*` de la télé à la fois.
  `Ambiance.set_room()` change les lumières et la sonde de reflets (`"probe"` du plan). La visite : `tante.glb`,
  `oncle.glb` (`people.py -- tante oncle`). `PersonView.seat_y` assoit quelqu'un (les jambes plient sous toute pose) ;
  `"hanches"` et `"siege"` d'une place ou d'un poste disent où et à quelle hauteur.
- **À table** (salle à manger, party) : Maman fait le tour de la table (`Sim.mom_grid` bloque les cachettes « dessous »,
  `Nav.around_tables` ; la chienne passe toujours dessous, la cuisine ne change pas). Les places ont leurs `"hanches"`
  6 cm vers le dossier. Chaque chaise a son couvert dans le modèle (`Couvert_<chaise>`), montré seulement aux places
  occupées (`Stage._set_places`). Le `"plat"` d'un niveau (`PersonView.DISHES` : lasagne, pâté chinois, hot-dogs,
  tourtière, ou `"cafe"` au brunch) est le vrai modèle que Maman tient à deux mains, toujours à plat (`hold_dish`).
  Assis à table, `"manger"` fait des bouchées, coupe, boit (vin, jus au brunch, lait pour Charlotte) et se tourne pour
  jaser ; Papa lit `"journal"` au brunch. Une place n'est prise qu'une fois (`Levels.validate`).
- **Les conversations à table** : `scenes/table_talk.gd` (`TableTalk`), rien que de l'affichage (le hasard des règles
  n'est pas touché). Les répliques dans `Texts.TABLE_TALK` (`"sur"` : moment ou plat ; vide = à table, dans la salle à
  manger seulement) et `Texts.TABLE_SOLO`. **La visite ne parle que lorsqu'elle jase pour vrai** (état `"jase"`, assez de
  temps pour sa dernière réplique ; trois répliques au plus), Charlotte pas en glissant un morceau, Maman seulement
  assise et occupée ; rien pendant un indice, un regard ou une chicane. Les autres regardent qui parle (`Stage.talk`).
  Bulles de jasette plus petites (`Hud.bubble(…, small)`) ; aucune bulle ne cache celle de Maman, son étiquette
  d'activité ni l'annonce (`Hud._clear_of`).
- **La chambre de Charlotte, la soirée pyjama (mission 15)** : `data/pieces/chambre.json`, modèle `chambre.glb`
  (`tools/blender/chambre.py`, d'après les photos de Julien sans en rien copier). **Charlotte surveille** (`"watcher":
  "charlotte"`, en pyjama : `"tenues"` du niveau → `charlotte_pyjama.glb`, `Stage.OUTFITS`), avec les mêmes règles que
  Maman (indices, regards, coin, allers-retours à la cuisine) et ses propres répliques (`Texts.CHARLOTTE_WATCH`).
  Alyzée (`alyzee.glb`, coton ouaté à oursons) est une visite « témoin » assise dans le nid. Assis par terre
  (`siege` < `PersonView.FLOOR_SEAT`), les jambes vont devant. Le dessous du lit est une cachette « dessous ». Le party
  des Fêtes est la 16 (les sauvegardes d'avant y font suivre son record, `SaveData` version 2) ; la finale est la
  fête de Maman (17).
- **La fête de Maman (mission 17, la finale), partout dans la maison** : une mission en **actes** (`"actes"` du
  niveau : chaque acte reprend les clés de la mission et remplace les siennes, `Levels.acts`). `Sim` passe à l'acte
  suivant quand son temps est écoulé (`_next_act` : autre pièce et ses grilles, `Sim.grids_for` / `share_grids`,
  Blanche à son coin, la nourriture et les gens de l'acte ; le pointage, le combo et les prises continuent, la méfiance
  baisse de moitié, ce qu'elle avait dans la gueule est avalé) ; `over` seulement après le dernier. `main.gd` montre la
  carte de l'acte (`Hud.act_card`, `ENTRACTE` : les règles attendent) puis sa scène d'ouverture (`"debut"`). Le
  robot réapprend la pièce (`Bot._learn_room`). Un acte peut avoir ses **moments** (`"moments"` : [{at, activity,
  who}]) : dès que qui surveille est occupée dans la pièce, une longue fenêtre (`cadeau`, `discours`, `chanson`,
  `telephone`) que suit un indice comme toujours ; rien ne l'interrompt (sauf un bruit) ; `Sim.in_moment()`. Leurs
  scènes sont dans `Texts.SCENES` (« tous » : tout le monde le dit), jouées par `main._play_scene` ; pendant ce temps
  la visite applaudit, lève son verre ou chante (`Stage._moment_poses`) et les conversations se taisent. Ses répliques
  propres (`"repliques"` → `Texts.WATCH_SETS`), son sujet de jasette (`"jasette"` : « anniversaire »), la visite qui
  échappe des bouchées (`"walker_drops"`), grand-maman complice (`Texts.BUSTED`, `Texts.CHICANE_WITH`), des
  **figurants** debout qui ne bougent pas (`"figurants"`, places `"debout"` des plans : pas des obstacles, ils jasent).
  Les invités inventés (`Levels.GUESTS`, `people.py`) ne sont fabriqués qu'au chargement de la mission
  (`Stage.prepare_cast`). L'onglet des missions d'une mission en plusieurs pièces : `"onglet"` (`Levels.tab_of`). À la
  fête, la visite qui circule fait le tour des tables et du lit (`"visite_contourne"`, `mom_nav`). Captures : `tools/shots.sh dossier 1600x900
  --seulement=fete`.
- `kitchen/stage.gd` : la scène 3D qui montre une `Sim` ; `kitchen/ambiance.gd` : lumières, rendu et moments du jour
  (`"moment"` de chaque niveau) ; `kitchen/effects.gd` : les particules. `characters/` : `rig.gd` (poses par code, rotations dans les
  axes du modèle), `dog_view.gd`, `person_view.gd`. `ui/` : `hud.gd`, `menus.gd`, `ui_style.gd`, `icons.gd`,
  `logo.gd`, `confetti.gd`.
- `scenes/main.gd` : états, commandes, sons, sauvegarde. `scenes/autotest.gd`, `scenes/scenario.gd` : essais.
- `audio/sound.gd` (autoload `Sound`).

## Règles du jeu à ne pas casser

- Toute période où Maman surveille commence par un indice d'au moins `hint_min` ; redescendre (0,2 s) est plus court que
  tout indice. Un appui la gueule pleine lâche le morceau. Le robot « sage » ne doit **jamais** être pris.
- Les pattes en l'air, Blanche n'est jamais cachée (ni de Maman, ni de Charlotte).
- Aucun poste de Maman ne doit coincer Blanche (`test_maman_ne_coince_jamais`) : le revérifier si le plan change.
- Les stratégies dégénérées (marteler, camper, miettes seulement, ne jamais redescendre) ne gagnent pas.
- La méfiance (`Sim.suspicion`, constantes `WARY_*`) doit **se voir monter** dans toutes les missions (testé).
- La chicane (`activity == "chicane"`) : Maman ne surveille pas ; ce qui suit repasse toujours par un indice. Quelqu'un
  d'immobile n'est pas un obstacle (`Sim.people_circles`), sinon Blanche peut rester coincée ; la visite qui s'arrête
  pour jaser non plus. **Sauf** qui est assis par terre (`Sim.FLOOR_SEAT`, le nid) et les figurants de la fête
  (`Sim.static_circles`) : ils ne bougent pas de l'acte, et `test_on_ne_traverse_personne` vérifie que tout reste
  accessible avec eux en place (à revérifier si on en ajoute).
- **Rien ne traverse un meuble** : sous un meuble bas (le lit de Charlotte, 32 cm ; `Stage.LOW_CEILING`), Blanche rampe
  à plat ventre ou se couche à plat (`DogView.low_ceiling`, pose `"lie"`), même au bord du lit, la tête dessous
  (`Stage._low_above`) ; sous une table, pas de saut de joie (`HOP_ROOM`). La revue : `tools/shots.sh dossier
  1600x900 --seulement=revue` (Blanche figée aux endroits délicats de chaque pièce, en jeu et de près ; les parties
  roses sont sa silhouette vue à travers un meuble, pas un défaut).
- Fête de Maman : un **moment** ne commence jamais pendant un indice, un regard ou une sortie, et ce qui le suit passe
  par un indice ; chaque acte a son indice minimal (le plus court de tous est celui de la mission, la finale).
- Salle à manger et salon : le **retour de la cuisine** s'annonce toujours (indice « retour » d'au moins `hint_min`,
  puis elle apparaît dans la porte) ; **dans le noir**, les pattes en l'air sont toujours vues, et la lumière de la télé
  ne monte jamais pendant un regard ; **assis, on n'est pas un obstacle** ; la chicane avec Charlotte (`_bust`) remplace
  un regard et ce qui suit repasse par un indice ; aucune **poche** de plancher hors d'atteinte, même avec Maman à un de
  ses postes (`test_aucune_poche`) : le revérifier si un plan change.
- Après tout changement de règle : `tools/calibrate.py --games 400 --write-stars`, puis `tools/test.sh`.

## Art et son

- **Ne jamais modifier un `.glb` ni un `.wav` à la main** : changer le script (`tools/blender/*.py`,
  `tools/audio/generate_audio.py`) et régénérer. Aperçus dans `art/previews/` (non versionnés) : les regarder.
- Blanche est un **chiot de cinq mois**, petit et mignon (demande de Julien). Sa taille est `TAILLE` dans `dog.py` et
  `DogView.SIZE` (même valeur, testée) ; dressée, elle est soulevée et étirée pour accrocher ses pattes au meuble
  (`DogView._plant_feet`, `STRETCH`), et `stage.gd` la place en face du morceau.
- Têtes des personnages : `tools/blender/heads.py` (`LOOKS` par personne) ; corps fondus en surfaces lisses dans
  `people.py` (`_soft`). Matières : `tools/blender/textures.py` (couleur, relief, brillance).
- Les couleurs peintes aux sommets des personnages sont enregistrées en **sRGB** (`C.for_game`) ;
  `PersonView._paint_by_vertex` le dit au moteur Forward+ (le moteur mobile les prend telles quelles).
- Maman ne doit pas avoir un visage large (demande de Julien) ; son visage reste visible quand elle regarde (signes à
  côté de sa tête, `Hud._beside_mom`, tête haute dans la pose « look »).
- Les images des plats des menus (`art/ui/plat_N.png`) sont rendues par `food.py` (`PLATS`). Les plats en grès
  (`baking_dish`) montrent leurs étages par la portion déjà servie (`layers_around_cut`) ; leurs dessus sont des
  reliefs peints carreau par carreau à 2,5 mm (`relief`, `bumps`) : la lasagne gratinée (`cheese_top`), la purée à la
  fourchette du pâté chinois (`mashed_top`).
- Deux surfaces au même niveau clignotent : le plancher des pièces s'arrête où commence celui du corridor (testé).
- Décor de la cuisine : rien près des endroits à nourriture ; l'objet `Noel` n'est montré qu'au moment « noel » ; le
  tapis reste sous la zone cachée (hauteur < 0,006).
- Sur le moteur mobile (iPad, Android), le jeu démarre mais la lumière est trop forte : à régler avant d'y livrer.
- `tools/shots.sh` ignore un avertissement du moteur à la fermeture (images de la sonde de reflets).
- **Mesurer la performance aux tailles des écrans de Julien** (3440×1440 et plein écran Retina 3456×2160), pas
  seulement en 1080p : `tools/shots.sh dossier 3440x1440 --seulement=perf` (sans limite ; `--cadence` pour le jeu tel
  qu'on y joue). Référence M1 Pro : environ 105 images/s en 3440×1440, 95 en Retina.
- `kitchen/fluidity.gd` règle la part calculée en 3D et la cadence ; `stage.tick()` interpole les positions entre les
  pas des règles (`physics_jitter_fix` à 0).
- Musique **joyeuse** (demande de Julien) : `jeu` et `tension` ont le même tempo, la même durée et les mêmes accords.
- `common.py` : tout est écrit en coordonnées Godot. Les personnages sont une peau liée à un squelette ; les noms d'os
  sont utilisés par le code (`test_modeles_complets`).
- Performance : ne pas créer de matière ou d'objet 3D en pleine partie (recompilation de shader, à-coup de 135 ms) : les
  fabriquer une fois et les montrer ou cacher.

## Vie privée

`reference/` (photos de famille et de la maison) est ignoré par git et exclu de l'exportation. N'en tirer aucune texture,
aucun visage, aucune inscription.
