import 'package:flutter_test/flutter_test.dart';
import 'package:kidslearn_ai/algorithms/child_sound_swaps.dart';

void main() {
  // ── Common swaps of young children, in sound codes ──
  test('th said as t or d, f or s is a child swap', () {
    expect(ChildSoundSwaps.isSwap('0', 'T'), isTrue);
    expect(ChildSoundSwaps.isSwap('0', 'F'), isTrue);
    expect(ChildSoundSwaps.isSwap('0', 'S'), isTrue);
  });

  test('r said as w or l, and k said as t, are child swaps', () {
    expect(ChildSoundSwaps.isSwap('R', 'W'), isTrue);
    expect(ChildSoundSwaps.isSwap('R', 'L'), isTrue);
    expect(ChildSoundSwaps.isSwap('K', 'T'), isTrue);
  });

  test('a swap works in both directions', () {
    expect(ChildSoundSwaps.isSwap('T', '0'), isTrue);
    expect(ChildSoundSwaps.isSwap('W', 'R'), isTrue);
    expect(ChildSoundSwaps.isSwap('S', 'X'), isTrue);
  });

  test('other changes and equal sounds are not swaps', () {
    expect(ChildSoundSwaps.isSwap('M', 'K'), isFalse);
    expect(ChildSoundSwaps.isSwap('P', 'S'), isFalse);
    expect(ChildSoundSwaps.isSwap('T', 'T'), isFalse);
  });
}
