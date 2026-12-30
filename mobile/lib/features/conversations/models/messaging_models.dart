enum MessageKind {
  text,
  image,
  video,
  audio,
  file,
  location,
  system;

  static MessageKind fromApi(String raw) => switch (raw.toUpperCase()) {
        'IMAGE' => MessageKind.image,
        'VIDEO' => MessageKind.video,
        'AUDIO' => MessageKind.audio,
        'FILE' => MessageKind.file,
        'LOCATION' => MessageKind.location,
        'SYSTEM' => MessageKind.system,
        _ => MessageKind.text,
      };
}

enum MessageState {
  queued,
  accepted,
  delivered,
  read,
  failed;

  static MessageState fromApi(String raw) => switch (raw.toUpperCase()) {
        'QUEUED' => MessageState.queued,
        'ACCEPTED' => MessageState.accepted,
        'DELIVERED' => MessageState.delivered,
        'READ' => MessageState.read,
        'FAILED' => MessageState.failed,
        _ => MessageState.queued,
      };
}

class MessageEnvelope {
  const MessageEnvelope({
    required this.id,
    required this.conversationId,
    required this.senderId,
    this.senderDeviceId,
    required this.clientMessageId,
    required this.protocolVersion,
    required this.sequenceNumber,
    required this.kind,
    required this.ciphertextBase64,
    this.replyToId,
    required this.state,
    required this.isDeleted,
    required this.createdAt,
  });

  final String id;
  final String conversationId;
  final String senderId;
  final String? senderDeviceId;
  final String clientMessageId;
  final int protocolVersion;
  final int sequenceNumber;
  final MessageKind kind;
  final String ciphertextBase64;
  final String? replyToId;
  final MessageState state;
  final bool isDeleted;
  final DateTime createdAt;

  factory MessageEnvelope.fromJson(Map<String, dynamic> json) => MessageEnvelope(
        id: json['id'] as String,
        conversationId: json['conversationId'] as String,
        senderId: json['senderId'] as String,
        senderDeviceId: json['senderDeviceId'] as String?,
        clientMessageId: json['clientMessageId'] as String,
        protocolVersion: json['protocolVersion'] as int? ?? 1,
        sequenceNumber: json['sequenceNumber'] as int,
        kind: MessageKind.fromApi(json['kind'] as String? ?? 'TEXT'),
        ciphertextBase64: json['ciphertextBase64'] as String? ?? '',
        replyToId: json['replyToId'] as String?,
        state: MessageState.fromApi(json['state'] as String? ?? 'ACCEPTED'),
        isDeleted: json['isDeleted'] as bool? ?? false,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}
