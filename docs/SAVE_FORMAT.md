# BIEF — Format de sauvegarde

> Version 0.1 — 17/08/2026. Spécifie le format `save_format_version = 1`.
> Format : **JSON** (décision D7), lisible, diffable dans Git, migrable.
> Passage éventuel à un format binaire compressé uniquement si la taille devient un
> problème **mesuré**, jamais par anticipation.

---

## 1. Principes

1. **La sauvegarde appartient à l'hôte.** Un client n'écrit rien qui fasse foi.
2. **Elle n'est validée qu'à l'hibernation dans un refuge.** Il n'existe aucune sauvegarde
   automatique en cours de cycle : c'est ce qui donne son poids au retour au refuge.
3. **Aucune référence fragile.** Jamais de `NodePath`, de chemin de scène, d'identifiant
   d'instance ou d'identifiant réseau. Uniquement des identifiants stables et des types
   sérialisables.
4. **Une créature apprivoisée n'est jamais recréée sans sa mémoire.** C'est le contrat
   central du jeu ; toute évolution du format doit le préserver.
5. **Versionnée et migrable dès la version 1**, même si aucune migration n'existe encore.
6. **Écriture transactionnelle** avec sauvegardes de secours tournantes.

---

## 2. Fichiers

```
user://saves/
├── world_01.save            sauvegarde principale
├── world_01.backup_1        la plus récente des précédentes
├── world_01.backup_2
├── world_01.backup_3
└── world_01.tmp             temporaire, supprimé après validation
```

### Procédure d'écriture, dans cet ordre strict

1. construire l'objet de données en mémoire ;
2. le valider (schéma, identifiants, cohérence des références) ;
3. écrire `world_01.tmp` ;
4. **relire `world_01.tmp` et le reparser entièrement** ;
5. faire tourner les secours : `backup_2 → backup_3`, `backup_1 → backup_2`,
   `world_01.save → backup_1` ;
6. renommer `world_01.tmp` en `world_01.save` ;
7. journaliser la réussite avec le cycle, la taille et la durée.

Si l'une des étapes 2 à 4 échoue, **on n'écrase rien** et on signale l'échec au joueur —
une sauvegarde ratée doit être visible, jamais silencieuse.

### Lecture

`world_01.save` → si illisible, `backup_1` → `backup_2` → `backup_3` → nouvelle partie.
Chaque repli est journalisé et signalé au joueur avec le cycle retrouvé.

---

## 3. Identifiants stables

| Type | Forme | Origine |
|---|---|---|
| Joueur | `pl_` + 12 hex | généré au premier lancement, stocké dans les réglages locaux, indépendant de la session |
| Créature | `cr_` + 8 hex | tiré du générateur de la graine du monde |
| Salle | `room_<region>_<nom>` | défini dans les données, jamais généré |
| Région | `reg_<nom>` | idem |
| Connexion | `con_<salle_a>_<salle_b>_<n>` | idem |
| Objet persistant | `it_` + 8 hex | attribué par l'hôte à la création |
| Espèce | `sp_<nom>` | défini dans les données |
| Groupe social | `grp_` + 8 hex | attribué à la formation du groupe |

Un identifiant de contenu (`room_`, `reg_`, `sp_`, `con_`) **ne doit jamais être renommé**
après la première sauvegarde publiée : il faudrait alors écrire une migration.

---

## 4. Schéma, version 1

```jsonc
{
  "save_format_version": 1,
  "game_version": "0.1.0",
  "saved_at_unix": 1755436800,
  "world": {
    "seed": 8412739,
    "cycle": 12,
    "active_shelter_id": "room_reg_pumping_shelter_a",
    "narrative_progress": ["vision_first_machine", "vision_empty_basin"],
    "discovered_regions": ["reg_pumping", "reg_dry_galleries"],
    "discovered_rooms": ["room_reg_pumping_intake", "..."],
    "open_shortcuts": ["con_intake_settling_2"],
    "modified_passages": [
      { "connection_id": "con_settling_pumps_1", "state": "open", "since_cycle": 7 }
    ],
    "persistent_items": [
      { "item_id": "it_9ab31c02", "type_id": "stone", "room_id": "room_reg_pumping_intake",
        "position": [128.0, 196.0], "in_water": false }
    ],
    "environment_events": [
      { "event_id": "pump_a_restarted", "cycle": 9, "permanent": true }
    ],
    "populations": [
      { "species_id": "sp_crawler", "region_id": "reg_pumping",
        "count": 14, "health": 0.8, "pressure": 0.3 }
    ]
  },
  "difficulty": {
    "cycle_duration_scale": 1.0,
    "food_quota_scale": 1.0,
    "darkness_intensity": 1.0,
    "predator_aggression_scale": 1.0,
    "show_air_meter": false,
    "keep_progress_on_failure": false
  },
  "players": [
    {
      "player_id": "pl_4f2a91c07b3e",
      "display_name": "",
      "appearance": { "pattern": 2, "color": "#6ea678" },
      "return_shelter_id": "room_reg_pumping_shelter_a",
      "known_creatures": ["cr_a91f3c02", "cr_77bd1e40"],
      "discoveries": ["shortcut_intake_west"],
      "participated_last_cycle": true,
      "individual_settings": { "reduced_motion": false }
    }
  ],
  "creatures": [
    {
      "creature_id": "cr_a91f3c02",
      "species_id": "sp_crawler",
      "current_region_id": "reg_pumping",
      "current_room_id": "room_reg_pumping_intake",
      "territory_id": "ter_intake_north",
      "group_id": "grp_1188aa03",
      "health_state": 0.85,
      "hunger_state": 0.40,
      "behavior_state": "waiting_near_shelter",
      "primary_bond_player_id": "pl_4f2a91c07b3e",
      "last_saved_cycle": 12,
      "relationships_by_player": {
        "pl_4f2a91c07b3e": {
          "familiarity": 0.92, "trust": 0.81, "fear": 0.05,
          "attachment": 0.74, "aggression": 0.00,
          "last_interaction_cycle": 12, "is_primary_bond": true
        },
        "pl_08cc5512dd91": {
          "familiarity": 0.34, "trust": 0.22, "fear": 0.41,
          "attachment": 0.05, "aggression": 0.10,
          "last_interaction_cycle": 10, "is_primary_bond": false
        }
      }
    }
  ]
}
```

### Ce qui n'est pas sauvegardé

Les créatures sauvages sans relation significative — elles sont représentées par
`world.populations` et régénérées au chargement à partir de la graine et de la pression de
population. Les positions exactes des créatures non liées, l'état d'animation, les objets
non persistants, tout ce qui est visuel.

**Critère d'entrée dans la liste `creatures`** : la créature a un premier lien, **ou** une
relation dont `familiarity > 0.2` avec au moins un joueur, **ou** un rôle narratif marqué.
C'est ce filtre qui empêche la sauvegarde de grossir sans limite (risque n° 9).

---

## 5. Migration

```gdscript
const CURRENT_VERSION: int = 1

# Chaque migration transforme la version N en N+1, sans jamais sauter d'étape.
# migrate_1_to_2(data: Dictionary) -> Dictionary
```

Règles :
- une version inconnue **plus récente** que celle du jeu est refusée avec un message clair,
  jamais chargée « au mieux » ;
- une migration ne supprime jamais une relation ni un premier lien ; en cas d'ambiguïté,
  elle conserve ;
- avant toute migration, la sauvegarde d'origine est copiée en
  `world_01.pre_migration_v<N>` ;
- chaque migration écrite s'accompagne d'un test unitaire qui part d'un fichier réel de
  l'ancienne version, stocké dans `tests/fixtures/`.

---

## 6. Tests obligatoires

| Test | Vérifie |
|---|---|
| aller-retour | sauvegarder puis charger produit des données identiques |
| relations préservées | les cinq axes et le premier lien survivent au cycle complet |
| compagnon resté dehors | un compagnon non entré dans le refuge garde sa mémoire |
| écriture transactionnelle | une coupure simulée entre les étapes 3 et 6 ne corrompt rien |
| repli sur secours | un fichier principal corrompu charge `backup_1` |
| filtre de créatures | une créature sans relation n'entre pas dans le fichier |
| taille | la sauvegarde reste sous un seuil défini après 50 cycles simulés |
| migration | un fichier de version N se charge après écriture de la migration |
| multijoueur | un joueur déconnecté puis reconnecté retrouve ses relations |
| aucune duplication | aucun `item_id` n'apparaît deux fois |

Ces tests tournent en headless et font partie de `validate.yml`.
