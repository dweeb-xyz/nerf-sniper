# Sniper S-3 : version à imprimer (Prusa MINI), 100 % vis imprimées

Un vrai blaster à élastiques, inspiré du dessin et de la version 3D. Il tire des fléchettes Nerf « Elite » standard.

**Aucune vis en métal, aucun écrou.** Il n'y a que **6 vis**, toutes imprimées, et les filetages (taraudages) sont imprimés directement dans les pièces. Des pions, des crochets et un rail font le reste. Même le tournevis est imprimé.

La crosse a des **caches interchangeables** et la poignée existe en **3 tailles rondes** : une seule vis à enlever pour changer l'un ou l'autre.

Il est en **deux étages** :

1. **Le noyau.** C'est le mécanisme, fin (20 mm d'épaisseur). On y trouve le canon, le piston avec sa poignée Y, les élastiques, la gâchette et le loquet.
2. **La coque.** Elle se visse par-dessus : la crosse et ses caches, le garde-main, le long canon et la lunette.

Le noyau a besoin de la coque : ce sont les vis de la coque qui servent d'axe à la gâchette et d'accroche aux élastiques.

![Vue de côté](sniper-cote.png)
![Vue 3/4](sniper-3-4.png)
![Où va chaque vis](vis-eclate.png)
![Le mécanisme, noyau ouvert](mecanisme.png)

**Comment il marche :**
- On tire le **Y** en arrière : les élastiques se tendent dans le noyau et un loquet bloque le piston.
- On met une fléchette par le bout du canon.
- On appuie sur la **gâchette** : le loquet descend, le piston part et pousse la fléchette. Pioum !

> **Prototype.** Tout a été vérifié sur ordinateur : maillages fermés, taille du plateau, aucune pièce ne se chevauche, les 6 vis entrent et tiennent dans leur filetage, découpe dans PrusaSlicer. Mais rien n'a encore été imprimé. **Commence par le test de filetage ci-dessous.**

---

## 1. D'abord : le test de filetage (20 minutes)

Imprime `ecrou_essai.stl` et **une** `vis_moyenne.stl`, avec le même filament et les mêmes réglages que le reste. Visse à la main.

| Résultat | Que faire |
|---|---|
| Ça tourne à la main, avec un tout petit jeu | Parfait, lance le reste |
| Ça force | Visse et dévisse 3 ou 4 fois pour roder. Si ça force encore : `JEU_FIL = 0.4` |
| Ça flotte ou ça saute | `JEU_FIL = 0.2` |

`JEU_FIL` se trouve dans `sniper_s3.scad`. Il change les trous taraudés, pas les vis. Si tu le changes, réexporte `ecrou_essai`, `droite`, `crosse_droite`, `garde_main_droite` et les caches **droits** (voir la fin).

## 2. Les fichiers à imprimer (dossier `stl/`)

| Fichier | Qté | Couleur conseillée | Temps environ |
|---|---|---|---|
| `gauche.stl` (noyau) | 1 | gris | 3 h 35 |
| `droite.stl` (noyau, taraudé) | 1 | gris | 3 h 35 |
| **Une poignée** `poignee_S`, `_M` ou `_L`, voir la partie 3 | 1 | au choix | 1 h 50 à 2 h 10 |
| `crosse_gauche.stl` | 1 | noir | 4 h 05 |
| `crosse_droite.stl` (taraudée) | 1 | noir | 4 h 05 |
| **Un style de caches** (gauche + droite), voir la partie 3 | 1 paire | au choix | 3 h 35 à 4 h 25 la paire |
| `garde_main_gauche.stl` | 1 | noir | 3 h 25 |
| `garde_main_droite.stl` (taraudé) | 1 | noir | 3 h 25 |
| `canon_long.stl` | 1 | noir | 2 h 40 |
| `lunette.stl` | 1 | noir | 2 h 50 |
| `monture.stl` | 1 | noir | 1 h 30 |
| **`plateau_vis.stl`** : les 6 vis (+ 1 rechange de chaque sorte), l'écrou d'essai et le tournevis | 1 | au choix | 1 h 25 |
| `piston.stl` (piston + poignée Y) | 1 | bleu | 27 min |
| `gachette.stl` | 1 | gris | 11 min |
| `loquet.stl` | 1 | au choix | 5 min |
| `ressort.stl` | 1 (+1 de rechange) | **PETG de préférence** | 5 min |
| `rouge_trou_pouce.stl`, `rouge_ecailles.stl` | 2 de chaque | rouge | 5 à 9 min pièce |
| `rouge_disque.stl` | 2 | rouge | 1 min pièce |
| `bouton.stl` | 6 | rouge | 3 min pièce |

Les vis existent aussi à l'unité, pour en réimprimer une : `vis_longue` (×5), `vis_moyenne` (×1), et `tournevis`.

Le dossier `ancienne_coque/` contient l'ancienne version à carrés bleus. Elle ne va **pas** avec ce noyau.

## 3. Les pièces interchangeables

### Les caches de crosse

| Style | Fichiers | Pièces de couleur à coller dessus |
|---|---|---|
| **rouge** : le look d'origine, crosse ouverte | `cache_rouge_gauche` + `cache_rouge_droite` | 2 `rouge_cadre`, 2 `rouge_talon` |
| **carrés** : les 3 □□□ du dessin, crosse fermée | `cache_carres_gauche` + `cache_carres_droite` | 6 `carre_crosse`, 2 `rouge_talon` |
| **nid** : nid d'abeille ajouré | `cache_nid_gauche` + `cache_nid_droite` | 2 `rouge_talon` |

![Cache rouge](cache-rouge.png)
![Cache carrés](cache-carres.png)
![Cache nid d'abeille](cache-nid.png)

**Changer de cache :**
1. Enlève la vis en bas de la crosse. C'est la seule.
2. Fais glisser chaque cache de 3 mm **vers le bas**, puis tire-le vers toi.
3. Pose le nouveau cache 3 mm trop bas, puis pousse-le **vers le haut** : ses crochets passent sous le bord de l'ouverture.
4. Quand les deux caches sont en place, remets la vis. Elle bloque les deux d'un coup.

Cette vis ferme aussi l'arrière de la crosse : ne joue pas sans les caches.

### La poignée ronde

![Les 3 tailles](poignees.png)

| Taille | Fichier | Grosseur au plus large (avant-arrière × côté) | Pour |
|---|---|---|---|
| **S** | `poignee_S` | 29 × 25 mm | petite main |
| **M** | `poignee_M` | 33 × 29 mm | main moyenne |
| **L** | `poignee_L` | 37 × 35 mm | grande main |

**Changer de poignée :**
1. Enlève la vis de la poignée.
2. Tire la poignée **vers le bas** : elle glisse sur l'âme du noyau.
3. Glisse la nouvelle **par le bas**, l'ouverture vers la gâchette, jusqu'à ce qu'elle touche le pontet.
4. Remets la vis.

Pour une taille sur mesure, change les nombres de `TAILLES` dans `sniper_s3.scad`. La poignée tient aussi les deux moitiés du noyau serrées : ne joue pas sans elle.


## 4. Réglages d'impression

- **PLA** pour tout, sauf le ressort en **PETG** si possible.
- Couches de **0,2 mm**, **3 périmètres**, remplissage 15 à 20 %, **aucun support**.
- **Bordure (brim) de 4 mm** pour `plateau_vis`, les deux moitiés du noyau, la poignée et le long canon.
- La poignée s'imprime **debout**, le fond sur le plateau.
- **Ne tourne pas les pièces** : elles sont déjà dans le bon sens.
  - Les **vis** sont **couchées** sur leur côté plat. Debout, elles casseraient entre deux couches.
  - La crosse, les caches et le garde-main ont leur **face extérieure sur le plateau**.
- N'utilise jamais la fonction **miroir** du slicer : le filetage serait à l'envers et rien ne se visserait.
- PrusaSlicer peut parler de « longs ponts » : c'est normal, ce sont les plafonds des logements.

## 5. Ce qu'il faut en plus

- **2 ou 3 élastiques de bureau** d'environ 6 à 7 cm.
- Des **fléchettes Nerf Elite**.
- Un peu de colle pour les pièces rouges, si elles ne tiennent pas seules.

Et c'est tout.

## 6. Les vis

| Vis | Où |
|---|---|
| `vis_longue` (27 mm) | l'**axe de la gâchette** |
| `vis_longue` | l'**accroche des élastiques**, en haut à l'avant |
| `vis_longue` | le **nez**, en bas à l'avant : elle serre le canon |
| `vis_longue` | l'**avant de la crosse**, au-dessus de la poignée |
| `vis_longue` | les **caches**, en bas de la crosse |
| `vis_moyenne` (19 mm) | la **poignée** |

- La tête est toujours à **gauche** et le filetage à **droite**.
- Pour démarrer une vis, tourne d'abord **à l'envers** jusqu'à sentir un petit « clac », puis visse. Le filet est bien en place.
- Serre **à deux doigts** avec le tournevis imprimé. Dès que la tête touche le fond, stop : c'est du plastique.

## 7. Montage

### A. Le noyau

Repère des pièces : voir **mecanisme.png**.

1. Pose le **noyau gauche** à plat, face intérieure vers le haut.
2. **Ressort** (vert) : dans son logement rectangulaire, devant la gâchette.
3. **Loquet** (orange) : dans sa glissière verticale, la dent en haut, sa pente tournée **vers l'avant**.
4. **Gâchette** (grise) : glisse son bras dans l'encoche du loquet, puis pose son trou en face du trou de l'axe. Son bras appuie sur le ressort.
5. **Élastiques** : passe 2 ou 3 élastiques dans le trou ovale du **piston**.
6. **Piston** : couche-le dans le canon, avec le Y qui sort par-dessus. Étire les élastiques jusqu'au trou d'accroche, tout devant. Tiens-les avec un crayon passé dans le trou.
7. Pose le **noyau droit** par-dessus.
8. Glisse la **poignée ronde** par le bas jusqu'au pontet : elle serre les deux moitiés. Puis mets la **vis_moyenne**.

### B. Le garde-main et le canon

9. Pose le **garde-main gauche** : ses plots ronds s'emboîtent dans les trous du noyau.
10. Pose la **bride du long canon** dans le demi-logement rond du nez.
11. Pose le **garde-main droit** de l'autre côté : les 3 pions entrent dans leurs trous.
12. Enlève le crayon et passe tout de suite une **vis_longue** à sa place, **à travers les boucles des élastiques**.
13. Mets la **vis_longue** de l'**axe de la gâchette**. Vérifie que la gâchette tourne bien.
14. Mets la **vis_longue** du **nez**.

### C. La crosse et la lunette

15. Referme les deux moitiés de **crosse** sur l'arrière du noyau (3 pions), puis mets la **vis_longue** de l'avant de la crosse.
16. Colle les pièces de couleur sur les **caches**, le garde-main et le trou du pouce. Ne colle rien sur les vis.
17. Accroche les 2 **caches** (voir la partie 3) et mets leur **vis_longue**.
18. Glisse la **monture** de lunette sur le rail du garde-main, **par l'avant**, jusqu'au clic. Pour l'enlever, tire-la fort vers l'avant.
19. Clipse la **lunette** dans la monture.

Le piston et la gâchette doivent bouger librement. Sinon, desserre un peu les vis.

## 8. Utilisation

1. **Armer :** tire le Y **jusqu'au bout vers l'arrière**. On entend un petit « clic ».
2. **Charger :** pointe le blaster **vers le haut** et lâche une fléchette dans le bout du long canon. Sinon, pousse-la doucement avec un crayon.
3. **Tirer :** vise (jamais les yeux) et appuie sur la gâchette. Pioum !
4. Il faut **toujours armer avant de charger**.

## 9. Si ça coince (réglages)

- **Une vis force :** voir le test de filetage. Un peu de savon sec ou de cire de bougie sur le filet aide beaucoup.
- **Une vis casse :** fais tourner le bout cassé avec une pointe, par l'autre côté (le trou est débouchant), puis réimprime-la avec 5 périmètres.
- **Une vis se desserre après des tirs :** ajoute un tour de ruban de plombier (téflon) sur le filet.
- **Un plot, un pion ou un crochet n'entre pas :** ponce un peu son bord.
- **La poignée ne monte pas jusqu'au bout :** ponce un peu les bords de l'âme du noyau. **Elle bouge :** un tour de scotch sur l'âme.
- **La monture ne clique pas :** ponce un peu la bosse sous sa languette. **Elle bouge :** un tour de scotch sur les lèvres du rail.
- **Le piston frotte :** ponce un peu l'aileron, ou lime la fente.
- **Ça tire trop mollement :** ajoute un élastique.
- **Le loquet ne remonte pas :** réimprime le ressort en PETG.
- **Le long canon a du jeu :** serre la vis du nez, ou ajoute un tour de scotch sur la bride.

Toutes les mesures sont réglables dans **`sniper_s3.scad`**, à ouvrir avec OpenSCAD. Pour réexporter une pièce (environ 1 minute pour les plus longues) :

```bash
"C:/Program Files/OpenSCAD/openscad.com" -o stl/droite.stl -D 'part="droite"' sniper_s3.scad
```

Pour créer ton propre cache : ajoute un style dans `cache_plein2d` et `cache_creux2d`. Les variables `style` et `poignee`, en haut du fichier, choisissent ce qu'on voit dans l'assemblage.

Pour voir les images : `assemblage`, `eclate`, `noyau`, `mecanisme`, `plateau_vis`.

## 10. Sécurité

- Ne vise jamais les yeux, et ne tire pas sur quelqu'un de près.
- Utilise seulement des fléchettes en mousse.
- Un adulte vérifie que toutes les vis sont serrées et entières avant de jouer, surtout **celle des élastiques** : c'est elle qui retient toute la force.
- Les vis sont petites : ne les laisse pas à portée d'un tout-petit.
