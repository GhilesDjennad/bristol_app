<p align="center">
  <img src="assets/icon/icon.png" width="96" alt="Icône de Bristol" />
</p>

<h1 align="center">Bristol</h1>

<p align="center">
  Vos cours en flashcards : importez un PDF, révisez des cartes générées par IA.
</p>

<p align="center">
  <a href="https://github.com/GhilesDjennad/bristol_app/actions/workflows/ci.yml"><img src="https://github.com/GhilesDjennad/bristol_app/actions/workflows/ci.yml/badge.svg?branch=master" alt="CI de l'app" /></a>
  <a href="https://github.com/GhilesDjennad/bristol_app/actions/workflows/backend.yml"><img src="https://github.com/GhilesDjennad/bristol_app/actions/workflows/backend.yml/badge.svg?branch=master" alt="CI du back-end" /></a>
</p>

<p align="center">
  <img src="docs/screenshots/accueil.png" width="200" alt="Accueil : le cours à réviser, les statistiques de la semaine et la grille des cours" />
  <img src="docs/screenshots/revision.png" width="200" alt="Révision : une carte retournée avec les boutons « À revoir » et « Je savais »" />
  <img src="docs/screenshots/resultats.png" width="200" alt="Résultats : le score de la série et les cartes à revoir" />
  <img src="docs/screenshots/fiche.png" width="200" alt="Fiche d'un cours : progression, historique et liste des fiches" />
</p>

## Le projet

Bristol est une application mobile de révision. On importe un cours au format PDF, et l'application en tire des flashcards (une question, une réponse) à réviser par séries courtes. Son nom vient des fiches bristol, les cartes sur lesquelles on écrit ses révisions à la main.

> **Le serveur n'est pas hébergé en ligne.** Pour générer des cartes, on le lance sur son ordinateur, avec sa propre clé Groq gratuite : voir [Lancer le projet](#lancer-le-projet).

## Démonstration

<div align="center">

https://github.com/user-attachments/assets/ff753308-eb9d-4861-8a06-bed24d3698d7

</div>

## Fonctionnalités

- **Import d'un PDF** : nom du cours pré-rempli d'après le fichier, nombre de cartes (de 5 à 30) et difficulté (facile, moyen, difficile).
- **Génération par IA** : le back-end lit le PDF et fait écrire les cartes par un modèle de langage. Un PDF protégé, abîmé ou scanné est refusé, avec une explication.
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
| Back-end | Python, FastAPI, Pydantic, pypdf |
| IA | API Groq, modèle `gpt-oss-120b` |
| Qualité | Tests Flutter et pytest, Ruff, GitHub Actions |

## Design

L'interface a sa propre identité, au lieu du style Material par défaut :

- **Palette** : le citron `#C6F13D` pour les actions principales ; le violet, le corail et le bleu ciel pour distinguer les cours ; l'encre `#0E0F13` pour le texte et le mode sombre.
- **Thème** : toutes les couleurs passent par une `ThemeExtension` (`BristolColors`), en version claire et sombre. Aucun écran n'utilise de couleur écrite en dur.
- **Valeurs communes** : espacements, arrondis et durées d'animation sont définis une seule fois, dans `app_dimens.dart`.
- **Composants partagés** dans `lib/widgets/` : boutons, cartes, champ de texte, sélecteur, feuille de confirmation… Une galerie, accessible en mode debug, les présente tous.
- **Animations** : cartes qui se retournent en 3D, fond d'un cours qui s'agrandit jusqu'à sa fiche (transition Hero), retour haptique à l'appui.

## Architecture

Le dépôt contient les deux parties du projet : l'application Flutter à la racine, et le serveur Python dans `backend/`.

### Du PDF aux cartes

1. L'application envoie le PDF, le nombre de cartes et la difficulté à `POST /flashcards`.
2. Le serveur vérifie le fichier et lit son texte : 60 pages au maximum, réparties sur tout le document.
3. Si le texte dépasse le quota gratuit de Groq, le serveur garde des pages entières du début à la fin du cours, au lieu de s'arrêter au premier chapitre.
4. Le modèle répond dans un format JSON imposé, que le serveur vérifie avant de renvoyer les cartes.
5. L'application crée le cours et l'enregistre sur le téléphone. Le serveur, lui, ne garde rien.

La clé Groq reste sur le serveur : dans l'application, n'importe qui pourrait l'extraire de l'APK.

### Application

```
lib/
├── main.dart     Point d'entrée : thème et écran d'accueil
├── data/         Sauvegarde sur le téléphone et appels au back-end
├── models/       Cours, flashcards, sessions de révision
├── providers/    État Riverpod : cours, thème, statistiques, accès au back-end
├── screens/      Un fichier par écran
├── widgets/      Composants réutilisables
├── theme/        Couleurs, typographie, dimensions, transitions
├── utils/        Formatage des dates, pourcentages et pluriels
└── dev/          Données de démonstration
```

Les cours vivent dans un seul provider, `coursesProvider`, sous forme de liste immuable. Chaque modification crée une nouvelle liste, et Riverpod redessine les écrans qui l'observent. Les chiffres de l'accueil (cours à réviser, statistiques de la semaine) sont des providers dérivés, recalculés automatiquement.

### Back-end

```
backend/
├── app/
│   ├── main.py         Routes : /health et /flashcards
│   ├── upload.py       Vérification du fichier reçu
│   ├── pdf.py          Lecture du texte du PDF
│   ├── selection.py    Choix des pages quand le cours est long
│   ├── generator.py    Consignes du modèle et appel à Groq
│   ├── schemas.py      Forme des données échangées avec l'app
│   └── settings.py     Réglages et clé, lus dans .env
├── scripts/            Essais en ligne de commande
└── tests/
```

Chaque échec donne un message que l'application affiche tel quel. Le code HTTP indique s'il est utile de réessayer : 4xx quand le PDF est en cause, 503 quand la panne est passagère.

## Lancer le projet

Prérequis : Flutter 3.47.2 ou plus récent, Python 3.11 ou plus récent, une [clé Groq](https://console.groq.com/keys) gratuite, et un téléphone Android ou un émulateur.

### 1. Le back-end

```bash
git clone https://github.com/GhilesDjennad/bristol_app.git
cd bristol_app/backend
python -m venv .venv
.venv\Scripts\activate          # macOS et Linux : source .venv/bin/activate
pip install -r requirements-dev.txt
cp .env.example .env
```

Collez votre clé dans le fichier `.env`, puis lancez le serveur :

```bash
uvicorn app.main:app --reload
```

La documentation de l'API s'affiche sur http://127.0.0.1:8000/docs.

### 2. L'application

Dans un autre terminal, à la racine du dépôt :

```bash
flutter pub get
adb reverse tcp:8000 tcp:8000   # le téléphone joint le serveur de l'ordinateur
flutter run
```

Pour utiliser un serveur à une autre adresse : `flutter run --dart-define=API_URL=https://…`

Pour voir l'application avec du contenu sans lancer le serveur, en mode debug : **Paramètres → Galerie des composants → Ajouter des cours de démo**.

### Tests

À la racine pour l'application, dans `backend/` pour le serveur :

```bash
flutter test
pytest
```

Aucun test n'appelle le vrai Groq : ils tournent sans clé ni réseau, sur votre machine comme dans la CI.

### Icône et écran de démarrage

Ils sont générés à partir des images de `assets/icon/` et `assets/splash/` :

```bash
dart run flutter_launcher_icons
dart run flutter_native_splash:create
```

## Limites

- Les cartes sont écrites par une IA : elles peuvent contenir des erreurs, à vérifier avec le cours.
- Les PDF scannés ne sont pas pris en charge, car ils contiennent des images et pas de texte.
- Avec l'offre gratuite de Groq, un cours long n'est lu qu'en partie.

## Crédits

- Polices [Bricolage Grotesque](https://fonts.google.com/specimen/Bricolage+Grotesque) et [DM Sans](https://fonts.google.com/specimen/DM+Sans), sous licence SIL Open Font License 1.1 (textes dans `assets/licenses/`).
- Icônes [Phosphor](https://phosphoricons.com), sous licence MIT.

## Licence

Le code de Bristol est sous licence MIT (voir [LICENSE](LICENSE)). Les polices gardent leur propre licence, indiquée dans les crédits.

## Auteur

Ghiles Djennad · [GitHub](https://github.com/GhilesDjennad)