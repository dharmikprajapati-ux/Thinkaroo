# Decision log • 2026-12-12

## Confirmed by owner

- Grade 1 mathematics replaces the Grade 3 proposal. Texas families, Katy ISD first. iPad first, then iPhone. Android excluded.
- Prioritize accurate answers on school-relevant questions through focused practice. Reuse original content and minimize recurring infrastructure and AI usage.
- Owner authorized core framework implementation after planning. Cloud provisioning and purchases remain out of scope.

## Proposed for validation

- Begin with separating sets within 10 because the change is easy to model and errors can guide a retry. Change sequence if the verified unit differs.
- Use an offline Flutter client and local adult area to test learning before paying for infrastructure. Revisit when families need remote assignments.
- Use delayed unseen first attempts as the in-app measure. Start with optional manual school scores and compare like assessments.

## Open

Owner and educator to select first unit, language coverage, pilot thresholds and scope. Owner to decide name, mascot, parent portal, pricing, budget and vendors after validation. Thinkaroo and Pip are placeholders. Record date, rationale and superseded decision when updating.

## Owner update • 2026-12-12

Visible improvement in school performance is the primary product goal. Include parent photo import of returned graded work in future plans. No model, processing service or score guarantee selected.

## Reuse priority • 2026-12-12

Owner prioritizes repository research before coding to reduce generated code, token use and testing time. [Candidates](REUSE.md) remain provisional until Apple builds and repeat-work measurements.

## Agent setup • 2026-12-12

Owner chose a lightweight start. Use existing tools and project notes. The shortlist is optional. Revisit individual tools if recurring work justifies the overhead.

## Local persistence • 2026-12-12

Adopted sqlite3 with system SQLite and path_provider for Application Support. This lets the Mac file tests and iOS app use one Dart database interface. The earlier sqflite pairing remains an evaluated alternative. No additional database service.

## Family demo and optional race • 2026-12-12

Owner requested a timed car race with first place for 10/10 and a three-answer bonus route. Prototype defaults to 15 seconds per fact, one place gained per correct answer and one optional streak attempt. Keep practice untimed. Use native iOS speech, Keychain and print rendering for the offline demo. Keep one learner and one waiting assignment.

## 2026-12-12 • Optional fluency rewards
Use 15 seconds per fact and a second star for correct responses within five seconds. Bank stars after all ten questions. Three cumulative quiz scores of at least 80% unlock Math Rally until local progress is cleared. Count regular, chapter and Sprint quizzes. Exclude guided practice, delayed checks and races. Keep a device-only nickname with Pip as the default. Treat timing thresholds as prototype settings pending educator review.
