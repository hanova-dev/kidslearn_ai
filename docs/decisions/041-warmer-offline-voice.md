# 041 — A warmer offline read-aloud voice, chosen by ear

- **Date:** 2026-11-25 · **Status:** Accepted (team choice, 25 Nov) · **FR:** FR-TTS-01, FR-TTS-02, FR-TTS-03

**Context:** In the pilot the read-aloud voice sounded robotic. `DeviceTtsNarrator` used the phone's default voice at pitch 1.0.

**Decision:**
- We listed the Pixel 7's English voices (26 offline, each also online) with a temporary build and the team listened to four offline candidates (US `sfg`, US `tpf`, British `gba`, Indian English `ena`). The team chose **`en-us-x-sfg-local`**.
- `DeviceTtsNarrator.storyVoiceFor('en')` asks for it with `setVoice`; pitch 1.1 (`storyPitch`); speed stays 0.4. A phone without this voice keeps its default voice.

**Alternatives:** an online AI voice (needs internet, so not for the offline demo; a new service and a free-tier check); the online copy of the same voice (needs internet).

**Consequences:** Works offline; on the Pixel 7 the log showed `en-us-x-sfg` loading and speaking. Other phones may sound different. Lumi's mouth still follows the voice's word events. 3 new tests.
