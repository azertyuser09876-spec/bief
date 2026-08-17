# Bief

Jeu d'aventure, de survie et d'exploration en 2D. On y incarne une petite créature
amphibie dans un complexe industriel abandonné repris par la végétation, où une
obscurité revient à la fin de chaque cycle.

> **En développement.** Ce dépôt contient un prototype jouable, pas un jeu.
> Aucune fonctionnalité n'est décrite ici comme disponible tant qu'elle n'a pas été
> réellement testée.

## État actuel

| Lot | Contenu | Statut |
|---|---|---|
| 0 | conception, kit d'assets temporaires | terminé |
| **1** | **contrôleur terrestre et aquatique, une salle, caméra fixe** | **terminé** |
| 2 | plusieurs salles, nourriture, deux mains | à venir |
| 3 | créature à apprivoiser, prédateur, relations | à venir |
| 4 | cycle, le Noir, refuge, sauvegarde | à venir |

Ce qui fonctionne aujourd'hui : marcher, courir, sauter avec une hauteur variable, ramper
dans un conduit bas, nager, plonger, manquer d'air, ressortir de l'eau. Une salle, une
caméra fixe, clavier et manette.

Ce qui n'existe pas encore : créatures, objets, nourriture, cycle, sauvegarde,
multijoueur, son, contrôles tactiles, exports.

## Moteur et plateformes

- **Godot 4.7.1-stable**, GDScript typé, rendu `gl_compatibility`.
- Résolution interne 480 × 270, agrandie au plus proche.
- Cibles prévues : Windows et Android. Aucun export n'a encore été produit.

## Lancer le projet

1. Télécharger Godot 4.7.1 (version standard, pas .NET) sur `godotengine.org`.
2. Ouvrir Godot, `Importer`, sélectionner le fichier `project.godot` de ce dossier.
3. Attendre la fin de l'import initial.
4. Appuyer sur **F5**.

## Contrôles

| Action | Clavier | Manette |
|---|---|---|
| Se déplacer | Q/D ou flèches | stick gauche, croix directionnelle |
| Nager | Z/Q/S/D ou flèches | stick gauche |
| Sauter | Espace | A |
| Courir | Maj | X |
| Ramper | Ctrl | B |
| Interagir | E | Y |
| Replacer au départ | R | Select |
| Infos de débogage | F3 | — |

Les touches sont notées ici en AZERTY ; la carte d'entrées utilise les codes physiques,
elle s'adapte donc automatiquement à la disposition du clavier.

## Tests

```
godot --headless --path . --script tests/run_tests.gd    # 21 tests unitaires
godot --headless --path . --script tests/smoke_main.gd   # scène réelle simulée
```

Les deux tournent aussi automatiquement à chaque envoi sur GitHub
(onglet **Actions**, workflow **Validation**, déclenchable à la main).

## Structure

```
assets/     images et sons (générés par code pour l'instant)
data/       ressources de gameplay éditables : salles, réglages de déplacement
docs/       conception, architecture, réseau, format de sauvegarde, feuille de route
scenes/     scènes Godot, générées par tools/build_resources.gd
scripts/    code source
tests/      exécuteur maison, tests unitaires, test de fumée
tools/      scripts de génération (à relancer si l'on change la carte d'entrées)
```

## Régénérer les scènes et ressources

Les fichiers `scenes/*.tscn` et `data/**/*.tres` sont produits par Godot lui-même,
pour garantir un format exact :

```
godot --headless --path . --script tools/build_resources.gd
```

Nécessaire seulement après modification de la carte d'entrées ou de la géométrie
de la salle.

## Licences

Code sous licence MIT, assets sous tous droits réservés. Voir `LICENSES.md`.

## Signaler un problème

Ouvrir une issue sur https://github.com/azertyuser09876-spec/bief/issues en indiquant : la version de Godot, le système, ce qui était
attendu, ce qui s'est produit, et le contenu de la console de Godot.
