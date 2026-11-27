# 042 — Favourite character as the story's hero; a code map for the viva

- **Date:** 2026-11-27 · **Status:** Accepted (supervisor request; team choices 27 Nov) · **FR:** FR-STORY-01, FR-STORY-02, FR-STORY-06, FR-STORY-08, new FR-STORY-10 · not in SRS 12.6 (added at the supervisor's request) · renumbered from FR-STORY-09 on 28 Nov, because SRS v1.2 already uses FR-STORY-09 for the safety classifier

**Context:**
- The supervisor asked for two things: (1) children have favourite cartoon characters, so the parent should be able to pick one on Create story (at least 15); (2) we must be able to show the code of any screen, button or function quickly in the viva.
- The buddy is the hero by default (name redaction FR-STORY-08, character sheet, same-looking pictures). FLUX.1 schnell draws only from words and writes names it sees as text in the picture (decision 021); it cannot take a reference image.

**Decision:**
- `FavouriteCharacters.all` (16 names) and a `FavouriteCharacterPicker` ("Favourite character as hero (optional)") on Create story. When one is picked, **that character is the hero** of the story instead of the buddy; with none picked, the buddy stays the hero as before.
- Each character has a fixed **look line** (`FavouriteCharacters.looks`, never containing the name). The request says `Hero: Doraemon.` and `Hero's look: …`; the model copies the look line word for word into the hero's character-sheet line, which FLUX receives with every page, and calls the hero only by a short label in picture prompts. `imageText` also turns the name into "the hero" as a safety net.
- The child's real name in the parent's text becomes the famous hero's name ("Zayan won't share" → "Pikachu won't share").
- System prompt: keep a famous hero kind and gentle; never copy lines, songs or catchphrases from their show.
- Saved as `stories.favourite_character` (SQLite version 5, `ALTER TABLE … DEFAULT ''`), so "Make a new version" and "Draw pictures again" keep it.
- `docs/CODE_MAP.md`: every screen, button and main function with `file:line`, checked by a script. One file renamed to follow the rule "file name = main class": `path_road.dart` → `path_road_painter.dart`.

**How we got here (27 Nov, Pixel 7):** first the character joined as the hero's best friend, with no look line: FLUX drew a generic robot cat that changed every page. With look lines it became a steady lookalike. The team then asked for the character as the hero and for the exact TV pictures. The free model cannot copy official pictures, and pasting the studios' artwork into the app was rejected (it belongs to the studios; demo-only; not publishable), so the team chose AI lookalikes.

**Alternatives:** the character as best friend (first version); pasting the official pictures onto each page (exact look, but studio artwork in the app); renaming many files (risky five days before the evaluation).

**Consequences:**
- Pictures are steady lookalikes, not the TV originals (Doraemon still had cat ears because FLUX cannot follow "no ears"; Pikachu came out close). Famous characters belong to their owners: fine for a university prototype, a public release would need permission or must remove the list.
- Pixel 7: database 4 → 5 kept all 7 stories; "Pikachu Learns Kindness" had Pikachu as hero (in the text on 7 of 12 pages, the buddy not at all), one picture prompt contained the name and the safety net replaced it.
- 17 new tests (333 in total). `create_story_screen.dart` is 211 lines (aim < 200).
