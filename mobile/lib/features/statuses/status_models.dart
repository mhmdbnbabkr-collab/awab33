enum StatusMediaKind { text, image, video }

enum StatusAudienceKind { contacts, contactsExcept, onlyShareWith }

class StatusStory {
  final String id;
  final String authorUserId;
  final StatusMediaKind mediaKind;
  final String? captionOrText;
  final String? attachmentId;
  final String? backgroundColorHex;
  final StatusAudienceKind audience;
  final DateTime createdAt;
  final DateTime expiresAt;
  final bool viewedByMe;
  final bool authorMuted;

  const StatusStory({
    required this.id,
    required this.authorUserId,
    required this.mediaKind,
    this.captionOrText,
    this.attachmentId,
    this.backgroundColorHex,
    required this.audience,
    required this.createdAt,
    required this.expiresAt,
    this.viewedByMe = false,
    this.authorMuted = false,
  });

  bool isActiveAt(DateTime now) => now.isBefore(expiresAt);
}
