enum CallPhase {
  idle,
  outgoingRinging,
  incomingRinging,
  connecting,
  active,
  reconnecting,
  ended,
  missed,
  failed,
}

class CallSessionState {
  final String callId;
  final bool isVideo;
  final CallPhase phase;
  final bool muted;
  final bool speakerOn;
  final bool cameraOn;
  final bool usingFrontCamera;
  final bool screenSharing;
  final DateTime? connectedAt;

  const CallSessionState({
    required this.callId,
    required this.isVideo,
    required this.phase,
    this.muted = false,
    this.speakerOn = false,
    this.cameraOn = false,
    this.usingFrontCamera = true,
    this.screenSharing = false,
    this.connectedAt,
  });

  CallSessionState copyWith({
    CallPhase? phase,
    bool? muted,
    bool? speakerOn,
    bool? cameraOn,
    bool? usingFrontCamera,
    bool? screenSharing,
    DateTime? connectedAt,
  }) {
    return CallSessionState(
      callId: callId,
      isVideo: isVideo,
      phase: phase ?? this.phase,
      muted: muted ?? this.muted,
      speakerOn: speakerOn ?? this.speakerOn,
      cameraOn: cameraOn ?? this.cameraOn,
      usingFrontCamera: usingFrontCamera ?? this.usingFrontCamera,
      screenSharing: screenSharing ?? this.screenSharing,
      connectedAt: connectedAt ?? this.connectedAt,
    );
  }
}
