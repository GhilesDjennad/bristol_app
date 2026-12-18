<p align="center">
  <img src="assets/icon/icon.png" width="96" alt="Icône de Bristol" />
</p>

<h1 align="center">Bristol</h1>

<p align="center">
  Vos cours en flashcards : importez un PDF, révisez des cartes générées par IA.
</p>

<p align="center">
  <a href="https://github.com/GhilesDjennad/bristol_app/actions/workflows/ci.yml"><img src="https://github.com/GhilesDjennad/bristol_app/actions/workflows/ci.yml/badge.svg?branch=master" alt="CI" /></a>
</p>

<p align="center">
  <img src="docs/screenshots/accueil.png" width="200" alt="Accueil : le cours à réviser, les statistiques de la semaine et la grille des cours" />
  <img src="docs/screenshots/revision.png" width="200" alt="Révision : une carte retournée avec les boutons « À revoir » et « Je savais »" />
  <img src="docs/screenshots/resultats.png" width="200" alt="Résultats : le score de la série et les cartes à revoir" />
  <img src="docs/screenshots/fiche.png" width="200" alt="Fiche d'un cours : progression, historique et liste des fiches" />
</p>

## Le projet

Bristol est une application mobile de révision. On importe un cours au format PDF, et l'application en tire des flashcards (une question, une réponse) à réviser par séries courtes. Son nom vient des fiches bristol, les cartes sur lesquelles on écrit ses révisions à la main.

> **État actuel :** l'application fonctionne de bout en bout et garde vos cours et vos réglages d'un lancement à l'autre, mais la génération des cartes est encore simulée. Le back-end (FastAPI et API Groq) est en cours de développement.

## Fonctionnalités

- **Import d'un PDF** : nom du cours pré-rempli d'après le fichier, nombre de cartes (de 5 à 30) et difficulté (facile, moyen, difficile).
- **Révision** : chaque carte se retourne pour montrer la réponse. On la glisse à droite (« Je savais ») ou à gauche (« À revoir »), ou on utilise les boutons.
- **Résultats** : le score de la série et la liste des cartes à retravailler.
- **Suivi de chaque cours** : progression des dernières sessions, historique, liste complète des fiches. Un cours peut être renommé ou supprimé.
- **Accueil** : le cours à réviser en priorité (jamais révisé, sinon celui révisé il y a le plus longtemps) et les statistiques de la semaine.
- **Thème clair, sombre ou celui du téléphone**, au choix dans les paramètres.
- **Accessibilité** : écrans lisibles par TalkBack et VoiceOver, animations coupées quand le téléphone le demande, mise en page qui suit la taille de texte du système.

## Stack

| | |
|---|---|
| Application | Flutter, Dart 3 |
| État | Riverpod 3 |
| Interface | Design system maison, icônes Phosphor, polices Bricolage Grotesque et DM Sans |
| Back-end (en cours) | Python, FastAPI, API Groq |

## Design

L'interface a sa propre identité, au lieu du style Material par défaut :

- **Palette** : le citron `#C6F13D` pour les actions principales ; le violet, le corail et le bleu ciel pour distinguer les cours ; l'encre `#0E0F13` pour le texte et le mode sombre.
- **Thème** : toutes les couleurs passent par une `ThemeExtension` (`BristolColors`), en version claire et sombre. Aucun écran n'utilise de couleur écrite en dur.
- **Valeurs communes** : espacements, arrondis et durées d'animation sont définis une seule fois, dans `app_dimens.dart`.
- **Composants partagés** dans `lib/widgets/` : boutons, cartes, champ de texte, sélecteur, feuille de confirmation… Une galerie, accessible en mode debug, les présente tous.
- **Animations** : cartes qui se retournent en 3D, fond d'un cours qui s'agrandit jusqu'à sa fiche (transition Hero), retour haptique à l'appui.

## Architecture

```
lib/
├── main.dart     Point d'entrée : thème et écran d'accueil
├── data/         Sauvegarde : cours en JSON, thème dans les préférences
├── models/       Cours, flashcards, sessions de révision
├── providers/    État Riverpod : cours, thème, statistiques
├── screens/      Un fichier par écran
├── widgets/      Composants réutilisables
├── theme/        Couleurs, typographie, dimensions, transitions
├── utils/        Formatage des dates, pourcentages et pluriels
└── dev/          Données de démonstration
```

Les cours vivent dans un seul provider, `coursesProvider`, sous forme de liste immuable. Chaque modification crée une nouvelle liste, et Riverpod redessine les écrans qui l'observent. Les chiffres de l'accueil (cours à réviser, statistiques de la semaine) sont des providers dérivés, recalculés automatiquement.

## Lancer le projet

Prérequis : Flutter 3.41 ou plus récent.

```bash
git clone https://github.com/GhilesDjennad/bristol_app.git
cd bristol_app
flutter pub get
flutter run
```

Pour voir l'application avec du contenu, en mode debug : **Paramètres → Galerie des composants → Ajouter des cours de démo**.

### Tests

```bash
flutter test
```

Les tests couvrent les fonctions de formatage, la logique des cours (providers Riverpod) et le démarrage de l'application.

### Icône et écran de démarrage

Ils sont générés à partir des images de `assets/icon/` et `assets/splash/` :

```bash
dart run flutter_launcher_icons
dart run flutter_native_splash:create
```

## Feuille de route

- [x] Interface complète : import, génération, révision, résultats, suivi des cours, paramètres
- [ ] Back-end FastAPI : extraction du texte du PDF et génération des cartes avec l'API Groq
- [x] Sauvegarde locale des cours et des réglages

## Crédits

- Polices [Bricolage Grotesque](https://fonts.google.com/specimen/Bricolage+Grotesque) et [DM Sans](https://fonts.google.com/specimen/DM+Sans), sous licence SIL Open Font License 1.1 (textes dans `assets/licenses/`).
- Icônes [Phosphor](https://phosphoricons.com), sous licence MIT.

## Licence

Le code de Bristol est sous licence MIT (voir [LICENSE](LICENSE)). Les polices gardent leur propre licence, indiquée dans les crédits.

## Auteur

Ghiles Djennad · [GitHub](https://github.com/GhilesDjennad)