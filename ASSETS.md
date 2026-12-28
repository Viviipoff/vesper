# Vesper · Guide du projet et des assets

**Gouache 6.0 · Windows x64 · Godot 4.8 · 28 décembre 2026**

FPS solo contre l’IA, avec trois héros jouables, une voie principale, deux quartiers à capturer et une boutique. Le jeu et les noms de ses objets sont en anglais. La documentation ci-dessous correspond à la version du dépôt.

Pour préparer le moteur, suivre le [README](README.md). Les chemins relatifs partent de la racine du dépôt.

**Accès direct** — [Jouer](outputs/Play%20Vesper.cmd) · [Ouvrir l’éditeur](outputs/Edit%20Vesper.cmd) · [Projet Godot](outputs/VesperGodot) · [Sources Blender](outputs/Blender) · [Modèles du jeu](outputs/VesperGodot/models) · [Commandes et combos](outputs/Guide%20FR.txt)

## 1. Où se trouve le projet ?

**Racine du travail**  
`.`

| Dossier ou fichier | Utilité |
|---|---|
| [outputs](outputs) | Version livrée, raccourcis, captures et archive |
| [VesperGodot](outputs/VesperGodot) | Projet actif. Dans Godot, `res://` désigne ce dossier |
| [project.godot](outputs/VesperGodot/project.godot) | Configuration et point d’entrée pour importer le projet |
| [main.tscn](outputs/VesperGodot/main.tscn) | Scène principale. Lance F5 pour voir le monde construit au démarrage |
| [main.gd](outputs/VesperGodot/main.gd) | Logique, armes, personnages, caméra, interface, construction du monde |
| [Godot](outputs/Godot) | Après extraction de work/gd.zip, moteur Windows fourni avec le jeu et [licence Godot](outputs/Godot/LICENSE.txt) |
| [work](work) | Atelier de développement, exports bruts, prototypes, scripts et résultats de tests. Hors archive de jeu |
| [Vesper-Windows.zip](https://github.com/redchift-odt/vesper/releases/download/v6.0.0/Vesper-Windows.zip) | Archive Windows. Extraire entièrement avant de lancer le jeu |

**Chemins à copier dans l’Explorateur**

- [Play Vesper.cmd](outputs/Play%20Vesper.cmd) · `.\outputs\Play Vesper.cmd`
- [Edit Vesper.cmd](outputs/Edit%20Vesper.cmd) · `.\outputs\Edit Vesper.cmd`
- [VesperGodot](outputs/VesperGodot) · `.\outputs\VesperGodot`
- [Blender](outputs/Blender) · `.\outputs\Blender`
- [models](outputs/VesperGodot/models) · `.\outputs\VesperGodot\models`
- [surfaces](outputs/VesperGodot/surfaces) · `.\outputs\VesperGodot\surfaces`
- **blender.exe** · `%USERPROFILE%\AppData\Local\Programs\blender-4.5.18-windows-x64\blender.exe`

Si le lecteur Markdown bloque les liens locaux, copie le chemin avec Windows + R.  Conserve les deux lanceurs à côté des dossiers `Godot` et `VesperGodot`. Blender et Python servent à la création des assets. Le jeu peut fonctionner sans ces deux outils.

## 2. Modèles 3D

**22 paires vérifiées.** Le fichier Blender contient la source modifiable. Godot lit le fichier GLB correspondant au lancement via `from_blender()`. Les trois héros jouables utilisent des bras et des armes à la première personne. Leurs portraits sont des images 2D.

| Élément | Source modifiable | Modèle chargé |
|---|---|---|
| Rook · répétiteur et bras | [Rook.blend](outputs/Blender/Rook.blend) | [Rook.glb](outputs/VesperGodot/models/Rook.glb) |
| Wisp · carabine et bras | [Wisp.blend](outputs/Blender/Wisp.blend) | [Wisp.glb](outputs/VesperGodot/models/Wisp.glb) |
| Vicar · fusil à lunette et bras | [Vicar.blend](outputs/Blender/Vicar.blend) | [Vicar.glb](outputs/VesperGodot/models/Vicar.glb) |
| Champion adverse de la voie centrale | [Hex.blend](outputs/Blender/Hex.blend) | [Hex.glb](outputs/VesperGodot/models/Hex.glb) |
| Soldat de base, couleurs par équipe | [Watch.blend](outputs/Blender/Watch.blend) | [Watch.glb](outputs/VesperGodot/models/Watch.glb) |
| Variante de soldat à crête | [Lancer.blend](outputs/Blender/Lancer.blend) | [Lancer.glb](outputs/VesperGodot/models/Lancer.glb) |
| Gardienne de Meridian, à l’ouest | [Oracle.blend](outputs/Blender/Oracle.blend) | [Oracle.glb](outputs/VesperGodot/models/Oracle.glb) |
| Gardien de Crucible, à l’est | [Kiln.blend](outputs/Blender/Kiln.blend) | [Kiln.glb](outputs/VesperGodot/models/Kiln.glb) |
| Tour ennemie | [Belfry0.blend](outputs/Blender/Belfry0.blend) | [Belfry0.glb](outputs/VesperGodot/models/Belfry0.glb) |
| Tour alliée | [Belfry1.blend](outputs/Blender/Belfry1.blend) | [Belfry1.glb](outputs/VesperGodot/models/Belfry1.glb) |
| Véhicule servant de couverture | [CableCar.blend](outputs/Blender/CableCar.blend) | [CableCar.glb](outputs/VesperGodot/models/CableCar.glb) |
| Génératrices servant de couverture | [Dynamos.blend](outputs/Blender/Dynamos.blend) | [Dynamos.glb](outputs/VesperGodot/models/Dynamos.glb) |
| Dôme et architecture de l’ouest | [Meridian.blend](outputs/Blender/Meridian.blend) | [Meridian.glb](outputs/VesperGodot/models/Meridian.glb) |
| Fonderie de l’est | [Crucible.blend](outputs/Blender/Crucible.blend) | [Crucible.glb](outputs/VesperGodot/models/Crucible.glb) |
| Réverbère | [Argand.blend](outputs/Blender/Argand.blend) | [Argand.glb](outputs/VesperGodot/models/Argand.glb) |
| Escalier métallique de façade | [Catwalk.blend](outputs/Blender/Catwalk.blend) | [Catwalk.glb](outputs/VesperGodot/models/Catwalk.glb) |
| Encadrement de vitrine | [Pavilion.blend](outputs/Blender/Pavilion.blend) | [Pavilion.glb](outputs/VesperGodot/models/Pavilion.glb) |
| Auvent rayé | [Scallop.blend](outputs/Blender/Scallop.blend) | [Scallop.glb](outputs/VesperGodot/models/Scallop.glb) |
| Horloge en saillie | [Lantern.blend](outputs/Blender/Lantern.blend) | [Lantern.glb](outputs/VesperGodot/models/Lantern.glb) |
| Rideau métallique | [Shutter.blend](outputs/Blender/Shutter.blend) | [Shutter.glb](outputs/VesperGodot/models/Shutter.glb) |
| Jeton de la banque ouest | [Tithe.blend](outputs/Blender/Tithe.blend) | [Tithe.glb](outputs/VesperGodot/models/Tithe.glb) |
| Bonus de soin et de charge à l’est | [Chalice.blend](outputs/Blender/Chalice.blend) | [Chalice.glb](outputs/VesperGodot/models/Chalice.glb) |

## 3. Décors, images, textures et sons

Les images 2D et les fichiers WAV sont directement dans [VesperGodot](outputs/VesperGodot). Une partie de la géométrie est générée en mémoire, dont les rampes et le cœur de base.

| Ressource | Contenu et utilisation |
|---|---|
| [art.json](outputs/VesperGodot/art.json) et [art.gd](outputs/VesperGodot/art.gd) | Maillages, matériaux de la ville, textures numérotées et instances groupées |
| [atelier.gd](outputs/VesperGodot/atelier.gd) | Constructions procédurales, passerelles et cœur |
| [skyline.png](outputs/VesperGodot/skyline.png) | Panorama de ciel utilisé par `dusk()` |
| [nocturne.png](outputs/VesperGodot/nocturne.png) | Planche de six illustrations des vitrines, portes et affiches. Découpage UV dans `arcades()` |
| [broadsheet.png](outputs/VesperGodot/broadsheet.png) | Journaux au sol |
| [roster.png](outputs/VesperGodot/roster.png) | Illustrations des trois héros et portraits |
| [items.png](outputs/VesperGodot/items.png) | Icônes de la boutique |
| [sigils.png](outputs/VesperGodot/sigils.png) | Pictogrammes de capacités |
| [Credits.txt](outputs/VesperGodot/surfaces/Credits.txt) | Auteurs et sources des cinq matériaux Poly Haven en CC0 |

**PNG numérotés de la ville** — [6.png](outputs/VesperGodot/6.png), [7.png](outputs/VesperGodot/7.png), [8.png](outputs/VesperGodot/8.png), [9.png](outputs/VesperGodot/9.png), [10.png](outputs/VesperGodot/10.png), [11.png](outputs/VesperGodot/11.png), [13.png](outputs/VesperGodot/13.png), [16.png](outputs/VesperGodot/16.png), [19.png](outputs/VesperGodot/19.png), [22.png](outputs/VesperGodot/22.png), [25.png](outputs/VesperGodot/25.png), [28.png](outputs/VesperGodot/28.png), [31.png](outputs/VesperGodot/31.png), [32.png](outputs/VesperGodot/32.png), [35.png](outputs/VesperGodot/35.png), [38.png](outputs/VesperGodot/38.png), [41.png](outputs/VesperGodot/41.png), [44.png](outputs/VesperGodot/44.png), [47.png](outputs/VesperGodot/47.png), [50.png](outputs/VesperGodot/50.png), [52.png](outputs/VesperGodot/52.png). Les nombres sont référencés dans `art.json`. Garde ces noms lors des remplacements.

### Matériaux de surface

Chaque série comporte une couleur, une carte de normales OpenGL et une carte de rugosité. Le rendu Gouache utilise aussi certaines cartes pour varier la patine.

| Série | Couleur | Normales | Rugosité |
|---|---|---|---|
| brick_wall_001 | [Diffuse](outputs/VesperGodot/surfaces/brick_wall_001_Diffuse.jpg) | [nor_gl](outputs/VesperGodot/surfaces/brick_wall_001_nor_gl.jpg) | [Rough](outputs/VesperGodot/surfaces/brick_wall_001_Rough.jpg) |
| brown_leather | [Diffuse](outputs/VesperGodot/surfaces/brown_leather_Diffuse.jpg) | [nor_gl](outputs/VesperGodot/surfaces/brown_leather_nor_gl.jpg) | [Rough](outputs/VesperGodot/surfaces/brown_leather_Rough.jpg) |
| cobblestone_floor_03 | [Diffuse](outputs/VesperGodot/surfaces/cobblestone_floor_03_Diffuse.jpg) | [nor_gl](outputs/VesperGodot/surfaces/cobblestone_floor_03_nor_gl.jpg) | [Rough](outputs/VesperGodot/surfaces/cobblestone_floor_03_Rough.jpg) |
| metal_plate_02 | [Diffuse](outputs/VesperGodot/surfaces/metal_plate_02_Diffuse.jpg) | [nor_gl](outputs/VesperGodot/surfaces/metal_plate_02_nor_gl.jpg) | [Rough](outputs/VesperGodot/surfaces/metal_plate_02_Rough.jpg) |
| worn_asphalt | [Diffuse](outputs/VesperGodot/surfaces/worn_asphalt_Diffuse.jpg) | [nor_gl](outputs/VesperGodot/surfaces/worn_asphalt_nor_gl.jpg) | [Rough](outputs/VesperGodot/surfaces/worn_asphalt_Rough.jpg) |

### Audio

- [rifle.wav](outputs/VesperGodot/rifle.wav) · fusil, identifiant 95
- [shot.wav](outputs/VesperGodot/shot.wav) · tir, identifiant 170
- [arc.wav](outputs/VesperGodot/arc.wav) · effet électrique, identifiant 270
- [slide.wav](outputs/VesperGodot/slide.wav) · glissade, identifiant 330

`sfx()` synthétise aussi des sons en cours de jeu. Les fichiers de travail sont [listen.wav](work/listen.wav) et [music-8s-ef6d10e5a7ef.wav](work/music-8s-ef6d10e5a7ef.wav). Le jeu lit les quatre extraits WAV ci-dessus.

## 4. Rendu Gouache 6.0

- [gouache.gdshader](outputs/VesperGodot/gouache.gdshader) définit les couleurs mates, les transitions d’ombre et la patine. Les reflets spéculaires sont désactivés pour ces matériaux.
- [engraving.gdshader](outputs/VesperGodot/engraving.gdshader) utilise la profondeur et les normales pour renforcer les contours. `strength` règle leur intensité.
- [enamel.gdshader](outputs/VesperGodot/enamel.gdshader) traite les éléments procéduraux de l’atelier. [plasma.gdshader](outputs/VesperGodot/plasma.gdshader) et [sigil.gdshader](outputs/VesperGodot/sigil.gdshader) servent aux éclairs et aux zones de capacités.
- `project.godot` conserve un repère d’interface de 1280 × 720 et ouvre une fenêtre de 1920 × 1080. Le moteur utilise Forward+. F11 bascule en plein écran.
- Pendant la pause, F7 change le niveau de détail. Le mode rapide utilise MSAA 2×. Le mode détaillé utilise MSAA 4× et l’occlusion ambiante à l’écran. Les deux modes gardent les reflets d’écran désactivés. F6 modifie les mouvements de caméra. Les flèches règlent la sensibilité et le champ de vision.

**Captures de la version 6** — [Oracle](outputs/Oracle.jpg) · [Kiln](outputs/Kiln.jpg) · [Voie centrale](outputs/Lantern-Row.jpg) · [Combat](outputs/Chain-Arc.jpg) · [Meridian](outputs/Meridian.jpg) · [Crucible](outputs/Crucible.jpg) · [Héros](outputs/Roster.jpg) · [Boutique](outputs/Night-Exchange.jpg)

**Avant la refonte** — [Oracle en version 5](outputs/Oracle-v5.jpg) · [Rue en version 5](outputs/Lantern-Row-v5.jpg)

## 5. Comment modifier un modèle sans perdre ses ombres ?

1. Ferme le jeu, conserve une copie du `.blend` et du `.glb` concernés puis ouvre la source dans Blender 4.5 LTS.
2. Préserve l’échelle, les origines, les noms d’os et les noms de matériaux. `Uniform` et `Signal` pilotent la couleur d’équipe. Les pièces `Cycler`, `Bracer` et `Cartridge` servent aux animations des armes.
3. Exporte en glTF binaire GLB, axe Y vers le haut, sans compression Draco, en gardant les UV, normales et armatures. Pour Oracle, place le nouvel export dans `work/Oracle-raw.glb`.
4. Le jeu lit l’occlusion dans `COLOR_0`. [BakeAO.py](outputs/Blender/BakeAO.py) calcule cette information avec 64 rayons par sommet pour les GLB triangulés du projet. Les modules NumPy et Embreex sont à installer séparément. Les modèles livrés sont déjà traités.
5. Pour recalculer Oracle depuis PowerShell, après avoir créé l’export brut, lance cette commande. Elle écrit un nouveau fichier de contrôle.

```powershell
Set-Location -LiteralPath '.'
python ".\outputs\Blender\BakeAO.py" ".\work\Oracle-raw.glb" ".\work\Oracle-baked.glb"
```

6. Après sauvegarde, copie le résultat sous le nom `Oracle.glb` dans `outputs/VesperGodot/models`. Relance le jeu pour vider le cache des modèles. Vérifie le personnage à l’ouest. Si sa taille change, adapte les volumes de collision et de tir dans `main.gd`.
7. Sur un autre PC, le recalcul nécessite Python 3.11, `numpy==2.4.6` et `embreex==4.4.0.post1`. Les versions brutes utilisées avant le calcul sont dans [models50](work/models50).

## 6. Où modifier le code ?

Repères dans [main.gd](outputs/VesperGodot/main.gd) pour cette version. Après une modification, cherche le nom de la fonction plutôt que de te fier au numéro de ligne.

| Domaine | Fonctions et lignes |
|---|---|
| Héros, armes et capacités | `HEROES` (7), `fire` (915), `power` (651), `damage` (526) |
| Apparition, vagues et IA | `spawn` (269), `send_wave` (329), `brains` (1028), `pose_guard` (2314) |
| Physique et caméra | `build_collision` (1949), `_physics_process` (2065), `track_camera` (2211), `update_player` (981) |
| Carte, objectifs et mini-carte | `crossroads` (2620), `lane_tick` (1708), `ward_tick` (2710), `city_map` (2742) |
| Menus, HUD et achats | `roster_draw` (1538), `draw_hud` (1156), `shop_draw` (1498) |
| Modèles et vitrines | `from_blender` (1878), `arcades` (2855) |
| Éclairage et rendu | `dusk` (2234), `paint` (2914), `etch` (2934), `tune` (2596) |

## 7. Sauvegardes, tests et historique

**Données utilisateur**  
**Vesper — The Bell War** · `%USERPROFILE%\AppData\Roaming\Godot\app_userdata\Vesper — The Bell War`

Godot utilise encore le nom interne « Vesper — The Bell War » pour conserver les données existantes. `records.cfg` reçoit les records et les réglages lorsqu’ils sont enregistrés. Le fichier peut être absent au premier lancement. Les journaux sont dans **logs**. Les sauvegardes personnelles restent en dehors de l’archive Windows.

**Tests fournis** — [tir](outputs/VesperGodot/fire_check.gd) · [contrôles et boutique](outputs/VesperGodot/input_check.gd) · [déplacements](outputs/VesperGodot/traversal.gd) · [course murale](outputs/VesperGodot/runway.gd) · [esquive](outputs/VesperGodot/dodge.gd) · [quartiers](outputs/VesperGodot/city_check.gd) · [parties complètes](outputs/VesperGodot/exercise.gd) · [performance](outputs/VesperGodot/motion_check.gd) · [captures](outputs/VesperGodot/shots5.gd). Les captures automatiques utilisent le dossier `work` et peuvent remplacer les images de test qui portent le même nom.

Exemple de vérification des déplacements dans PowerShell, depuis la racine du dépôt.

```powershell
Set-Location -LiteralPath '.\outputs'
& ".\Godot\Godot_v4.8-stable_win64_console.exe" --headless --path ".\VesperGodot" --script traversal.gd --fixed-fps 60 --quit-after 900
```

**Atelier de développement**  
[work](work) · `.\work`

- Modélisation et génération initiale — `foundry.py`, `district.py`, `couture.py`, `plate.py`, `oracle.py`, `arcade.py`, `coach.py`, `relics.py` et `gas.py`.
- Passage au nouveau rendu — `v6.py`, `light.py`, `bake.py`. Les scripts historiques régénèrent ou écrasent des fichiers à partir de versions intermédiaires. Pour éditer la version actuelle, pars directement des sources actives dans `outputs`.
- État antérieur au changement de rendu — [v50.gd](work/v50.gd), [art50.gd](work/art50.gd), [project50.txt](work/project50.txt), [models50](work/models50).
- Anciennes versions — [Vesper-2.0-backup.zip](https://github.com/redchift-odt/vesper/releases/download/v2.0.0/Vesper-2.0-backup.zip), [Vesper.html](outputs/Vesper.html), [Vesper - First Draft.html](outputs/Vesper%20-%20First%20Draft.html). Les fichiers HTML sont les anciens prototypes web.

**Pour sauvegarder tout le travail**, copie le dossier parent qui contient `outputs` et `work`, ce guide et le dossier de données utilisateur si tu souhaites conserver tes records. L’archive Windows contient le jeu, le moteur, les sources Godot, Blender et l’utilitaire de calcul des ombres. Elle exclut les outils de travail locaux et les données de profil.
