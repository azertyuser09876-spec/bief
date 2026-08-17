# BIEF — Architecture technique

> Version 0.1 — 17/08/2026. Proposition de Phase 1, à confronter au premier code réel.
> Moteur : **Godot 4.7.1-stable**, GDScript typé. Rendu 2D, `gl_compatibility`
> (compatibilité Android maximale).

---

## 1. Principes directeurs

1. **Une classe, une responsabilité.** Si une classe a besoin d'un « et » pour être
   décrite, elle se scinde.
2. **Composition plutôt qu'héritage.** Une créature n'hérite pas de « créature qui nage » :
   elle possède un composant de locomotion aquatique.
3. **Les données ne sont pas dans le code.** Espèces, aliments, objets, régions, salles,
   profils de locomotion et règles de simulation sont des `Resource` éditables.
4. **La logique ne connaît pas l'affichage.** Une IA ne lit jamais un `Sprite2D`, une
   sauvegarde ne connaît pas de `NodePath`, le réseau ne connaît pas l'interface.
5. **Pas de singleton par défaut.** Trois autoloads maximum (voir § 3). Tout le reste est
   instancié et injecté.
6. **Rien de codé en dur sur le nombre de joueurs.** Aucune constante `2`, `4` ou `8`.
7. **Tout état important est sérialisable et identifié par un identifiant stable**, jamais
   par un chemin de nœud.

---

## 2. Arborescence

```
bief/
├── .github/workflows/        validate.yml, export-windows.yml, export-android.yml
├── addons/                   (vide — aucune dépendance externe prévue)
├── assets/
│   ├── audio/{sfx,music}/
│   ├── fonts/  materials/  shaders/  sprites/  tilesets/  ui/
├── data/
│   ├── creatures/            SpeciesData (.tres)
│   ├── items/                ItemData, FoodData
│   ├── regions/              RegionData
│   ├── rooms/                RoomData
│   └── world/                WorldRules, SimulationRules, NetworkSettings
├── docs/
│   ├── ARCHITECTURE.md  DESIGN.md  NETWORKING.md  SAVE_FORMAT.md
│   ├── ROADMAP.md  TESTING.md  ETAT_DU_PROJET.md  PROMPTS_ASSETS.md
│   └── art/concepts/         concepts IA, hors build
├── scenes/
│   ├── creatures/  items/  player/  rooms/  shelters/  ui/  world/
├── scripts/
│   ├── components/           briques réutilisables
│   ├── core/                 boucle de jeu, services, utilitaires
│   ├── creatures/            IA, perception, relations
│   ├── items/                objets, mains, nourriture
│   ├── network/              hôte, client, sessions, découverte
│   ├── player/               contrôleur, entrées, caméra
│   ├── resources/            classes de Resource
│   ├── save/                 sérialisation, migration
│   ├── ui/                   interface, menus, mode spectateur
│   └── world/                salles, connexions, graphe, cycle, Noir
├── tests/
│   ├── unit/  integration/  network/
│   └── run_tests.gd          exécuteur maison
├── CHANGELOG.md  LICENSE  README.md  .gitignore
├── export_presets.cfg  project.godot
```

**Convention.** Fichiers en `snake_case`, classes en `PascalCase`, un fichier par classe,
nom de fichier = nom de classe en `snake_case`. Identifiants de code en anglais,
commentaires et documentation en français (décision D3).

---

## 3. Services et systèmes

### 3.1 Les trois seuls autoloads

| Autoload | Rôle | Pourquoi il mérite d'être global |
|---|---|---|
| `Game` | point d'entrée unique, possède et expose les services, gère le changement de scène racine | il faut un endroit d'où tout part |
| `EventBus` | **uniquement** les événements réellement globaux : cycle démarré, Noir déclenché, sauvegarde validée, joueur connecté ou déconnecté | sans limite explicite, un bus devient un dépotoir |
| `Log` | journalisation structurée par catégorie et par niveau, activable par catégorie | sans lui, l'IA et le réseau seront indébogables |

**Règle sur `EventBus`** : un signal n'y entre que s'il a **au moins trois abonnés dans des
domaines différents**. Sinon, connexion directe ou injection.

### 3.2 Les services, possédés par `Game`, injectés à qui en a besoin

| Service | Responsabilité | Ne fait pas |
|---|---|---|
| `WorldManager` | graphe du monde, régions, chargement et déchargement des salles | ne connaît pas les créatures |
| `RoomManager` | salle active, connexions, transitions, placement à l'arrivée | ne décide pas quand on change de salle |
| `CycleManager` | horloge du cycle, phases, hibernation, passage au cycle suivant | ne dessine rien |
| `DarknessManager` | table de propagation du Noir, signes, exposition des joueurs | ne tue pas directement : il déclare l'exposition |
| `SaveManager` | sérialisation, écriture transactionnelle, migration | ne décide pas *quand* sauvegarder |
| `CreatureManager` | registre des créatures par identifiant, cycle de vie, niveau de simulation | ne contient pas l'IA |
| `EcosystemManager` | simulation abstraite des populations, migrations, événements écologiques | ne pilote pas une créature visible |
| `RelationshipManager` | relations par couple (créature, joueur), premier lien, groupes sociaux | ne joue aucune animation |
| `CompanionManager` | suivi entre salles, blocages, replacement, attente au refuge | ne remplace pas l'IA de la créature |
| `SpawnManager` | apparition et disparition contrôlées, budget d'entités | n'invente pas de créature près du joueur |
| `NetworkManager` | pair réseau, autorité, snapshots, RPC | ne connaît pas l'interface |
| `SessionManager` | cycle de vie d'une session, joueurs, capacité, reconnexion | ne gère pas la découverte |
| `SessionDiscoveryProvider` | interface abstraite : créer, publier, résoudre un code, lister, expirer | ne parle pas de gameplay |
| `InputManager` | carte d'actions, périphériques, tactile, réattribution | ne bouge aucun personnage |
| `AudioManager` | bus, ambiances par salle, atténuation sous l'eau et pendant le Noir | ne décide pas des événements |

### 3.3 Règle de dépendance

```
ui  ──────►  core  ◄────── network
                ▲
   world ───────┼─────── creatures
                │
              save
```

`core` ne dépend de personne. `save` ne dépend que de types de données. **`ui` ne stocke
jamais d'état réseau ou de jeu** : il lit et affiche. Toute dépendance circulaire est un
défaut à corriger immédiatement, pas à contourner.

---

## 4. Le joueur

`Player` est un `CharacterBody2D` composé, pas une classe monolithique :

| Composant | Rôle |
|---|---|
| `LocomotionComponent` | état de locomotion (sol, air, rampe, nage, accroche) et transitions |
| `GroundMotor` / `WaterMotor` | intégration du mouvement, à pas fixe |
| `BreathComponent` | réserve d'air, seuils, signaux de manque |
| `HandsComponent` | deux emplacements, objet encombrant, transferts, offrandes |
| `InteractionComponent` | détection de ce qui est interactible, demande d'action à l'hôte |
| `SignalEmitterComponent` | signaux sonores et corporels destinés aux créatures |
| `VisualRig` | couche semi-procédurale : tête, pattes, queue, courbure, compression |
| `NetworkAvatar` | envoi des entrées, réception des corrections, interpolation |

**Séparation stricte imposée par le § 4 du cahier des charges** : `VisualRig` peut lire
l'état du gameplay, **jamais l'inverse**. Aucun corps rigide, aucune articulation physique
dans la boucle de jeu. La collision de gameplay est une capsule ou une boîte simple, plus
petite que la silhouette dessinée.

Physique à pas fixe : toute la logique de mouvement dans `_physics_process`, à
`physics/common/physics_ticks_per_second = 60`, sans dépendance à la fréquence d'affichage.

---

## 5. Les créatures

`Creature` est également composé :

```
Creature (Node2D)
├── SpeciesData (Resource, injectée)
├── PerceptionComponent      ouïe, odorat, vue
├── NeedsComponent           faim, fatigue, peur, santé
├── BrainComponent           HFSM + scores d'utilité
├── LocomotionProfile        (Resource) ce qu'elle peut franchir
├── NavigationComponent      chemin dans la salle, chemin dans le graphe
├── RelationshipHolder       relations par joueur, premier lien, groupe social
├── VisualRig                animation, postures, orientation
└── NetworkReplica           réplication depuis l'hôte
```

**Identité.** `creature_id` = chaîne stable de la forme `cr_` + 8 caractères hexadécimaux,
tirée du générateur aléatoire de la graine du monde. Elle ne dépend **jamais** du chemin de
scène et survit au déchargement de la salle.

**Décision.** `BrainComponent` évalue à intervalle variable selon le niveau de simulation
(§ 6). Chaque évaluation peut écrire une ligne dans `Log` sous la catégorie `ai`, avec le
score de chaque candidat. C'est non négociable : sans cette trace, l'écosystème sera
impossible à régler.

---

## 6. Les trois niveaux de simulation

| Niveau | Où | Fréquence de décision | Ce qui tourne |
|---|---|---|---|
| **1 — complète** | salle contenant un joueur | 10 Hz | perception, navigation fine, collisions, combat, interactions, relations |
| **2 — réduite** | salles adjacentes | 2 Hz | décisions simplifiées, perception grossière, navigation par points, pas d'animation secondaire |
| **3 — abstraite** | tout le reste du monde | 1 fois par « tic de monde » (2 s) | position logique dans le graphe, faim, santé, objectif, territoire, relations, déplacement entre salles |

**Règles de transition, contraignantes :**
- passer du niveau 3 au niveau 1 ne crée jamais une créature « neuve » : son état est
  reconstruit depuis le registre ;
- une créature ayant une relation avec un joueur **n'est jamais supprimée** pour économiser
  des ressources ; au pire elle passe au niveau 3 ;
- la dégradation de niveau est journalisée ;
- une créature ne meurt jamais silencieusement au niveau 3 sans qu'un événement l'explique.

**Budget mesuré en continu** : temps CPU, nombre d'entités par niveau, nombre de salles
actives, nombre de compagnons, fréquence réseau, taille des snapshots. Affichage de
débogage dédié. On mesure avant d'optimiser (§ 39 du cahier des charges), mais on mesure
dès le premier jour.

---

## 7. Le monde

- `WorldGraph` : régions, salles, connexions ; chargé depuis `data/`. C'est **la** structure
  qui sert à la navigation abstraite, à la propagation du Noir et au déplacement des
  compagnons hors champ.
- `RoomData` (Resource) : dimensions, scène associée, connexions et leurs contraintes
  (taille maximale, aquatique, sens unique, verrouillage), points d'apparition sûrs, zones
  d'eau, refuge éventuel, ambiance sonore, palette de région.
- `RoomInstance` (scène) : ce qui est réellement chargé quand un joueur y est.
- `Connection` : identifiant stable, deux extrémités, contraintes, état ouvert ou fermé
  persistant.

Une salle tient sur un écran fixe. La caméra ne suit pas le joueur à l'intérieur d'une
salle : elle cadre la salle, avec des limites de sécurité et des marges décoratives pour
les formats d'écran différents. Le champ visible supplémentaire ne doit jamais donner un
avantage significatif.

---

## 8. Ressources de données

| Resource | Contenu principal |
|---|---|
| `SpeciesData` | identité, taille, locomotions, régime, prédateurs, seuils, sociabilité, apprivoisement, réaction au Noir |
| `LocomotionProfile` | vitesses, saut, capacité de nage, taille de passage franchissable, coût de navigation |
| `ItemData` / `FoodData` | masse, encombrement (une ou deux mains), odeur, valeur nutritive, dégradation, comportement dans l'eau, préférences par espèce |
| `RegionData` | palette, ambiance, faune, éléments industriels, règles environnementales |
| `RoomData` | voir § 7 |
| `WorldRules` | durée des phases du cycle, quota par joueur, réserve d'air, seuils d'apprivoisement |
| `SimulationRules` | fréquences par niveau, budgets, seuils de dégradation |
| `NetworkSettings` | fréquences d'envoi, tailles de tampon, délais d'interpolation, capacité par défaut |

Tous les paramètres d'équilibrage vivent ici, jamais dans le code. C'est ce qui rendra les
options d'accessibilité (durée de cycle, quota, intensité du Noir, comportement des
prédateurs) triviales à implémenter : ce sont des surcharges de `WorldRules`.

---

## 9. Tests

Exécuteur maison `tests/run_tests.gd`, lancé par :

```
godot --headless --path . --script tests/run_tests.gd
```

Il découvre les fichiers `tests/**/test_*.gd`, exécute chaque méthode `test_*`, compte les
assertions, affiche un rapport et renvoie un code de sortie non nul en cas d'échec — ce qui
suffit à faire échouer la CI.

Trois familles :
- `tests/unit/` — logique pure : relations, quota, migration de sauvegarde, table du Noir.
- `tests/integration/` — plusieurs systèmes ensemble dans une `SceneTree` headless.
- `tests/network/` — **deux processus Godot headless**, hôte et client, sur `127.0.0.1`.
  Capacité vérifiée en conditions réelles le 17/08/2026 : connexion ENet et RPC
  bidirectionnels fonctionnels en headless.

Détail dans `TESTING.md`, à écrire en Phase 2 avec l'exécuteur.

---

## 10. Ce qu'on s'interdit

- un `GameManager` de deux mille lignes ;
- un autoload par système ;
- `get_node("../../..")` ;
- des nombres magiques dans la logique de gameplay ;
- de la logique réseau dans un script d'interface ;
- des `NodePath` ou des références de scène dans une sauvegarde ;
- une IA qui lit une position de sprite ;
- du code dupliqué entre le joueur et les créatures là où un composant suffit ;
- une optimisation sans mesure préalable ;
- un `if is_multiplayer` dispersé partout : le solo est une session à un joueur.
