# Proposed architecture

Start with one Flutter/Dart client for iPad and iPhone and an authenticated adult section. Keep a future web portal optional. Separate screens from pure scoring and scheduling rules through a session controller. Put storage, audio, printing and eventual sync behind replaceable interfaces.

## Data path

- Author original lessons in versioned files. Validate, review and bundle a small immutable content pack with a manifest and checksums. Retain the last valid pack if an update fails. Pin current sessions to their original revisions.
- Select a blueprint locally, instantiate items, persist the session and append each response atomically. Resume from the log. Derive reports locally and build both paper and key from one saved instance list.
- Start with fictional profiles and embedded storage. No network dependency for lessons, quizzes or printing. Defer hosting until remote access is needed.
- For shared devices across a family, later add one authenticated API, a relational store and a scheduled digest job. Queue offline events with unique IDs, retry safely, recompute scores from trusted versions and reject unauthorized writes. Separate concurrent sessions. Deletion takes precedence over stale retries.

## Cost controls

Target zero hosted services for the prototype and zero model tokens per child session. Track authoring tokens per approved family. Reuse reviewed content, local narration and static art. Avoid always-running workers. Before hosting, estimate monthly active families × sessions × events × bytes plus backups, content downloads and opted-in email volume. Compare current free limits, privacy terms, recovery, export and paid overages against an owner-approved ceiling. Alert before exceeding budget and pause optional jobs first. No vendor selected.

## Future photo import

Isolate local recognition from scoring. A temporary draft passes through adult review and the same validation as manual entry. Only confirmed fields reach storage. Clear temporary data on interruption and recovery. Benchmark advanced models on fictional samples against local extraction for accuracy, latency, privacy and cost per confirmed result. Keep remote processing disabled unless separately approved.

See [reuse shortlist and test strategy](REUSE.md) before adding dependencies. Keep ordinary story variations in data and native plugins outside scoring.
