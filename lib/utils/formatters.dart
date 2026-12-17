// Petites fonctions d'affichage partagées par plusieurs écrans.

/// « aujourd'hui », « hier » ou « il y a 5 jours ».
String formatDaysAgo(DateTime date) {
  final now = DateTime.now();
  // On compare des jours du calendrier, en UTC, pour éviter l'heure de
  // décalage des passages heure d'été / heure d'hiver.
  final today = DateTime.utc(now.year, now.month, now.day);
  final day = DateTime.utc(date.year, date.month, date.day);
  final days = today.difference(day).inDays;

  if (days <= 0) return "aujourd'hui";
  if (days == 1) return 'hier';
  return 'il y a $days jours';
}

/// 0.62 → « 62 % », avec l'espace insécable de la typographie française
/// (le « % » ne part jamais seul à la ligne).
String formatPercent(double rate) => '${(rate * 100).round()}\u00A0%';

/// 1 → « 1 fiche », 24 → « 24 fiches ». En français, 0 et 1 restent au
/// singulier. [plural] sert pour les mots irréguliers (« cours »).
String formatCount(int count, String singular, [String? plural]) {
  final word = count > 1 ? (plural ?? '${singular}s') : singular;
  return '$count $word';
}

/// Taille d'un fichier : 356 000 octets → « 348 Ko », 2 500 000 → « 2,4 Mo ».
String formatFileSize(int bytes) {
  const kilo = 1024;
  if (bytes < kilo * kilo) return '${(bytes / kilo).ceil()}\u00A0Ko';
  final mega = (bytes / (kilo * kilo)).toStringAsFixed(1).replaceAll('.', ',');
  return '$mega\u00A0Mo';
}

const _months = [
  'janv.',
  'févr.',
  'mars',
  'avr.',
  'mai',
  'juin',
  'juil.',
  'août',
  'sept.',
  'oct.',
  'nov.',
  'déc.',
];

/// « 17 déc. », avec l'année seulement si ce n'est pas l'année en cours.
String formatShortDate(DateTime date) {
  final dayMonth = '${date.day}\u00A0${_months[date.month - 1]}';
  return date.year == DateTime.now().year ? dayMonth : '$dayMonth ${date.year}';
}

/// « 14h05 ».
String formatTime(DateTime date) {
  final minutes = date.minute.toString().padLeft(2, '0');
  return '${date.hour}h$minutes';
}
