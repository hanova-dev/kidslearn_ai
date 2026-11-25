/// Sound swaps that young children make while their speech is still growing (decision 039).
///
/// Each pair is two Double Metaphone sound codes; a swap costs half a mistake in [Levenshtein.soundDistance].
class ChildSoundSwaps {
  // ── The swaps, with an example of each ──
  /// 0 = th, X = sh/ch, J = j or soft g, F = f/v, P = p/b, T = t/d, K = k/g/c.
  static const List<String> pairs = [
    '0T', // "da" for "the", "tree" for "three"
    '0F', // "fink" for "think"
    '0S', // a lisp: "thun" for "sun"
    'ST', // "tun" for "sun"
    'KT', // "tat" for "cat", "Mando" for "Mango"
    'JT', // "diddles" for "giggles"
    'XS', // "sip" for "ship"
    'RW', // "wabbit" for "rabbit"
    'RL', // "lun" for "run"
    'LW', // "wion" for "lion"
    'FP', // "bery" for "very"
  ];

  /// Cost of one swap: half of a normal change.
  static const double swapCost = 0.5;

  // ── Is this change a child swap? ──
  /// True when [a] and [b] are different codes that form one of the [pairs], in either order.
  static bool isSwap(String a, String b) {
    if (a == b) {
      return false;
    }
    return pairs.contains(a + b) || pairs.contains(b + a);
  }
}
