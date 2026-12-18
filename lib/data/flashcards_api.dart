import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../models/flashcard.dart';

/// Un échec de la génération, avec un message à afficher tel quel.
class GenerationException implements Exception {
  const GenerationException(this.message, {this.canRetry = true});

  final String message;

  /// Faux quand le problème vient du PDF : réessayer donnerait le même
  /// résultat.
  final bool canRetry;
}

/// Le back-end, qui crée les cartes à partir d'un PDF.
class FlashcardsApi {
  FlashcardsApi(this._client);

  final http.Client _client;

  /// L'adresse du serveur : par défaut, celui qui tourne sur le PC. On en
  /// choisit une autre avec `--dart-define=API_URL=https://…`.
  static const _baseUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'http://127.0.0.1:8000',
  );

  /// Large : un gros PDF met du temps à partir avec une connexion lente.
  static const _timeout = Duration(seconds: 90);

  /// Envoie le PDF et renvoie les cartes. Lève une [GenerationException] en
  /// cas d'échec.
  Future<List<Flashcard>> generate({
    required Uint8List pdf,
    required int cardCount,
    required String difficulty,
  }) async {
    final request =
        http.MultipartRequest('POST', Uri.parse('$_baseUrl/flashcards'))
          ..fields['card_count'] = '$cardCount'
          ..fields['difficulty'] = difficulty
          ..files.add(
            http.MultipartFile.fromBytes('file', pdf, filename: 'cours.pdf'),
          );

    final http.Response response;
    try {
      response = await _client
          .send(request)
          .then(http.Response.fromStream)
          .timeout(_timeout);
    } on Exception {
      throw const GenerationException(
        'Impossible de joindre le serveur. Vérifiez votre connexion, puis réessayez.',
      );
    }
    return _readCards(response);
  }

  /// Lit la réponse : les cartes, ou le message d'erreur du serveur.
  List<Flashcard> _readCards(http.Response response) {
    try {
      // On précise UTF-8 nous-mêmes, pour que les accents soient bien lus.
      final json = jsonDecode(utf8.decode(response.bodyBytes));
      switch (json) {
        case {'flashcards': List<dynamic> cards} when cards.isNotEmpty:
          return [
            for (final card in cards)
              Flashcard.fromJson(card as Map<String, dynamic>),
          ];
        case {'detail': String message}:
          // 4xx : le PDF est en cause. 5xx : la panne est passagère.
          throw GenerationException(
            message,
            canRetry: response.statusCode >= 500,
          );
      }
    } on FormatException {
      // Pas du JSON, par exemple la page d'erreur d'un hébergeur.
    }
    throw const GenerationException(
      'La génération a échoué. Réessayez dans un instant.',
    );
  }
}
