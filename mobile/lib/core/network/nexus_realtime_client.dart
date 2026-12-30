import 'dart:async';

import 'package:socket_io_client/socket_io_client.dart' as io;

import '../config/app_config.dart';
import '../storage/secure_session_storage.dart';

/// Authenticated Socket.IO client for the NestJS `/ws` namespace.
/// The server validates the access token and its device session at handshake.
class NexusRealtimeClient {
  NexusRealtimeClient(this._session);

  final SecureSessionStorage _session;
  io.Socket? _socket;
  final StreamController<Map<String, dynamic>> _messages =
      StreamController<Map<String, dynamic>>.broadcast();
  final StreamController<bool> _connection =
      StreamController<bool>.broadcast();

  Stream<Map<String, dynamic>> get incomingMessages => _messages.stream;
  Stream<bool> get connectionChanges => _connection.stream;
  bool get isConnected => _socket?.connected ?? false;

  Future<void> connect() async {
    final token = await _session.readAccessToken();
    if (token == null || token.isEmpty) {
      throw StateError('سجّل الدخول أولاً قبل الاتصال بخدمة الرسائل');
    }
    disconnect();
    final uri = Uri.parse(AppConfig.apiBaseUrl);
    final origin = uri.replace(path: '', query: null, fragment: null).toString();
    final socket = io.io(
      '$origin/ws',
      io.OptionBuilder()
          .setTransports(['websocket'])
          .setAuth({'token': token})
          .enableAutoConnect()
          .enableReconnection()
          .setReconnectionAttempts(12)
          .setReconnectionDelay(1000)
          .setReconnectionDelayMax(15000)
          .build(),
    );
    _socket = socket;
    final connected = Completer<void>();
    socket.onConnect((_) {
      _connection.add(true);
      if (!connected.isCompleted) connected.complete();
    });
    socket.onDisconnect((_) => _connection.add(false));
    socket.onConnectError((dynamic error) {
      _connection.add(false);
      if (!connected.isCompleted) {
        connected.completeError(StateError('تعذر الاتصال بخادم NEXUS: $error'));
      }
    });
    socket.on('message:new', (dynamic value) {
      if (value is Map) {
        _messages.add(Map<String, dynamic>.from(value));
      }
    });

    // Do not report a successful connect while Socket.IO is still handshaking.
    // Callers can safely join rooms immediately after this future completes.
    try {
      await connected.future.timeout(const Duration(seconds: 15));
    } on TimeoutException {
      socket.dispose();
      if (identical(_socket, socket)) _socket = null;
      throw TimeoutException('انتهت مهلة الاتصال بخادم NEXUS', const Duration(seconds: 15));
    } catch (_) {
      socket.dispose();
      if (identical(_socket, socket)) _socket = null;
      rethrow;
    }
  }

  Future<bool> joinConversation(String conversationId) async {
    final socket = _requireSocket();
    final completer = Completer<bool>();
    socket.emitWithAck('conversation:join', {'conversationId': conversationId},
        ack: (dynamic response) {
      if (!completer.isCompleted) {
        completer.complete(response is Map && response['ok'] == true);
      }
    });
    return completer.future.timeout(const Duration(seconds: 10), onTimeout: () => false);
  }

  Future<Map<String, dynamic>> sendMessage({
    required String conversationId,
    required String clientMessageId,
    required String ciphertextBase64,
    int protocolVersion = 1,
  }) async {
    final socket = _requireSocket();
    final completer = Completer<Map<String, dynamic>>();
    socket.emitWithAck('message:send', {
      'conversationId': conversationId,
      'clientMessageId': clientMessageId,
      'ciphertextBase64': ciphertextBase64,
      'protocolVersion': protocolVersion,
      'kind': 'TEXT',
    }, ack: (dynamic response) {
      if (completer.isCompleted) return;
      if (response is Map) {
        completer.complete(Map<String, dynamic>.from(response));
      } else {
        completer.complete({'ok': false, 'error': 'Invalid server response'});
      }
    });
    return completer.future.timeout(const Duration(seconds: 15),
        onTimeout: () => {'ok': false, 'error': 'Message acknowledgement timed out'});
  }

  void leaveConversation(String conversationId) {
    _socket?.emit('conversation:leave', {'conversationId': conversationId});
  }

  void disconnect() {
    _socket?.dispose();
    _socket = null;
  }

  io.Socket _requireSocket() {
    final socket = _socket;
    if (socket == null || !socket.connected) {
      throw StateError('الاتصال بالخادم غير متاح حالياً');
    }
    return socket;
  }

  Future<void> dispose() async {
    disconnect();
    await _messages.close();
    await _connection.close();
  }
}
