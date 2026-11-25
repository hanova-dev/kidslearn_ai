import 'package:flutter_test/flutter_test.dart';
import 'package:kidslearn_ai/algorithms/levenshtein.dart';

void main() {
  // ── Edit distance (SRS 8.1.3, FR-SCORE-02) ──
  test('equal texts have distance 0', () {
    expect(Levenshtein.distance('', ''), 0);
    expect(Levenshtein.distance('ALFNT', 'ALFNT'), 0);
  });

  test('an empty text needs one insert per letter', () {
    expect(Levenshtein.distance('', 'ABC'), 3);
    expect(Levenshtein.distance('ABC', ''), 3);
  });

  test('one change, insert or delete costs 1', () {
    expect(Levenshtein.distance('RPT', 'WPT'), 1);
    expect(Levenshtein.distance('KT', 'KTS'), 1);
    expect(Levenshtein.distance('KTS', 'KT'), 1);
  });

  test('the classic examples', () {
    expect(Levenshtein.distance('kitten', 'sitting'), 3);
    expect(Levenshtein.distance('flaw', 'lawn'), 2);
  });

  test('the order of the two texts does not matter', () {
    expect(
      Levenshtein.distance('sunday', 'saturday'),
      Levenshtein.distance('saturday', 'sunday'),
    );
  });

  // ── Sound distance: a child swap costs half (decision 039) ──
  test('sound distance: equal codes cost 0, a child swap costs 0.5', () {
    expect(Levenshtein.soundDistance('MNK', 'MNK'), 0.0);
    expect(Levenshtein.soundDistance('MNK', 'MNT'), 0.5);
    expect(Levenshtein.soundDistance('RPT', 'WPT'), 0.5);
  });

  test('sound distance: other changes, inserts and deletes still cost 1', () {
    expect(Levenshtein.soundDistance('MNK', 'MNP'), 1.0);
    expect(Levenshtein.soundDistance('KT', 'KTS'), 1.0);
    expect(Levenshtein.soundDistance('', 'ABC'), 3.0);
  });

  test('sound distance is never more than the plain distance', () {
    const pairs = [
      ['0R', 'TR'],
      ['KRYNS', 'HFNS'],
      ['JKLS', 'TTLS'],
      ['FLKRS', 'FLTRS'],
    ];
    for (final pair in pairs) {
      expect(
        Levenshtein.soundDistance(pair[0], pair[1]),
        lessThanOrEqualTo(Levenshtein.distance(pair[0], pair[1])),
      );
    }
  });
}
