# Reuse before implementation

Research snapshot, 2026-12-12. Original shortlist. See DECISIONS.md for the selected SQLite implementation. Optimize total maintenance and verification time per approved skill.

## Shortlist in adoption order

| Repository | Reuse | Boundary and first check |
|---|---|---|
| [Flutter Compass](https://github.com/flutter/samples/tree/main/compass_app) | Follow the [testing examples](https://docs.flutter.dev/app-architecture/case-study/testing) for a small view model, fake repository and widget tests | Reference only. Skip travel screens, assets, server and authentication. A fictional session must run with no network, storage plugin or simulator. Check [source notices](https://github.com/flutter/samples/blob/main/LICENSE) before copying any file |
| [tekartik/sqflite](https://github.com/tekartik/sqflite) | [sqflite 2.4.7](https://pub.dev/packages/sqflite/versions) for local records and [sqflite_common_ffi 2.4.8](https://pub.dev/packages/sqflite_common_ffi/versions) for Mac tests, BSD-2-Clause | Introduce when persistence is needed. Inject a database factory and share queries. Test migrations, duplicate events, score correction and deletion in temporary databases. Verify native reopen and persistence separately on Apple targets |
| [DavBfr/dart_pdf](https://github.com/DavBfr/dart_pdf) | [pdf 3.13.1](https://pub.dev/packages/pdf/versions) and [printing 5.15.1](https://pub.dev/packages/printing/versions), Apache-2.0 | Add at paper milestone. Use one instance list for screen, paper and worked key. Check six matching numbers, page breaks and offline fonts locally. Test native preview, cancel and share on iPad and iPhone |

All four package versions listed a minimum Dart SDK of 3.12, below the installed 3.14.0. This checks one constraint only. Recheck release activity, open Apple issues, minimum OS, dependency resolution, Swift Package Manager or CocoaPods support and license notices including fonts before adoption. Lock tested versions and record results. No upstream tests cover our school outcomes.

[Very Good Templates](https://github.com/VeryGoodOpenSource/very_good_templates) is an MIT-licensed alternative for team scaffolding. Defer until multiple environments justify maintaining generated configuration. Start with a minimal iOS project after authorization. Avoid a full quiz fork unless it demonstrates separate first attempts, revisions, delayed transfer, private local data and original content rights with fewer changes than a small custom engine.

## Biggest recurring saving

Keep a single family schema, deterministic evaluator and shared test suite. Add new stories as reviewed data. A second take-away story using existing inputs should require zero new Dart files. Keep grade alignment, hint timing, evidence rules and school comparisons under project control.

1. For each task read the handoff and relevant contract only. Search the relevant upstream example or package API narrowly. Keep upstream trees, generated files and passing logs out of model context. Record the chosen version, reason and test command once.
2. Use a shared fictional fixture with a fixed seed and adjustable clock. Replay 8 → hint → 5, then an independent 7 after two simulated days. Assert first-try failure, coached success and independent success separately. Reuse the fixture for the parent report, print key and persistence checks. Maintain independently calculated expected answers.
3. On content edits run exhaustive constrained-pair tests and changed-family checks locally. On UI changes run [Flutter widget tests](https://docs.flutter.dev/testing/overview) at phone, tablet and narrow split widths. Run the complete host suite before merging. Reserve simulator runs for critical journeys and native changes. Keep physical device, accessibility and educator review before release.
4. At the first authorized build, record authoring tokens if available, edited production lines, failed runs and elapsed test time for the first family and a second equivalent family. Separate setup from recurring work. Compare median of five warm host and simulator runs for the same persistence scenario, recording cold start separately. Report measured savings and retained checks. Reject dependencies that increase ongoing work without a clear benefit.

## AI development tools

See [agent workflows and repository shortlist](AGENT_WORKFLOW.md#repositories-worth-keeping) for Flutter team plugins, Codex examples, repository instructions and specification templates. These are development references with no app dependency.
