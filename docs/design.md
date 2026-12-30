# Bloodcode : conception

Ce document décrit la première version et les choix qui l'ont guidée.

Statut : validé le 2026-12-30. « (choix de Claude) » signale une décision proposée, pas demandée.

## Pourquoi

VSCode est trop lourd et plein d'extensions inutiles pour le besoin réel : une petite fenêtre simple pour voir un fichier ou deux, l'arborescence d'un projet et ce qui a changé, avec de quoi faire une retouche.

**Réussi si** on ouvre un dossier, on lit un fichier en couleur, on voit ses changements et on corrige une ligne, sans rien configurer.

**Raté si** l'app devient lente, demande des réglages, ou perd du texte.

## Ce que fait la première version

```
┌ bloodcode ──────────────────────────────────────────┐
│ FICHIERS        │ main.blood ●       [Code] [Diff]  │
│ ▾ src           │  1  namespace app                 │
│    main.blood M │  2                                │
│    tree.blood   │  3 - let title = "Hello"          │
│ README.md     M │  3 + let title = "Bloodcode"      │
└─────────────────────────────────────────────────────┘
```

- **Ouvrir** : `bloodcode chemin` avec un dossier ou un fichier, ou Cmd+O. Sans argument, un écran vide propose d'ouvrir. Un fichier seul s'affiche sans arborescence.
- **Arborescence** : dossiers repliables, dossiers d'abord puis ordre alphabétique. Les fichiers et dossiers ignorés par git apparaissent grisés, comme dans VSCode, et s'ouvrent normalement ; seul `.git` est masqué. Un dossier n'est lu que lorsqu'on le déplie, pour qu'un gros `node_modules` ne ralentisse rien. `M` = modifié, `A` = nouveau. Un fichier supprimé reste listé avec `D`, et son diff est consultable.
- **Code** : numéros de ligne, coloration, défilement vertical et horizontal. Pas de retour à la ligne automatique.
- **Diff** : dans la même zone, sur une colonne, lignes retirées et ajoutées. Il compare le texte affiché, même non enregistré, au dernier commit. Il est en lecture seule : on édite dans la vue Code.
- **Édition** : saisie, accents et touches mortes, curseur, sélection clavier et souris, copier/couper/coller, annuler/rétablir, Tab, Cmd+S. Un point signale un fichier non enregistré.
- **Recherche** (ajoutée ensuite) : Cmd+P cherche dans le nom des fichiers et dans leur contenu, sans les fichiers ignorés par git.
- **Terminal** (ajouté ensuite, à la demande) : un seul, en bas, avec le shell de l'utilisateur ouvert dans le projet. Fermer le panneau laisse le shell en marche ; quitter l'arrête. Ce qu'un programme affiche ne peut ni remplir le presse-papiers ni ouvrir de lien.
- **Aperçus** (ajoutés ensuite) : images, SVG et PDF dessinés par macOS, en arrière-plan ; seules les pages proches de l'écran sont gardées. Pour les autres formats, la vignette du système quand elle existe.
- **Apparence** : un seul thème sombre, qui suit la direction artistique d'Anomaly telle qu'on la voit dans la version web d'OpenCode (demande du 2026-12-30).

## Protection du texte

- Quitter ou changer de fichier avec des modifications demande : Enregistrer, Abandonner ou Annuler.
- Si le fichier change sur le disque : rechargement automatique s'il n'y a rien à perdre, sinon on demande. On revérifie juste avant d'enregistrer.
- L'enregistrement écrit un fichier temporaire puis le renomme, en gardant les permissions. Un échec s'affiche et le texte reste en mémoire.
- Les fins de ligne d'origine sont conservées.
- Fichier binaire ou non UTF-8 : aperçu en lecture seule, jamais réécrit. Au-delà de 5 Mo : lecture seule (choix de Claude).

## Hors de cette version

Commits, branches, onglets, deux fichiers côte à côte, extensions, autocomplétion, débogueur, réglages, Linux et Windows. Git est la suite la plus probable.

## Contraintes

- Blood 0.0.26, en pré-alpha : la version est fixée dans le projet, et une mise à jour peut demander des corrections.
- macOS 15 ou plus, Apple Silicon.
- Git est lu, jamais modifié. Le paquet `git` ne lit pas certains dépôts (`reftable`, index scindé, sparse index) : l'app affiche alors « changements indisponibles » et le reste fonctionne.
- Le paquet `syntax` colore les langages courants ; `languages.blood` ajoute les pages web, les feuilles de style, Markdown et une table d'autres langages.

## Approches

1. **Une seule zone de texte pour lire, comparer et éditer : retenue.** Même rendu partout, un seul affichage à maintenir. Il faut bien la concevoir dès le départ.
2. **Un lecteur et un éditeur séparés.** Lecteur prêt un peu plus tôt, mais deux affichages et un changement de mode pour corriger un mot.
3. **L'éditeur fourni par `ui`.** Le moins de travail, mais sans coloration pendant l'édition : écarté.

## Construction

| Partie | Rôle | S'appuie sur |
|---|---|---|
| `surface` | dessine les lignes visibles ; clavier, souris, sélection | `ui`, `ui.doc` |
| `highlight` | couleurs par ligne, recalculées à partir de la ligne modifiée | `syntax` |
| `project` | arborescence, lecture, enregistrement, surveillance | `std.sys.Fs`, `watch` |
| `changes` | état git et lignes du diff | `git`, `diff` |
| `app` | fenêtre, messages, dialogues | `ui.app`, `ui.desktop` |

`surface` reçoit des lignes prêtes à dessiner (texte, couleurs, numéro, type) et ignore si elles viennent du code ou d'un diff. Seules les lignes visibles sont dessinées. Lecture de git et surveillance ne doivent pas bloquer la fenêtre.

**Ordre** : 1. fenêtre et code en couleur ; 2. arborescence ; 3. diff ; 4. édition et enregistrement. Chaque étape donne une app utilisable.

**Risque principal** : la saisie des accents dans une zone faite maison. On la teste par un petit essai dès l'étape 1, avant de bâtir le reste dessus.

## Vérification

- Tests sans fenêtre pour l'édition, la coloration, l'arborescence, le diff et l'enregistrement, y compris les échecs d'écriture.
- Essai réel sur ce projet : ouvrir, lire, comparer, taper « é » et « ê », enregistrer.
- Mesure du temps d'ouverture et de la mémoire, avec un fichier de 10 000 lignes qui doit défiler sans saccade.

## Laissé au développeur

Couleurs exactes, police à chasse fixe, largeur du panneau, détails des raccourcis (conventions macOS).
