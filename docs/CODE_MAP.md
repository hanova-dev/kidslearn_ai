# KidsLearn AI — Code map

Use this when an evaluator says "show us the code for this screen / this button / this function".
Line numbers were checked on 27 Nov 2026 (commit after decision 042). If a number moved, search the function name.

## How to jump to code in 5 seconds

- **Android Studio:** `Ctrl+Shift+N`, type `login_screen.dart:34` → opens the file at line 34.
- **VS Code:** `Ctrl+P`, type `login_screen.dart:34`.
- **Find a button by its text:** `Ctrl+Shift+F` (search in files) for the label, e.g. `'Create story'`.
- **Naming rule we follow:** a file is named after its main class in snake_case: `PhoneticScorer` → `phonetic_scorer.dart`, `CreateStoryScreen` → `create_story_screen.dart`. Screens end in `_screen.dart`, Riverpod controllers in `_controller.dart` or `_provider.dart`, adapters are named after their service (`GroqWhisperTranscriber`, `FluxIllustrator`), as in the SRS class diagram (Figure 7.2).
- **Folders:** `screens/` = what you see, `controllers/` = what happens when you tap, `services/` = Groq / Cloudflare / phone voice and microphone, `algorithms/` = pure Dart (scoring, motion), `data/` = SQLite and Firebase.

## 1. Screens (route → file → class)

| Screen | Route | File | Class |
|---|---|---|---|
| Splash | `/splash` | `lib/features/auth/screens/splash_screen.dart` | `SplashScreen` |
| Log in / Sign up | `/login` | `lib/features/auth/screens/login_screen.dart` | `LoginScreen` |
| Parental gate (maths) | `/gate` | `lib/features/auth/screens/parental_gate_screen.dart` | `ParentalGateScreen` |
| Parent home | `/parent` | `lib/features/children/screens/parent_home_screen.dart` | `ParentHomeScreen` |
| Add child | `/add-child` | `lib/features/children/screens/add_child_screen.dart` | `AddChildScreen` |
| Who's reading | `/who` | `lib/features/children/screens/who_is_reading_screen.dart` | `WhoIsReadingScreen` |
| Path map | `/path` | `lib/features/reading/screens/path_map_screen.dart` | `PathMapScreen` |
| Create story | `/create-story` | `lib/features/stories/screens/create_story_screen.dart` | `CreateStoryScreen` |
| Story generating | `/story-generating` | `lib/features/stories/screens/story_generating_screen.dart` | `StoryGeneratingScreen` |
| Story preview / approve | `/story-preview` | `lib/features/stories/screens/story_preview_screen.dart` | `StoryPreviewScreen` |
| Story library | `/library` | `lib/features/stories/screens/story_library_screen.dart` | `StoryLibraryScreen` |
| Story viewer (ages 2–4) | `/story` | `lib/features/reading/screens/story_viewer_screen.dart` | `StoryViewerScreen` |
| Reader Mode (ages 5–7) | `/read` | `lib/features/reading/screens/reader_screen.dart` | `ReaderScreen` |
| Story complete | `/story-complete` | `lib/features/reading/screens/story_complete_screen.dart` | `StoryCompleteScreen` |

All routes and both guards (signed in, parental gate): `lib/app/router.dart:81` (`buildRouter`, `redirect` at line 84).

## 2. Buttons → the function they run

| Screen | Button (text on screen) | Runs | Where the real work is |
|---|---|---|---|
| Log in | **Log in** / **Create account** | `_submit` `login_screen.dart:34` | `LoginController.logIn` `login_controller.dart:14` → `FirebaseAuthRepository.logIn` `firebase_auth_repository.dart:28`, `signUp` `firebase_auth_repository.dart:15` |
| Log in | **Forgot password?** | `_forgotPassword` `login_screen.dart:50` | `firebase_auth_repository.dart:38` (`sendPasswordReset`) |
| Parental gate | digit keys | `_addDigit` `parental_gate_screen.dart:29` | question: `GateQuestion` `gate_question.dart:4` |
| Parental gate | delete key | `_deleteDigit` `parental_gate_screen.dart:35` | |
| Parental gate | **OK** | `_check` `parental_gate_screen.dart:42` | unlocks `parentUnlockProvider` (`parent_unlock.dart`) |
| Parental gate | **Back to stories** | `parental_gate_screen.dart:131` | |
| Parent home | **Create a story** / **Add a reader** | `parent_home_screen.dart:100` / `:106` | |
| Parent home | profile menu: **Go to child mode** / **Log out** | `_onMenu` `parent_home_screen.dart:21` | locks the parent area again (`parent_unlock.dart`) |
| Add child | buddy faces, age cards | `add_child_screen.dart:124`, `:183` | |
| Add child | **Start the adventure** | `_save` `add_child_screen.dart:37` | `AddChildController.save` `add_child_controller.dart:17` |
| Who's reading | a child's card | `_pick` `who_is_reading_screen.dart:21` | `activeChildProvider` (`active_child.dart`) |
| Who's reading | **Grown-ups** | `who_is_reading_screen.dart:105` | goes through the gate (router) |
| Create story | value chips | `_pickValue` `create_story_screen.dart:68` | chips: `story_value_picker.dart` |
| Create story | favourite character chips (the hero) | `_pickCharacter` `create_story_screen.dart:76` | chips: `favourite_character_picker.dart`; names and look lines: `FavouriteCharacters.lookOf` `favourite_characters.dart:77` |
| Create story | **Create story** | `_create` `create_story_screen.dart:44` | `StoryInputCheck.check` `story_input_check.dart:6` → `StoryCreationController.create` `story_creation_controller.dart:27` |
| Story generating | **Preview story** / **Try again** / **Back to home** | `story_generating_screen.dart:100` / `:107` / `:114` | `retry` `story_creation_controller.dart:96` |
| Story preview | **Approve for …** | `_approve` `preview_actions.dart:22` | `StoryPreviewController.approve` `story_preview_controller.dart:24` |
| Story preview | **Make a new version** | `_makeNewVersion` `preview_actions.dart:43` | `regenerate` `story_creation_controller.dart:68` |
| Story preview | **Delete story** | `_delete` `preview_actions.dart:64` | |
| Story preview | **Draw pictures again** | `_redraw` `story_preview_screen.dart:125` | `redraw` `story_preview_controller.dart:45` |
| Path map | a story stone | `_openStory` `path_map_screen.dart:21` | `pathMapProvider` (`path_map_provider.dart`) |
| Story viewer | speaker (**Read aloud**) | `_readAloud` `story_viewer_screen.dart:58` | `NarrationTracker.narrate` `narration_tracker.dart:34` → `DeviceTtsNarrator.speak` `device_tts_narrator.dart:34` |
| Story viewer | ← / → | `_goTo` `story_viewer_screen.dart:80`, `_next` `:89` | last page: `StoryFinisher.finish` `story_finisher.dart:43` |
| Reader Mode | microphone (**Tap and read**) | `_startReading` `reader_screen.dart:73` | `ReadingController.startReading` `reading_controller.dart:16` |
| Reader Mode | stop | `_stopReading` `reader_screen.dart:98` | `finishReading` `reading_controller.dart:22` → `PhoneticScorer.scoreSentence` |
| Reader Mode | **Read again** / **Next page** | `_readAgain` `reader_screen.dart:139`, `_next` `:149` | |
| Story complete | **Next adventure** / **Read it again** | `story_complete_screen.dart:121` / `:135` | |
| Every child screen | yellow Home button | `child_home_button.dart:24` | |

## 3. Main functions by module

**M1 Accounts and safety** — router guards `router.dart:84`; maths question `gate_question.dart:15`; child profile model `child_profile.dart`; age rules `AgeExperiencePolicy.of` `age_experience_policy.dart:10`; theme `app/theme.dart`, colours `app/app_colors.dart`.

**M2 Story generation** — `StoryCreationController.create` `story_creation_controller.dart:27` (draft saved before the network call), `_writeAndDraw` `:106`; name redaction `StoryPromptBuilder.redactName` `story_prompt_builder.dart:93`; rules for the model `systemPrompt` `:11`; request text `userMessage` `:171` (the favourite character as hero, with its look line); picture text without names `imageText` `:144`; full hero look for FLUX `heroSheet` `:158`; Groq call `GroqStoryGenerator.generateNarrative` `groq_story_generator.dart:70`; SQLite `sqlite_story_repository.dart`, tables `AppDatabase.upgradeTables` `app_database.dart:33`.

**M3 Illustration** — `SceneDrawer.draw` `scene_drawer.dart:29`; FLUX call `FluxIllustrator.renderScene` `flux_illustrator.dart:98`, picture style `styleText` `:28`, full prompt `buildPrompt` `:82`; fallback `PlaceholderIllustrator.renderScene` `placeholder_illustrator.dart:16`; picture files `ImageFileStore.save` `image_file_store.dart:15`.

**M4 Speech to text** — Whisper `GroqWhisperTranscriber.startListening` `groq_whisper_transcriber.dart:46`, request `_send` `:86`; switch to the phone `SpeechToTextWithFallback.stopListening` `speech_to_text_with_fallback.dart:29`; phone recogniser `DeviceSpeechRecognizer.startListening` `device_speech_recognizer.dart:25`.

**M5 PhoneticScorer** — `scoreSentence` `phonetic_scorer.dart:24`, `score` `:59`, `similarityOf` `:73`; `WordAligner.tokenize` `word_aligner.dart:8`, `align` `:24`; `DoubleMetaphone.encode` `double_metaphone.dart:8`; `Levenshtein.distance` `levenshtein.dart:8`, `soundDistance` `:42`; `ChildSoundSwaps.isSwap` `child_sound_swaps.dart:26`; stars `SentenceCheck.stars` `sentence_check.dart:13`, word to practise `:47`.

**M6 Reading screens** — see section 2 (Story viewer, Reader Mode, Path map, Story complete).

**M11 Motion comic** — motion line parser `motion_directive_parser.dart:63`; camera `SceneChoreographer.timelineFor` `scene_choreographer.dart:13`; player widget `motion_scene_player.dart`; effects `AmbientEffect.statesAt` `ambient_effect.dart:77`; slow-phone switch `FrameDropDetector.addFrame` `frame_drop_detector.dart:21`.

## 4. Where settings live

| What | File |
|---|---|
| Model IDs, endpoints, keys, limits | `lib/app/app_config.dart` |
| Which adapter is used (Groq/Whisper/FLUX/phone) | `lib/app/providers.dart` (story `:61`, pictures `:69`, speech `:89`) |
| Age differences (text size, motion, story text rule) | `lib/policy/age_experience_policy.dart` |
| Value chips / favourite characters / buddies | `lib/core/constants/story_values.dart`, `favourite_characters.dart`, `buddies.dart` |
| Read-aloud voice, speed, pitch | `lib/services/device_tts_narrator.dart` |
| Scoring thresholds and child sound swaps | `lib/algorithms/phonetic_scorer.dart`, `child_sound_swaps.dart` |
