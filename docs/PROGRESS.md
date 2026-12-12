# Session handoff • 2026-12-12

Core prototype built. Read [decisions](DECISIONS.md), [plan](PLAN.md) and [roadmap](DEVELOPMENT_ROADMAP.md). Grade 1 math is confirmed. Prioritize school-topic fit and independent accuracy. Use fictional data only.

## Verified locally

Initial Git workspace contained only untracked AGENTS.md outside Git metadata. Ran flutter doctor -v, flutter devices, xcodebuild -version and simulator inventory. Flutter stable 3.50.1, Dart 3.14.0, macOS 26.5.1 on Apple silicon, Xcode 26.6 selected. Simulator runtimes 26.4 and 26.5 available. Booted iPad A16 on 26.5 and confirmed Flutter detected it alongside the running iPhone 17 simulator. Shut down only that iPad afterward.

Only doctor warning was missing CocoaPods. Check selected plugin requirements before first build. Flutter packages resolved. Physical devices and release signing untested.

## Planning outputs

- [Requirements](PRODUCT_REQUIREMENTS.md), [curriculum sources](CURRICULUM_STRATEGY.md), [question contracts](QUESTION_FRAMEWORK.md) and [learning rules](LEARNING_ENGINE.md)
- [Apple layouts](UI_UX_DESIGN.md), [architecture](ARCHITECTURE.md) and [data model](DATABASE_DESIGN.md)

## Resume here

Verify the 2026–27 Katy Grade 1 math unit and grading period from dated district material. Capture evidence and rights status. If unavailable, use a family-selected topic. Draft a skill matrix, three original family specifications and matched baseline and follow-up forms for educator review. Current examples are illustrative. No district adoption, classroom quiz match, educator approval or learning outcomes established. Update this file and AGENTS.md when priorities change.

## Latest owner direction • 2026-12-12

[School outcomes](SCHOOL_OUTCOMES.md) now defines the family value proposition, fictional report, school comparisons and future parent photo workflow. During unit planning, test the report on comparable, mixed and missing fictional results. Confirm pilot thresholds before recruitment. Manual entry is proposed. No real records, photo processing, model selection or paid experiments authorized.

## Repository research • 2026-12-12

[Reuse shortlist](REUSE.md) covers Compass testing patterns, SQLite host tests and PDF printing. Versions and licenses screened from public sources. No clones, builds, benchmarks or dependency changes. Keep curriculum planning first. The in-memory prototype uses the Flutter template dependencies only.

## Agent workflow research • 2026-12-12

Saved [a reusable curriculum task and agent repository links](AGENT_WORKFLOW.md). No tools installed. Next action remains the dated Katy unit check above.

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
