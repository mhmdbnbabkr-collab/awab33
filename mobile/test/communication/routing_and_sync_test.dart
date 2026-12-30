import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexus_messenger/communication/bluetooth/ble_framer.dart';
import 'package:nexus_messenger/communication/routing/smart_routing_engine.dart';
import 'package:nexus_messenger/communication/synchronization/retry_backoff.dart';
import 'package:nexus_messenger/communication/synchronization/sync_engine.dart';

class InMemoryQueueRepository implements QueueRepository {
  final Map<String, QueueItem> items = {};

  @override
  Future<bool> existsByIdempotencyKey(String senderDeviceId, String idempotencyKey) async {
    return items.values.any(
      (i) => i.senderDeviceId == senderDeviceId && i.idempotencyKey == idempotencyKey,
    );
  }

  @override
  Future<List<QueueItem>> dueItems(DateTime now, {int limit = 25}) async {
    return items.values
        .where((i) => !i.nextAttemptAt.isAfter(now))
        .take(limit)
        .toList();
  }

  @override
  Future<void> upsert(QueueItem item) async {
    items[item.messageId] = item;
  }

  @override
  Future<void> updateStatus(String messageId, QueueStatus status) async {
    final current = items[messageId];
    if (current != null) {
      items[messageId] = current.copyWith(status: status);
    }
  }
}

void main() {
  test('SmartRoutingEngine routes large offline payloads to LAN/Wi-Fi Direct', () {
    final router = SmartRoutingEngine();
    final decision = router.selectRoute(
      payloadBytes: 512 * 1024,
      hasInternet: false,
      hasLanPeer: true,
      hasWifiDirectPeer: true,
      hasBlePeer: true,
    );
    expect(decision.primary, TransportKind.lan);
  });

  test('BleFramer chunks envelope without losing bytes', () {
    final framer = BleFramer();
    final payload = Uint8List.fromList(List<int>.generate(600, (i) => i % 256));
    final chunks = framer.chunkEnvelope(messageId: 'm1', encodedEnvelopeBytes: payload, chunkSize: 180);
    expect(chunks.length, 4);
    final reassembled = chunks.expand((c) => c.payload).toList();
    expect(reassembled, payload);
  });

  test('SyncEngine deduplicates idempotencyKey and backs off on failure', () async {
    final repo = InMemoryQueueRepository();
    var attempts = 0;
    final engine = SyncEngine(
      repository: repo,
      backoff: RetryBackoffPolicy(maxAttempts: 3),
      dispatch: (_) async {
        attempts++;
        throw StateError('transient network error');
      },
    );

    final now = DateTime.utc(2026, 12, 30, 12, 0);
    final item = QueueItem(
      messageId: 'msg-1',
      conversationId: 'conv-1',
      senderDeviceId: 'dev-1',
      idempotencyKey: 'idem-1',
      sequenceNumber: 1,
      encryptedEnvelope: const {'ciphertext': 'abc'},
      status: QueueStatus.pending,
      attemptCount: 0,
      nextAttemptAt: now,
    );

    await engine.enqueue(item);
    await engine.enqueue(item); // duplicate ignored
    expect(repo.items.length, 1);

    await engine.flushDue(now);
    expect(attempts, 1);
    expect(repo.items['msg-1']!.attemptCount, 1);
    expect(repo.items['msg-1']!.status, QueueStatus.pending);
  });
}
