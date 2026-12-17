import '../models/course.dart';
import '../models/flashcard.dart';

/// Cours fictifs pour tester les écrans sans importer de PDF.
/// Utilisés uniquement par la galerie des composants, en debug.
List<Course> buildDemoCourses() {
  final now = DateTime.now();
  final batch = now.microsecondsSinceEpoch;

  Attempt attempt(int daysAgo, int correct, int total) => Attempt(
    date: now.subtract(Duration(days: daysAgo)),
    results: List.generate(total, (i) => i < correct),
  );

  Course course(
    int index,
    String name,
    List<Flashcard> cards,
    int cardCount,
    List<Attempt> attempts,
  ) => Course(
    id: 'demo-$batch-$index',
    name: name,
    flashcards: List.generate(cardCount, (i) => cards[i % cards.length]),
    attempts: attempts,
  );

  return [
    course(0, 'Photosynthèse', _photosynthesis, 24, [attempt(5, 15, 24)]),
    course(1, 'Loi normale', _normalLaw, 18, [
      attempt(8, 11, 18),
      attempt(1, 15, 18),
    ]),
    course(2, 'Transformée de Fourier', _fourier, 30, [attempt(3, 14, 30)]),
    course(3, 'Modèle OSI', _osi, 15, []),
  ];
}

const _photosynthesis = [
  Flashcard(
    question: 'Quel est le rôle de la chlorophylle ?',
    answer: "Elle capte l'énergie lumineuse, surtout dans le bleu et le rouge, et la transmet aux réactions qui produisent l'ATP et le NADPH.",
  ),
  Flashcard(
    question: 'Où se déroule la photosynthèse dans la cellule végétale ?',
    answer: 'Dans les chloroplastes.',
  ),
  Flashcard(
    question: 'Que produit la phase claire ?',
    answer:
        "De l'ATP, du NADPH et du dioxygène, libéré par la photolyse de l'eau.",
  ),
  Flashcard(
    question: 'Comment s\'appelle le cycle de la phase sombre ?',
    answer: 'Le cycle de Calvin, qui fixe le CO₂ pour fabriquer des sucres.',
  ),
];

const _normalLaw = [
  Flashcard(
    question: 'Que représentent μ et σ dans N(μ, σ²) ?',
    answer: "μ est la moyenne (le centre de la courbe), σ l'écart-type (sa largeur).",
  ),
  Flashcard(
    question: 'Quelle part des valeurs se trouve entre μ − σ et μ + σ ?',
    answer: 'Environ 68 %.',
  ),
  Flashcard(question: 'Et entre μ − 2σ et μ + 2σ ?', answer: 'Environ 95 %.'),
  Flashcard(
    question: 'Comment centrer et réduire une variable X ?',
    answer: 'On calcule Z = (X − μ) / σ, qui suit la loi normale N(0, 1).',
  ),
];

const _fourier = [
  Flashcard(
    question: 'Que fait la transformée de Fourier ?',
    answer: "Elle décompose un signal en une somme de sinusoïdes et donne l'amplitude et la phase de chaque fréquence.",
  ),
  Flashcard(
    question: 'Que dit le théorème de Shannon-Nyquist ?',
    answer: "Pour reconstruire un signal sans perte, il faut l'échantillonner à une fréquence au moins deux fois plus grande que la plus haute fréquence qu'il contient. En dessous, les hautes fréquences se replient sur les basses : c'est le repliement de spectre (aliasing), qu'on évite avec un filtre passe-bas avant l'échantillonnage.",
  ),
  Flashcard(
    question: 'Que devient une convolution dans le domaine fréquentiel ?',
    answer: 'Un simple produit des transformées.',
  ),
  Flashcard(
    question: "Qu'est-ce que la FFT ?",
    answer: 'Un algorithme rapide pour calculer la transformée de Fourier discrète, en O(N log N) au lieu de O(N²).',
  ),
];

const _osi = [
  Flashcard(
    question: 'Combien de couches compte le modèle OSI ?',
    answer: 'Sept.',
  ),
  Flashcard(
    question: 'Quelle couche gère le routage des paquets ?',
    answer: 'La couche 3, réseau (par exemple IP).',
  ),
  Flashcard(
    question: 'À quelle couche appartient TCP ?',
    answer: 'La couche 4, transport.',
  ),
  Flashcard(
    question: 'Quel est le rôle de la couche liaison de données ?',
    answer: 'Elle transmet les trames entre deux machines voisines et détecte les erreurs de transmission (Ethernet, adresses MAC).',
  ),
];
