# BIEF — État du projet

> **Fichier de continuité. À coller (ou à donner en lien) au début de chaque nouvelle
> conversation avec l'IA, qui n'a aucune mémoire d'une session à l'autre.**
> Mis à jour à la fin de chaque lot. Dernière mise à jour : 17/08/2026.

---

## Où on en est

| | |
|---|---|
| **Phase en cours** | Lot 1 — contrôleur et première salle : **livré, en attente de ton test** |
| **Phase suivante** | Lot 2 — plusieurs salles, nourriture, deux mains |
| **Prototype en cours** | A (déplacement) + B (eau), fusionnés |
| **Dernier lot livré** | Lot 1 — projet Godot jouable |
| **Dépôt GitHub** | https://github.com/azertyuser09876-spec/bief — public, à créer |
| **CI** | `validate.yml` écrit, jamais exécuté sur GitHub |
| **Tests** | 21 unitaires + 11 vérifications de fumée, tous verts en local |

---

## Ce qui existe réellement

| Élément | Statut | Vérification |
|---|---|---|
| `docs/DESIGN.md` | v0.1 | rédigé |
| `docs/ARCHITECTURE.md` | v0.1 | rédigé |
| `docs/NETWORKING.md` | v0.1 | rédigé |
| `docs/SAVE_FORMAT.md` | v0.1 | rédigé |
| `docs/ROADMAP.md` | v0.1 | rédigé |
| `docs/PROMPTS_ASSETS.md` | v1 | rédigé |
| Kit d'assets placeholder | 63 fichiers | **généré et exécuté** le 17/08/2026 |
| Import des assets dans Godot | OK | **test exécuté** sous 4.7.1 : sprite 192×256, wav 0,16 s, ogg 27,50 s |
| Exécution de tests GDScript headless | OK | **test exécuté** |
| Réseau ENet headless hôte/client + RPC | OK | **test exécuté**, deux processus sur 127.0.0.1 |
| `VirtualJoystick` disponible | OK | **test exécuté**, `ClassDB.class_exists` → vrai |

---

## Décisions validées

- Godot **4.7.1-stable**, GDScript typé, rendu `gl_compatibility`.
- Titre provisoire **Bief**, remplaçable par recherche/remplacement.
- Identifiants de code en anglais, documentation et commits en français.
- Résolution interne de travail 480×270, à confirmer au prototype A.
- Sauvegarde JSON versionnée et transactionnelle.
- Exécuteur de tests maison, aucune dépendance externe.
- Le solo est une session multijoueur à un participant : pas de chemin de code séparé.
- **Le multijoueur en ligne est reporté après la tranche verticale.** L'abstraction
  `SessionDiscoveryProvider` est écrite dès le début ; seule une implémentation réseau
  local sera développée.
- Le prototype G (sessions) est déplacé en fin de parcours.
- Toutes les décisions du § 42 du cahier des charges d'origine restent valides.

## Décisions en attente

Voir `DESIGN.md` § 22. Bloquantes : D4 (nom et visibilité du dépôt), D5 (licence).
Les autres se tranchent pendant les prototypes.

---

## Prochaine action

**Lot 1 — Phase 2 : squelette du projet Godot.**

Contenu prévu : `project.godot` réglé (résolution, filtre de texture, physique à pas fixe,
carte d'entrées), arborescence complète, `.gitignore`, `README.md`, `CHANGELOG.md`,
`LICENSE`, exécuteur de tests `tests/run_tests.gd` avec deux tests de démonstration,
`.github/workflows/validate.yml` (import du projet + exécution des tests), et les
commandes Git d'initialisation.

Aucun gameplay. Objectif : que la CI soit verte avant d'écrire la moindre mécanique.

---

## Protocole de reprise de session

À donner à l'IA en ouverture de chaque nouvelle conversation :

1. le cahier des charges d'origine (le grand document de spécification) ;
2. **ce fichier** ;
3. l'URL du dépôt GitHub s'il est public — l'IA peut alors le cloner dans son conteneur,
   lire l'état réel du code et exécuter les tests dessus ;
4. le retour de test du lot précédent : ce qui marche, ce qui ne marche pas, la sortie
   d'erreur exacte s'il y en a une.

L'IA doit alors : télécharger Godot 4.7.1 dans son conteneur (~30 s), cloner ou recevoir le
projet, exécuter la suite de tests, et **rapporter le résultat réel avant de proposer quoi
que ce soit**.

Vocabulaire de statut imposé, jamais détourné :
`Code préparé, non exécuté` · `Validation statique effectuée` · `Test exécuté` ·
`Export vérifié`.

---

## Journal des lots

| Lot | Date | Contenu | Résultat du test manuel |
|---|---|---|---|
| 0 | 17/08/2026 | kit d'assets, prompts, documents de conception | — |
| 1 | 17/08/2026 | projet Godot, contrôleur terre + eau, salle 01, tests, CI | **en attente de ton retour** |
