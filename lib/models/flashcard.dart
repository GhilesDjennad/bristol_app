/// Une carte de révision : une question et sa réponse.
class Flashcard {
  final String question;
  final String answer;

  const Flashcard({required this.question, required this.answer});

  /// Relit une carte écrite par [toJson]. Lève une [FormatException] si
  /// le JSON n'a pas la bonne forme.
  factory Flashcard.fromJson(Map<String, dynamic> json) {
    return switch (json) {
      {'question': String question, 'answer': String answer} => Flashcard(
        question: question,
        answer: answer,
      ),
      _ => throw FormatException('Carte invalide', json),
    };
  }

  Map<String, dynamic> toJson() => {'question': question, 'answer': answer};
}
