# Second Brain

MVP macOS natif (macOS 14+) de capture de notes, écrit en Swift avec SwiftUI, AppKit et SwiftData. L’application fonctionne entièrement hors ligne : aucun appel réseau, compte, SDK tiers ni télémétrie.

## Fonctionnement

- L’application utilise la policy AppKit `regular` et apparaît dans le Dock comme une application macOS normale. Son menu de barre des menus reste disponible.
- Au lancement manuel, la fenêtre d’historique s’ouvre automatiquement. Un clic ultérieur sur l’icône du Dock ramène cette fenêtre ou la recrée si elle a été fermée.
- `⌃Espace` masque temporairement l’historique, puis ouvre uniquement la fenêtre flottante de capture et place immédiatement le curseur dans l’éditeur.
- `Entrée` enregistre, vide et ferme ; `⇧Entrée` insère une nouvelle ligne ; `Échap` vide le brouillon et ferme sans enregistrer.
- Après l’enregistrement ou `Échap`, l’historique reste masqué. Il revient via l’icône du Dock, « Ouvrir l’historique » dans le menu ou `⌘⇧H`. La lettre `H` seule n’est jamais interceptée.
- Les raccourcis globaux reposent sur `RegisterEventHotKey` (Carbon), une API macOS native qui ne demande pas la permission Accessibilité.
- Dans l’historique, `Q` et `E` passent au jour précédent/suivant uniquement si aucun champ texte n’est actif. `⌘←` et `⌘→` sont les alternatives conventionnelles.
- Les notes peuvent être recherchées, filtrées par type, modifiées, archivées/restaurées et supprimées après confirmation.

## Données

SwiftData stocke les données dans :

```text
~/Library/Application Support/SecondBrain/SecondBrain.store
```

Une note contient un UUID, un contenu non vide, un type (`note`, `idea`, `bug`, `task`), ses dates de création/modification et une date d’archivage optionnelle.

## Compiler et tester

Une installation complète de Xcode avec le SDK macOS 14+ est nécessaire, car le modèle SwiftData dépend du plugin compilateur Apple `SwiftDataMacros`. Les commandes restent entièrement utilisables depuis un terminal après sélection de Xcode avec `xcode-select` :

```sh
swift build -c release
swift test
```

## Construire l’application

Le script de packaging compile l’exécutable SwiftPM en release, crée une structure macOS standard et applique une signature ad hoc locale lorsque `codesign` est disponible. Il ne copie et n’installe rien hors du dépôt.

```sh
./scripts/build-app.sh
open "dist/Second Brain.app"
```

Le résultat se trouve dans `dist/Second Brain.app`. Après lancement, l’historique apparaît et reste accessible principalement depuis l’icône du Dock ; la capture utilise `⌃Espace`. Pour fermer complètement le processus, choisissez « Quitter Second Brain » dans le menu de barre des menus.

L’application est conçue pour rester ouverte : elle n’effectue aucun polling, appel réseau ou télémétrie. Le lancement reste manuel ; aucun login item ou démarrage automatique n’est configuré.

## Installation manuelle optionnelle

Le bundle peut être glissé dans le dossier Applications depuis le Finder. L’équivalent en ligne de commande, à exécuter manuellement si souhaité, est :

```sh
cp -R "dist/Second Brain.app" /Applications/
```

Cette copie n’est jamais exécutée par le script de build.

## Architecture

```text
Sources/SecondBrain/
├── App/          # cycle de vie, fenêtres AppKit et coordination
├── Models/       # modèle SwiftData et types métier
├── Persistence/  # création du ModelContainer local
├── Services/     # raccourcis et logique testable
└── Views/        # capture et historique SwiftUI
```

Les tests ciblent la validation, les calculs calendaires, le filtrage, les touches de capture et le routage du cycle de vie : lancement vers historique, capture seule avec historique masqué, et réouverture Dock vers historique.

## Limites

- La signature ad hoc éventuelle convient à un usage local, mais elle ne remplace ni un certificat Apple Developer ID ni la notarisation. Gatekeeper peut donc afficher un avertissement sur une autre machine.
- Le bundle n’inclut pas encore d’icône Finder dédiée.
- Les Command Line Tools seuls peuvent exposer le runtime SwiftData sans inclure `SwiftDataMacros` ; dans ce cas `swift build` nécessite de sélectionner une installation Xcode complète.
- Les raccourcis globaux peuvent échouer s’ils sont déjà réservés par macOS ou une autre application ; le menu affiche alors l’erreur et reste utilisable.
- Le jour d’une note est déterminé à partir de sa date de création dans le calendrier et le fuseau courants.
- Il n’y a ni export/import, ni synchronisation, ni pièces jointes dans ce premier MVP.
