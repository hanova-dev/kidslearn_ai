import 'package:flutter_test/flutter_test.dart';
import 'package:kidslearn_ai/core/constants/favourite_characters.dart';

void main() {
  // ── The list on Create story (decision 042) ──
  test('there are at least 15 favourite characters', () {
    expect(FavouriteCharacters.all.length, greaterThanOrEqualTo(15));
  });

  test('every name is filled in and appears only once', () {
    final seen = <String>{};
    for (final name in FavouriteCharacters.all) {
      expect(name.trim(), isNotEmpty);
      expect(seen.add(name), isTrue, reason: '$name is listed twice');
    }
  });

  test('the list has the characters the team chose', () {
    expect(FavouriteCharacters.all, contains('Doraemon'));
    expect(FavouriteCharacters.all, contains('Pikachu'));
    expect(FavouriteCharacters.all, contains('Motu Patlu'));
  });

  // ── A fixed look per character, so every page draws the same friend ──
  test('every character has a look line', () {
    for (final name in FavouriteCharacters.all) {
      expect(FavouriteCharacters.lookOf(name).trim(), isNotEmpty, reason: name);
    }
  });

  test('a look line never contains the character name (FLUX writes names)', () {
    for (final name in FavouriteCharacters.all) {
      final look = FavouriteCharacters.lookOf(name).toLowerCase();
      for (final word in name.toLowerCase().split(' ')) {
        if (word.length > 3) {
          expect(look, isNot(contains(word)), reason: '$name: $word');
        }
      }
    }
  });

  test('an unknown name has no look line', () {
    expect(FavouriteCharacters.lookOf('Batman'), '');
  });
}
