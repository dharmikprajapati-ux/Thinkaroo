# Thinkaroo · What should happen after 7 out of 10?

**Product review · December 13, 2026 · iPad and iPhone · Build 1b880f1**

[Open the illustrated review and clickable proposal](../output/ux/Thinkaroo-UX-review.html) in a browser. Select **Next** twice to compare the same learner’s results, Home and Parents. Select **Try the redesign** to answer a story incorrectly and see how the proposed feedback changes.

## The decision

**Make the next release about finishing one learning journey.** A child should know what to do, get useful help, and return to the right skill. A parent should see the same result, understand the next step and be able to assign it. Hold additional game modes and currencies until that path works.

The existing art gives us a good starting point. The nickel can be turned over. Math Garden grows something the child chose. The Rally track carries the learner’s name. Each action has an understandable consequence. Bring that quality to the daily math activity.

## The walkthrough that sets the priorities

Ari is fictional. I staged five finished lessons and a 7/10 Chapter 1 quiz including two misses on take-away stories. These are actual app views with controlled inputs. The proposed screens are labeled separately in the review.

| Moment | What Ari sees today | Recommended correction |
| --- | --- | --- |
| Results | A 100% ring alongside 7/10 correct. Four choices come before the review, which starts with correct answers. | Show **7 right out of 10**. Illustrate one missed idea. Offer **Practice taking away** and **Done for now**. Put the full review below. |
| Return | Home moves on to “Facts through 10”. It says 5 of 65 lessons complete, while two cards beneath it show zero in other paths. | Lead with **Who stays at the pond?** and **Play 3 stories**. Give the child a way to continue to Chapter 2 instead. |
| Parent | School entry and Rally come first. The older Addition and Pond pals reports have no quiz submitted. The actual 7/10 chapter result is absent. | Lead with **What changed? · 7/10** and **Both take-away stories were missed**. Offer **Preview** and **Assign 3 stories**. Never infer a cause from two answers. |
| Two days later | The older story mode has an independent check. Garden stores a practice cue. A completed 13-chapter quiz does not produce a matching parent-visible transfer check. | Offer one new, uncoached story on the same skill and range. Show the count and date separately from the original quiz and guided practice. |

The chapter menu does expose recent quiz scores and the current five-question extension puts missed goals first. Reuse those signals. The problem is where the child and parent encounter them.

## First release · Correct the learning record and the next step

Start with one complete example in Chapter 1. Use shared chapter identifiers and expand the same behavior to all 13 chapters once the example passes. Keep the app offline and retain existing progress.

### 1. Protect the answer a child meant to give

**Why first.** A stray tap currently advances a chapter quiz and the tenth tap submits it. On the subtraction challenge the child chooses and confirms. In the main quiz there is a separate review flow. These different rules make mistakes hard to undo.

- Chapter quiz buttons select an option. Show a thick outline, checkmark and “Selected” semantics, with no indication of correctness. Use **Next**, **Back**, **Skip** and a final **Review and submit**. Keep single-tap racing in Rally and timed Sprint.
- Show “Question 2 of 10” with ten small progress segments. At the end replace completion with the score. If keeping a ring, pair it with an explicit “answered” label and remove it on results.
- Keep the first committed choice, revision, skip and final choice separately. A changed selection before Next is still a draft. Restore the exact question, choice order and cursor after interruption. No score, win or feedback before submission.
- **Fix a read-aloud answer leak.** The rotated-shape prompt asks which shape is shown. The spoken fallback can say “I turn a triangle” when triangle is the correct option. Describe the number of sides and the turn without naming the shape. Use the same neutral information for read-aloud and screen-reader labels. Review picture-dependent questions in Chapters 6, 10, 11 and 12 with an educator.

**Acceptance.** Select an incorrect option, change it before Next, skip, return, close the app and resume. The final score reflects the submitted choices exactly once. The spoken rotation question never names its answer. A skip remains identifiable. A saved older quiz still opens with its original option order.

**Code references** · [CoursePage](../lib/course_page.dart) choices and quizScreen · [UnitRecord](../lib/course.dart) answer and restore · [VisualPrompt](../lib/lesson_visual.dart) spoken · [learning contract](LEARNING_ENGINE.md).

### 2. Turn mistakes into a useful next action

Ari’s question asks how many birds stay when 15 of 19 leave. The current review says the answer is 4. Rebuild that picture after submission. Cross out the 15 that left and let Ari tap the four that remain. Ask “Which birds are still here?” The primary action opens a short practice set.

| Signal from submitted work | Proposed response | Guardrail |
| --- | --- | --- |
| Same goal missed twice | Offer three fresh items on that goal. Start with a familiar model, change the context, then fade the help. | Identify the skill, never diagnose rushing. |
| Single scattered misses | Show the missed cards first and offer a short mixed review. | Let the child choose a specific missed item. |
| All correct | Name the skill and offer the next lesson or finish. | No automatic extra round or forced review. |
| Correct after help | Celebrate the strategy. Save “with help” and offer a new example. | Preserve the original quiz score. |
| Two wrong attempts in a lesson | Show the model, then a smaller example. Save “tried”. | Do not label independent success or lock the child in a loop. |

The existing lesson sets `done` after two picks even when both are wrong. Retain old checks as participation. Add distinct evidence for independent and coached success. Keep “lessons visited” separate from “quiz accuracy”. Never relabel legacy completion as mastery.

**Acceptance.** With Ari’s staged draw the review opens on the missed goal in one tap. Three new stories match that goal, use distinct values or contexts, and do not change 7/10 or the race win count. If only repeated prompts remain, label them review. A child who stops can return later.

### 3. Make Today a dependable place to return

Use a single resolver for the large Home button. A visible action must open the named activity directly. The current chapter rule checks whether five lesson flags and any quiz score exist. Even 0/10 can send the child on. The current independent-check action opens Practice, where another button launches the actual check.

1. Resume the most recently active learning task at its saved step. If an assignment or independent check is waiting, show a small secondary cue. Do not overwrite another unfinished task.
2. If nothing is active, show a ready parent assignment, then a due independent check, then a missed-skill offer, then the next unchecked lesson or chapter quiz.
3. Keep voluntary games in Play. Give an interrupted challenge or Garden a labeled resume row. Never silently discard it or force it ahead of school practice.
4. Remember a dismissal for that result. Let children choose another chapter and always offer a clear route home. A clean quiz advances normally. A missed-skill offer can be completed once or dismissed.

**Acceptance.** Check a new profile, one unfinished lesson, two unfinished quizzes, a queued assignment, a due check, an interrupted challenge, 0/10, 7/10, 10/10 and all chapters complete. Each state has one unambiguous primary action. Tapping a due check reaches its question directly. Resume restores the exact unfinished item.

**Code references** · [main.dart](../lib/main.dart) dashboard, library and checkCard · [garden.dart](../lib/garden.dart) start · [progress.dart](../lib/progress.dart) pending and save.

### 4. Give Parents a reason to come back

The first screen behind the parent lock should answer three questions. **What did my child do? What needs practice? What can I assign now?**

> **Ari · What changed? · 7/10**<br>
> Both take-away stories were missed. Try counting the objects that stay.<br>
> **Preview three stories** · **Assign to Ari**<br>
> Independent check pending. School results have not been entered.

- Show all 13 chapter results in one consistent structure. Place school comparisons, assignment history, printing, nickname and game rewards below the learning summary. Move the detailed child-facing History list into Parents while retaining an age-appropriate recap after each session.
- For each submitted chapter round, save a dated summary with chapter, question family, stable skill ID, item version, first and final results, and assistance. Today the score list survives but the detailed draw and responses are replaced on a new round. Preserve old totals and label missing detail honestly. Avoid copying learner names or free text into every entry.
- Extend assignments beyond the existing addition and subtraction story topics. Use one frozen set for preview and delivery. If a set is waiting, offer **Keep it** or an explicit replacement. Never overwrite in-progress work.
- After guided work, offer a fresh independent check in the existing 48–72 hour window. Count the first unassisted response. Keep late, missed, coached and independent outcomes distinct. Show the numerator and denominator. One successful question is one observation.
- Keep the existing demo warning and parent lock. Use fictional data until privacy and consent review. Keep classroom marks separate from app practice. Show change only for comparable school results. No claim of improved grades from a game score.

**Acceptance.** After the sample quiz, a parent can see the 7/10 result, find the two misses and queue the three previewed items in under a minute. Verify that a new round, restart, and retry after a save failure preserve the prior result. Clear Learner removes new records as well.

**Code references** · [family.dart](../lib/family.dart) FamilyPage and assign · [course.dart](../lib/course.dart) startRound · [progress.dart](../lib/progress.dart) ProgressStore · [school evidence](SCHOOL_OUTCOMES.md).

## Next release · Make every screen feel like Thinkaroo

| Screen | Concrete design change | What to keep |
| --- | --- | --- |
| Welcome | Clip the pond illustration to its bounds. Move the buddy label onto a solid background. Lead with **Play with Pip**. Make typing and changing buddies optional. The first tap should put a frog on a log. | Local nickname, adult lock, mascot choice and calm sound settings. |
| Home | Use three destinations, **Today**, **Chapters**, **Play**. Put one illustrated activity above the fold. A small secondary row shows a saved task or the last result. Remove zero stars from a first visit. | Ari’s greeting, selected buddy and direct access to Parents. |
| Chapters | Use one 13-chapter sequence. Place the two older paths inside the related chapter as extra practice. Use subtitles such as “Add and take away” under “What changed?”. Replace empty 0% rings with a clear start marker. | Five goals per chapter, earlier records, teacher-facing period mapping and optional quiz access. |
| Lesson | Make the picture respond. Tap to join, cross out, pair, rotate, measure or count. Reveal one piece of the worked example at a time. Let fluent children skip the demonstration. | The coin explorer is the reference. Every visual must still use the question’s actual numbers. |
| Coin lesson | The first phone view cuts off part of My turn. Reserve a safe-area action bar with enough scroll padding. Keep the Mint and quarter credits available. | Real photos, flip control, both faces and the reminder about different designs. |
| Challenge | Move the 20-question challenge out of the first-session spotlight. Offer four natural stopping points of five. Visually link each jump arrow to the active answer box. | Unhurried keypad entry, resume, worked answers and separate core/stretch scores. |
| Garden | Offer a named three-question goal before choosing a flower. Keep flower selection optional. Garden currently mixes goals, so explicitly build a focused set before promising three questions on one skill. | Existing blooms, delayed cues and independent game progress. |
| Rally and Sprint | In Play, put the three-win gate beside the activity and provide a direct untimed route. Before GO, lead with the track and Start. Move paint to Garage. During play show one prompt, answers and place. Put the unlock explanation and detailed averages in Garage or results. | Optional timer, first-attempt rank, retry, 0–20 limit, vehicle saves, quiet mode, bonus and reduced motion. |

### Visual direction and device checks

- **Visual identity.** Keep the dark blue headings, pond green, warm yellow and Pip. Use yellow for a single featured invitation, teal for the main action on white, and a neutral base for unselected answers. Use color plus shape and text for selection. Replace mixed emoji styles gradually, starting with the chapter covers. Keep recognizable photos for real objects.
- **iPad.** Use width for interaction. On a wide lesson, give roughly three fifths of the space to a large touchable model and the rest to the question, read-aloud and answers. On Home, pair Today with a slim chapter strip. Retain breathing room. Avoid stretching narrow text across the device.
- **iPhone.** Keep the prompt, model and primary response visible together at default text size. At larger sizes allow vertical scrolling with reachable actions. Collapse two columns based on available space, including split view. Use a project target of at least 48 logical points for controls. For narrow number-line intervals, add large forward, back and undo controls.
- **Motion and sound.** Animate the math itself before adding more confetti. Let a frog move exactly one space per count. Keep the final state legible in reduced motion. Never require audio to understand a correction. Ensure read-aloud stops on navigation, including chapter changes.
- **Consistency.** One back action should return to the previous screen. Provide a direct Home exit for lessons. Stop displaying a percentage when the fraction is clearer. Make a visible distinction between coached practice, scored quizzes and timed games.

These are proposed design choices. Apple’s [onboarding guidance](https://developer.apple.com/design/human-interface-guidelines/onboarding) supports a short, optional first experience taught through interaction.

## How to judge the redesign

Start with a small moderated comparison after the required child-pilot review. Use fresh equivalent questions, fictional profiles and no recording by default. These are proposed checks, not observed outcomes.

| Task | Proposed release check |
| --- | --- |
| First visit | At least 4 of 5 children reach a meaningful math interaction in 30 seconds without adult navigation help. |
| Read results | At least 4 of 5 can say how many they got right and pick relevant practice without being directed. |
| Come back | Every scripted interruption restores the saved item. The next-day recommendation never repeats a dismissed offer for the same result. |
| Parent usefulness | At least 4 of 5 parents can identify the missed skill and assign relevant practice within one minute. Ask them to distinguish quiz performance from school results. |
| Learning | Compare unaided first attempts on matched unseen items after 48–72 hours. Report missing checks. Separately compare eligible school assessments over time. Time spent, rewards and return visits do not establish academic improvement. |

**Scope of this audit.** Sixteen screen states rendered on each of two portrait simulators with a temporary in-memory harness. The last pair simulates 1.6× text. Some views were mounted directly, so system bars and automatic route arrows may differ. Return and parent views use the fictional quiz above. Navigation, persistence and read-aloud findings also use source inspection. The review did not include a child study, live classroom data, physical-device testing, actual spoken playback, assistive-technology operation, landscape or split view. No app ranking is predicted.
