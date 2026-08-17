# BIEF — Feuille de route

> Version 0.1 — 17/08/2026. Couvre les points 22, 23 et 24 de la Phase 1.
> Aucune date n'est un engagement : ce sont des estimations à réviser après chaque
> prototype, avec les durées réellement constatées.

---

## 1. Contenu exact du premier prototype (point 22)

Le premier prototype est le **Prototype A — déplacement terrestre**. Rien d'autre.
C'est délibérément petit : il doit être terminé et jouable en quelques séances, sinon la
méthode par lots ne prouvera rien.

### 1.1 Contenu

**Une seule salle**, terrestre, sans eau, construite avec le tileset placeholder :
un sol, trois plateformes de hauteurs différentes, deux pentes (une douce, une raide),
un rebord accrochable, un conduit bas obligeant à ramper, deux murs de bordure.

**Le personnage** avec :
- marche, course, demi-tour ;
- saut à hauteur variable selon la durée d'appui ;
- coyote time et tampon d'entrée (jump buffer) ;
- reptation dans le conduit ;
- glissade sur pente raide ;
- accroche brève à un rebord ;
- détection de sol fiable, y compris sur pente ;
- physique à pas fixe, indépendante de la fréquence d'affichage.

**La caméra** fixe, cadrant la salle entière, sans suivi.

**Les entrées** : clavier et manette, via une carte d'actions nommées (jamais de touche en
dur dans le code). Le tactile est prévu dans la carte mais désactivé.

**L'animation** : `AnimatedSprite2D` avec les sprites placeholder. Aucune couche procédurale
à ce stade — la couche visuelle semi-procédurale arrivera dans un lot dédié, une fois le
contrôleur figé.

**Le débogage** : affichage optionnel de la boîte de collision, de la vélocité, de l'état de
locomotion et de la présence au sol. Activable par une touche.

**Les tests automatisés** : gravité et vitesse terminale, cohérence du saut à pas fixe,
non-franchissement des murs, conservation de l'état sur pente, absence d'accrochage aux
angles de tuiles.

### 1.2 Critères de validation

Le prototype A est validé quand, manette et clavier en main :
1. dix sauts identiques donnent dix trajectoires identiques ;
2. aucun blocage dans un angle après cinq minutes d'essais volontairement brutaux ;
3. la transition marche → pente → glissade est lisible sans y penser ;
4. entrer et sortir du conduit ne demande aucune précision millimétrique ;
5. la sensation est jugée agréable **par toi**, pas par moi — je ne vois pas le jeu ;
6. les tests automatisés passent en headless.

### 1.3 Livraison du lot

Fichiers complets, procédure d'intégration, actions à faire dans l'éditeur Godot,
procédure de test manuel, résultat attendu, erreurs probables, journaux à consulter,
critères de validation, commandes Git. Comme prévu au § 36 du cahier des charges.

---

## 2. Explicitement exclu du premier prototype (point 23)

**Exclu du prototype A :**
eau, nage, respiration, autres salles, transitions, objets, deux mains, nourriture, quota,
refuge, cycle, Noir, sauvegarde, créatures, IA, relations, apprivoisement, compagnons,
réseau, multijoueur, interface, menus, son définitif, animation procédurale, art définitif,
export Android, GitHub Actions.

**Exclu de toute la première tranche verticale :**
des dizaines d'espèces, un monde vaste, une campagne longue, la migration d'hôte, les
comptes permanents, une économie, des achats intégrés, du jeu compétitif, un éditeur de
niveaux public, de la génération procédurale à grande échelle, plusieurs boss, une IA
générale.

**Exclu de la version 1 du jeu — décision de réduction de risque :**
le multijoueur **en ligne** (parties privées par code et liste publique). L'interface
`SessionDiscoveryProvider` est écrite dès le départ et une implémentation réseau local la
respecte, mais aucun service en ligne n'est développé tant que le LAN, la synchronisation,
la mort, la reconnexion et la sauvegarde ne sont pas fiables sur la durée. C'est le point
n° 2 du tableau des risques.

---

## 3. Calendrier réaliste (point 24)

### 3.1 Hypothèses, à corriger si elles sont fausses

- **10 à 12 heures de travail effectif par semaine**, régulières.
- Un développeur seul, assisté par IA pour la production de code et de documentation.
- Le temps de test manuel, de ressenti et de décision **n'est pas compressible par l'IA** :
  c'est le facteur limitant réel, et il représente environ 40 % du temps total.
- Aucune journée pleine de disponible ; le rythme est celui d'un projet de soirée.
- Les estimations ci-dessous sont en **semaines calendaires**, pas en heures.

### 3.2 Jalon 1 — Fondations jouables

| Étape | Semaines | Cumul | Livrable vérifiable |
|---|---|---|---|
| Phase 1 — documents de conception | fait | — | ce dossier `docs/` |
| Phase 2 — dépôt, structure Godot, exécuteur de tests, CI minimale | 1 | 1 | `godot --headless --import` passe en CI |
| Prototype A — déplacement terrestre | 2 | 3 | une salle jouable à la manette |
| Prototype B — eau, nage, respiration | 2 | 5 | transition terre/eau, apnée lisible sans jauge |
| Caméra fixe, salles, connexions | 2 | 7 | trois salles reliées, passages dans les deux sens |
| Objets, deux mains | 1,5 | 8,5 | prendre, poser, transférer, lancer, porter à deux mains |

### 3.3 Jalon 2 — La boucle

| Étape | Semaines | Cumul | Livrable vérifiable |
|---|---|---|---|
| Nourriture et quota | 1,5 | 10 | un cycle qu'on peut réussir ou rater |
| Refuge, cycle, hibernation | 2 | 12 | boucle complète sans le Noir |
| Le Noir : signes, table de propagation, effet écran | 2,5 | 14,5 | mort par exposition, retour au refuge |
| Sauvegarde locale, transactionnelle, versionnée | 2 | 16,5 | fermer le jeu, rouvrir, tout est là |
| **Prototype C validé** | — | **16,5** | **boucle solo complète, trois salles** |

### 3.4 Jalon 3 — Le vivant, cœur du projet

| Étape | Semaines | Cumul | Livrable vérifiable |
|---|---|---|---|
| Créature neutre, HFSM + utilité, journal de décision | 3 | 19,5 | une bête qui vit sans le joueur |
| Prédateur simple, perception, poursuite, abandon | 2,5 | 22 | un danger lisible et évitable |
| Relations individuelles, cinq axes, persistance | 2,5 | 24,5 | tests automatisés de relation |
| Apprivoisement, trois stades, rendements décroissants | 3 | 27,5 | apprivoiser demande deux cycles |
| Premier lien et fidélité | 1,5 | 29 | le lien survit à la fermeture du jeu |
| Suivi, protection, passage entre salles, blocages | 3,5 | 32,5 | un compagnon fiable sur dix minutes |
| **Prototype D validé** | — | **32,5** | **la mécanique originale du jeu existe** |

C'est le jalon décisif. Si le jeu doit s'arrêter quelque part, il faut au moins être arrivé
ici : c'est ce qui rend le projet unique, et c'est ce qui se démontre en vidéo.

### 3.5 Jalon 4 — Coopération

| Étape | Semaines | Cumul | Livrable vérifiable |
|---|---|---|---|
| Multijoueur local, autorité de l'hôte, synchro du déplacement | 3 | 35,5 | deux instances sur la même machine |
| Synchronisation des objets et des créatures | 3 | 38,5 | aucun objet dupliqué sous latence artificielle |
| Mort individuelle, spectateur, réapparition | 2 | 40,5 | un joueur emporté suit les autres |
| Sauvegarde multijoueur et reconnexion | 2,5 | 43 | se déconnecter, revenir, tout est conservé |
| Paix entre compagnons, groupe social | 2 | 45 | deux meutes fusionnent sans se battre |
| **Prototypes E et F validés** | — | **45** | **coopération en réseau local fiable** |

### 3.6 Jalon 5 — Plateformes et tranche verticale

| Étape | Semaines | Cumul | Livrable vérifiable |
|---|---|---|---|
| Contrôles tactiles Android, accessibilité | 2 | 47 | jouable au doigt en paysage |
| Exports Windows et Android, GitHub Actions complet | 2 | 49 | un `.exe` et un `.apk` téléchargés depuis Actions |
| Simulation écologique abstraite, niveaux de simulation | 3 | 52 | budget d'entités tenu et mesuré |
| Art définitif d'une région, 8 à 12 salles | 8 | 60 | la région 01 finie |
| Son et musique de la tranche | 3 | 63 | ambiances en place |
| Level design, équilibrage, vision d'hibernation, passage secret | 4 | 67 | 20 à 30 minutes de jeu tenables |
| Polissage, corrections, tests extérieurs | 4 | 71 | **tranche verticale** |

### 3.7 Synthèse honnête

| Objectif | Estimation | En temps réel à 10–12 h/semaine |
|---|---|---|
| Boucle solo complète (prototype C) | ~17 semaines | 4 mois |
| Mécanique d'apprivoisement démontrable (prototype D) | ~33 semaines | 7 à 8 mois |
| Coopération locale fiable (prototypes E et F) | ~45 semaines | 10 à 11 mois |
| **Tranche verticale jouable et présentable** | **~71 semaines** | **16 à 18 mois** |
| Jeu complet tel que décrit dans le cahier des charges | non estimable de façon sérieuse | plusieurs années |

Ajoute **20 à 30 % de marge** : c'est le taux de dépassement habituel d'un projet solo, et
il n'y a aucune raison que celui-ci y échappe. Les chiffres ci-dessus sont donc une borne
optimiste, pas une prévision.

**Le poste le plus variable est l'art** (8 semaines pour une région, dans le tableau).
Il peut doubler. C'est aussi le seul poste qu'on peut décider de réduire sans toucher à la
conception : une région plus petite reste une région.

---

## 4. Ordre de production, aligné sur le § 40 du cahier des charges

```
✔ Phase 1   vision et décisions
  Phase 2   dépôt et structure Godot          ← prochaine étape
  Phase 3   contrôleur terrestre              ← prototype A
  Phase 4   nage et respiration               ← prototype B
  Phase 5   caméra fixe et salles
  Phase 6   objets et deux mains
  Phase 7   nourriture et quota
  Phase 8   refuge et cycle
  Phase 9   le Noir
  Phase 10  sauvegarde locale                 ← prototype C
  Phase 11  créature neutre
  Phase 12  prédateur simple
  Phase 13  relations individuelles
  Phase 14  apprivoisement
  Phase 15  premier lien
  Phase 16  suivi et protection               ← prototype D
  Phase 17  paix entre compagnons
  Phase 18  simulation écologique abstraite
  Phase 19  multijoueur local                 ← prototype E
  Phase 20  autorité de l'hôte
  Phase 21  synchronisation objets et créatures
  Phase 22  mort, spectateur, réapparition
  Phase 23  sauvegarde multijoueur
  Phase 24  reconnexion                       ← prototype F
  Phase 25  contrôles Android
  Phase 26  export Windows
  Phase 27  export Android
  Phase 28  GitHub Actions                    ← prototype H
  Phase 29  codes privés                      ← reporté après la tranche verticale
  Phase 30  liste publique                    ← reporté après la tranche verticale
  Phase 31  première tranche verticale
```

Le prototype G (sessions) est déplacé après la tranche verticale, conformément à la
décision de réduction de risque du § 2.

---

## 5. Définition de « terminé » pour un lot

Un lot n'est pas terminé tant que les six conditions suivantes ne sont pas remplies :

1. les fichiers sont livrés complets, pas en fragments ;
2. les tests automatisés du lot passent réellement en headless — résultat collé dans la
   réponse, jamais inventé ;
3. la procédure de test manuel a été exécutée **par toi** et le résultat rapporté ;
4. `docs/ETAT_DU_PROJET.md` est à jour ;
5. `CHANGELOG.md` a une ligne de plus ;
6. le lot est poussé sur GitHub et la CI est verte.

Tant qu'un lot n'est pas terminé, on n'en commence pas un autre. C'est la seule protection
contre l'accumulation de code non testé, qui est la façon dont ce type de projet meurt.
