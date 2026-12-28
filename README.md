# Vesper · Gouache 6.0

FPS solo en vue subjective sous Godot 4.8. Trois héros, deux quartiers à capturer, une voie centrale, une boutique et des vagues d’adversaires.

![Combat sur Lantern Row](outputs/Chain-Arc.jpg)

## Jouer sur Windows x64

**Version prête à jouer** — [Télécharger Vesper-Windows.zip](https://github.com/redchift-odt/vesper/releases/download/v6.0.0/Vesper-Windows.zip) depuis le compte autorisé, extraire toute l’archive et ouvrir **Play Vesper.cmd**.

**Depuis un clone** — ouvrir **Jouer.cmd** à la racine. Le moteur est inclus dans [work/gd.zip](work/gd.zip). Si PowerShell bloque le script de préparation, extraire manuellement les deux exécutables de cette archive dans le dossier `outputs/Godot`, puis lancer [Play Vesper.cmd](outputs/Play%20Vesper.cmd). Le jeu fonctionne hors ligne.

Sur AZERTY, utiliser ZQSD pour se déplacer, le clic gauche pour tirer, le clic droit pour viser, Espace pour sauter ou franchir, Maj pour esquiver et C pour glisser. A, E et F activent les capacités. B ouvre la boutique. Échap ouvre les réglages.

- [Guide de jeu en français](outputs/Guide%20FR.txt)
- [Index des assets, du code et des outils](ASSETS.md)
- [Version Windows et empreintes de contrôle](https://github.com/redchift-odt/vesper/releases/tag/v6.0.0)

## Éditer

Après l’extraction de Godot, lancer [Edit Vesper.cmd](outputs/Edit%20Vesper.cmd) ou importer [project.godot](outputs/VesperGodot/project.godot) dans Godot 4.8. Lancer F5 pour construire la scène complète à l’exécution.

| Répertoire | Contenu |
|---|---|
| [outputs/VesperGodot](outputs/VesperGodot) | Scène, code, tests, shaders, images, sons et décors |
| [outputs/Blender](outputs/Blender) | 22 sources Blender, utilitaire de précalcul des ombres |
| [outputs/VesperGodot/models](outputs/VesperGodot/models) | 22 modèles GLB prêts pour le moteur |
| [outputs/VesperGodot/surfaces](outputs/VesperGodot/surfaces) | Textures et [crédits](outputs/VesperGodot/surfaces/Credits.txt) |
| [work](work) | Scripts historiques, modèles avant occlusion, prototypes et captures de contrôle |

Les scripts historiques peuvent réécrire les versions actuelles. Utiliser une branche de travail ou une copie pour les essais. Les fichiers de profil, caches et installations locales de développement restent hors dépôt.

## Outils et crédits

- [Godot 4.8 pour Windows](https://github.com/godotengine/godot/releases/download/4.8-stable/Godot_v4.8-stable_win64.exe.zip) · [Licence MIT](outputs/Godot/LICENSE.txt)
- [Blender 4.5 LTS](https://www.blender.org/) pour les fichiers source.
- Python 3.11 avec `numpy==2.4.6` et `embreex==4.4.0.post1` pour recalculer les ombres, opération facultative.
- [Poly Haven](https://polyhaven.com/license) pour les surfaces CC0 et [Three.js](work/license.txt) pour les anciens prototypes web.

![Oracle](outputs/Oracle.jpg)
