class EmojiRecentStore {
  static const int maxRecent = 36;
  final List<String> _items = <String>[];

  List<String> get items => List.unmodifiable(_items);

  void recordUsage(String emoji) {
    final normalized = emoji.trim();
    if (normalized.isEmpty) return;

    _items.remove(normalized);
    _items.insert(0, normalized);
    if (_items.length > maxRecent) {
      _items.removeRange(maxRecent, _items.length);
    }
  }

  void hydrate(Iterable<String> emojis) {
    _items.clear();
    for (final e in emojis) {
      recordUsage(e);
    }
  }
}
