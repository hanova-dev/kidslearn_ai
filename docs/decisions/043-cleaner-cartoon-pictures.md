# 043 — Cleaner cartoon pictures: new style text and a character count; steps stay at 4

- **Date:** 2026-11-27 · **Status:** Accepted (team request "improve the characters more", 27 Nov) · **FR:** FR-ILLUS-01

**Context:**
- After decision 042 the team wanted favourite characters closer to the originals. Exact copies of studio designs are not a goal (they belong to the studios), but cleaner, steadier pictures help every story.
- Cloudflare docs (checked 27 Nov): FLUX.1 schnell `steps` default 4, maximum 8; pricing is per 512×512 tile and per step; free allocation 10,000 neurons per day. 8 steps costs about twice the free allowance of 4 (roughly 104 instead of 173 pictures a day by our reading; the docs allow a stricter reading of about 30 instead of 57).

**Test (same Pikachu page, scratch script, not in the app):** old wording at 4 steps; new wording at 4 steps (twice); new wording at 8 steps (twice).
- New wording gave clean outlines and flat colours; the hero's details (black-tipped ears, red cheeks, zigzag tail) stayed clear in both 4-step pictures.
- 8 steps was not better: one picture added an extra bird, the other put the bird's hat on the hero.

**Decision:**
- `FluxIllustrator.styleText`: "children's picture-book cartoon illustration, clean bold outlines, flat bright colours, simple rounded shapes … Every character looks exactly as described, with every detail" (no-writing sentence kept).
- `buildPrompt` says how many characters are in the picture: "Exactly two characters in this picture and nobody else: …" (old one-sentence sheets keep "Characters:").
- `AppConfig.imageSteps` stays 4.
- `StoryPromptBuilder.heroSheet`: with a famous hero, the app writes the full fixed look line into the hero's sheet line (the first line, as the rules ask) before drawing, because on the phone the model once shortened the look line and dropped details.

**Alternatives:** 8 steps (no clear gain, half the free pictures per day); another model on Workers AI (more testing than the time before 2 Dec allows).

**Consequences:**
- Pixel 7 (27 Nov), "Doraemon Shares Kindness", two new versions: a clean cartoon style and the same hero on every page; with `heroSheet` every page showed the big white face, red nose, whiskers, red collar with yellow bell, white belly and pocket. FLUX still draws cat ears, and once drew the hero twice with an extra character.
- 6 new tests (339 in total). Images in `notes/images/m3_cleaner_pictures_2026-11-27/`.
