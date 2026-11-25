import '../core/constants/app_sizes.dart';
import '../data/models/age_group.dart';
import 'motion_profile.dart';

/// What changes between the two age groups; screens ask the policy instead of checking the age (SRS 10.6, FR-HCI-01).
abstract class AgeExperiencePolicy {
  const AgeExperiencePolicy();

  /// The policy for one age group: Listener for 2–4, Reader for 5–7 (FR-MODE-01).
  static AgeExperiencePolicy of(AgeGroup ageGroup) {
    if (ageGroup == AgeGroup.reader) {
      return const ReaderPolicy();
    }
    return const ListenerPolicy();
  }

  /// Saved in reading_sessions.mode: 'LISTENER' or 'READER'.
  String get sessionMode;

  /// True when the child reads each sentence aloud into the microphone.
  bool get readsAloud;

  /// The smallest button size on child screens (SRS 10.7).
  double get touchTarget;

  /// The size of the page text (SRS 10.7; smaller for 2–3 sentences, decision 032).
  double get storyTextSize;

  /// How much the picture may move (M11, FR-MOTION-04).
  MotionProfile get motion;

  /// How long a story page is and how easy its words are; sent to the story model (decision 040).
  String get storyTextRule;
}

/// Ages 2–4: the story viewer with read aloud, no microphone and no scoring.
class ListenerPolicy extends AgeExperiencePolicy {
  const ListenerPolicy();

  @override
  String get sessionMode => 'LISTENER';

  @override
  bool get readsAloud => false;

  @override
  double get touchTarget => AppSizes.listenerTouchTarget;

  @override
  double get storyTextSize => 24;

  @override
  MotionProfile get motion => MotionProfile.listener;

  @override
  String get storyTextRule =>
      'A grown-up or the phone reads the story to a child aged 2 to 4. '
      'Each page has 2 or 3 short sentences, 22 to 25 words in total, '
      'at most 10 words in a sentence. Use only simple everyday words a '
      '3-year-old knows, fun sound words such as splash, pop and whoosh, '
      'and repeat one short happy line on several pages.';
}

/// Ages 5–7: Reader Mode, the child reads each sentence aloud and sees coloured words.
class ReaderPolicy extends AgeExperiencePolicy {
  const ReaderPolicy();

  @override
  String get sessionMode => 'READER';

  @override
  bool get readsAloud => true;

  @override
  double get touchTarget => AppSizes.readerTouchTarget;

  @override
  double get storyTextSize => 22;

  @override
  MotionProfile get motion => MotionProfile.reader;

  @override
  String get storyTextRule =>
      'A child aged 5 to 7 who is just learning to read reads every page '
      'aloud alone. Each page has 2 or 3 short sentences, 22 to 25 words in '
      'total, at most 10 words in a sentence. Use short, common words of one '
      'or two syllables that a beginner can sound out, such as sun, play, '
      'happy, friend and jump. Avoid long or hard words such as whispers, '
      'flickers, forgetting, excited or adventure. Keep speech lines short.';
}
