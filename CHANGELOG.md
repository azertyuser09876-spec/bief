# Journal des modifications

Le format suit approximativement [Keep a Changelog](https://keepachangelog.com/fr/).
Les versions ne sont pas encore numérotées : le projet est en développement.

## [Non publié]

### Lot 1 — 17/08/2026 — Contrôleur et première salle

Ajouté
- Projet Godot 4.7.1 configuré : 480×270, filtrage au plus proche, physique à 60 Hz.
- Carte d'entrées clavier + manette (10 actions), générée par `tools/build_resources.gd`.
- `MotionConfig` : tous les réglages de déplacement dans une Resource éditable.
- `PlayerMotion` : mathématiques du déplacement, pures et testables sans moteur physique.
- `Player` : marche, course, saut à hauteur variable, coyote time, tampon de saut,
  reptation avec test de dégagement, nage, flottabilité, réserve d'air de 25 s.
- `PlayerVisual` : planche de 8 animations, perte progressive de couleur quand l'air manque.
- `RoomData` / `Room` : une salle décrite par des données, collisions construites et
  décor dessiné par code de façon déterministe.
- Superposition de débogage (F3).
- Exécuteur de tests maison, 21 tests unitaires, test de fumée sur la scène réelle.
- `.github/workflows/validate.yml`.

### Lot 0 — 17/08/2026 — Conception

Ajouté
- Documents de conception : DESIGN, ARCHITECTURE, NETWORKING, SAVE_FORMAT, ROADMAP.
- Kit d'assets placeholder généré par code.
- Bibliothèque de prompts de production d'assets.
