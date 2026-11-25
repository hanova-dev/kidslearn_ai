# 039 — Fair scoring for young children: Whisper hint and child sound swaps

- **Date:** 2026-11-25 · **Status:** Accepted (team choice, 25 Nov) · **FR:** FR-STT-02, FR-SCORE-02, FR-SCORE-03, FR-SCORE-04, FR-SCORE-05 · deviates from SRS 8.1.3 (plain Levenshtein)

**Context:**
- First pilot on the Pixel 7: a 6-year-old read well for his age, but 4 pages gave 7 red and 10 amber words. A temporary log (removed) showed what Whisper heard.
- Most red words: Whisper chose other real words ("crayons" → "heavens", "fox" → "fort", "big oak tree" → "bed of the"). The rest: normal child sound swaps ("Mango" → "Mando", "giggles" → "diddles").

**Decision:**
- Send the page text to Groq Whisper as the optional `prompt` field (docs checked 25 Nov: at most 224 tokens, same language as the audio); cut to 600 letters. `SpeechToTextService.startListening` gets an optional `hint`; the phone recogniser ignores it.
- `ChildSoundSwaps` (pure Dart): 11 pairs of Double Metaphone codes (th↔t/d, th↔f, th↔s, s↔t, k↔t, j↔t, sh↔s, r↔w, r↔l, l↔w, f↔p). `Levenshtein.soundDistance` counts such a change as 0.5; the scorer uses it.
- English NEAR_MISS starts at 0.50 (margin 0.30, was 0.25). CORRECT stays at 0.80.

**Alternatives:** Whisper hint only (child swaps stay red); lowering CORRECT to 0.65 (clearly wrong words turn green more often).

**Consequences:**
- Same child after the fix, 6 pages: 65 of 66 words green, 1 amber, 0 red ("Mando" → 0.83, green). Wrong words stay red ("run" for "jump" 0.17).
- The hint biases Whisper toward the page words, so a mumbled word may be heard as correct more often; a skipped word is still red. Scoring speed is still far below 300 ms. 15 new tests; 3 old examples changed.
