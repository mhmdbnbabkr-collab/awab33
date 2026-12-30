enum TransportKind {
  internet,
  lan,
  wifiDirect,
  bluetooth,
}

class RoutingDecision {
  final TransportKind primary;
  final List<TransportKind> fallbacks;
  final String reason;

  const RoutingDecision({
    required this.primary,
    required this.fallbacks,
    required this.reason,
  });
}

class SmartRoutingEngine {
  RoutingDecision selectRoute({
    required int payloadBytes,
    required bool hasInternet,
    required bool hasLanPeer,
    required bool hasWifiDirectPeer,
    required bool hasBlePeer,
  }) {
    final isLargeAttachment = payloadBytes > 64 * 1024;

    if (hasInternet && (!isLargeAttachment || (!hasLanPeer && !hasWifiDirectPeer))) {
      return const RoutingDecision(
        primary: TransportKind.internet,
        fallbacks: [TransportKind.lan, TransportKind.wifiDirect, TransportKind.bluetooth],
        reason: 'INTERNET_AVAILABLE',
      );
    }
    if (hasLanPeer) {
      return const RoutingDecision(
        primary: TransportKind.lan,
        fallbacks: [TransportKind.wifiDirect, TransportKind.internet],
        reason: 'SAME_LAN_PEER_AVAILABLE',
      );
    }
    if (hasWifiDirectPeer) {
      return const RoutingDecision(
        primary: TransportKind.wifiDirect,
        fallbacks: [TransportKind.lan, TransportKind.internet],
        reason: 'WIFI_DIRECT_PEER_AVAILABLE',
      );
    }
    if (!isLargeAttachment && hasBlePeer) {
      return const RoutingDecision(
        primary: TransportKind.bluetooth,
        fallbacks: [TransportKind.internet],
        reason: 'BLE_SMALL_PAYLOAD_FALLBACK',
      );
    }
    return const RoutingDecision(
      primary: TransportKind.internet,
      fallbacks: [TransportKind.lan, TransportKind.wifiDirect],
      reason: 'QUEUE_FOR_NEXT_AVAILABLE_TRANSPORT',
    );
  }
}
