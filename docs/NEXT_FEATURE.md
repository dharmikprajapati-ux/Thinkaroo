# Next feature proposal · Practice for my next quiz

Build 17 review · December 13, 2026 · Planning only

**Recommendation.** Let a parent select one skill from this week’s classwork and get a short practice plan, a fresh independent check and a place to record what happened at school. Put it in Parents and Today. Keep the three existing tabs.

**Why now.** A family can choose Chapter 11 for racing today. That mixes coins, equal shares and clocks. A family can also manually assign the nickel lesson. But the school result form offers only take-away, addition and mixed stories. A parent whose child missed counting nickels has to connect those experiences from memory. This is a concrete reason to try the next release.

## Review of the current app

This review used the local implementation, existing previews, tests and handoff notes. It did not include a fresh device walkthrough, family interviews or a competitor subscription trial.

| Journey | What to keep | What to address |
|---|---|---|
| Welcome and Today | Nickname, mascot, a single next action and saved drafts | A due check can sit behind unfinished work. Add a small secondary action for a due quiz plan without replacing the resume button. [Dashboard](../lib/main.dart) |
| Chapters and illustrated lessons | 13 chapters, five goals each, matching drawings, neutral quiz drafts, first and final responses | More numbers alone cannot test transfer. Chapter 11 goal 1 changes the nickel count while keeping the same wording. Add a new representation before using it for independent evidence. [Question generator](../lib/course.dart) |
| Review and assignment | Parents can already preview a specific goal, assign three items and see one delayed response | One answer gives little evidence. Keep that existing result intact. Add a separate four-item check for the pilot. [Parent preview](../lib/family.dart) |
| Garden, Sprint, subtraction challenge and Rally | Choice, illustrated practice, core and stretch scores, special boosts, chapter filters and PIN limits | Keep play optional. A game miss may reflect the clock or reading load. Never turn it into a school weakness automatically. [Race draws](../lib/race_chapters.dart) |
| Parent results and print | Existing comparison, retake handling and story paper generation | The three [story topics](../lib/questions.dart) constrain [school results](../lib/progress.dart). Link the selected goal to a school record. Defer chapter-wide print expansion. |

## What families can already get

| Public offer | Implication for Thinkaroo |
|---|---|
| [IXL Texas Grade 1](https://www.ixl.com/standards/texas/math/grade-1) lists standards and links to individual skills. | Give the parent a recognizable classroom example beside each skill. Keep standards metadata out of the child’s way. |
| [Khan Academy Kids](https://en.khanacademy.org/kids/pricing) advertises free adaptive learning and parent visibility. | Test whether a family values a specific answer to “What should we practice before Friday?” enough to return. |
| [Prodigy](https://www.prodigygame.com/main-en/blog/learning-progress-support) describes game goals and parent progress reports. | Rally already gives children a reason to play. Give parents a reason to check back when schoolwork comes home. |
| [SplashLearn](https://support.splashlearn.com/hc/en-us/articles/12275144246546-How-do-I-view-and-track-my-child-s-progress) describes topic reports and separates some game time from progress. | Show the evidence source and date beside each result. |

These are public product descriptions. They establish neither comparative effectiveness nor an exclusive market position. The commercial hypothesis is that families will pay for less guesswork about their own schoolwork. Test it before expanding. Use family-confirmed topics. The [district map](CURRICULUM_STRATEGY.md) is a starting point and cannot identify Friday’s quiz.

## One week in the product

1. **Parents → Practice for my next quiz.** Pick a chapter, tap an example and optionally enter the quiz date. Start from a returned result or from a topic alone. If unsure, suggest a short topic check. A total alone cannot identify the missed skill. Confirm the selection and preview the practice.
2. **Today → Count nickels.** Start with four short independent questions without feedback until submission. Record support used. If all four are correct, offer the later check and skip redundant drills. Otherwise teach the missed idea and offer three guided attempts. No speed requirement.
3. **Two days later → Try it on your own.** Give four matched items with new amounts, layouts and contexts. For example, move from a row of coins to two small groups in a purse. Keep the operation and number range comparable. If the quiz is tomorrow, offer practice today and label the later check as follow-up. Never shorten the delay silently.
4. **Parents → What changed?** Show first attempts, help and school records separately. Ask for the next returned result. If the skill still looks difficult, offer a concrete model and another example rather than a longer race.

> **Fictional example · Counting nickels**<br>
> On your own · Monday 2/4 → Thursday 3/4 on new questions<br>
> Guided practice · Three finished, one with help<br>
> School · Waiting for a comparable result<br>
> Next · Lay out three nickels. Ask “How many coins? How many cents?”

Show raw counts. Do not label 3/4 as mastery. A mixed paper such as 7/10 belongs to the whole paper unless a skill subtotal is known. Compare only parent-confirmed similar scopes, formats, difficulty and support on different dates. Exclude retakes. Avoid attributing a change to the app.

## Delivery order

| Slice | Work | Release check |
|---|---|---|
| 1. Parent prototype | Test a clickable flow with fictional work. Pilot take-away stories and counting nickels to cover a story and a visual skill. Use existing chapter names and goal IDs. | Proposed usability target of four of five adults choosing the intended skill and assigning it in under a minute without help. No phantom assignment after cancellation. |
| 2. Offline learning | Reuse taskFor, LessonVisual, existing assignment checks and Today. Add educator-reviewed equivalent item families. Reserve baseline and later draws before practice. Keep the pilot plan separate from the existing four-draw FocusSet contract. | Every supported goal has two reviewed forms. Reject a repeated underlying item even if its seed differs. Never show reserved check items in previews, races, Garden or drills. If the pool runs dry, label review and omit the comparison. |
| 3. Evidence and return | Add an optional versioned local plan with unit, goal, due date, immutable draw IDs, attempts, support and linked school result IDs. Keep old story results readable and unclassified by chapter. Reuse PIN access. | Restart mid-check without losing answers. Prevent duplicate submissions. Editing or deleting a school mark invalidates affected comparisons. No changes to race caps, unlocks or quiz wins. |
| 4. Pilot and decide | Verify iPhone, iPad, read-aloud neutrality, reduced motion and offline use. Require educator, privacy and consent review before child testing. | Expand only where matched forms pass review and families can interpret the report. No photo storage, remote AI, new service or subscription integration needed for the pilot. |

**Primary outcome.** Follow the [school outcome protocol](SCHOOL_OUTCOMES.md). For the first eligible pair per learner, report the median change in school percentage points and counts improved, unchanged and declined. Show comparable pairs over all enrolled families. If few pairs exist, report insufficient school evidence.

**Earlier signals.** Track delayed independent correct counts against matched baselines, completion at 48–72 hours, missing checks and whether parents voluntarily start a second plan. Predefine pilot size and meaningful change before enrollment. A useful report and willingness to pay are separate hypotheses.

**What waits.** Photo import could shorten entry but needs reliable labels, correction and deletion first. More vehicles could increase play without showing classroom transfer. A broad adaptive diagnostic would require calibration across 65 goals. The first investment should be two complete, measurable skill journeys.
