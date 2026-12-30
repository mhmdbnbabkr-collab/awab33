class ReactionSummary {
  final String emoji;
  final Set<String> actorIds;
  final bool includesCurrentUser;

  const ReactionSummary({
    required this.emoji,
    required this.actorIds,
    required this.includesCurrentUser,
  });

  int get count => actorIds.length;
}

class ReactionAggregator {
  final Map<String, Set<String>> _byEmoji = <String, Set<String>>{};

  void toggleReaction({
    required String emoji,
    required String actorId,
  }) {
    final key = emoji.trim();
    if (key.isEmpty) return;

    final actors = _byEmoji.putIfAbsent(key, () => <String>{});
    if (!actors.remove(actorId)) {
      actors.add(actorId);
    }
    if (actors.isEmpty) {
      _byEmoji.remove(key);
    }
  }

  List<ReactionSummary> summarize(String currentUserId) {
    return _byEmoji.entries
        .map(
          (entry) => ReactionSummary(
            emoji: entry.key,
            actorIds: Set<String>.from(entry.value),
            includesCurrentUser: entry.value.contains(currentUserId),
          ),
        )
        .toList(growable: false);
  }
}
