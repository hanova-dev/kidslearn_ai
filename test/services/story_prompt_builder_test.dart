import 'package:flutter_test/flutter_test.dart';
import 'package:kidslearn_ai/core/constants/favourite_characters.dart';
import 'package:kidslearn_ai/data/models/age_group.dart';
import 'package:kidslearn_ai/data/models/child_profile.dart';
import 'package:kidslearn_ai/policy/age_experience_policy.dart';
import 'package:kidslearn_ai/services/story_prompt_builder.dart';

ChildProfile makeChild(String name, {AgeGroup ageGroup = AgeGroup.listener}) {
  return ChildProfile(
    id: 'child-1',
    parentId: 'parent-1',
    name: name,
    buddyId: 'mango',
    ageGroup: ageGroup,
    language: 'en',
    starBalance: 0,
    readingLevel: 1,
    createdAt: DateTime(2026, 11, 2),
  );
}

void main() {
  // ── Name redaction (FR-STORY-08) ──
  group('redactName', () {
    test('replaces the child name with the buddy name', () {
      expect(
        StoryPromptBuilder.redactName(
          'Zayan does not want to share his toys',
          'Zayan',
          'Mango',
        ),
        'Mango does not want to share his toys',
      );
    });

    test('ignores upper and lower case', () {
      expect(
        StoryPromptBuilder.redactName('zayan and ZAYAN', 'Zayan', 'Mango'),
        'Mango and Mango',
      );
    });

    test('keeps possessives like Zayan\'s', () {
      expect(
        StoryPromptBuilder.redactName("Zayan's sister", 'Zayan', 'Mango'),
        "Mango's sister",
      );
    });

    test('does not touch other words that only contain the name', () {
      expect(
        StoryPromptBuilder.redactName('Zayana and Zayan', 'Zayan', 'Mango'),
        'Zayana and Mango',
      );
    });

    test('replaces the full name and each part of it', () {
      expect(
        StoryPromptBuilder.redactName(
          'Fatima Khan lies. Fatima says sorry. Khan family.',
          'Fatima Khan',
          'Sky',
        ),
        'Sky lies. Sky says sorry. Sky family.',
      );
    });

    test('an empty child name changes nothing', () {
      expect(
        StoryPromptBuilder.redactName('Share your toys', '  ', 'Mango'),
        'Share your toys',
      );
    });
  });

  // ── Building the prompt ──
  group('build and userMessage', () {
    test('the message has the buddy and animal but never the real name', () {
      final prompt = StoryPromptBuilder.build(
        parentText: '  Zayan does not want to share with his baby sister ',
        value: 'Sharing',
        child: makeChild('Zayan'),
        buddyName: 'Mango',
        buddyAnimal: 'fox',
      );
      final message = StoryPromptBuilder.userMessage(prompt);

      expect(
        prompt.behaviour,
        'Mango does not want to share with his baby sister',
      );
      expect(message, contains('Mango the fox'));
      expect(message, contains('Sharing'));
      expect(message.toLowerCase(), isNot(contains('zayan')));
    });

    test('a value with no text leaves out the Situation line', () {
      final prompt = StoryPromptBuilder.build(
        parentText: '',
        value: 'Kindness',
        child: makeChild('Zayan'),
        buddyName: 'Mango',
        buddyAnimal: 'fox',
      );
      final message = StoryPromptBuilder.userMessage(prompt);

      expect(message, contains('Lesson: Kindness.'));
      expect(message, isNot(contains('Situation')));
    });

    // ── Words that fit the child's age (decision 040) ──
    test('a 5-7 reader gets short pages with easy words', () {
      final prompt = StoryPromptBuilder.build(
        parentText: '',
        value: 'Kindness',
        child: makeChild('Zayan', ageGroup: AgeGroup.reader),
        buddyName: 'Mango',
        buddyAnimal: 'fox',
      );
      final message = StoryPromptBuilder.userMessage(prompt);

      expect(
        message,
        contains('Page text: ${const ReaderPolicy().storyTextRule}'),
      );
    });

    test('a 2-4 listener gets the listener page rule', () {
      final prompt = StoryPromptBuilder.build(
        parentText: '',
        value: 'Kindness',
        child: makeChild('Zayan'),
        buddyName: 'Mango',
        buddyAnimal: 'fox',
      );
      final message = StoryPromptBuilder.userMessage(prompt);

      expect(
        message,
        contains('Page text: ${const ListenerPolicy().storyTextRule}'),
      );
    });

    // ── The child's favourite character becomes the hero (decision 042) ──
    test('a favourite character is the hero, with its look line', () {
      final prompt = StoryPromptBuilder.build(
        parentText: '',
        value: 'Kindness',
        child: makeChild('Zayan'),
        buddyName: 'Mango',
        buddyAnimal: 'fox',
        favouriteCharacter: 'Doraemon',
      );
      final message = StoryPromptBuilder.userMessage(prompt);

      expect(prompt.favouriteCharacter, 'Doraemon');
      expect(message, contains('Hero: Doraemon.'));
      expect(
        message,
        contains("Hero's look: ${FavouriteCharacters.lookOf('Doraemon')}"),
      );
      expect(message, isNot(contains('Mango')));
    });

    test("the child's name becomes the famous hero's name", () {
      final prompt = StoryPromptBuilder.build(
        parentText: 'Zayan will not share his toys',
        value: '',
        child: makeChild('Zayan'),
        buddyName: 'Mango',
        buddyAnimal: 'fox',
        favouriteCharacter: 'Pikachu',
      );

      expect(prompt.behaviour, 'Pikachu will not share his toys');
    });

    test('no favourite character: the buddy is the hero, as before', () {
      final prompt = StoryPromptBuilder.build(
        parentText: '',
        value: 'Kindness',
        child: makeChild('Zayan'),
        buddyName: 'Mango',
        buddyAnimal: 'fox',
      );
      final message = StoryPromptBuilder.userMessage(prompt);

      expect(message, contains('Hero: Mango the fox.'));
      expect(message, isNot(contains("Hero's look")));
    });

    test('a famous hero never gets its name into picture text', () {
      final prompt = StoryPromptBuilder.build(
        parentText: '',
        value: 'Kindness',
        child: makeChild('Zayan'),
        buddyName: 'Mango',
        buddyAnimal: 'fox',
        favouriteCharacter: 'Doraemon',
      );

      expect(
        StoryPromptBuilder.imageText('Doraemon waves in the garden.', prompt),
        'the hero waves in the garden.',
      );
    });

    test(
      'the system prompt keeps a famous hero gentle and unnamed in pictures',
      () {
        final rules = StoryPromptBuilder.systemPrompt.toLowerCase();

        expect(rules, contains('famous cartoon character'));
        expect(rules, contains('never copy lines'));
        expect(rules, contains("copy the hero's look"));
      },
    );

    // ── The full look always reaches FLUX, even if the model shortened it (decision 043) ──
    test("heroSheet puts the full look into the hero's first sheet line", () {
      final prompt = StoryPromptBuilder.build(
        parentText: '',
        value: 'Kindness',
        child: makeChild('Zayan'),
        buddyName: 'Mango',
        buddyAnimal: 'fox',
        favouriteCharacter: 'Doraemon',
      );
      const sheet =
          'The blue robot cat: round, blue, red collar.\n'
          'The yellow duck: small, yellow, blue scarf.';

      final fixed = StoryPromptBuilder.heroSheet(sheet, prompt);

      expect(
        fixed.split('\n').first,
        'The blue robot cat: ${FavouriteCharacters.lookOf('Doraemon')}',
      );
      expect(
        fixed.split('\n').last,
        'The yellow duck: small, yellow, blue scarf.',
      );
    });

    test('heroSheet leaves the sheet alone when the buddy is the hero', () {
      final prompt = StoryPromptBuilder.build(
        parentText: '',
        value: 'Kindness',
        child: makeChild('Zayan'),
        buddyName: 'Mango',
        buddyAnimal: 'fox',
      );
      const sheet = 'The fox: small, orange, green scarf.';

      expect(StoryPromptBuilder.heroSheet(sheet, prompt), sheet);
    });

    test('imageText swaps the buddy name for the animal', () {
      final prompt = StoryPromptBuilder.build(
        parentText: '',
        value: 'Kindness',
        child: makeChild('Zayan'),
        buddyName: 'Mango',
        buddyAnimal: 'fox',
      );

      expect(
        StoryPromptBuilder.imageText('Mango hugs a friend.', prompt),
        'the fox hugs a friend.',
      );
    });

    test('the system prompt keeps stories gentle and age-appropriate', () {
      final rules = StoryPromptBuilder.systemPrompt.toLowerCase();

      expect(rules, contains('aged 2 to 7'));
      expect(rules, contains('violence'));
      expect(rules, contains('exactly 12 pages'));
    });

    // ── Story shape (decisions 031, 032) ──
    test(
      'the system prompt asks for one connected story with a clear shape',
      () {
        final rules = StoryPromptBuilder.systemPrompt.toLowerCase();

        expect(rules, contains('page text rule in the request'));
        expect(rules, contains('one connected little adventure'));
        expect(rules, contains('never a list of routines'));
        expect(rules, contains('a small everyday problem'));
        expect(rules, contains('the good thing is the lesson itself'));
        expect(rules, contains('never by a name'));
        expect(rules, contains('never by name'));
        expect(rules, contains('each page also has a motion line'));
        expect(rules, contains('slow_zoom_in, slow_zoom_out, pan_left'));
        expect(rules, contains('stars_twinkle'));
      },
    );
  });
}
