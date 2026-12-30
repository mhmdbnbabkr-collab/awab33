class UploadChunkSpec {
  final int index;
  final int startByte;
  final int endByte;

  const UploadChunkSpec({
    required this.index,
    required this.startByte,
    required this.endByte,
  });

  int get length => endByte - startByte;
}

class ChunkedUploadPlanner {
  static const int defaultChunkBytes = 512 * 1024; // 512 KB

  List<UploadChunkSpec> planRemaining({
    required int totalBytes,
    required Set<int> completedChunkIndices,
    int chunkBytes = defaultChunkBytes,
  }) {
    if (totalBytes <= 0 || chunkBytes <= 0) return const [];

    final totalChunks = (totalBytes / chunkBytes).ceil();
    final remaining = <UploadChunkSpec>[];

    for (var i = 0; i < totalChunks; i++) {
      if (completedChunkIndices.contains(i)) continue;
      final start = i * chunkBytes;
      final end = (start + chunkBytes < totalBytes) ? start + chunkBytes : totalBytes;
      remaining.add(UploadChunkSpec(index: i, startByte: start, endByte: end));
    }
    return remaining;
  }
}
