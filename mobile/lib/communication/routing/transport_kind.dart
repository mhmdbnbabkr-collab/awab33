enum TransportKind { internet, wifiDirect, localNetwork, bluetooth }

enum TransportAvailability { unavailable, discovering, available, connected }

class TransportStatus {
  const TransportStatus({required this.kind, required this.availability});

  final TransportKind kind;
  final TransportAvailability availability;
}
