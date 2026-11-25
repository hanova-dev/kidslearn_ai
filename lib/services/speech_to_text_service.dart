import '../data/models/transcript_result.dart';

/// Listens to one sentence and gives back the text; screens only know this interface (SRS 4.3, decision 028).
abstract class SpeechToTextService {
  /// Starts listening in [languageCode] ('en' or 'ur'); [hint] is the text the child should read (decision 039).
  /// Throws a SpeechFailure if the microphone cannot be used.
  Future<void> startListening(String languageCode, {String hint = ''});

  /// Stops listening and returns the transcript, or throws a SpeechFailure (FR-STT-02).
  Future<TranscriptResult> stopListening();

  /// Stops listening and throws away anything heard.
  Future<void> cancel();
}
