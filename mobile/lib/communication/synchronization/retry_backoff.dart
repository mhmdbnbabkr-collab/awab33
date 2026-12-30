import 'dart:math';

class RetryBackoffPolicy {
  final Duration baseDelay;
  final Duration maxDelay;
  final int maxAttempts;
  final Random _random;

  RetryBackoffPolicy({
    this.baseDelay = const Duration(milliseconds: 500),
    this.maxDelay = const Duration(seconds: 60),
    this.maxAttempts = 8,
    Random? random,
  }) : _random = random ?? Random.secure();

  Duration computeDelay(int attempt) {
    final safeAttempt = attempt < 0 ? 0 : attempt;
    final expFactor = 1 << safeAttempt.clamp(0, 12);
    final rawMs = (baseDelay.inMilliseconds * expFactor)
        .clamp(baseDelay.inMilliseconds, maxDelay.inMilliseconds);
    final jitterMs = _random.nextInt((rawMs * 0.25).toInt().clamp(1, 15000));
    return Duration(milliseconds: (rawMs + jitterMs).clamp(0, maxDelay.inMilliseconds));
  }

  bool canRetry(int attempt) => attempt < maxAttempts;
}
