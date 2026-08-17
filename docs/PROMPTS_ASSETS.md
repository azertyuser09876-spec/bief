# [NOM_DU_JEU] — Bibliothèque de prompts pour la production d'assets

Document de travail — version 1, 17/08/2026.
À placer dans `docs/PROMPTS_ASSETS.md`. Il complète `docs/DESIGN.md` (Phase 1).

---

## 0. Sept règles avant d'écrire un seul prompt

1. **Ne jamais nommer un jeu, un studio, un artiste vivant, un film ou un personnage
   existant dans un prompt.** Le cahier des charges interdit toute reprise reconnaissable.
   Décris des *attributs* (anatomie, matière, lumière, posture), jamais des *références*.
2. **Copilot ne produit pas de pixel art exploitable directement.** Les modèles d'image
   génèrent du « faux pixel art » : grille irrégulière, anti-aliasing, centaines de couleurs,
   taille de pixel qui varie dans la même image. Un sprite doit être aligné sur une grille
   exacte et limité à une palette. Donc : **Copilot = concept art, moodboard, référence de
   matière et de lumière. Le sprite final se fait dans Aseprite / LibreSprite.**
3. **Pas de prompt négatif.** Copilot ne gère pas les « negative prompts » comme Stable
   Diffusion. Formule en positif : écris « fond uni gris moyen » plutôt que « sans fond ».
4. **Un sujet par image.** Les planches multi-sujets (turnaround, feuille d'expressions)
   sortent incohérentes : génère chaque pose séparément, puis assemble.
5. **Vérifie les droits avant toute publication.** Les images Copilot sont soumises aux
   conditions Microsoft (usage commercial, provenance C2PA intégrée) et l'audio généré est
   soumis aux conditions de la plateforme utilisée (le plan gratuit de Suno, par exemple, est
   historiquement limité à l'usage personnel et le téléchargement y est restreint depuis 2026).
   Ces conditions changent souvent : relis-les le jour où tu publies, pas aujourd'hui.
6. **Trace tout.** Un tableau `docs/art/TRACABILITE.md` avec : fichier final, outil, date,
   prompt exact, niveau de retouche manuelle. Sans ça, tu ne pourras plus prouver l'origine
   de tes assets dans deux ans.
7. **Les concepts ne vont pas dans `assets/`.** Range-les dans `docs/art/concepts/`.
   `assets/` ne contient que ce qui est réellement chargé par le jeu.

---

## 1. Bloc de style maître

À **coller en tête de chaque prompt visuel**, en remplaçant la ligne de palette.

```
Concept art pour un jeu vidéo 2D indépendant, vue de côté strictement orthographique,
sans perspective, sans profondeur de champ. Univers : immense complexe industriel
abandonné depuis très longtemps, repris par la végétation, humide, silencieux, sans
aucun être humain. Ambiance mélancolique, vivante, organique. Éclairage doux et naturel
venant d'ouvertures hautes, rayons diffus dans la poussière et l'humidité.
Palette limitée à ces huit couleurs dominantes : #0d1418 #16242b #274449 #3d6b63
#6ea678 #a8cf8e #d9e6c3 #e8a35a. Aplats nets, silhouettes très lisibles, contours
propres, image plate sans flou artistique. Aucun texte, aucun logo, aucune signature,
aucune interface, aucun filigrane. Fond uni gris moyen neutre.
```

Palettes des cinq régions (fichiers `.gpl` et `.png` fournis dans le kit placeholder) :

| Région | Couleurs à coller |
|---|---|
| 01 — Stations de pompage | `#0d1418 #16242b #274449 #3d6b63 #6ea678 #a8cf8e #d9e6c3 #e8a35a` |
| 02 — Galeries sèches | `#120f0e #241c19 #3d2c25 #5c4335 #8a6647 #b98f5e #d9bd8c #79b0a1` |
| 03 — Bassins profonds | `#04080f #0a1626 #123354 #1d5c7e #2f93a8 #6fd0c4 #c2f0e6 #f2e2a3` |
| 04 — Salles de contrôle | `#0f0d14 #1c1826 #332a44 #4f4166 #7b6b96 #a99cc4 #ded6ef #ff8f4d` |
| 05 — Serres effondrées | `#0b120c #17251a #2b4430 #436b41 #6ba055 #9ecc6b #d7ea9f #e0607a` |

> Si un résultat déçoit, retraduis le prompt en anglais : les modèles d'image suivent
> souvent mieux le vocabulaire d'art en anglais. Le contenu reste identique.

---

## 2. Protagoniste

### 2.1 — Fiche de personnage (image de référence principale)

```
[BLOC DE STYLE — palette région 01]
Sujet : une petite créature fictive originale, reptile amphibien quadrupède, de la taille
d'un chat. Corps allongé et souple, peau lisse et humide légèrement translucide sur le
ventre, dos vert-gris avec de fines rainures, ventre pâle. Quatre pattes courtes et
préhensiles à quatre doigts palmés capables de saisir des objets. Queue épaisse à la base
et aplatie à l'extrémité, comme une rame. Tête large et basse, museau court et arrondi,
grands yeux ronds placés haut et vers l'avant, deux petites fentes branchiales derrière
la mâchoire, courte crête de peau souple le long de la colonne. Aucune écaille dure,
aucune corne, aucune arme. Expression curieuse et vulnérable, ni mignonne ni monstrueuse.
Posture : debout de profil, quatre pattes au sol, tête légèrement tournée vers le
spectateur. Format paysage.
```

**À produire ensuite en réutilisant la même conversation** (Copilot garde le contexte,
enchaîne avec « garde exactement la même créature, change seulement la pose ») :

- `pose de course, corps étiré, deux pattes en l'air`
- `pose de reptation, corps aplati au sol, pattes écartées`
- `pose de nage, corps ondulé, queue courbée, pattes repliées`
- `pose de peur, corps ramassé, crête dressée, queue basse`
- `pose de transport, dressée sur les pattes arrière, un fruit rond tenu à deux pattes avant`
- `vue de face, symétrique, pour vérifier la largeur`
- `gros plan de la tête, quatre expressions séparées : calme, curieuse, effrayée, endormie`

### 2.2 — Que faire du résultat

1. Recadre la créature sur fond transparent (Aseprite, `Magic Wand` + `Delete`).
2. `Sprite > Sprite Size`, interpolation **Nearest**, hauteur cible **≈ 20 px**
   (le personnage doit tenir dans une salle de 480×270 en occupant ~7 % de la hauteur).
3. `Sprite > Color Mode > Indexed`, charge `palettes/region_01_....gpl`.
4. Repasse **chaque pixel de la silhouette à la main.** C'est inévitable et c'est là que
   naît l'identité du jeu. Le concept ne sert qu'à fixer l'anatomie et les proportions.
5. Vérifie la lisibilité : le sprite doit rester identifiable en noir pur sur fond blanc.

Raccourci facultatif si tu as ImageMagick :

```
magick concept.png -filter point -resize 32x32 -dither None \
  -remap palettes/region_01_stations_de_pompage.png sprite_base.png
```

---

## 3. Créatures

Même bloc de style, un prompt par espèce. Décris **la niche écologique en même temps que
l'anatomie** : ça évite les créatures génériques et ça alimente directement la fiche
`data/creatures/*.tres`.

### 3.1 — Petite créature apprivoisable (sentinelle)

```
[BLOC DE STYLE — palette région 05]
Sujet : petite créature fictive originale de la taille d'un moineau, hybride entre un
amphibien et un insecte. Corps rond couvert d'un duvet court jaune-ocre, six pattes fines,
deux grands yeux latéraux occupant un tiers de la tête, longues antennes souples terminées
par une pastille sensible. Pas d'ailes. Vit dans les fissures des murs et se nourrit de
mousses. Comportement de guetteur : se dresse sur les pattes arrière au moindre bruit.
Posture : dressée en alerte, antennes tendues vers le haut. Format carré.
```

### 3.2 — Créature aquatique apprivoisable (guide)

```
[BLOC DE STYLE — palette région 03]
Sujet : créature fictive originale strictement aquatique, longue d'un bras. Corps fuselé
segmenté en anneaux souples, peau bleu profond marquée de taches phosphorescentes cyan qui
s'allument par vagues. Nageoires latérales larges et translucides, queue en éventail
vertical, tête sans mâchoire visible avec une bouche circulaire filtrante. Yeux minuscules,
sens principalement vibratoire. Nage en spirale lente. Posture : de profil, corps
légèrement ondulé, en train d'accompagner quelque chose. Format paysage.
```

### 3.3 — Petit prédateur

```
[BLOC DE STYLE — palette région 02]
Sujet : prédateur fictif original de la taille d'un renard, bas sur pattes. Corps sec et
nerveux, peau plissée brun-rouge tendue sur les côtes, quatre longues pattes articulées
haut, cou court et puissant, crâne triangulaire aplati, mâchoire garnie de dents fines et
serrées, deux petits yeux enfoncés. Longue queue rigide servant de balancier. Chasse à
l'affût dans les conduits secs. Posture : accroupi, prêt à bondir, tête basse. Format paysage.
```

### 3.4 — Grand prédateur rare

```
[BLOC DE STYLE — palette région 02]
Sujet : très grand prédateur fictif original, six fois la taille d'un homme, occupant toute
la hauteur d'une salle industrielle. Corps massif et lent, carapace de plaques épaisses
recouvertes de mousse et de concrétions minérales, comme s'il faisait partie du bâtiment.
Quatre membres colonnaires terminés par des griffes plates, tête minuscule par rapport au
corps, enfoncée entre les épaules, sans yeux visibles, orientée par de larges fosses
sensorielles. Se déplace rarement. Posture : de profil, immobile, tête inclinée vers le sol.
Format paysage, la créature doit paraître écrasante.
```

### 3.5 — Créature volante observatrice

```
[BLOC DE STYLE — palette région 04]
Sujet : petite créature fictive originale volante, envergure d'un avant-bras. Corps très
léger, membrane tendue entre quatre bras allongés comme un cerf-volant vivant, sans plumes,
peau violet pâle veinée. Tête réduite à un bulbe portant un unique grand œil sombre.
Se déplace par planés silencieux entre les poutres, se suspend la tête en bas pour dormir.
Posture : en vol plané, membranes tendues, vue de profil. Format paysage.
```

---

## 4. Key art de région (référence de décor)

Un prompt par région. **Ne sers-t'en jamais comme fond de jeu directement** : c'est une
image de référence dont tu extrais la lumière, les matières et la composition, puis tu
construis la salle en tuiles.

```
[BLOC DE STYLE — palette de la région concernée]
Sujet : grande salle industrielle abandonnée vue de côté, comme une coupe d'architecture.
Éléments : [VOIR TABLEAU]. La végétation pousse dans les fissures et le long des
conduites. L'eau stagne en bas. Aucune créature, aucun personnage. Composition avec un
plan lointain sombre, un plan intermédiaire structurel et un premier plan de silhouettes
noires. Format paysage large 16:9.
```

| Région | À mettre dans `[VOIR TABLEAU]` | Moment mémorable visé |
|---|---|---|
| 01 Stations de pompage | quatre énormes pompes verticales rouillées, tuyauterie horizontale, passerelles en caillebotis, bassin de décantation en contrebas | une pompe redémarre seule et fait vibrer l'eau |
| 02 Galeries sèches | tunnel technique effondré, gaines électriques pendantes, poussière, éboulis, lucarnes cassées au plafond | un rayon de lumière traverse la poussière |
| 03 Bassins profonds | réservoir immergé aux trois quarts, échelles disparaissant sous l'eau, végétation aquatique dense, lumière filtrée bleue venant de la surface | la surface vue depuis le fond |
| 04 Salles de contrôle | mur de pupitres et d'écrans éteints, sièges renversés, câblage arraché, une seule diode encore allumée | la diode qui clignote encore |
| 05 Serres effondrées | verrière géante effondrée, végétation qui a traversé le verre, structures métalliques envahies, forte lumière naturelle verte | la végétation qui sort par le toit |

---

## 5. Matières et tuiles

Les tuiles se dessinent à la main, mais une planche de matières aide énormément.

```
[BLOC DE STYLE — palette de la région]
Sujet : planche d'étude de matières, quatre carrés séparés alignés horizontalement sur
fond gris uni : 1. tôle d'acier rivetée fortement rouillée, 2. béton coulé humide taché de
traînées vertes, 3. caillebotis métallique vu de face, 4. mousse épaisse et lichen
recouvrant du métal. Chaque carré rempli à bord perdu, éclairage frontal identique,
aucune ombre portée, aucune étiquette, aucun texte. Format paysage.
```

Utilisation : tu prélèves 3 à 4 couleurs par matière avec la pipette et tu dessines la
tuile 16×16 à la main. Une tuile de 16×16 ne contient que 256 pixels : aucune IA ne fera
mieux que toi à cette échelle.

---

## 6. Objets, nourriture, interface

```
[BLOC DE STYLE — palette région 05]
Sujet : un seul objet isolé au centre, sur fond gris uni, éclairage frontal doux,
vue de trois quarts légèrement de côté. Objet : [UN SEUL ÉLÉMENT CI-DESSOUS].
Format carré.
```

Un passage par élément :
`fruit charnu rond à peau ridée poussant sur une conduite` ·
`grappe de champignons pâles bioluminescents` ·
`œuf coriace tacheté posé dans un nid de fibres` ·
`galet lisse de rivière` ·
`vieux boulon industriel percé qui siffle dans le vent` ·
`sac de graines odorantes crevé` ·
`plaque d'identification métallique gravée illisible et corrodée` ·
`éclat de verre épais enroulé dans des fibres végétales`

**Interface** : ne la génère pas par IA. Elle doit être diégétique, minuscule et cohérente
avec les sprites — dessine directement les 8 icônes de 16×16 fournies dans le kit.

---

## 7. Le Noir

Le plus difficile à obtenir : les modèles veulent en faire un monstre. Insiste sur
l'absence de forme.

```
Illustration abstraite pour un jeu vidéo 2D. Une salle industrielle envahie de végétation,
vue de côté, dont la moitié droite est en train de disparaître : les couleurs se vident
vers le gris puis vers le noir absolu, les contours se dissolvent, des fragments entiers de
l'image manquent comme des morceaux découpés, le noir n'a aucun contour net, aucun visage,
aucune silhouette, aucune créature, aucun œil, aucune fumée, aucune flamme. Ce n'est pas
une entité, c'est une absence d'image. Palette : #0b120c #17251a #2b4430 #436b41 #6ba055
à gauche, dégradé vers le noir pur à droite. Aucun texte. Format paysage large 16:9.
```

Décline en quatre étapes en enchaînant dans la même conversation : `10 % de la salle
absorbée`, puis `40 %`, puis `75 %`, puis `95 %, il ne reste qu'un éclat de couleur`.
Ces quatre images servent de référence pour le shader, pas d'assets.

---

## 8. Visions d'hibernation

Quatre vignettes courtes, style volontairement différent du jeu (plus flou, plus fragmentaire).

```
Vignette de souvenir fragmentaire pour un jeu vidéo, image très sombre et granuleuse,
comme une mémoire abîmée, contraste fort, silhouettes sans détail, palette réduite à
quatre couleurs froides. Sujet : [UN SEUL ÉLÉMENT]. Aucun texte, aucun visage lisible.
Format paysage 16:9.
```

- `le complexe industriel intact et en fonctionnement, vu de très loin, éclairé`
- `une silhouette humaine de dos devant un pupitre de contrôle, floue, à peine suggérée`
- `un bassin parfaitement propre rempli d'eau claire, avant l'abandon`
- `une immense forme noire sans contour au-dessus des toits, la première venue du Noir`

---

## 9. Habillage du dépôt et des boutiques

| Besoin | Format exact | Notes |
|---|---|---|
| Bannière README GitHub | 1280×640 | key art région 01 recadré + titre ajouté **par toi**, pas par l'IA |
| Icône Android | 432×432, sujet dans un cercle de 288 px au centre | zone de sécurité obligatoire pour les icônes adaptatives |
| Icône Windows | 256×256 `.ico` | dérivée de la même image |
| Capture d'écran boutique | 1920×1080 | vraie capture du jeu, jamais une illustration |

**Le titre et les textes se composent toujours dans un éditeur d'image.** Les modèles
d'image écrivent encore mal, et un titre déformé sur une bannière fait immédiatement
« projet bâclé ».

---

## 10. Musique et ambiances

### 10.1 — Outils

| Besoin | Outil conseillé | Remarque |
|---|---|---|
| Ambiances longues, nappes | Suno ou Udio | Suno est/a été accessible via une extension Copilot ; vérifie que c'est toujours le cas dans ton Copilot. **Le plan gratuit est en principe réservé à l'usage personnel** : à ne pas utiliser tel quel dans un jeu distribué. |
| Bruitages courts | **jsfxr / Bfxr / ChipTone** (gratuits, navigateur) | Les générateurs de musique IA sont mauvais sur les sons de moins d'une seconde. Ces outils-là sont faits pour ça. |
| Bruitages « organiques » (cris, éclaboussures) | banques CC0 (Freesound filtré CC0) ou enregistrement au téléphone | Un cri de créature convaincant se fabrique très bien en ralentissant un son réel. |
| Base de travail immédiate | `_scripts/gen_audio.py` du kit fourni | 16 SFX + 5 ambiances déjà générés, paramètres modifiables. |

### 10.2 — Structure d'un prompt Suno / Udio

Toujours : **style d'abord, instrumentation ensuite, ce qu'on ne veut pas exprimé en
positif, et `[Instrumental]`** (sinon tu récupères du chant).

```
Style : dark ambient, drone industriel, musique concrète, texture de field recording.
Instrumental uniquement, aucune voix, aucune batterie, aucune percussion rythmée,
aucune mélodie identifiable. Nappe très lente en évolution continue, bourdon métallique
grave, résonances lointaines de tuyaux, gouttes d'eau éparses, souffle d'air dans des
conduits. 55 BPM, tonalité mineure, dynamique très faible et constante, sans montée,
sans final. Doit pouvoir tourner en boucle sans qu'on remarque le point de reprise.
Durée cible 2 minutes. [Instrumental]
```

Les cinq variantes à produire :

| Fichier visé | Ce qui change dans le prompt |
|---|---|
| `amb_complexe_industriel_loop` | le prompt ci-dessus tel quel |
| `amb_sous_leau_loop` | « tout est filtré comme entendu sous l'eau, aigus absents, bourdon très grave, bulles rares, sensation de pression et d'enfermement » |
| `mus_refuge_loop` | « chaleur, sécurité, respiration lente ; nappe consonante douce, une seule note tenue qui respire, quelques harmoniques ; réconfortant sans être sentimental » |
| `amb_approche_du_noir` | « tension qui monte lentement sur 90 secondes, la texture se vide progressivement de ses harmoniques aigus, il ne reste qu'une pulsation grave ; pas de final, ça s'arrête net » |
| `mus_hibernation` | « miniature de 40 secondes, mélancolique et apaisée, trois ou quatre notes seulement, beaucoup de silence, réverbération longue » |

### 10.3 — Après génération

1. Export en WAV si ton offre le permet, sinon MP3 de meilleure qualité disponible.
2. Dans Audacity : couper au silence, normaliser à **−16 LUFS** environ pour les ambiances
   (elles doivent rester très en dessous des SFX), **−12 dB de crête** pour les SFX.
3. Rendre bouclable : dupliquer la piste, la décaler de 2 s, fondu croisé, couper la queue.
4. Exporter en **OGG Vorbis qualité 5** pour la musique, **WAV 16 bits mono** pour les SFX.
5. Dans Godot, cocher `Loop` à l'import des `.ogg` bouclés uniquement.

### 10.4 — Prompts de bruitages (jsfxr / ChipTone, en réglages plutôt qu'en texte)

| Son | Réglage de départ |
|---|---|
| Saut | forme sinus, sweep montant 220 → 560 Hz, attaque 4 ms, durée 160 ms |
| Atterrissage | bruit filtré passe-bas 900 Hz + sinus 80 Hz, durée 220 ms |
| Ramasser un objet | deux sinus 880 + 1320 Hz, durée 180 ms |
| Entrée dans l'eau | bruit filtré + sweep descendant 420 → 120 Hz, durée 500 ms |
| Alerte de manque d'air | trois impulsions à 520 Hz espacées de 280 ms, avec réverbération |
| Avertissement du Noir | sweep descendant 90 → 38 Hz sur 2 s, attaque très lente |

Ces réglages sont exactement ceux du script `gen_audio.py` : tu peux partir des fichiers
générés et les retoucher plutôt que repartir de zéro.

---

## 11. Convention de nommage

```
assets/sprites/player/spr_player_<anim>.png
assets/sprites/creatures/spr_<species_id>_<anim>.png
assets/tilesets/tile_<region_id>_<materiau>.png
assets/ui/ui_<fonction>_<taille>.png
assets/audio/sfx/sfx_<categorie>_<nom>[_<variante>].wav
assets/audio/music/amb_<lieu>_loop.ogg   |   mus_<moment>.ogg
docs/art/concepts/concept_<sujet>_<AAAAMMJJ>.png
```

Règles : minuscules, `snake_case`, pas d'accent, pas d'espace, pas de numéro de version
dans le nom (c'est le rôle de Git).

---

## 12. Fiche de traçabilité (`docs/art/TRACABILITE.md`)

| Fichier final | Outil | Date | Prompt (résumé ou lien) | Retouche manuelle | Statut droits |
|---|---|---|---|---|---|
| `spr_player_idle.png` | Copilot → Aseprite | | fiche personnage 2.1 | intégrale (repixelisé) | à vérifier |
| `amb_refuge_loop.ogg` | script `gen_audio.py` | 17/08/2026 | — | paramètres | libre (code du projet) |

À remplir **au moment de la création**, jamais après.

---

## 13. Ordre de production conseillé

1. Tant que les Prototypes A à F ne sont pas validés : **kit placeholder uniquement**.
   Le cahier des charges l'impose (§29) et c'est le bon appel.
2. Après validation du déplacement (A) et de l'eau (B) : fiche du protagoniste (§2)
   et repixelisation du sprite joueur. C'est le seul asset qui mérite d'être fini tôt,
   parce qu'il est à l'écran en permanence.
3. Après la boucle solo (C) : la région 01 entière (tuiles + key art) en tranche verticale.
4. Ensuite seulement les autres créatures et régions.
5. La musique définitive **en dernier**, quand le rythme réel du cycle est connu :
   composer sur une boucle de jeu qui n'existe pas encore est le meilleur moyen de tout refaire.
