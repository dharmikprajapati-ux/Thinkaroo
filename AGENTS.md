# Thinkaroo handoff

## Math Garden
Keep garden practice optional and separate from school readiness, quiz wins and speed. Preserve gardenV1 snapshots, mute and reduced motion. See docs/DECISIONS.md for the research and docs/PROGRESS.md for the latest checks.

## Current implementation
The first welcome, dedicated dashboard, 13 draft chapters and voluntary five-question practice are in the workspace. See lib/course.dart and lib/course_page.dart. Owner asks to minimize testing token use. Avoid repeated runs or verbose output. Verification is deferred until requested.

## Latest playtest direction
Plan first. See [Grade 1 playtest plan](docs/GRADE1_PLAYTEST_PLAN.md). Cruise and race rewards are implemented. Next plan items are voluntary continuation for learning rounds, a first-name or nickname welcome and a dedicated home. Use the 13-topic Katy overview in docs/CURRICULUM_STRATEGY.md. The plan is proposed, not shipped.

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
Math Rally defaults to untimed facts within 10. Preserve the middle track through 20, untimed pit stops and separate practice counts. Keep the timer and two-digit challenge optional. Speed only affects the gauge, motion and sound, never rank or learning evidence.
Use ProgressRing for activity completion. Show latest quiz accuracy separately from lesson completion on topic cards.
