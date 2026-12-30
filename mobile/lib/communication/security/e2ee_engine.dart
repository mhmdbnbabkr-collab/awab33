import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/services.dart';

class EncryptedEnvelope {
  final String messageId;
  final String conversationId;
  final String senderDeviceId;
  final String? recipientDeviceId;
  final String protocolVersion;
  final String messageType;
  final int sequenceNumber;
  final String idempotencyKey;
  final DateTime createdAt;
  final Map<String, dynamic> cryptoHeader;
  final String encryptedPayload;
  final String aadDigest;

  const EncryptedEnvelope({
    required this.messageId,
    required this.conversationId,
    required this.senderDeviceId,
    this.recipientDeviceId,
    required this.protocolVersion,
    required this.messageType,
    required this.sequenceNumber,
    required this.idempotencyKey,
    required this.createdAt,
    required this.cryptoHeader,
    required this.encryptedPayload,
    required this.aadDigest,
  });

  Map<String, dynamic> toJson() => {
        'messageId': messageId,
        'conversationId': conversationId,
        'senderDeviceId': senderDeviceId,
        'recipientDeviceId': recipientDeviceId,
        'protocolVersion': protocolVersion,
        'messageType': messageType,
        'sequenceNumber': sequenceNumber,
        'idempotencyKey': idempotencyKey,
        'createdAt': createdAt.toUtc().toIso8601String(),
        'cryptoHeader': cryptoHeader,
        'encryptedPayload': encryptedPayload,
        'aadDigest': aadDigest,
      };
}

abstract class E2eeEngine {
  Future<String> getOrCreateIdentityPublicKey();
  Future<String> signPreKeyBundle(Uint8List bundleDigest);
  Future<EncryptedEnvelope> encryptForDevice({
    required String messageId,
    required String conversationId,
    required String senderDeviceId,
    required String recipientDeviceId,
    required String messageType,
    required int sequenceNumber,
    required String idempotencyKey,
    required Uint8List plaintextBytes,
  });
  Future<Uint8List> decryptFromEnvelope(EncryptedEnvelope envelope);
  Future<String> rotateIdentityKey();
}

class KeystoreE2eeBridge implements E2eeEngine {
  static const MethodChannel _channel =
      MethodChannel('com.nexus.messenger/keystore');

  @override
  Future<String> getOrCreateIdentityPublicKey() async {
    final result = await _channel.invokeMethod<String>('getIdentityPublicKey');
    if (result == null || result.isEmpty) {
      throw StateError('Failed to obtain device identity public key');
    }
    return result;
  }

  @override
  Future<String> signPreKeyBundle(Uint8List bundleDigest) async {
    final sig = await _channel.invokeMethod<String>(
      'signPreKeyBundle',
      {'digestBase64': base64Encode(bundleDigest)},
    );
    if (sig == null || sig.isEmpty) {
      throw StateError('Failed to sign pre-key bundle');
    }
    return sig;
  }

  @override
  Future<EncryptedEnvelope> encryptForDevice({
    required String messageId,
    required String conversationId,
    required String senderDeviceId,
    required String recipientDeviceId,
    required String messageType,
    required int sequenceNumber,
    required String idempotencyKey,
    required Uint8List plaintextBytes,
  }) async {
    throw UnimplementedError(
      'Wire audited Signal/Double-Ratchet session cipher before production use.',
    );
  }

  @override
  Future<Uint8List> decryptFromEnvelope(EncryptedEnvelope envelope) async {
    throw UnimplementedError(
      'Wire audited Signal/Double-Ratchet session cipher before production use.',
    );
  }

  @override
  Future<String> rotateIdentityKey() async {
    final result = await _channel.invokeMethod<String>('rotateIdentityKey');
    if (result == null || result.isEmpty) {
      throw StateError('Failed to rotate device identity key');
    }
    return result;
  }
}
