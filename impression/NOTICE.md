# Sniper S-3 : version à imprimer (Prusa MINI)

Un vrai blaster à élastiques, inspiré du dessin et de la version 3D. Il tire des fléchettes Nerf « Elite » standard.

Il est en **deux étages** :

1. **Le noyau.** C'est le mécanisme, **très fin** : 20 mm d'épaisseur. On y trouve le canon, le piston avec sa poignée Y, les élastiques cachés à l'intérieur, la gâchette et le loquet.
2. **La coque.** Ce sont 2 plaques qui se vissent **par-dessus** le noyau, une de chaque côté, avec les 3 carrés bleus en diagonale. Elles tiennent un **long canon de sniper** qui rallonge le blaster d'environ 17 cm à environ **32 cm**.

Le noyau marche aussi tout seul, sans la coque. Mais certaines vis ne servent qu'avec la coque : imprime les deux.

![Vue de côté](vue-cote.png)
![Vue 3/4](vue-3-4.png)
![Le noyau fin, sans la coque](noyau-fin.png)
![Le mécanisme, noyau ouvert](mecanisme.png)

**Comment il marche :**
- On tire le **Y** en arrière : les élastiques se tendent dans le noyau et un loquet bloque le piston.
- On met une fléchette par le bout du canon.
- On appuie sur la **gâchette** : le loquet descend, le piston part et pousse la fléchette. Pioum !

Les carrés bleus sont décoratifs : ils ne bougent pas au tir.

> **Prototype v1.** Les pièces ont été vérifiées sur ordinateur : maillage propre, taille du plateau, découpe dans PrusaSlicer. Mais aucune n'a encore été imprimée ni essayée en vrai. Il faudra peut-être poncer ou ajuster un jeu après le premier essai (voir « Si ça coince »).

---

## 1. Les fichiers à imprimer (dossier `stl/`)

| Fichier | Qté | Couleur conseillée | Taille (mm) | Temps environ |
|---|---|---|---|---|
| `gauche.stl` (noyau, côté gauche) | 1 | gris | 172 × 132 × 10 | ~4 h |
| `droite.stl` (noyau, côté droit) | 1 | gris | 172 × 132 × 10 | ~4 h |
| `coque_gauche.stl` | 1 | **blanc** | 174 × 53 × 14 | ~2 h 30 |
| `coque_droite.stl` | 1 | **blanc** | 174 × 53 × 14 | ~2 h 30 |
| `canon_long.stl` | 1 | blanc | Ø 28 × **150 de haut** | ~3 h |
| `piston.stl` (piston + poignée Y) | 1 | bleu ou cyan | 47 × 63 × 5,5 | ~30 min |
| `gachette.stl` | 1 | gris ou noir | 27 × 38 × 6 | ~10 min |
| `loquet.stl` | 1 | n'importe | 9 × 16 × 6 | ~5 min |
| `ressort.stl` (zigzag) | 1 (+1 de rechange) | **PETG de préférence** | 11 × 13 × 6 | ~5 min |
| `carre.stl` | **6** | **bleu** | 13,6 × 13,6 × 2,4 | ~5 min chacun |

Les temps viennent d'une découpe avec des réglages génériques. PrusaSlicer, avec le vrai profil MINI, donnera le temps exact.

## 2. Réglages d'impression (PrusaSlicer, profil Prusa MINI)

- **PLA** pour tout. Le ressort est plus solide en **PETG**.
- Couches de 0,2 mm, **3 périmètres**, remplissage **15 à 20 %**.
- **Aucun support.**
- Orientation des pièces :
  - **Noyau (gauche, droite)** : face intérieure contre le plateau, celle qui a les creux du canon et du mécanisme.
  - **Coque (gauche, droite)** : **face extérieure contre le plateau**, celle qui a les creux des carrés et des vis. Le « nez » de l'avant monte vers le haut. Les creux des carrés se trouvent sous la pièce : l'imprimante fait de petits ponts par-dessus, c'est normal.
  - **Long canon** : **debout**, la bride (le gros disque) en bas.
  - Le piston, la gâchette, le loquet, le ressort et les carrés se posent à plat.
- Bordure (brim) conseillée pour le **long canon** : il est haut et fin.

## 3. Ce qu'il faut en plus

- **2 vis M3 × 16** pour l'arrière et la poignée du noyau, là où la coque ne recouvre pas.
- **7 vis M3 × 25** qui traversent la coque et le noyau ensemble :
  - 3 pour fermer ;
  - 1 pour l'axe de la gâchette ;
  - 1 pour l'accroche des élastiques ;
  - 2 à l'avant, pour serrer le long canon.
- **9 écrous M3**.
- **2 ou 3 élastiques de bureau** d'environ 6 à 7 cm.
- Des **fléchettes Nerf Elite**.
- Un peu de colle forte, pour les carrés bleus s'ils ne tiennent pas seuls.

## 4. Montage

### A. Le noyau

Repère des pièces : voir l'image **mecanisme.png**.

1. Pose le **noyau gauche** à plat, face intérieure vers le haut.
2. **Ressort** (vert) : mets-le debout dans son logement rectangulaire, devant la gâchette.
3. **Loquet** (orange) : mets-le dans sa glissière verticale, la dent en haut. La dent dépasse dans le canon, avec sa pente tournée **vers l'avant**.
4. **Gâchette** (grise) : glisse son bras dans l'encoche du loquet, puis pose son trou en face du trou de l'axe. Son bras doit appuyer sur le ressort.
5. **Élastiques** : passe 2 ou 3 élastiques dans le trou ovale du **piston**.
6. **Piston** : couche le poussoir dans le canon, avec l'aileron dans la fente du dessus et le Y qui sort par-dessus. Étire les élastiques vers l'avant de la chambre, jusqu'au trou de la vis d'accroche (tout devant, sous la fenêtre). Tiens-les avec un trombone déplié.
7. Pose le **noyau droit** par-dessus.
8. Visse les **2 vis M3 × 16** :
   - à l'arrière, en haut ;
   - en bas de la poignée.
   Les écrous vont dans les trous hexagonaux du côté droit.

### B. La coque et le long canon

9. Enfonce les **6 carrés bleus** dans les creux en diagonale des deux plaques. Ajoute une goutte de colle si besoin.
10. Enfonce les **écrous M3** dans les trous hexagonaux de la **coque droite**.
11. Pose la **coque gauche** contre le côté gauche du noyau.
12. Pose la **bride du long canon** dans le demi-logement rond du nez, à l'avant. Le canon doit être bien dans l'axe du canon du noyau.
13. Pose la **coque droite** de l'autre côté. Le noyau et la bride du canon se retrouvent pris en sandwich.
14. Passe la **vis d'accroche des élastiques** (à l'avant, sous la fenêtre) **à travers les boucles des élastiques**.
15. Mets les autres **vis M3 × 25** :
    - celle de l'axe de la gâchette ;
    - les 3 vis du corps ;
    - les 2 vis du nez, qui serrent le canon.
16. Serre **sans forcer**. Le piston et la gâchette doivent bouger librement.

## 5. Utilisation

1. **Armer :** tire le Y **jusqu'au bout vers l'arrière**. On entend un petit « clic ».
2. **Charger :** pointe le blaster **vers le haut** et lâche une fléchette dans le bout du long canon. Elle glisse toute seule jusqu'au loquet. Sinon, pousse-la doucement avec un crayon.
3. **Tirer :** vise (jamais les yeux) et appuie sur la gâchette. Pioum !
4. Il faut **toujours armer avant de charger**.

## 6. Si ça coince (réglages)

- **Le piston frotte :** ponce un peu l'aileron, ou lime la fente.
- **La fléchette ne descend pas toute seule :** pousse-la avec un crayon, ou ponce un peu l'intérieur du canon du noyau.
- **Ça tire trop mollement :** ajoute un élastique.
- **Le loquet ne remonte pas :** réimprime le ressort en PETG, ou remplace-le par un ressort de stylo coupé à environ 11 mm.
- **Le long canon a du jeu :** serre les 2 vis du nez, ou ajoute un tour de scotch sur la bride.

Toutes les mesures sont réglables dans **`sniper_s3.scad`**, à ouvrir avec OpenSCAD (installé sur cet ordinateur). En haut du fichier :

- `T` : l'épaisseur du noyau ;
- `PT` : l'épaisseur de la coque ;
- `BAR_L` : la longueur du long canon (180 au maximum sur la MINI) ;
- `BORE_R` : le rayon du canon ;
- `SLOT_W` : la largeur de la fente.

Pour réexporter une pièce :

```bash
"C:/Program Files/OpenSCAD/openscad.com" -o stl/coque_gauche.stl -D 'part="coque_gauche"' sniper_s3.scad
```

Les pièces disponibles sont : `gauche`, `droite`, `coque_gauche`, `coque_droite`, `canon_long`, `piston`, `gachette`, `loquet`, `ressort`, `carre`. Pour voir les images : `assemblage`, `noyau`, `mecanisme`.

Les fichiers STL s'ouvrent aussi dans **SolidWorks** (Fichier > Ouvrir > type STL).

## 7. Sécurité

- Ne vise jamais les yeux, et ne tire pas sur quelqu'un de près.
- Utilise seulement des fléchettes en mousse.
- Un adulte s'occupe des vis et vérifie que tout est bien serré avant de jouer.
