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

Sessions are in memory. Next engineering step is local persistence and restart tests before delayed unseen checks. Sample stories are unreviewed and independent of district pacing. No real child data, parent access, reporting or backend. Replace example bundle ID before distribution.
