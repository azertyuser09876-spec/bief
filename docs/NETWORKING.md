# BIEF — Architecture réseau

> Version 0.1 — 17/08/2026. Proposition de Phase 1.
> Transport : `ENetMultiplayerPeer` (Godot 4.7.1). Modèle : **hôte autoritaire**.
> Statut de vérification : connexion hôte/client et RPC bidirectionnels **testés** entre
> deux processus Godot headless le 17/08/2026. Le reste de ce document est une conception,
> pas un résultat.

---

## 1. Modèle

Le solo **est** une session multijoueur à un participant, hébergée localement. Il n'existe
aucun chemin de code séparé. Cela coûte un peu au début et évite la réécriture complète du
jeu au moment d'ajouter la coopération — le piège classique de ce type de projet.

### 1.1 Ce que l'hôte possède, seul

Monde, graphe, chargement des salles, horloge du cycle, table de propagation du Noir,
exposition des joueurs, créatures, IA, navigation, relations, apprivoisement, attribution du
premier lien, objets, nourriture, dégâts, morts, réapparitions, transitions de salle,
événements narratifs, graine aléatoire, sauvegardes.

### 1.2 Ce que le client envoie

Ses entrées, ses demandes d'interaction, ses demandes de prise ou de lancer d'objet, ses
intentions de déplacement, ses signaux destinés aux créatures. **Des demandes, jamais des
faits.**

### 1.3 Ce qu'un client ne peut jamais décider seul

Qu'une créature est apprivoisée, qu'un objet existe, qu'un joueur a subi des dégâts, qu'un
quota est atteint, qu'une sauvegarde est valide, qu'un nouveau cycle commence, qu'il est
mort ou vivant.

**Règle d'implémentation :** toute RPC entrante sur l'hôte commence par valider
`multiplayer.get_remote_sender_id()`, vérifier que ce joueur existe dans la session, qu'il
est vivant, qu'il est dans la salle concernée, et que l'action est physiquement possible.
Une RPC qui ne fait pas ces quatre vérifications est un bug de sécurité, même en LAN.

---

## 2. Ce qui est synchronisé, et à quelle fréquence

| Donnée | Sens | Fréquence | Fiabilité |
|---|---|---|---|
| Entrées du joueur | client → hôte | 30 Hz | non fiable, horodatée |
| État du joueur (position, vélocité, orientation, locomotion, état aquatique, mains, interaction) | hôte → tous | 20 Hz | non fiable, snapshot |
| Créatures de la salle active | hôte → concernés | 10 Hz | non fiable, snapshot |
| Objets au sol | hôte → concernés | événementiel | fiable |
| Changement de salle | hôte → tous | événementiel | fiable |
| Table de propagation du Noir | hôte → tous | **une fois par cycle** | fiable |
| Phase du cycle | hôte → tous | événementiel | fiable |
| Relation modifiée | hôte → joueur concerné | événementiel | fiable |
| Premier lien établi ou transféré | hôte → tous | événementiel | fiable |
| Mort, spectateur, réapparition | hôte → tous | événementiel | fiable |
| Sauvegarde validée | hôte → tous | événementiel | fiable |
| Instantané complet du monde | hôte → un client | à la connexion et à la reconnexion | fiable |

### 2.1 Ce qui n'est jamais synchronisé

Les articulations du `VisualRig`, la courbure du corps, le mouvement de la queue,
l'orientation de la tête, les pattes sur le terrain, les particules, les décors animés,
les sons locaux, les effets du Noir côté client. **Chaque client reconstruit ces couches
localement** à partir des quelques paramètres d'animation reçus. C'est explicitement exigé
au § 4 du cahier des charges et c'est ce qui rend la bande passante tenable.

### 2.2 Portée

Un joueur ne reçoit que ce qui concerne sa salle et les salles adjacentes. Un spectateur
reçoit la salle qu'il regarde. Aucun envoi global d'état de créature.

---

## 3. Fluidité

- **Interpolation** : tampon de 100 ms sur les entités distantes ; on affiche le passé
  interpolé plutôt que le présent extrapolé.
- **Prédiction locale limitée** : uniquement sur son propre déplacement, avec réconciliation
  douce. Si l'écart avec l'hôte dépasse un seuil, correction progressive sur quelques
  images ; au-delà d'un second seuil, replacement sec.
- **Pas de prédiction sur les créatures.** Une créature qui « saute » parce qu'on l'a mal
  prédite détruit l'attachement, alors qu'un léger retard ne se remarque pas.
- **Perte de paquets** : les snapshots sont non fiables et complets ; on ne reconstruit
  jamais un état à partir de deltas dont on aurait pu perdre un maillon.

---

## 4. Sessions

### 4.1 Cycle de vie

```
créer → (privée : générer un code | publique : publier) → ouverte
      → joueurs rejoignent / partent → hôte quitte → fermer (sauvegarde propre)
```

### 4.2 Codes privés

Cinq caractères, insensibles à la casse, alphabet `346789ABCDEFGHJKMNPQRTUVWXY`
(27 caractères, ni O/0, ni I/1/L, ni S/5, ni Z/2 — les confusions classiques à l'oral et à
l'écrit). Exemple : `7K2MX`. Espace de 27⁵ ≈ 14,3 millions de combinaisons, suffisant pour
des sessions éphémères.

Le code est unique parmi les sessions actives, expire à la fermeture de la session, sert
uniquement à retrouver une session, n'apparaît jamais dans la liste publique, et **n'est
pas un dispositif de sécurité**. Il faut le traiter comme un numéro de table de
restaurant, pas comme un mot de passe.

### 4.3 L'interface abstraite

```gdscript
class_name SessionDiscoveryProvider extends RefCounted

func create_private(info: SessionInfo) -> String        # renvoie le code
func create_public(info: SessionInfo) -> void
func resolve_code(code: String) -> SessionEndpoint      # code → point de connexion
func list_public(filter: SessionFilter) -> Array[SessionInfo]
func heartbeat(session_id: String) -> void
func remove(session_id: String) -> void
```

Trois implémentations prévues, dans cet ordre :

| Implémentation | Quand | Comment |
|---|---|---|
| `LocalLoopbackProvider` | tout de suite | tout en mémoire, pour le solo et les tests |
| `LanBroadcastProvider` | prototype E | diffusion UDP sur le réseau local, les codes se résolvent sans serveur |
| `RemoteServiceProvider` | **après la tranche verticale** | service HTTP + relais, technologie non décidée (D16) |

**Rien dans le gameplay ne connaît l'implémentation utilisée.** C'est la seule protection
contre le risque n° 2 : si le service en ligne n'est jamais construit, le jeu existe quand
même.

**GitHub Actions n'héberge rien.** Ce n'est ni un serveur de jeu, ni un service de
découverte, ni un relais. Uniquement de la validation et des exports.

### 4.4 Liste publique

Affiche : nom de la session, joueurs connectés, capacité de sécurité, phase du cycle,
progression générale, région réseau approximative, latence estimée, possibilité de
rejoindre en cours de cycle, version du jeu, présence de modifications.
**Aucune adresse IP n'est jamais affichée ni saisie par un joueur, nulle part.**

### 4.5 Capacité

Aucune limite basse codée en dur. La capacité de sécurité est **calculée** au démarrage à
partir du processeur, de la mémoire et de la plateforme de l'hôte, puis ajustable par lui,
et réévaluée en continu selon le nombre de salles actives, de créatures et de compagnons.
L'hôte peut refuser une connexion qui menacerait la stabilité, avec un message
compréhensible — jamais un échec silencieux.

---

## 5. Déconnexion et reconnexion

Chaque joueur possède un `player_id` **stable**, généré à la première partie et conservé
localement. Il ne dépend ni de l'identifiant réseau ENet, ni de l'ordre de connexion.

À la reconnexion, l'hôte : vérifie l'identité de session, renvoie un instantané complet,
restaure les relations de toutes les créatures avec ce joueur, conserve les premiers liens,
place le joueur à une position sûre, et **ne duplique aucun objet** — les objets qu'il
tenait ont été traités au moment de sa déconnexion selon une règle unique et testée.

Si l'hôte quitte, la v1 met fin à la session après une tentative de sauvegarde propre de
l'état validé. **La migration d'hôte est explicitement hors périmètre** et ne doit
compliquer aucune décision actuelle.

---

## 6. Robustesse

| Menace | Réponse |
|---|---|
| RPC forgée | validation systématique de l'émetteur, de son état et de la faisabilité |
| Inondation de RPC | limitation par joueur et par type, avec journalisation |
| Objet dupliqué | l'hôte est seul créateur d'objets ; identifiants uniques ; test automatisé dédié |
| Client hors salle | toute action est rejetée si le joueur n'est pas dans la salle concernée |
| Version différente | comparaison de version à la connexion, refus explicite et lisible |
| Sauvegarde falsifiée | seule celle de l'hôte fait foi |

---

## 7. Plan de test réseau

Ces tests tournent en headless, avec deux processus Godot ou plus sur la même machine.

| Test | Ce qu'il vérifie |
|---|---|
| connexion et RPC | ✔ **vérifié le 17/08/2026** |
| latence artificielle 100 / 250 ms | l'interpolation tient, aucun téléport visible dans les données |
| perte de paquets 2 % / 10 % | aucune désynchronisation permanente |
| déconnexion brutale de l'hôte | la session se ferme proprement, la sauvegarde est valide |
| déconnexion brutale d'un client | ses objets ne sont ni dupliqués ni perdus |
| reconnexion | relations et premier lien intacts, position sûre |
| joueur rejoignant en cours de cycle | reçoit un instantané cohérent, ne casse pas le quota |
| joueurs dans des salles différentes | chacun ne reçoit que sa portée |
| plusieurs compagnons synchronisés | budget réseau tenu, aucun compagnon perdu |
| Noir synchronisé | tous les clients emportent les mêmes joueurs, au même moment logique |
| quota avec un nombre variable de joueurs | aucune hypothèse sur le nombre de participants |

**Aucun résultat de test ne sera rapporté sans avoir été réellement exécuté.**
La formulation utilisée sera « Test exécuté » et suivie de la sortie brute.
