# Logical data model

Use stable IDs and immutable revisions for published content. Embedded relational storage is proposed locally. PostgreSQL is an option later.

| Records | Relationships and constraints |
|---|---|
| Source, standard revision | URL, effective dates, jurisdiction, code, rights, review date. Unique code within edition |
| District unit revision, publisher section revision | Separate district/year/period and publisher/edition keys. Each links many-to-many to skill through reviewed evidence |
| Skill, prerequisite, standard mapping | Stable skill with acyclic dependencies and many-to-many standard revision links |
| Lesson, family, blueprint revisions | Link to skills and reviewed assets. Release manifest pins exact revisions |
| Household, adult membership, child profile, consent | Adult contact separate from pseudonymous profile. Record purpose, policy version, grant and withdrawal |
| Assignment, session, instance | Child and blueprint, mode and submission state, ordered materialized questions. Unique session and ordinal |
| Response event | Unique event ID, instance, sequence, type, selected value or hint ID. Unique instance and sequence. Append only during retention |
| Follow-up, summary, preference | Link source skill and due window to later session. Rebuild counts from events. Digest cadence per adult, deduplicate per period |

Example event order is first answer 8, hint shown, revision 5, complete. A later independent 7 belongs to another instance and session. Never overwrite the first event.

## Privacy gates

Use fictional fixtures only until review. Avoid child email, full name, birth date, school identifiers, voice recordings and raw free text. Require approved parent consent before child data collection. Protect local storage and transport, reauthenticate for reports, enforce household membership on every server read and write. Exclude answers from logs and email. Test sibling isolation and cross-household denial.

Before pilot document retention periods, consent verification, withdrawal, access/export, vendors and incident response with privacy review. On deletion revoke access, cancel jobs, purge linked records, cached reports and pending sync, and prevent restoration from backups through deletion replay. Test offline reconnection and backup expiry before collecting real data.

## School evidence

Store an optional household-scoped assessment linked to a child, date, topic, format, scoring scale, support level, retake flag, source method and adult confirmation. Require positive possible points and earned points in range for ordinary numeric scores. Keep unknowns null. Optional skill rows hold subtotals and reviewed error categories. Link comparable pairs with a reason. Keep school records separate from app events. On edit or deletion invalidate comparisons, cached summaries and pending recommendations. No image, raw transcript or school identity fields.

## Implemented prototype • schema 1

One device-local SQLite file in Application Support. The active row contains mode, both session snapshots, positions, practice draft and counter movement. Each save runs in a transaction. On first submission the same transaction adds a timestamped history row. Reopening or switching modes does not duplicate a submission. Try again replaces the active run and keeps earlier results. Each snapshot includes original stories and ordered responses. Session rules reconstruct hint use and scores. History displays 20 latest submissions. Older rows remain stored.

This is a single fictional profile. The prototype uses synchronous writes for small snapshots. Measure latency on hardware before scaling. Future scoring rule changes require versioned replay or migration.

The offline family demo adds a school table for manually entered points, date, topic, retake flag and confirmed baseline ID. Editing or deleting a baseline clears dependent comparisons. Mixed and retake scores remain standalone. Active JSON includes sound and motion settings plus one waiting assignment. Assignment topic persists with the submitted session. Learner deletion clears logical app records and preserves the device-local parent PIN in Keychain. Race state is ephemeral.
