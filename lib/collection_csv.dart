/// Creates a spreadsheet-friendly CSV export of collection and wishlist rows.
String encodeCollectorCsv({
  required List<Map<String, dynamic>> cards,
  List<Map<String, dynamic>> wishlist = const [],
}) {
  const headers = ['Type', 'Kaartnaam', 'Kaart-ID', 'Kaartnummer', 'Taal', 'Aantal'];
  String cell(Object? value) {
    var text = value?.toString() ?? '';
    // Prevent spreadsheet formula execution when opening untrusted card names.
    if (text.startsWith('=') || text.startsWith('+') ||
        text.startsWith('-') || text.startsWith('@')) {
      text = "'$text";
    }
    return '"${text.replaceAll('"', '""')}"';
  }

  final rows = <List<Object?>>[headers];
  for (final card in cards) {
    rows.add([
      'Collectie',
      card['name'],
      card['id'],
      card['localId'],
      card['language'],
      card['quantity'] ?? 1,
    ]);
  }
  for (final card in wishlist) {
    rows.add([
      'Verlanglijst',
      card['name'],
      card['id'],
      card['localId'],
      card['language'],
      1,
    ]);
  }
  // Excel on Windows otherwise often misreads UTF-8 card names and accents.\n  return '\uFEFF' + rows.map((row) => row.map(cell).join(',')).join('\r\n');
}
