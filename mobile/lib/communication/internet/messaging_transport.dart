import '../../features/conversations/models/messaging_models.dart';

/// Contract for the Internet transport engine (REST + Socket.IO `/ws`).
///
/// Implementations must attach a fresh access token, reconnect with exponential
/// backoff, and run catch-up sync using `afterSequence` on every reconnect.
abstract class InternetMessagingTransport {
  Stream<MessageEnvelope> get incomingMessages;

  Future<void> connect({required String accessToken});
  Future<void> disconnect();

  Future<MessageEnvelope> sendEnvelope({
    required String conversationId,
    required String clientMessageId,
    required MessageKind kind,
    required String ciphertextBase64,
    String? replyToId,
  });

  Future<List<MessageEnvelope>> syncAfterSequence({
    required String conversationId,
    required int afterSequence,
    int limit = 50,
  });

  Future<void> acknowledgeReceipt({
    required String messageId,
    required bool isRead,
  });
}
