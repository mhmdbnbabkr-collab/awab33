import 'retry_backoff.dart';

enum QueueStatus {
  pending,
  sending,
  sentToServer,
  delivered,
  read,
  failed,
}

class QueueItem {
  final String messageId;
  final String conversationId;
  final String senderDeviceId;
  final String idempotencyKey;
  final int sequenceNumber;
  final Map<String, dynamic> encryptedEnvelope;
  final QueueStatus status;
  final int attemptCount;
  final DateTime nextAttemptAt;

  const QueueItem({
    required this.messageId,
    required this.conversationId,
    required this.senderDeviceId,
    required this.idempotencyKey,
    required this.sequenceNumber,
    required this.encryptedEnvelope,
    required this.status,
    required this.attemptCount,
    required this.nextAttemptAt,
  });

  QueueItem copyWith({
    QueueStatus? status,
    int? attemptCount,
    DateTime? nextAttemptAt,
  }) {
    return QueueItem(
      messageId: messageId,
      conversationId: conversationId,
      senderDeviceId: senderDeviceId,
      idempotencyKey: idempotencyKey,
      sequenceNumber: sequenceNumber,
      encryptedEnvelope: encryptedEnvelope,
      status: status ?? this.status,
      attemptCount: attemptCount ?? this.attemptCount,
      nextAttemptAt: nextAttemptAt ?? this.nextAttemptAt,
    );
  }
}

abstract class QueueRepository {
  Future<List<QueueItem>> dueItems(DateTime now, {int limit = 25});
  Future<void> upsert(QueueItem item);
  Future<bool> existsByIdempotencyKey(String senderDeviceId, String idempotencyKey);
  Future<void> updateStatus(String messageId, QueueStatus status);
}

typedef DispatchEnvelopeFn = Future<QueueStatus> Function(QueueItem item);

class SyncEngine {
  final QueueRepository repository;
  final RetryBackoffPolicy backoff;
  final DispatchEnvelopeFn dispatch;

  SyncEngine({
    required this.repository,
    required this.backoff,
    required this.dispatch,
  });

  Future<void> enqueue(QueueItem item) async {
    final duplicate = await repository.existsByIdempotencyKey(
      item.senderDeviceId,
      item.idempotencyKey,
    );
    if (duplicate) return;
    await repository.upsert(item);
  }

  Future<void> flushDue(DateTime now) async {
    final items = await repository.dueItems(now);
    items.sort((a, b) {
      final convCmp = a.conversationId.compareTo(b.conversationId);
      if (convCmp != 0) return convCmp;
      return a.sequenceNumber.compareTo(b.sequenceNumber);
    });

    for (final item in items) {
      if (item.status == QueueStatus.delivered || item.status == QueueStatus.read) {
        continue;
      }
      if (!backoff.canRetry(item.attemptCount)) {
        await repository.updateStatus(item.messageId, QueueStatus.failed);
        continue;
      }

      await repository.updateStatus(item.messageId, QueueStatus.sending);
      try {
        final nextStatus = await dispatch(item);
        await repository.updateStatus(item.messageId, nextStatus);
      } catch (_) {
        final nextAttempt = item.attemptCount + 1;
        final delay = backoff.computeDelay(nextAttempt);
        final nextStatus =
            backoff.canRetry(nextAttempt) ? QueueStatus.pending : QueueStatus.failed;
        await repository.upsert(
          item.copyWith(
            status: nextStatus,
            attemptCount: nextAttempt,
            nextAttemptAt: now.add(delay),
          ),
        );
      }
    }
  }
}
