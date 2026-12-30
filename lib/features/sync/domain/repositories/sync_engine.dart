abstract class SyncEngine {
  bool get isProcessing;

  /// When the last recording this engine sent reached the project.
  DateTime? get lastSentAt;

  /// Whether a pass started now would have something of the signed-in person's
  /// to send. Asks only the phone, never the network.
  Future<bool> hasSomethingToSend();

  Future<void> processQueue({
    bool deleteAfterUpload = false,
    bool wifiOnly = false,
    int maxConcurrency = 1,
    void Function(String recordingId, int bytesSent, int totalBytes)?
    onProgress,
  });

  /// Drains the metadata outbox (ENG-403) and the owed removals of divided
  /// recordings' originals, without the uploads.
  ///
  /// [processQueue] already does both first; this exists for the
  /// one caller that must skip the rest — `SyncNotifier._runQueue`, which
  /// returns before reaching the engine when the Wi-Fi-only preference holds
  /// the uploads back. That preference is about mobile data spent on audio, and
  /// an edit is a few hundred bytes, so it goes up on any connection.
  Future<void> processPendingMetadata();

  Future<void> uploadSingle(
    String recordingId, {
    bool deleteAfterUpload = false,
    void Function(String recordingId, int bytesSent, int totalBytes)?
    onProgress,

    /// Called once the server has answered about the recording's name, with
    /// the audio not yet sent.
    void Function()? onNameAnswered,
  });

  /// Sends the storyteller [id] now, when it is still only on the phone, and
  /// answers the id the server knows it by: null while it has none.
  Future<String?> sendStoryteller(String id);

  void stopUpload(String recordingId);
}
