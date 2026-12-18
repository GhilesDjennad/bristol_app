import 'dart:convert';
import 'dart:typed_data';

import 'package:bristol_app/data/flashcards_api.dart';
import 'package:bristol_app/models/flashcard.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// Une API dont le serveur répond toujours la même chose, sans réseau.
FlashcardsApi apiReturning(int status, String body) {
  return FlashcardsApi(
    MockClient((_) async => http.Response.bytes(utf8.encode(body), status)),
  );
}

Future<List<Flashcard>> generate(FlashcardsApi api) {
  return api.generate(
    pdf: Uint8List.fromList([1, 2, 3]),
    cardCount: 10,
    difficulty: 'Moyen',
  );
}

/// Vérifie le message montré à l'utilisateur, et s'il peut réessayer.
Matcher throwsGeneration(String message, {required bool canRetry}) {
  return throwsA(
    isA<GenerationException>()
        .having((e) => e.message, 'message', contains(message))
        .having((e) => e.canRetry, 'canRetry', canRetry),
  );
}

const _cards =
    '{"flashcards": [{"question": "Où ?", "answer": "Dans les chloroplastes"}]}';

void main() {
  test('envoie le PDF et les réglages au serveur', () async {
    late http.Request sent;
    final api = FlashcardsApi(
      MockClient((request) async {
        sent = request;
        return http.Response.bytes(utf8.encode(_cards), 200);
      }),
    );
    await generate(api);

    expect(sent.method, 'POST');
    expect(sent.url.path, '/flashcards');
    final body = latin1.decode(sent.bodyBytes);
    expect(body, contains('name="file"; filename="cours.pdf"'));
    expect(body, contains('name="card_count"\r\n\r\n10'));
    expect(body, contains('name="difficulty"\r\n\r\nMoyen'));
  });

  test('lit les cartes, accents compris', () async {
    final cards = await generate(apiReturning(200, _cards));

    expect(cards.single.question, 'Où ?');
    expect(cards.single.answer, 'Dans les chloroplastes');
  });

  test('un PDF refusé : message du serveur, sans réessayer', () {
    expect(
      generate(apiReturning(422, '{"detail": "Ce PDF est protégé."}')),
      throwsGeneration('Ce PDF est protégé.', canRetry: false),
    );
  });

  test('un quota dépassé : message du serveur, on peut réessayer', () {
    expect(
      generate(apiReturning(503, '{"detail": "Trop de demandes."}')),
      throwsGeneration('Trop de demandes.', canRetry: true),
    );
  });

  test('un serveur injoignable', () {
    final api = FlashcardsApi(
      MockClient((_) async => throw http.ClientException('Pas de réseau')),
    );
    expect(
      generate(api),
      throwsGeneration('Impossible de joindre le serveur', canRetry: true),
    );
  });

  test("une réponse qui n'est pas du JSON", () {
    expect(
      generate(apiReturning(502, '<html>Bad Gateway</html>')),
      throwsGeneration('La génération a échoué', canRetry: true),
    );
  });
}
