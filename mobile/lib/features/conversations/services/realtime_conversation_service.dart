import 'dart:async';
import 'dart:collection';

import '../../../core/network/nexus_realtime_client.dart';
import '../models/messaging_models.dart';

/// Coordinates authenticated realtime events for a conversation.
/// The caller must connect the realtime client after authentication and must
/// only display/decrypt ciphertext after the E2EE layer has verified it.
class RealtimeConversationService {
  RealtimeConversationService(this._realtime) {
    _subscription = _realtime.incomingMessages.listen((payload) {
      try {
        final message = MessageEnvelope.fromJson(payload);
        if (_joinedConversationIds.contains(message.conversationId)) {
          // Socket reconnects and server retries can replay an event.
          // Keep a bounded in-memory window to avoid duplicate UI entries.
          final dedupeKey = '${message.id}:${message.clientMessageId}';
          if (_recentMessageKeys.add(dedupeKey)) {
            _recentMessageOrder.addLast(dedupeKey);
            if (_recentMessageOrder.length > _dedupeWindowSize) {
              _recentMessageKeys.remove(_recentMessageOrder.removeFirst());
            }
            _incoming.add(message);
          }
        }
      } on FormatException {
        // Ignore malformed/untrusted event payloads instead of crashing UI.
      } on TypeError {
        // Ignore payloads that do not match the versioned message contract.
      }
    });
  }

  final NexusRealtimeClient _realtime;
  final Set<String> _joinedConversationIds = <String>{};
  final StreamController<MessageEnvelope> _incoming =
      StreamController<MessageEnvelope>.broadcast();
  late final StreamSubscription<Map<String, dynamic>> _subscription;
  late final StreamSubscription<bool> _connectionSubscription =
      _realtime.connectionChanges.listen(_handleConnectionChange);
  static const int _dedupeWindowSize = 500;
  final Set<String> _recentMessageKeys = <String>{};
  final Queue<String> _recentMessageOrder = Queue<String>();
  bool _restoringRooms = false;
  bool _disposed = false;

  Stream<MessageEnvelope> get incomingMessages => _incoming.stream;
  Stream<bool> get connectionChanges => _realtime.connectionChanges;
  bool get isConnected => _realtime.isConnected;

  Future<void> _handleConnectionChange(bool connected) async {
    if (!connected || _disposed || _restoringRooms || _joinedConversationIds.isEmpty) {
      return;
    }
    _restoringRooms = true;
    try {
      // Socket.IO creates a new server-side socket after reconnect; room
      // membership must therefore be restored explicitly.
      for (final id in List<String>.of(_joinedConversationIds)) {
        if (_disposed || !_realtime.isConnected) break;
        final joined = await _realtime.joinConversation(id);
        if (!joined) _joinedConversationIds.remove(id);
      }
    } finally {
      _restoringRooms = false;
    }
  }

  Future<void> join(String conversationId) async {
    _ensureAlive();
    if (!_realtime.isConnected) {
      await _realtime.connect();
    }
    final joined = await _realtime.joinConversation(conversationId);
    if (!joined) {
      throw StateError('تعذر الانضمام للمحادثة أو ليست لديك صلاحية الوصول إليها');
    }
    _joinedConversationIds.add(conversationId);
  }

  Future<void> leave(String conversationId) async {
    _ensureAlive();
    _realtime.leaveConversation(conversationId);
    _joinedConversationIds.remove(conversationId);
  }

  Future<Map<String, dynamic>> send({
    required String conversationId,
    required String clientMessageId,
    required String ciphertextBase64,
    int protocolVersion = 1,
  }) async {
    _ensureAlive();
    if (!_joinedConversationIds.contains(conversationId)) {
      await join(conversationId);
    }
    return _realtime.sendMessage(
      conversationId: conversationId,
      clientMessageId: clientMessageId,
      ciphertextBase64: ciphertextBase64,
      protocolVersion: protocolVersion,
    );
  }

  void _ensureAlive() {
    if (_disposed) throw StateError('خدمة المحادثات تم إغلاقها');
  }

  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    for (final id in _joinedConversationIds) {
      _realtime.leaveConversation(id);
    }
    _joinedConversationIds.clear();
    await _subscription.cancel();
    await _connectionSubscription.cancel();
    await _incoming.close();
    await _realtime.dispose();
  }
}
