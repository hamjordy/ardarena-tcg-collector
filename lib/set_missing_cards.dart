/// A card from a set that is not yet present in the selected-language collection.
class CollectorMissingCard {
  const CollectorMissingCard({
    required this.id,
    required this.localId,
    required this.name,
    this.image,
  });

  final String id;
  final String localId;
  final String name;
  final String? image;
}

/// Compares the card list returned by TCGdex GET /sets/{id} with the
/// collection. Card identity is language + global card ID; quantities do not
/// turn a collected card into a missing one.
List<CollectorMissingCard> buildMissingCollectorCards(
  dynamic rawSet,
  List<Map<String, dynamic>> collection, {
  required String language,
}) {
  if (rawSet is! Map) return const [];
  final rawCards = rawSet['cards'];
  if (rawCards is! List) return const [];

  final ownedIds = <String>{};
  for (final card in collection) {
    if (card['language'] == language && card['id'] is String) {
      ownedIds.add(card['id'] as String);
    }
  }

  final missing = <CollectorMissingCard>[];
  final seen = <String>{};
  for (final raw in rawCards) {
    if (raw is! Map) continue;
    final id = raw['id'];
    final name = raw['name'];
    final localId = raw['localId'];
    final image = raw['image'];
    if (id is! String || id.isEmpty || name is! String || name.isEmpty ||
        localId == null || !seen.add(id) || ownedIds.contains(id)) {
      continue;
    }
    missing.add(CollectorMissingCard(
      id: id,
      name: name,
      localId: localId.toString(),
      image: image is String && image.isNotEmpty ? image : null,
    ));
  }
  return missing;
}
