# Session handoff • 2026-12-13

## Math Rally garage

Updated the existing Flutter game and reused the iOS rally audio bridge. All tracks use four options and stay within 20, including Neon City trick turns and pit stops. Keep the three-win entry gate and three-answer bonus. A first miss lowers speed and allows a retry on the same problem. A corrected retry can count toward a vehicle, while rank uses the first answer. A second miss or timeout goes to the worked pit stop.

Each ten-question race provides one unlock opportunity. Solve all ten with at most 50 seconds total active thinking time including retries. Pause, transitions and bonus turns are excluded. Garage level equals unlocked vehicle count. Progress stores garageV1 with selected vehicle and level. See lib/garage.dart, lib/race.dart and lib/rally_track.dart. The Rocket preview used a fictional unlocked garage on iPhone and iPad. The first widget check needed bounded animation waits for the continuous track. All ten focused race checks then passed. Next check real device audio and accessibility. Full suite deferred.

# Session handoff • 2026-12-12

## Subtraction challenge

The dashboard and Chapter 4 open lib/subtraction_page.dart. The first set follows the printable packet under output/pdf. Later rounds use local seeded generation in lib/subtraction.dart. Five items each cover hops, bridges, related facts and stories. Tapping a space marks it without counting for the child. A bridge requires both jumps and the total. Each confirmed answer is saved locally under subtractionV1. Submission shows separate core and stretch scores, then missed questions first with worked explanations. Starting another round replaces the last review. These optional scores do not count toward race unlocks or grade-level readiness.

Checked the iPhone number line and iPad bridge in simulator previews. Staggered tightly spaced labels. The interaction check first tapped a decorative arrow, so the keypad now has a labeled Next box button. Three targeted tests passed including 64 draws, paper answers, storage, wrong bridge steps, invalid answers and the submit flow. Flutter analysis passed for lib and test/subtraction_test.dart. Rebuilt the main debug app, installed and launched on both simulators. Full suite and physical devices deferred. Next check large text, spoken equations and finger placement on a real phone. Review item difficulty with an educator before using results for instruction.

## Illustrated Grade 1 chapters

All 65 goals across 13 chapters have offline visuals in lib/lesson_visual.dart and lib/coin_lab.dart. Pictures use the original draw from taskFor. Chapter quizzes, follow-up practice and Math Garden reuse the models. Existing saved question order and choice keys remain unchanged. The guided lesson shows the strategy, model and answer. Independent turns reveal a hint after a miss. Chapter quiz feedback still waits for submission.

Chapter 11 opens Know your coins on the nickel. Explore heads and tails, find one of four classic coins among shuffled photos, then practice value recognition. Count coins lets children tap nickels in order to count by fives. The quarter is included in exploration and the unscored hunt. The existing scored value questions still use the penny, nickel and dime. See [coin sources and credits](COIN_IMAGES.md).

Flutter analysis clean. Simulator previews covered a sheet of the 63 drawn models, the nickel explorer, a simulated wrong dime choice and a 20-frog example. The first preview exposed weak grouping. The revised example separates the groups and starts counting from the larger one. Fixed a temporary credits dialog build error. The normal debug app built, included all eight photos and launched on iPad and iPhone. Full tests, physical devices, spoken audio and a complete playthrough were deferred. Next, review the visuals with an educator, check large text, VoiceOver and resumed quizzes, and compare recognition using real coins including newer designs. No claims of measured school improvement.

## App icon
Updated all 15 iOS AppIcon assets with Pip holding a yellow plus sign. The 1024px PNG is the in-repo master. Reviewed 180px and 40px previews. Simulator build installed on iPad and iPhone.

## Latest • Math Rally redesign

The static lanes and brief wrong-answer flash were replaced by lib/rally_track.dart and lib/pit_stop.dart. Use Pine Valley through 10, Sunset Bay through 20 and optional Neon City for advanced work. A correct answer passes a rival. The clock waits during a worked example and optional practice. Separate race accuracy by operation from practice and the bonus. On Race again, use up to three misses from the previous ten in new questions. Game data stays outside learning evidence.

Visual previews on iPhone and iPad covered the starting grid, an untimed explanation after a simulated timeout and a two-digit challenge. Corrected car proportions and added animated counters after preview. The suite was deferred per owner preference. No measured school-score improvement yet.

## Previous • Math Garden

Home and submitted chapter quizzes now open Math Garden. See lib/garden.dart for selection and review scheduling, lib/garden_art.dart for flower animation and lib/garden_page.dart for the untimed three-question flow. Progress.garden saves a single in-progress activity and up to 13 blooms with review cues under gardenV1. Clear Learner removes them with the other active data. Rationale and sources in DECISIONS.md.

Flutter analysis clean for lib. Debug simulator build succeeded and launched on iPad and iPhone. Test suite and manual playthrough deferred per owner's testing preference. When requested, check restart after first miss, save failure and retry, a 48-hour return, and that no garden actions change quiz scores. These local changes include the earlier repeatable quiz work.

## Previous • repeatable chapter quizzes

Each new chapter quiz saves a drawV2 list of goal IDs and variations, two draws per goal. New arithmetic uses 0–20 and retains tighter chapter limits. Counting, comparison and place value still cover larger quantities. Keep the legacy taskFor branch for pre-update quizzes. Review and follow-up use the saved goal order. Tests updated but not run per owner preference.

## Previous • welcome, course and continuation

Implemented local optional display name with Pip fallback, dashboard, 13 chapters with 65 short draft lessons and ten-item checks, stored course progress and optional five-item practice after course quizzes and Star Sprint. Existing Addition and Pond pals remain separate. Course uses versioned courseV1 seed and choice indices. Preserve generator behavior for stored answers. The comparison activity animates pairs. Other models, richer feedback, delayed checks for the new course and educator review remain open.

Last run found a duplicate subtraction prompt between count-back and stop-at-ten tasks. Changed count-back to number-line language. Owner requested no further testing. No test rerun after that change. The requested iOS debug build succeeded and was installed and launched on the iPad and iPhone simulators.

## Previous • race speed and audio

Math Rally now starts with four facts within 5 and continues within 10. Timer and advanced two-digit track are independent opt-ins. Correct answers give cumulative +10 mph through 3 seconds, +7 through 6 and +4 thereafter. All pass one car. App mute overrides a local sound toggle. Five original WAVs use a separate iOS player. Replay starts at zero speed. No learning records changed.

47 tests passed. Flutter analysis clean. Simulator build includes the five cues and launched on iPad and iPhone. Auditioned source clips and a music loop seam with a turbo cue. Native speaker output and physical device timing are unverified. Next address voluntary continuation in learning rounds, onboarding and the dedicated dashboard. The chapter expansion remains planned.

## Previous • family playtest and plan
App checkpoint 794b578 passed 43 Flutter tests and analysis. No new application changes in this planning pass. The [playtest plan](GRADE1_PLAYTEST_PLAN.md) and [Katy topic evidence](CURRICULUM_STRATEGY.md) supersede earlier scope and pacing assumptions. Current limitations include two overlapping paths, no name welcome, practice on home and overly hard two-digit racing. The 65 goals are a proposed content backlog.

Next implementation starts with a gentle optional race and a saved continuation prompt. Then add local onboarding and dedicated home, followed by the comparison lesson and the rest of the 13-topic sequence. Check legacy progress migration, device restarts and missed-item follow-up. A teacher's weekly schedule and assessments remain unknown.

## Topic summary and progress rings
Home cards open each chapter and show completed lessons, latest submitted score and current quiz response count. ProgressRing uses steps in lessons, completed attempts in practice, distinct answered questions in quizzes and elapsed turns in timed modes. Skips and revisits do not inflate counts. See lib/progress_ring.dart and test/chapter_test.dart. All 43 tests passed and Flutter analysis is clean.

## Math Rally update
Race only uses two-digit operands and answers. Five additions and five subtractions include two missing terms and two balance puzzles. Bonus uses three fresh two-digit questions. Star Sprint stays within 10. See lib/race.dart and test/race_test.dart.

## Emoji mascots
Tap the home mascot to select one of 19 emojis or restore Pip. Progress.mascot stores the choice locally, with an empty string for Pip. The emoji follows the learner into celebrations and the race driver label. All 42 tests passed and analysis is clean.

## Star Sprint and Math Rally update

Star Sprint generates ten facts per set offline. See lib/fluency.dart and lib/sprint_page.dart. Three quiz wins unlock Math Rally. Parents can set a driver nickname. Existing full quiz history counts. Sprint stores aggregate stars, wins and personal bests on device. Review individual answers before leaving results.

41 tests passed, Flutter analysis clean, simulator debug build launched on iPhone and iPad. Home screens checked visually. Next, play through a full timed set and race on physical hardware and evaluate pacing with an educator before a pilot.

Core prototype built. Read [decisions](DECISIONS.md), [plan](PLAN.md) and [roadmap](DEVELOPMENT_ROADMAP.md). Grade 1 math is confirmed. Prioritize school-topic fit and independent accuracy. Use fictional data only.

## Verified locally

Initial Git workspace contained only untracked AGENTS.md outside Git metadata. Ran flutter doctor -v, flutter devices, xcodebuild -version and simulator inventory. Flutter stable 3.50.1, Dart 3.14.0, macOS 26.5.1 on Apple silicon, Xcode 26.6 selected. Simulator runtimes 26.4 and 26.5 available. Booted iPad A16 on 26.5 and confirmed Flutter detected it alongside the running iPhone 17 simulator. Shut down only that iPad afterward.

Only doctor warning was missing CocoaPods. Check selected plugin requirements before first build. Flutter packages resolved. Physical devices and release signing untested.

## Planning outputs

- [Requirements](PRODUCT_REQUIREMENTS.md), [curriculum sources](CURRICULUM_STRATEGY.md), [question contracts](QUESTION_FRAMEWORK.md) and [learning rules](LEARNING_ENGINE.md)
- [Apple layouts](UI_UX_DESIGN.md), [architecture](ARCHITECTURE.md) and [data model](DATABASE_DESIGN.md)

## Latest owner direction • 2026-12-12

[School outcomes](SCHOOL_OUTCOMES.md) now defines the family value proposition, fictional report, school comparisons and future parent photo workflow. During unit planning, test the report on comparable, mixed and missing fictional results. Confirm pilot thresholds before recruitment. Manual entry is proposed. No real records, photo processing, model selection or paid experiments authorized.

## Repository research • 2026-12-12

[Reuse shortlist](REUSE.md) covers Compass testing patterns, SQLite host tests and PDF printing. Versions and licenses screened from public sources. No clones, builds, benchmarks or dependency changes. Keep curriculum planning first. The in-memory prototype uses the Flutter template dependencies only.

## Agent workflow research • 2026-12-12

Saved [a reusable curriculum task and agent repository links](AGENT_WORKFLOW.md). No tools installed. District research was updated after the playtest.

The [opinionated tool shortlist](AGENT_WORKFLOW.md#opinionated-tools-for-smaller-changes) adds Ponytail, focused testing and output filtering options. Only the lightweight working rules were adopted. No hooks enabled.

Owner confirmed the lightweight setup. No plugin rollout planned.

## Core prototype • 2026-12-12

Flutter iOS scaffold, lib/learning.dart and lib/main.dart now support six sample stories across practice and quiz. test/learning_test.dart covers scoring and four layouts. All seven tests passed, analysis clean, debug simulator build successful. Installed and launched on iPad A16 and iPhone 17 simulators. Both processes stayed alive. No manual visual or physical-device validation yet.

The initial in-memory prototype now has local persistence. Sample stories are unreviewed and independent of district pacing. No real child data, parent access or backend. Replace example bundle ID before distribution.

## Local history • 2026-12-12

Added lib/progress.dart, resume and History. All 10 tests passed including file reopen, retry, revision and skip cases. Analysis clean. Debug build installed on iPad A16 and iPhone 17 simulators. Verified schema version 1 and SQLite integrity on each. Restart with answers tested on the Mac through file and widget tests. Physical device performance and manual accessibility review remain open.

Next engineering step is delayed practice using new material. Keep classroom evidence separate. Before a child pilot add adult controls, retention and deletion, and review device backup behavior. No automatic cloud sync implemented.

## Generated practice • 2026-12-12

Six templates replace fixed prompts. Try again rotates values locally. All 13 tests passed including exhaustive variant checks and older snapshot loading. Analysis clean. Debug build relaunched on both simulators and database integrity checked. Next step is an independent delayed check with a different context. Avoid treating number substitutions as proof of school transfer.

## Independent check • 2026-12-12

Implemented the [one-item follow-up](LEARNING_ENGINE.md#prototype-independent-check) with device time, shared SQLite history and no new dependencies. All 17 tests passed including simulated timing, reopening and duplicate submission. Analyzer clean. Installed the debug build and verified SQLite integrity on both simulators. No physical device or real-time wait test. Pending selection currently scans history. Next candidate is targeted practice based on repeated errors. Keep the one-item result separate from school evidence.

## Focused practice • 2026-12-12

Results now offer a worked example and a three-item focused set after repeated first-answer patterns. See [learning rules](LEARNING_ENGINE.md). The focus persists in SQLite. All 22 tests passed, analyzer clean. Debug build installed and launched on both simulators, database integrity verified. Rule thresholds are unvalidated. Next candidate is an adult progress summary with comparable school results kept separate from practice.

## Runnable family demo • 2026-12-12

Open Race for optional Math Rally or Parents for local PIN setup. Added a dashboard, assignment queue, manual school comparisons, local deletion, six-question native printing with worked key, speech, soft music, motion controls, original mascot and quiz navigation. See README.md. The race uses the shared arithmetic constraints and does not write to learning history.

Final verification after implementation: 30 tests passed, analyzer clean, iOS debug build launched on iPad and iPhone simulators. Verified main-screen screenshots and SQLite integrity. Parent widget test mocks native PIN operations. Keychain, voice, music, printing and full timed gameplay need hands-on validation. Use fictional records only. No PIN recovery. No multi-learner accounts, cloud, email delivery, billing or photo import. District mapping and educator approval remain open.

## Visual refresh • 2026-12-12

Updated lesson navigation, illustrated counters, results, dashboard and race. See [screenshots](UI_UX_DESIGN.md#current-visual-system). All 30 tests passed after correcting the 320-point progress row and compact race layout. Analysis clean. Rebuilt and relaunched both simulators. Visually inspected tablet practice and phone quiz. Dashboard and race had automated coverage only.

## Chapter 1 • Pond pals • 2026-12-12

Added original Grade 1 lessons and a six-item chapter quiz in lib/chapter.dart and lib/chapter_page.dart. See [curriculum notes](CURRICULUM_STRATEGY.md) for sources and limitations. The active SQLite snapshot uses chapter1v1. Freeze that blueprint for prior submissions. Only lesson completion persists between visits to the model. The quiz resumes by item. The dashboard separates chapter scores from other evidence. No recording of speech.

Analysis clean, 33 tests passed, debug build on both simulators, entry button visually checked. Chapter flow tested via widget tests. No educator approval or verification of school pacing. Suggested next step is a second chapter on counting strategies after content review.

## Music refresh • 2026-12-12

Still Pond replaces the short tone loop. Original 80-second instrumental at 72 BPM, mono 24 kHz PCM. Music stays opt-in with a saved 35% starting level, separate mute and a capped player gain. Narration owns playback until it finishes or is cancelled. Auditioned source and seam. Verified matching bundled bytes, 34 passing tests, clean analysis and simulator launches. Slider test mocks the platform channel. Hands-on iOS playback, volume and speech transition checks remain open.

## Addition path • 2026-12-12

Topic 1 • Addition covers nine lessons from the IXL 2.0 Texas mapping with a separate nine-item quiz and parent summary. Uses additionV1 alongside chapter1v1 in the active snapshot. All 37 tests passed, analyzer clean. Verified both entry buttons on the iPad and iPhone simulators. See [curriculum mapping](CURRICULUM_STRATEGY.md). Educator review pending. Topic 2 subtraction remains future work.
