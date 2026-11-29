class CollectorStatistics {
  const CollectorStatistics({
    required this.uniqueCards,
    required this.totalCopies,
    required this.setCount,
    required this.languageCount,
  });

  final int uniqueCards;
  final int totalCopies;
  final int setCount;
  final int languageCount;
}

/// Builds a compact overview from saved collector rows, ignoring malformed
/// entries and counting sets/languages only once.
CollectorStatistics buildCollectorStatistics(List<Map<String, dynamic>> rows) {
  final cards = <String>{};
  final sets = <String>{};
  final languages = <String>{};
  var copies = 0;

  for (final row in rows) {
    final id = row['id'];
    final language = row['language'];
    final quantity = row['quantity'];
    if (id is! String || id.trim().isEmpty ||
        language is! String || language.trim().isEmpty) {
      continue;
    }
    final key = '${language.trim()}: ${id.trim()}';
    if (!cards.add(key)) continue;
    final count = quantity is int && quantity > 0 ? quantity : 1;
    copies += count;
    languages.add(language.trim());
    final separator = id.lastIndexOf('-');
    if (separator > 0) sets.add(id.substring(0, separator));
  }

  return CollectorStatistics(
    uniqueCards: cards.length,
    totalCopies: copies,
    setCount: sets.length,
    languageCount: languages.length,
  );
}
