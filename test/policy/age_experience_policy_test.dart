import 'package:flutter_test/flutter_test.dart';
import 'package:kidslearn_ai/data/models/age_group.dart';
import 'package:kidslearn_ai/policy/age_experience_policy.dart';

void main() {
  // ── One policy per age group (SRS 10.6, FR-MODE-01) ──
  test('2-4 gets the Listener policy: no microphone', () {
    final policy = AgeExperiencePolicy.of(AgeGroup.listener);

    expect(policy, isA<ListenerPolicy>());
    expect(policy.readsAloud, isFalse);
    expect(policy.sessionMode, 'LISTENER');
    expect(policy.touchTarget, 64);
    expect(policy.storyTextSize, 24);
    expect(policy.motion.cameraMs, 8000);
    expect(policy.motion.effectCount, 16);
  });

  test('5-7 gets the Reader policy: reads aloud', () {
    final policy = AgeExperiencePolicy.of(AgeGroup.reader);

    expect(policy, isA<ReaderPolicy>());
    expect(policy.readsAloud, isTrue);
    expect(policy.sessionMode, 'READER');
    expect(policy.touchTarget, 56);
    expect(policy.storyTextSize, inInclusiveRange(22, 26));
    expect(
      policy.motion.cameraMs,
      lessThan(const ListenerPolicy().motion.cameraMs),
    );
    expect(
      policy.motion.maxZoom,
      lessThan(const ListenerPolicy().motion.maxZoom),
    );
    expect(
      policy.motion.effectCount,
      lessThan(const ListenerPolicy().motion.effectCount),
    );
  });

  // ── Story text for each age (decision 040) ──
  test('readers get 22-25 easy words per page', () {
    final rule = const ReaderPolicy().storyTextRule;

    expect(rule, contains('2 or 3 short sentences'));
    expect(rule, contains('22 to 25 words'));
    expect(rule, contains('reads every page aloud'));
    expect(rule, contains('Avoid long or hard words'));
  });

  test('listeners get 22-25 simple words per page and a repeated line', () {
    final rule = const ListenerPolicy().storyTextRule;

    expect(rule, contains('2 or 3 short sentences'));
    expect(rule, contains('22 to 25 words'));
    expect(rule, contains('repeat'));
  });
}
