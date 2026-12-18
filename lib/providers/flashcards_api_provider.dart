import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../data/flashcards_api.dart';

/// L'accès au back-end, partagé par toute l'app.
final flashcardsApiProvider = Provider<FlashcardsApi>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return FlashcardsApi(client);
});
