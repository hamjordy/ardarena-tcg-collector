/// Progress for one expansion in the user's selected card language.
class CollectorSetProgress {
  const CollectorSetProgress({
    required this.id,
    required this.name,
    required this.totalCards,
    required this.ownedCards,
  });

  final String id;
  final String name;
  final int totalCards;
  final int ownedCards;

  int get missingCards => (totalCards - ownedCards).clamp(0, totalCards).toInt();
  double get progress => totalCards <= 0 ? 0.0 : (ownedCards / totalCards).clamp(0.0, 1.0).toDouble();
  int get completionPercent => (progress * 100).round();
}

/// Builds set completion from TCGdex set metadata and saved card IDs.
///
/// TCGdex card IDs use the set ID followed by the card's local ID
/// (for example, "sv1-25"). Only cards in [language] count, so translated
/// versions of the same card are not accidentally counted twice.
List<CollectorSetProgress> buildCollectorSetProgress(
  List<dynamic> rawSets,
  List<Map<String, dynamic>> collection, {
  required String language,
}) {
  final ownedBySet = <String, Set<String>>{};
  for (final card in collection) {
    if (card['language'] != language) continue;
    final id = card['id'];
    if (id is! String || id.isEmpty) continue;
    final separator = id.lastIndexOf('-');
    if (separator <= 0 || separator == id.length - 1) continue;
    final setId = id.substring(0, separator);
    ownedBySet.putIfAbsent(setId, () => <String>{}).add(id);
  }

  final result = <CollectorSetProgress>[];
  final seen = <String>{};
  for (final raw in rawSets) {
    if (raw is! Map) continue;
    final id = raw['id'];
    final name = raw['name'];
    final counts = raw['cardCount'];
    final total = counts is Map ? counts['total'] : null;
    if (id is! String || id.isEmpty || name is! String || name.isEmpty ||
        total is! num || total <= 0 || !seen.add(id)) {
      continue;
    }
    result.add(CollectorSetProgress(
      id: id,
      name: name,
      totalCards: total.toInt(),
      ownedCards: ownedBySet[id]?.length ?? 0,
    ));
  }
  return result;
}
