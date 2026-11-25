import 'package:flutter_test/flutter_test.dart';
import 'package:kidslearn_ai/services/device_tts_narrator.dart';

void main() {
  // ── Voice for the child's language (FR-TTS-02) ──
  test('English uses en-US and Urdu uses ur-PK', () {
    expect(DeviceTtsNarrator.voiceTagFor('en'), 'en-US');
    expect(DeviceTtsNarrator.voiceTagFor('ur'), 'ur-PK');
  });

  test('an unknown language falls back to English', () {
    expect(DeviceTtsNarrator.voiceTagFor('fr'), 'en-US');
  });

  // ── The storytelling voice the team chose by ear (decision 041) ──
  test('English asks for the warm offline voice sfg', () {
    expect(DeviceTtsNarrator.storyVoiceFor('en'), 'en-us-x-sfg-local');
  });

  test('other languages keep the phone default voice', () {
    expect(DeviceTtsNarrator.storyVoiceFor('ur'), '');
  });

  test('the story voice is a little higher and slow for children', () {
    expect(DeviceTtsNarrator.storyPitch, 1.1);
    expect(DeviceTtsNarrator.childSpeechRate, 0.4);
  });
}
