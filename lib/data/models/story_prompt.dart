import 'age_group.dart';

/// What the story model receives. It is already redacted: no real names (FR-STORY-08).
class StoryPrompt {
  const StoryPrompt({
    required this.behaviour,
    required this.value,
    required this.language,
    required this.buddyName,
    required this.buddyAnimal,
    required this.ageGroup,
    this.favouriteCharacter = '',
  });

  /// The parent's description with the child's name replaced by the buddy name.
  final String behaviour;

  /// The chosen value, e.g. 'Sharing'; empty when none was picked.
  final String value;

  /// 'en' this semester (decision 005).
  final String language;

  final String buddyName;
  final String buddyAnimal;

  /// The child's age group; it sets how long and how easy each page is (decision 040).
  final AgeGroup ageGroup;

  /// A famous character who is the hero; empty when the buddy is the hero (decision 042).
  final String favouriteCharacter;
}
