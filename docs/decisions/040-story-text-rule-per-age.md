# 040 — Story text rule per age: 22–25 simple words per page

- **Date:** 2026-11-25 · **Status:** Accepted (team choice, 25 Nov) · **FR:** FR-STORY-02, FR-HCI-01 · changes decision 032 (2–3 sentences, 20–40 words for every age)

**Context:**
- In the pilot the stories used hard words ("flickers", "forgetting", "adventure") and up to 29 words per page; the same rule was used for ages 2–4 and 5–7.

**Decision:**
- `AgeExperiencePolicy.storyTextRule` (Listener and Reader) is sent as a `Page text:` line in the story request; `StoryPrompt` carries the child's `ageGroup`.
- Both ages: 2 or 3 short sentences, **22 to 25 words** per page, at most 10 words per sentence, simple everyday words. Listeners: sound words and one repeated happy line. Readers: short words a beginner can sound out, plus a short list of hard words to avoid.
- The team first tried 10–20 words for readers (tested: 9–14 words, 2 long words) and then chose to keep about the old length with simple words.

**Alternatives:** 10–20 words for readers only; one shorter rule for every age.

**Consequences:** On the Pixel 7 a new 5–7 story had 20–25 words per page (average 22) and 3 long words in 12 pages (was 13–25). The model mostly, not always, follows the avoid-list ("whispers" once). Old stories are unchanged.
