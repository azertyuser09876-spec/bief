# BIEF — Document de conception

> **Statut : Phase 1 — vision et décisions. Aucun code de gameplay produit.**
> Version 0.1 — 17/08/2026. Document vivant, révisé à chaque fin de prototype.
>
> **Titre provisoire.** Tous les documents utilisent `Bief`. Pour en changer :
> recherche/remplacement de `Bief` et `bief` dans `docs/`, `README.md` et
> `project.godot`. Aucun identifiant de code ne dépend du titre.

## Où trouver les 25 points de la Phase 1

| Point | Sujet | Emplacement |
|---|---|---|
| 1–21 | conception | ce document, sections 1 à 21 |
| 22–24 | prototype, exclusions, calendrier | `ROADMAP.md` |
| 25 | décisions restant à prendre | ce document, section 22 |

Le détail technique est réparti dans `ARCHITECTURE.md`, `NETWORKING.md` et `SAVE_FORMAT.md`.

---

## 1. Titre provisoire et alternatives

**Titre retenu provisoirement : `BIEF`.**

Un bief est la portion d'un canal comprise entre deux écluses, ou le canal qui amène l'eau
à une roue de moulin. Le mot est court, français, tient sur une icône, ne ressemble à aucun
titre existant, et dit exactement ce qu'est le monde : un système hydraulique découpé en
sections, construit par d'autres, dans lequel on circule.

| Alternative | Sens | Pour | Contre |
|---|---|---|---|
| **MUE** | changement de peau | l'amphibien, les cycles, la vulnérabilité de la renaissance | trois lettres, difficile à retrouver dans une recherche |
| **LIMON** | dépôt fin laissé par l'eau | ce qui reste quand tout s'est retiré ; sonorité douce | proche de « lemon » en anglais et en espagnol |
| **DÉCANTE** | phase où les matières se déposent au fond d'un bassin | très industriel, un peu étrange, mémorable | l'accent gêne les URL et les noms de fichiers |
| **CRUE** | montée des eaux | la menace cyclique, la répétition | peut faire attendre un jeu centré sur l'inondation |
| **VASQUE** | bassin recueillant l'eau | rond, doux, contraste avec le métal | moins immédiatement lisible |

**Avant de figer un titre** : vérifier qu'il est libre sur Steam, itch.io, l'INPI et en
nom de domaine. À faire avant la première communication publique, pas avant.

---

## 2. Pitch en une phrase

> Dans un complexe industriel englouti par la végétation, une petite créature amphibie
> apprend à survivre à une obscurité qui revient chaque cycle, en tissant des liens
> durables avec les bêtes qui y vivent déjà.

---

## 3. Présentation générale

*Bief* est un jeu d'aventure, de survie et d'exploration en 2D, jouable seul ou en
coopération. On y incarne une petite créature amphibie, ni prédatrice au sommet ni proie
sans défense : quelque part au milieu, agile, curieuse, et beaucoup plus fragile que le
lieu qu'elle traverse.

Ce lieu est un immense complexe hydraulique et industriel abandonné depuis assez longtemps
pour que la végétation ait traversé le béton et que des espèces entières se soient
réorganisées autour des machines. Les pompes, les bassins de décantation, les galeries
techniques et les salles de contrôle ne sont pas des décors : ce sont des habitats. Une
conduite éventrée est un couloir pour l'un, un piège pour l'autre, un nid pour un
troisième. Le monde ne se réordonne pas autour du joueur. Il continue quand celui-ci
regarde ailleurs.

Le jeu se déroule par cycles d'une vingtaine de minutes. Chaque cycle commence dans un
refuge et se termine par le retour d'une obscurité anormale, **le Noir**, qui balaie le
complexe. Le Noir ne détruit rien : il efface l'image, éteint les couleurs, avale les
contours, et emporte ceux qui sont restés dehors. L'environnement prévient longtemps
avant : la lumière baisse, les plantes se referment, les petites bêtes disparaissent dans
les fissures, les compagnons deviennent insistants. Rentrer à temps est la seule règle
absolue.

Entre deux refuges, il faut manger. La nourriture se transporte à deux mains — il n'y a pas
d'inventaire — ce qui oblige à choisir en permanence entre se nourrir, transporter, offrir,
ou garder une main libre pour se défendre.

La mécanique centrale n'est pas le combat, qui est presque toujours une erreur. C'est
**l'apprivoisement**. Presque toutes les créatures du jeu peuvent, avec du temps, de la
nourriture et de la constance, finir par accepter un joueur en particulier. Chacune garde
une relation distincte avec chaque joueur rencontré : la même bête peut suivre l'un,
tolérer le deuxième et fuir le troisième. La première personne qui gagne sa confiance
devient son référent durable, et ce lien survit à la mort, à la déconnexion et à
l'extinction du jeu.

Un compagnon n'est pas une capacité déguisée. Il garde sa faim, sa peur, son territoire et
ses limites : une bête aquatique ne suivra pas sur des kilomètres de galeries sèches, une
grosse ne passera pas dans un conduit étroit, une blessée cherchera un abri plutôt que le
combat. Il avertit, détourne, bloque, accompagne — et il attend dehors quand le joueur
hiberne, parce qu'il ne peut pas entrer.

En coopération, les compagnons des différents joueurs cessent de se battre entre eux dès
qu'ils se reconnaissent comme appartenant au même groupe. Une meute hétéroclite se forme,
qui n'appartient à personne complètement.

Il n'y a presque aucun texte. Tout passe par le décor, le comportement des bêtes, le son,
et de courtes visions pendant l'hibernation. On ne conquiert pas ce monde : on finit par y
être reconnu.

*(478 mots)*

---

## 4. Les quatre piliers de conception

Toute proposition future sera arbitrée contre ces quatre piliers. Une mécanique qui n'en
sert aucun est coupée, quelle que soit sa qualité.

### Pilier 1 — Appartenir, pas conquérir
Le monde préexiste au joueur et lui survivra. Aucun système ne doit suggérer qu'il a été
disposé pour lui : pas de coffre récompense, pas d'ennemi placé pour être tué, pas de
créature qui n'existe que dans son champ de vision.
*Test :* si on retire le joueur d'une salle, il doit encore s'y passer quelque chose.

### Pilier 2 — Le lien plutôt que l'arme
La solution à un problème passe par une relation, une observation ou une fuite, jamais par
la montée en puissance. Un objet sert d'abord à détourner, distraire, offrir ; blesser est
la dernière option et reste médiocre.
*Test :* toute nouvelle menace doit avoir au moins deux réponses non violentes.

### Pilier 3 — Le corps avant l'interface
Le joueur lit l'état du jeu dans l'animation, la posture, la couleur et le son. Chaque
élément d'interface ajouté est une défaite, tolérée seulement en accessibilité.
*Test :* l'information passe-t-elle avec l'interface entièrement désactivée ?

### Pilier 4 — Le cycle comme respiration
Tension croissante, retour au refuge, repos, mémoire conservée. Rien d'important ne doit
être perdu définitivement à la mort, sauf le cycle en cours. La peur doit venir de la perte
de temps et de position, pas de la punition.
*Test :* après un échec, le joueur a-t-il envie de repartir tout de suite ?

---

## 5. La boucle principale

1. Réveil dans un refuge, seul ou à plusieurs.
2. Les compagnons conservés attendent dehors, reviennent d'une salle voisine, ou cherchent
   leur joueur de référence.
3. Sortie. La lumière du début de cycle est la plus généreuse de tout le cycle.
4. Exploration de salles, chacune tenant sur un écran fixe.
5. Recherche de nourriture ; le quota du groupe se remplit.
6. Évitement ou détournement des prédateurs.
7. Transport d'objets et d'aliments, à une ou deux mains.
8. Dons de nourriture, renforcement des relations existantes, apprivoisement de nouvelles
   créatures.
9. Les compagnons suivent, avertissent, protègent, parfois refusent.
10. Découverte de raccourcis et d'indices sur l'ancienne fonction du complexe.
11. **Les signes du Noir apparaissent.** Le comportement de tout l'écosystème change.
12. Course de retour vers un refuge — le plus proche, pas forcément celui du départ.
13. Les joueurs exposés sont emportés et deviennent spectateurs pour la fin du cycle.
14. Les survivants hibernent : la progression est validée et sauvegardée.
15. Vision d'hibernation courte, muette.
16. Les joueurs emportés reviennent au refuge validé.
17. Cycle suivant. Les créatures se souviennent.

---

## 6. Boucles courte, moyenne et longue

| | Durée | Contenu | Récompense ressentie |
|---|---|---|---|
| **Courte** | 10 à 90 s | entrer dans une salle, la lire, décider (passer / attendre / détourner / rebrousser), franchir | soulagement, maîtrise du geste |
| **Moyenne** | un cycle, 15 à 20 min | remplir le quota, faire progresser une relation, ouvrir un raccourci, rentrer à temps | progression validée, confort du refuge |
| **Longue** | plusieurs heures | carte mentale du complexe, réseau de raccourcis, meute de compagnons, compréhension de ce que le lieu était et de ce qu'est le Noir | appartenance, attachement |

La boucle longue ne s'appuie sur **aucune liste de pouvoirs à débloquer**. Ce qui progresse
est la connaissance du joueur, l'état du monde (passages ouverts, populations) et les
relations. Les seules exceptions tolérées seront des accès physiques permanents (une grille
descellée, une vanne ouverte) qui restent des faits du monde, pas des compétences.

---

## 7. Le protagoniste

**Espèce.** Petit reptile amphibien fictif, de la taille d'un chat, quadrupède, à peau
lisse et humide. Ventre pâle légèrement translucide, dos vert-gris rainuré, queue épaisse
aplatie en rame, quatre pattes préhensiles à doigts palmés, fentes branchiales
vestigiales qui ne suffisent plus à respirer sous l'eau. Grands yeux placés haut et vers
l'avant : c'est un animal qui regarde, donc qui décide.

**Position écologique.** Milieu de chaîne. Prédateur d'invertébrés et de petites espèces,
proie de trois à quatre espèces plus grandes. Ni charognard, ni herbivore strict.

**Registre émotionnel.** Curieux avant d'être craintif. Il doit paraître *compétent mais
dépassé* — jamais mignon, jamais héroïque. La caméra ne le glorifie pas.

**Capacités.** Marcher, courir, ramper, se retourner, sauter, s'accrocher brièvement à un
rebord, grimper certaines surfaces, se faufiler dans un conduit, glisser sur une pente,
nager, plonger, résister aux courants faibles, retenir sa respiration, porter à une ou deux
mains, manger, offrir, lancer, signaler.

**Respiration.** Environ 25 secondes d'air par défaut. Communiquée sans jauge :
1. bulles qui s'échappent de plus en plus vite ;
2. son général qui s'assourdit puis se réduit à un battement ;
3. mouvements de nage qui perdent en amplitude ;
4. lente dérive de l'image vers le monochrome.
Le point de non-retour est atteint à environ 70 % de la réserve : à partir de là, la
créature amorce d'elle-même un mouvement vers la surface si le joueur ne fait rien. Une
option d'accessibilité ajoute un indicateur explicite. **Aucune noyade ne doit survenir
sans que les quatre signaux aient été donnés.**

**Ce qu'il ne fait pas.** Il n'a pas d'arme, pas d'attaque dédiée, pas de barre de vie
affichée, pas d'inventaire, pas d'arbre de compétences.

---

## 8. Le complexe industriel

**Nature du lieu.** Une station de traitement et de transport de l'eau à l'échelle d'une
vallée : captage, décantation, pompage, distribution, contrôle. Construit par une
civilisation qui n'est jamais montrée et jamais nommée. Abandonné depuis assez longtemps
pour que trois générations d'écosystème s'y soient succédé.

**Principe de lecture.** Chaque salle doit répondre visuellement à une question :
*à quoi servait cet endroit, et qui l'habite maintenant ?* Ces deux réponses sont souvent
en contradiction, et c'est là que naît l'ambiance.

**Structure.** Le monde est un graphe : `Région → Salle → Connexions`. Une salle tient sur
un écran fixe. Une connexion est une porte, un conduit, une chute d'eau, une grille ou un
passage immergé, et possède des contraintes (taille, aquatique, sens unique).

**Les cinq régions de référence** (palettes et ambiances déjà produites dans le kit
placeholder) :

| # | Région | Matière dominante | Lumière | Mécanique d'environnement | Moment mémorable |
|---|---|---|---|---|---|
| 01 | Stations de pompage | acier riveté, rouille | latérale, poussiéreuse | machines qui redémarrent par intermittence | une pompe se remet en marche et modifie le niveau d'eau |
| 02 | Galeries sèches | béton, éboulis | rare, verticale | effondrements, poussière qui masque les silhouettes | un rayon traverse la galerie et révèle un prédateur |
| 03 | Bassins profonds | eau, verre, algues | filtrée par la surface | courants, apnée, obscurité en profondeur | la surface vue depuis le fond |
| 04 | Salles de contrôle | plastique, câbles | froide, artificielle résiduelle | signaux électriques qui attirent ou repoussent | la dernière diode encore vivante |
| 05 | Serres effondrées | verre brisé, végétation | naturelle, abondante | végétation qui bouge, pollen, spores | la canopée qui sort par le toit crevé |

**Densité.** Un chemin principal lisible, deux à trois embranchements par région, des
raccourcis qui ne s'ouvrent que dans un sens la première fois, au moins un passage réservé
aux petites créatures et un passage strictement aquatique par région.

---

## 9. Le Noir — fonctionnement complet

### 9.1 Ce que c'est
Une obscurité anormale qui traverse le complexe à la fin de chaque cycle. Elle n'est ni un
monstre, ni un brouillard, ni une entité douée d'intention lisible. Elle n'a **aucun
contour, aucun visage, aucun son propre** — elle retire du son plutôt qu'elle n'en produit.
Le jeu n'explique jamais son origine ; les visions d'hibernation la suggèrent seulement.

### 9.2 Découpage temporel d'un cycle (valeurs par défaut, réglables)

| Phase | Durée | Ce qui se passe |
|---|---|---|
| Exploration | 14 min | conditions normales |
| Avertissement | 3 min | les signes s'accumulent, dans cet ordre imposé |
| Avancée | 2 min | le Noir traverse le monde, salle par salle |
| Résolution | 20 s | hibernation ou perte du cycle |

**Total ≈ 19 min 20 s.** Réglable de 8 à 40 minutes en accessibilité et par l'hôte.

### 9.3 Les signes, dans un ordre toujours identique
1. **T-3:00** — la lumière ambiante perd 15 % et vire vers le gris-bleu.
2. **T-2:30** — les plantes photosensibles se referment, salle par salle.
3. **T-2:00** — les petites espèces disparaissent dans les fissures ; le fond sonore
   s'appauvrit d'abord des aigus.
4. **T-1:30** — les prédateurs cessent de chasser et rejoignent leur territoire.
5. **T-1:00** — les machines anciennes émettent un signal grave, irrégulier, non musical.
6. **T-0:45** — les compagnons cessent d'obéir aux ordres implicites et tirent activement
   vers le refuge connu le plus proche. **C'est le dernier avertissement franc.**
7. **T-0:00** — l'avancée commence par les extrémités du graphe du monde.

L'ordre est constant pour que le joueur apprenne à lire l'heure sans horloge. Une option
d'accessibilité renforce le contraste de chaque signe sans en changer la nature.

### 9.4 Propagation — modèle « horaire », pas simulation continue
Au début de la phase d'avertissement, **l'hôte calcule une fois pour toutes** l'heure
d'arrivée du Noir dans chaque salle, à partir de la graine du monde et de la distance de
chaque salle aux nœuds d'entrée du graphe. Il diffuse cette table une seule fois.

Conséquences, toutes bonnes :
- coût réseau nul pendant l'avancée (une table de `room_id → timestamp`) ;
- chaque client peut jouer localement les effets visuels et sonores en avance ;
- le résultat est déterministe donc reproductible en test ;
- seule la question « ce joueur est-il exposé ? » reste tranchée par l'hôte.

Les refuges sont des nœuds **immunisés** : ils n'apparaissent jamais dans la table.

### 9.5 Effet visuel
Perte de saturation → perte des contours → aplats noirs → disparition de fragments
d'image entiers, comme découpés. Réalisé en shader d'écran, paramétrable en intensité.
Jamais de sang, jamais de silhouette, jamais de visage. Le personnage emporté ne meurt pas
à l'écran : il cesse simplement d'être dessiné, avec un dernier son étouffé.

### 9.6 Ce que le Noir ne détruit pas
Murs, salles, plantes, objets persistants, passages ouverts, créatures, compagnons,
relations, écosystème. **Rien.** Au cycle suivant, le décor est intact. Le Noir n'emporte
que les joueurs exposés, pour le cycle en cours.

### 9.7 Règles multijoueur
- Un joueur emporté devient **spectateur** : il suit librement les survivants, ne peut
  rien déclencher, conserve toutes ses relations, revient au cycle suivant.
- Si tous les joueurs sont emportés, on recharge la dernière sauvegarde validée en refuge.
- Le refuge est inviolable : le Noir peut l'entourer visuellement, jamais y entrer.
- L'hôte contrôle intégralement l'horloge, la table de propagation, la liste des joueurs
  atteints, le passage au cycle suivant et les réapparitions.

---

## 10. L'écosystème

### 10.1 Principe
Les créatures ont des besoins, pas des scripts. Elles ne « spawnent » pas à l'approche du
joueur : elles occupent des territoires, s'y déplacent et s'y reproduisent au niveau
abstrait, même dans les salles vides.

### 10.2 Fiche d'espèce (Resource `SpeciesData`)
Chaque espèce définit : locomotions autorisées, tailles de passage franchissables,
régime alimentaire, prédateurs, proies, seuils de faim et de peur, agressivité de base,
territoire préféré, période d'activité, sociabilité, sensibilité au bruit / au mouvement /
à l'odeur, capacité de mémoire, méthode d'apprivoisement, réaction au Noir.

### 10.3 Décision : hiérarchie + utilité
Une machine à états **hiérarchique** donne la lisibilité et la testabilité ; un score
d'**utilité** choisit à l'intérieur d'un niveau.

```
Racine
├── Survie      (fuir, se soigner, chercher un abri, paniquer au Noir)
├── Vital       (manger, boire, dormir)
├── Social      (suivre son joueur, protéger, interagir, défendre le nid)
└── Territorial (patrouiller, rentrer, intimider, chasser)
```

Le niveau supérieur gagne toujours. À l'intérieur d'un niveau, chaque action calcule un
score à partir des besoins et du contexte, et le meilleur l'emporte, avec une hystérésis
pour éviter le clignotement de décision. Toute décision est enregistrable dans un journal
lisible : `[cr_a91f] Social/suivre 0.72 > Vital/manger 0.61 (faim 0.4)`. Sans ce journal,
le système sera indébogable.

### 10.4 Perception
- **Ouïe** : les événements bruyants émettent dans un rayon, à travers une salle et une
  connexion, atténués.
- **Odorat** : chaque salle porte un champ d'odeurs qui décroît dans le temps ; la
  nourriture transportée laisse une traînée.
- **Vue** : cône orienté, uniquement dans les salles simulées finement.

### 10.5 Trois niveaux de simulation
Détaillés dans `ARCHITECTURE.md` § 6. En résumé : complète dans la salle des joueurs,
réduite dans les salles adjacentes, abstraite ailleurs (position logique, faim, santé,
objectif, relations conservées). **Le passage d'un niveau à l'autre ne doit jamais modifier
une relation ni tuer une créature liée.**

---

## 11. L'apprivoisement

### 11.1 Principe
Presque toutes les créatures sont apprivoisables, y compris des prédateurs, mais pas au
même prix ni avec les mêmes effets. Apprivoiser n'est pas capturer : c'est faire baisser la
peur puis monter la confiance, assez longtemps pour que la bête range le joueur dans la
catégorie « pas une menace », puis « membre du groupe ».

### 11.2 Les cinq axes d'une relation
Valeurs `0.0` à `1.0`, jamais affichées :

| Axe | Monte avec | Descend avec |
|---|---|---|
| `familiarite` | le nombre de rencontres distinctes | le temps sans rencontre (très lentement) |
| `confiance` | nourriture acceptée, aide, calme | agression, vol, abandon en danger |
| `peur` | agressions, mouvements brusques, prédateurs amenés | proximité calme répétée |
| `attachement` | protection mutuelle, cycles passés ensemble | absences longues |
| `agressivite` | attaques subies, nid menacé, groupe blessé | temps et confiance |

### 11.3 Progression
1. **Tolérance** — la créature cesse de fuir à distance moyenne.
   `peur < 0.4` et `familiarite > 0.2`.
2. **Acceptation** — elle accepte une nourriture posée puis tendue.
   `confiance > 0.4`, `peur < 0.3`.
3. **Lien** — elle suit et répond aux signaux.
   `confiance > 0.6`, `peur < 0.25`, et **au moins une interaction positive dans deux
   cycles différents**. Cette dernière condition est essentielle : elle empêche
   d'apprivoiser tout un écosystème en une session en distribuant de la nourriture.

### 11.4 Rendements décroissants
Offrir dix fois le même aliment à la même créature dans un cycle rapporte de moins en
moins. Ce qui compte : la variété, l'aliment préféré de l'espèce, le contexte (offrir
quand elle a faim vaut trois fois plus), et la protection réelle en situation de danger.

### 11.5 Ce que l'apprivoisement ne change pas
Une créature apprivoisée garde sa faim, sa peur, sa santé, ses limites physiques, son
territoire, ses relations sociales et son instinct de survie. Elle peut refuser de suivre,
avoir trop peur, avoir trop faim, ou être physiquement incapable de passer. **Un compagnon
qui obéit toujours est un bug de conception.**

---

## 12. Le premier lien

La première personne à atteindre le stade 3 avec une créature en devient le référent :
`primary_bond_player_id`. C'est une donnée sauvegardée, persistante entre les cycles, les
morts, les déconnexions et les redémarrages.

La créature liée suit ce joueur en priorité, le protège d'abord, reconnaît ses signaux,
réagit à sa disparition, l'attend, et le cherche au cycle suivant.

**Le lien ne se transfère jamais automatiquement.** Un changement n'est possible que si
l'une de ces trois conditions est remplie, et il se déroule alors sur un cycle entier,
annoncé uniquement par le comportement :
1. rupture grave et répétée de confiance (`confiance < 0.15` pendant trois cycles
   consécutifs) **et** un autre joueur au-dessus de `0.7` ;
2. absence du joueur référent pendant un nombre de cycles défini par espèce (long) ;
3. événement narratif explicite.

Un joueur absent temporairement ne perd rien. C'est un choix de design assumé : le lien
doit être un engagement, sinon il ne vaut rien.

---

## 13. Les relations individuelles

Chaque créature garde une relation distincte **par joueur rencontré** :
`relationships_by_player[player_id] = {familiarite, confiance, peur, attachement,
agressivite, dernier_cycle_vu, est_premier_lien}`.

La même bête peut donc suivre A, tolérer B, accepter la nourriture de C, craindre D et
attaquer E. C'est le cœur de l'intérêt du multijoueur : la meute n'est pas commune, elle est
faite de fidélités croisées.

**Rien n'est jamais affiché en barre ni en chiffre.** La relation se lit dans :
la distance conservée, la posture, l'orientation de la tête, l'acceptation ou le refus d'un
aliment, le suivi, la fuite, la protection, le sommeil à proximité, l'attente devant le
refuge.

**Actions positives :** nourrir, sauver, protéger, libérer, protéger le nid, rester
immobile à proximité, aider une bête blessée, offrir l'aliment préféré, protéger un membre
de son groupe.
**Actions négatives :** attaquer, attaquer son joueur référent, voler sa nourriture,
menacer le nid, blesser son groupe, l'attirer vers un danger, lui lancer des objets,
l'abandonner pendant un danger grave.

Une action négative pèse environ trois fois plus qu'une action positive équivalente, et
la remontée après une agression est lente. La confiance se construit en cycles et se casse
en secondes — c'est ce qui rend l'attachement réel.

---

## 14. Le comportement des compagnons

États disponibles : suivre, rattraper, attendre, rechercher son joueur, chercher un chemin
alternatif, défendre, avertir, distraire une menace, se nourrir, se reposer, retourner sur
son territoire, attendre près du refuge, fuir, rejoindre son joueur au nouveau cycle.

**L'avertissement est la fonction la plus importante**, avant la protection : un compagnon
qui signale un prédateur hors champ vaut plus que n'importe quelle attaque.

La décision de protéger dépend de : force du lien, taille relative, peur actuelle, santé,
faim, nombre d'adversaires, présence de son groupe, possibilités de fuite. **Protéger ne
veut pas dire mourir.** Un compagnon dominé doit fuir, et le joueur doit pouvoir le lire
comme une décision, pas comme une trahison ou un bug.

**Changement de salle.** Trois méthodes, dans cet ordre :
1. passage physique réel par la connexion ;
2. passage différé — la créature sort du champ et réapparaît quelques secondes plus tard ;
3. déplacement abstrait dans le graphe si elle est loin ou bloquée.
La téléportation de secours n'intervient qu'après détection d'un vrai blocage de navigation
et ne place jamais une créature dans un mur, dans l'eau si elle ne nage pas, au contact
d'un danger mortel, dans un refuge interdit, ou sur un autre personnage.

**Refuges.** La plupart des créatures ne peuvent pas entrer. Pendant l'hibernation, un
compagnon attend devant, cherche un abri, rentre sur son territoire ou dort dans une salle
voisine. Son état est sauvegardé, le Noir ne l'efface pas, et **il ne perd jamais sa
mémoire pour la seule raison qu'il est resté dehors.**

---

## 15. La paix entre compagnons

Dès que deux créatures apprivoisées appartiennent à des joueurs de la même session, elles
reçoivent le même `social_group_id` et appliquent une tolérance mutuelle, même entre
espèces normalement rivales.

Elles peuvent encore se menacer, grogner, garder leurs distances, défendre leur nourriture,
refuser de dormir côte à côte, montrer de la jalousie, éviter une espèce effrayante. Ces
frictions sont souhaitables : c'est ce qui donne l'impression d'un groupe et non d'une
escouade.

**Échelle d'escalade, obligatoire dans cet ordre :**
avertissement sonore → posture de menace → éloignement → séparation physique →
compétition non létale → et seulement en dernier, combat réel.

Le combat entre compagnons n'est possible que dans des cas rares et explicites : famine
extrême, panique exceptionnelle, maladie ou parasite, confusion causée par un événement du
monde, trahison grave, protection immédiate de petits, événement narratif, rupture du lien
avec les joueurs.

Une créature **sauvage** reste libre d'attaquer un compagnon : elle ne connaît pas le
groupe. Un nouveau compagnon transmet progressivement la tolérance aux autres compagnons,
sans jamais pacifier automatiquement les sauvages de son espèce.

---

## 16. Multijoueur — vue de conception

Détail technique complet dans `NETWORKING.md`.

- Solo et coopération partagent **exactement le même code** : le solo est une session
  hébergée localement avec un seul joueur. Aucune branche `if solo`.
- **Hôte autoritaire.** Le monde, le cycle, le Noir, les créatures, l'apprivoisement, les
  dégâts, les morts et la sauvegarde appartiennent à l'hôte.
- **Aucune adresse IP n'est jamais montrée ni saisie.**
- **Partie privée** : code de cinq caractères, insensible à la casse, tiré de l'alphabet
  `346789ABCDEFGHJKMNPQRTUVWXY` (ni O/0, ni I/1/L, ni S/5, ni Z/2). Exemple : `7K2MX`.
  Il n'apparaît jamais dans la liste publique et n'est pas un dispositif de sécurité.
- **Partie publique** : liste affichant nom, joueurs connectés, capacité, état du cycle,
  progression générale, région réseau, latence approximative, possibilité de rejoindre en
  cours, version, présence de modifications.
- **Nombre de joueurs dynamique.** Aucune constante `2` ou `4` dans le code. Une capacité
  de sécurité est calculée à partir des ressources de l'hôte et modifiable par lui ;
  l'hôte peut refuser une connexion qui menacerait la session.
- La découverte de sessions passe par une interface abstraite `SessionDiscoveryProvider`,
  avec une première implémentation purement réseau local. **GitHub Actions n'héberge rien.**

---

## 17. La sauvegarde — vue de conception

Détail complet dans `SAVE_FORMAT.md`.

La sauvegarde appartient à l'hôte et n'est validée **qu'au moment de l'hibernation dans un
refuge**. Elle est versionnée, migrable, et écrite de façon transactionnelle avec trois
sauvegardes de secours tournantes.

Elle contient l'état du monde (graine, cycle, refuge actif, régions découvertes, raccourcis
ouverts, objets persistants, populations abstraites), l'état de chaque joueur, et l'état
détaillé de chaque créature ayant une relation significative — jamais un chemin de nœud,
jamais une référence de scène. Une créature apprivoisée n'est **jamais** recréée sans sa
mémoire : c'est le contrat central du jeu.

---

## 18. La narration environnementale

**Aucun texte pendant l'exploration.** Ni dialogue, ni journal, ni note à ramasser.

L'histoire passe par : l'architecture et ce qu'elle impliquait comme usage, l'état des
machines, les traces d'un abandon plus ou moins précipité, les différences entre régions,
les objets encore en place, les comportements des espèces qui se sont adaptées aux
installations, les zones où la nature a gagné et celles où elle n'a pas pu.

**Les visions d'hibernation** durent 8 à 15 secondes, sont muettes, granuleuses, dans une
palette réduite, et volontairement fragmentaires. Elles montrent : le complexe en
fonctionnement, une silhouette floue devant un pupitre, un bassin encore propre, une
première apparition du Noir au-dessus des toits, ou un souvenir lié à un compagnon précis.
Elles n'expliquent jamais. **Une vision qui répond à une question doit en ouvrir une
autre.**

Trois questions ne recevront jamais de réponse explicite : qui a construit le complexe,
pourquoi ils sont partis, ce qu'est le Noir.

---

## 19. Ce qui rend le jeu original

1. **L'apprivoisement universel comme mécanique principale**, pas comme système annexe :
   la quasi-totalité du bestiaire est concernée, prédateurs compris.
2. **La relation individuelle par joueur** : une même créature entretient des rapports
   différents avec chaque personne de la session. À notre connaissance, aucun jeu de
   survie coopératif ne fait dépendre le comportement d'un PNJ de *qui* le regarde à ce
   point.
3. **Le premier lien** : une fidélité prioritaire, persistante, non transférable à la
   légère. Elle transforme un compagnon en relation à long terme plutôt qu'en ressource
   partagée par le groupe.
4. **La paix entre compagnons** : la coopération produit une meute inter-espèces qui
   n'aurait aucun sens dans la nature du jeu, et qui devient la preuve visible que le
   groupe existe.
5. **Un danger cyclique qui ne détruit rien** : le Noir supprime le temps et la position,
   jamais le monde ni la mémoire. La tension est réelle sans que l'échec soit punitif.
6. **La contrainte des deux mains** au lieu d'un inventaire : chaque objet ramassé est un
   renoncement, et l'entraide devient physique (se passer un objet, porter à deux).

---

## 20. Différenciation vis-à-vis des inspirations

On nous rapprochera de la famille des jeux de survie atmosphérique 2D à écosystème simulé,
et en particulier de *Rain World*, dont les points communs de surface sont réels : petite
créature vulnérable, écosystème autonome, salles en écrans fixes, danger cyclique,
narration muette. Autant l'assumer clairement en interne et travailler la divergence de
façon méthodique.

**Divergences structurelles, décidées et non négociables :**

| Axe | Notre choix |
|---|---|
| Rapport aux créatures | l'apprivoisement est la mécanique **centrale**, pas une exception ; il concerne presque tout le bestiaire |
| Mémoire | les créatures gardent une relation **par joueur**, persistante à travers les cycles et les sessions |
| Coopération | conçue dès le premier jour comme architecture autoritaire, pas ajoutée après |
| Danger cyclique | il n'inonde ni ne détruit ; il efface l'image et emporte les exposés, sans toucher au monde |
| Refuge | inviolable par principe, et les compagnons restent dehors sans rien perdre |
| Manipulation | deux mains dédiées, avec objets encombrants à deux mains et échanges entre joueurs |
| Univers | complexe hydraulique et industriel, végétal et humide, pas un réseau urbain vertical |
| Progression | connaissance, relations et état du monde ; aucune capacité déblocable |

**Règles d'auto-contrôle à appliquer à chaque asset et à chaque salle :**
1. aucune silhouette de créature ne doit être reconnaissable comme provenant d'un autre jeu ;
2. aucun nom d'espèce, de région, d'objet ou de mécanique repris ou traduit ;
3. aucune palette copiée : les nôtres sont fixées et versionnées ;
4. aucune composition de salle reproduite ;
5. **aucun prompt de génération ne doit contenir le nom d'un jeu, d'un studio ou d'un
   artiste** (voir `PROMPTS_ASSETS.md` § 0) ;
6. en cas de doute sur un élément, il est modifié — pas discuté.

---

## 21. Les dix risques principaux

Classés par produit *probabilité × impact*.

| # | Risque | Impact | Signal d'alerte précoce | Mitigation décidée |
|---|---|---|---|---|
| 1 | **Abandon par épuisement** (projet solo, ampleur d'un studio) | fatal | plus de deux semaines sans commit | tranche verticale jouable le plus tôt possible ; chaque prototype est jouable seul |
| 2 | **Le service de sessions en ligne** (découverte, relais, NAT, coût, maintenance) | très élevé | on commence à écrire du serveur avant que le LAN soit fiable | v1 = solo + réseau local ; `SessionDiscoveryProvider` abstrait dès le début ; en ligne reporté après la tranche verticale |
| 3 | **Volume d'art** : monde semi-ouvert en pixel art riche, seul | très élevé | on redessine des sprites avant que les mécaniques soient validées | placeholders jusqu'à validation ; une seule région finalisée d'abord ; palettes figées |
| 4 | **Relations illisibles sans texte** : le joueur ne comprend pas pourquoi une bête réagit | élevé | un testeur ne sait pas dire si une créature l'aime | vocabulaire comportemental limité et répétitif ; mode debug affichant les valeurs ; test sur une personne extérieure dès le prototype D |
| 5 | **Coût de la simulation** : trop de créatures, trop de compagnons, trop de salles actives | élevé | chute de framerate dès trois compagnons | trois niveaux de simulation dès le départ ; budget d'entités actives mesuré et journalisé |
| 6 | **Compagnons bloqués** entre les salles — le bug qui casse l'attachement | élevé | un compagnon disparaît sans explication | trois méthodes de passage + détection de blocage + téléportation de secours contrainte ; test automatisé dédié |
| 7 | **Performance Android** insuffisante | élevé | moins de 45 fps sur un téléphone milieu de gamme avec deux compagnons | export Android testé dès le prototype H, pas à la fin ; profils graphiques réductibles |
| 8 | **Déplacement organique mais imprécis** : le semi-procédural rend les commandes floues | moyen | on rate des sauts qu'on croyait réussis | séparation stricte gameplay / visuel ; collision plus simple que la silhouette ; pas de physique articulée dans le contrôleur |
| 9 | **Sauvegarde corrompue ou trop grosse** | moyen | fichier au-delà de quelques mégaoctets, temps de sauvegarde perceptible | écriture transactionnelle + 3 secours ; créatures sans relation représentées par population abstraite ; test de migration à chaque changement de format |
| 10 | **Ressemblance perçue** avec une inspiration connue | moyen | un retour extérieur cite spontanément un autre jeu | règles d'auto-contrôle § 20 appliquées à chaque lot |

Pour chaque système livré, les documents de lot préciseront systématiquement : version
idéale, version minimale, risques, critères de test, et ce qui peut être supprimé.

---

## 22. Décisions restant réellement à prendre (point 25)

### Bloquantes — nécessaires avant la Phase 2

| # | Décision | Ma recommandation | Pourquoi |
|---|---|---|---|
| D1 | Titre | garder `Bief` provisoirement | rien n'en dépend techniquement ; décision réversible à tout moment |
| D2 | Version de Godot à figer | **4.7.1-stable** | testée en headless ce jour ; contient un nœud `VirtualJoystick` intégré, directement utile aux contrôles tactiles Android exigés au § 1 du cahier des charges. Repli conservateur : 4.6.3 |
| D3 | Langue des identifiants de code | **anglais** pour le code et les noms de fichiers, **français** pour les commentaires, la documentation et les commits | compatibilité avec l'API Godot, avec les futures ressources externes, et avec une éventuelle contribution ; le confort de lecture reste en français |
| D4 | Nom et visibilité du dépôt | public | me permet de le cloner et de travailler sur l'état réel du projet à chaque session |
| D5 | Licence | code sous MIT, assets sous licence propriétaire « tous droits réservés » | classique pour un jeu : le code peut servir à d'autres, l'univers reste à toi |
| D6 | Framework de test | **exécuteur maison minimal** (≈ 150 lignes) plutôt que GUT | § 37 demande d'éviter les dépendances inutiles ; l'exécution headless de scripts est vérifiée |
| D7 | Format de sauvegarde | **JSON** en v1 | lisible, diffable dans Git, migrable ; passage à un format binaire seulement si la taille devient un problème mesuré |

### Importantes — à trancher pendant les prototypes

| # | Décision | Quand | Comment on tranchera |
|---|---|---|---|
| D8 | Résolution interne : 480×270 ou 384×216 | prototype A | à l'œil, avec le personnage réel dans une salle réelle |
| D9 | Mode d'étirement : `expand` ou `keep` | prototype A | mesurer l'avantage de champ visible réel entre 16:9 et 20:9 |
| D10 | Hauteur du personnage en pixels (18 / 20 / 24) | prototype A | lisibilité de la silhouette et coût d'animation |
| D11 | Durée du cycle par défaut | prototype C | ressenti : trop court = course, trop long = ennui |
| D12 | Quota alimentaire par joueur | prototype C | idem |
| D13 | Réserve d'air par défaut | prototype B | idem |
| D14 | Nombre maximum de compagnons actifs par joueur | prototype F | mesure de performance, pas préférence |
| D15 | Le premier lien est-il visible d'une manière ou d'une autre ? | prototype D | test sur une personne extérieure |

### Reportées — ne pas y penser maintenant

Technologie de relais et d'hébergement du service de sessions (D16), migration d'hôte
(D17), signature Android et publication (D18), traduction (D19), plateforme de
distribution (D20), musique définitive et compositeur éventuel (D21).
