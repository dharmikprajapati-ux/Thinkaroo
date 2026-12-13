# Thinkaroo handoff

## Quiz Coach
Parents assign one active plan. Today opens CoachPage. Keep coachV1 draws stable and separate from FocusSet, quiz wins, game rewards and school comparisons. Only an unassisted perfect baseline skips guided practice. See test/coach_test.dart.

## Learning journey
[The UX walkthrough](docs/UX_WALKTHROUGH.md) describes the pre-redesign baseline. See docs/PROGRESS.md for shipped local changes. Preserve Today, Chapters and Play. Keep unsubmitted chapter choices neutral and resumable. Only submission creates a ChapterReport. Keep the same FocusSet draws for Parents, the learner and the delayed check. Never merge coached practice or game results with school evidence. See test/journey_test.dart.

## Subtraction challenge
Play and Chapter 4 open optional, untimed practice. Keep the first round aligned with output/pdf/grade-1-subtraction-complete.pdf. Preserve subtractionV1 draws in lib/subtraction.dart when changing templates. Separate the 14 core and 6 stretch scores from each other, quiz wins and school evidence. See test/subtraction_test.dart.

## Illustrated chapters
Keep the 65 lesson pictures aligned with the same taskFor draw as the prompt. Use lib/lesson_visual.dart and lib/coin_lab.dart for lessons, chapter quizzes, extra practice and Math Garden. Preserve existing saved draws and option order. The coin hunt is unscored. Keep photos and credits together per docs/COIN_IMAGES.md. Next review the illustrated flow with a Grade 1 educator.

## Math Garden
Keep garden practice optional and separate from school readiness, quiz wins and speed. Preserve gardenV1 snapshots, mute and reduced motion. See docs/DECISIONS.md for the research and docs/PROGRESS.md for the latest checks.

## Current implementation
The first welcome, dedicated dashboard, 13 draft chapters and voluntary five-question practice are in the workspace. See lib/course.dart and lib/course_page.dart. Owner asks to minimize testing token use. Avoid repeated runs or verbose output. Keep verification output brief.

## Latest playtest direction
See [Grade 1 playtest plan](docs/GRADE1_PLAYTEST_PLAN.md) and the 13-topic Katy overview in docs/CURRICULUM_STRATEGY.md. The welcome, dashboard, optional follow-up practice and race rewards are in the local prototype.

Core implementation underway. Inspect the workspace and read docs/PROGRESS.md, docs/DECISIONS.md and docs/PLAN.md first. Keep personal paths and device identifiers out of docs.

## Product
Grade 1 math for Texas families, Katy ISD first. iPad then iPhone. Exclude Android. Aim for measurable improvement on comparable school assessments. Keep practice evidence separate. Use fictional records only. Require privacy, consent and deletion review before a child pilot. Parent photo import is future scope.

## Work economically
- Keep the initial agent setup lightweight. Use built-in tools and these instructions. Evaluate one optional tool at a time only when a recurring problem warrants it.
- Follow Ponytail's principle. Trace the need, check existing content and code, SDK, native features and installed dependencies. Make the smallest readable change that satisfies the checks. Avoid speculative abstractions and unrelated cleanup.
- Before implementation consult docs/REUSE.md. Prefer data changes for story variations. Keep ordinary practice deterministic, offline and free of AI calls.
- Test the behavior and a plausible failure. Preserve evidence of failures. Report checks skipped. Update this handoff when priorities change and docs/PROGRESS.md with the next action.

## Read by task under docs/
- PRODUCT_REQUIREMENTS.md and UI_UX_DESIGN.md for family features and accessibility.
- CURRICULUM_STRATEGY.md and QUESTION_FRAMEWORK.md for versioning, original content and educator approval. Verify dates, rights and district adoption before claims.
- LEARNING_ENGINE.md and SCHOOL_OUTCOMES.md for guided retries, quiz feedback after submission, delayed transfer and school results. Never infer rushing from speed.
- AGENT_WORKFLOW.md for optional agent tools and repeatable tasks.

## Offline demo
See README.md for Parents and Math Rally. Keep timed competition optional and separate from learning evidence. Use fictional school records. Group verification at the end of feature work as requested by the owner.

For audio changes, audition the music and the loop seam. Verify the bundled asset, mute, saved volume and read-aloud transitions. Distinguish source listening and mocked controls from device playback.

## Fluency handoff
Keep Star Sprint optional. Generate facts offline with lib/fluency.dart. Preserve the three-win Math Rally gate across timed and untimed quizzes and the local nickname in Parents. Keep speed rewards separate from school readiness. See docs/PROGRESS.md for verification.
Math Rally defaults to Chapters with the countdown off. Respect the local parent chapter set for every turn, rematch, bonus and repair. General and warm-ups require all chapters enabled. Charge each start before play and renew limits only through the parent gate. Preserve the optional 0–10 warm-up, its three daily starts and four-vehicle cap, untimed pit stops and the parent time limit. Keep scenery independent of math difficulty. First answers determine rank. Keep garageV2 on the existing learner profile, preserve garageV1 imports and parent-only vehicle access by default, and exclude racing from school evidence.
The garage and track share vehicle art in lib/rally_track.dart, lib/rally_finish.dart and lib/garage_art.dart. Keep vehicle order stable and check both views when changing art. Preserve mute and reduced motion.
Keep Power goals in lib/garage.dart reachable within both chapter races and the ten General questions in lib/race_facts.dart. Kit changes speed and boost strength. Only first-try math earns a pass. Preserve saved three-field kits when changing accessories.
Use ProgressRing for activity completion. Show latest quiz accuracy separately from lesson completion on topic cards.
