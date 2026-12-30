import 'dart:convert';
import 'dart:typed_data';

class BleChunk {
  final String messageId;
  final int index;
  final int total;
  final Uint8List payload;

  const BleChunk({
    required this.messageId,
    required this.index,
    required this.total,
    required this.payload,
  });

  Map<String, dynamic> toJson() => {
        'mid': messageId,
        'i': index,
        't': total,
        'p': base64Encode(payload),
      };
}

class BleFramer {
  static const int maxSafePayloadBytes = 180;

  List<BleChunk> chunkEnvelope({
    required String messageId,
    required Uint8List encodedEnvelopeBytes,
    int chunkSize = maxSafePayloadBytes,
  }) {
    if (chunkSize <= 0) {
      throw ArgumentError.value(chunkSize, 'chunkSize', 'Must be positive');
    }

    final totalChunks = (encodedEnvelopeBytes.length / chunkSize).ceil().clamp(1, 1 << 20);
    final chunks = <BleChunk>[];

    for (var i = 0; i < totalChunks; i++) {
      final start = i * chunkSize;
      final end = (start + chunkSize < encodedEnvelopeBytes.length)
          ? start + chunkSize
          : encodedEnvelopeBytes.length;
      chunks.add(
        BleChunk(
          messageId: messageId,
          index: i,
          total: totalChunks,
          payload: encodedEnvelopeBytes.sublist(start, end),
        ),
      );
    }
    return chunks;
  }
}
