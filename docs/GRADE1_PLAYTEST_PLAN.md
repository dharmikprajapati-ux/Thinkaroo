# Grade 1 math after the family playtest

**Proposal • December 12, 2026 • iPad first, then iPhone**

A child should be able to open Thinkaroo, recognize what they are learning in school, see how to solve a problem, practice independently and choose what comes next. A parent should see which skills transferred to a new problem a few days later.

## What the playtest exposed

| Current experience | Next release decision | How to check it |
|---|---|---|
| The home screen opens on a practice problem and two overlapping paths. | Give home its own screen with a single next activity and a browsable chapter list. | A returning child resumes an unfinished problem in one tap. |
| The two paths contain 9 and 3 guided lessons. Each chapter quiz rotates through three forms. | Map the existing lessons to individual skills. Add new models, story structures and response types. | A child can practice the same idea in a picture, a story and an equation without seeing the same item. |
| Even the opening race expects two-digit arithmetic. | Start with known facts and offer more challenge by choice. | A first race never requires regrouping, a hidden operand or racing against a deadline. |
| A ten-question round ends with results and little direction. | Celebrate a specific achievement, explain a missed idea and offer another short round. | Continuing takes one tap and stopping keeps every earned reward. |

## 1. What to build first

1. **Fix the first race and the end of a round.** Use existing fact generation and the current driver, track, unlock and bonus logic. Give an easy first success. Save exactly once before offering more.
2. **Give the learner a home.** Add welcome, resume, topic selection, chapter progress and a clear way back. Use the child's chosen mascot and a local display name.
3. **Build one full teaching sequence.** Start with comparisons, the missing piece in the first district topic. Connect the model to the quiz, targeted follow-up and delayed check. Verify that a child can explain the answer before scaling production.
4. **Complete chapters 1–5.** These cover all arithmetic topics in the first two grading periods. Build chapters 4 and 5 immediately after the shared models so a family studying equations can jump there. Offer an easier prerequisite when needed.
5. **Complete chapters 6–9, then 10–13.** Reuse counters and number lines. Add a chart, shape board, clock, coin tray and measurement strip only as each becomes necessary.

The release target is 13 chapters with 65 planned learning goals. A goal may need more than one short lesson. Count only playable, reviewed content on the child's map. The table below is a plan, not a shipment count.

## 2. Katy ISD chapter map

[Katy ISD's public Grade 1 overview](https://katyisd.instructure.com/courses/46406/pages/math-1st-grade-overview) was updated August 19, 2026. Its grading periods and 13 topics are the basis for this sequence. The [district family page](https://katyisd.instructure.com/courses/804981/pages/kisd-first-grade-math) also lists all 13. Both were checked December 12, 2026. The pages do not establish a particular teacher's weekly order, quiz items or dates. The chapter names, goals, examples and interactions below are Thinkaroo proposals. Parents can select any available topic.

| # | Grading period | Chapter | Five teaching goals | Sample child action |
|---|---|---|---|---|
| 1 | 1 | What changed? | Join, combine groups, take away, compare, find a missing part | Pair up two rows of shells and count unmatched shells. |
| 2 | 1 | Facts through 10 | Count on or back, use doubles, spot near doubles, make ten, undo addition | Show why 4 + 5 is one more than 4 + 4. |
| 3 | 1–2 | Add through 20 | Count on, jump on a line, double, bridge ten, write a story | Move two of five dots to turn 8 + 5 into 10 + 3. |
| 4 | 2 | Subtract through 20 | Count back, count up, break at ten, use related facts, model a story | Split 6 into 3 and 3 to solve 13 − 6. |
| 5 | 2 | Equal on both sides | Read equality, check true or false, fill any missing term, group three addends, draw a strip diagram | Complete 6 + 3 = 5 + □ and explain why. |
| 6 | 3 | Graph detectives | Sort up to three categories, tally, build picture graphs, build bars, compare results | Build a graph of pets and find how many more cats than fish. |
| 7 | 3 | Count to 120 | Count forward and back, read and write numbers, group by twos, count by fives, count by tens | Repair the broken sequence 98, 99, □, 101. |
| 8 | 3 | Tens and ones | Bundle tens, build hundreds to 120, expand numbers, add ones to tens, find one or ten more or less | Build 47 from four rods and seven cubes, then add one rod. |
| 9 | 3 | Compare and order | Compare tens, compare ones, place numbers on a line, use comparison signs, order sets | Decide where 62 falls among 59, 60 and 65. |
| 10 | 4 | Shape workshop | Sort shapes, name plane figures, test defining features, describe solids, compose new shapes | Rotate a triangle and choose the features that stayed the same. |
| 11 | 4 | Coins, fair shares and clocks | Name coins and values, count collections, split halves, split fourths, match hour and half-hour clocks | Match an analog 3:30 clock to the digital time. |
| 12 | 4 | Measure the world | Align endpoints, choose equal units, spot gaps and overlaps, compare unit sizes, measure a curve with string | Repair a row of cubes before measuring a pencil. |
| 13 | 4 | Money choices | Link work and income, identify needs, identify wants, save or spend, plan giving | Choose a way to save toward a stated goal and explain the choice. |

Use [Texas Grade 1 TEKS, §111.3, pp. 8–10](https://tea.texas.gov/laws-and-rules/state-board-education/teks/grade1-teks-062024.pdf#page=8) and each linked district standards page when reviewing content. For example, 1.3B and 1.3D address problems and strategies within 20. Counting through 120 and adding a multiple of ten to a single digit serve different goals. They do not justify a default timed 76 − 38. Keep original content and obtain educator review before a pilot.

## 3. The first minute

**Welcome once.** A large mascot pops up over the pond. “Hi! What should I call you?” Offer an optional first name or nickname, a visible “Use Pip” alternative and a mascot picker. Show the name and mascot together before “Let’s play”. Save locally only. Reuse an existing custom driver nickname. Store a separate welcome-complete flag so choosing Pip does not prompt again. Let Parents edit or clear the profile. Keep names out of analytics and shared worksheets by default.

**Home example with fictional data**

    Hi, Ari!                                      ★ 18    Parents
    [fox]  Today’s math
           How many more?  •  2 of 5 steps
           [Keep going]

    My chapters                                  [See all]
    What changed?      3/5 goals     Last quiz 7/10
    Facts through 10   1/5 goals     Quiz ready

    [Practice]     [Quiz]     [Star Sprint]
    [Math Rally • 2 of 3 wins]             [My stickers]

Show one recommendation in this order: unfinished learning, ready parent assignment, due independent check, focused review, next untaught goal. A saved assignment stays visible if another session is open. A new child starts with a picture. Offer chapter search by familiar school phrases such as “make ten” and “how many fewer”. Always allow a parent to pick the school topic.

On iPad put the next activity beside the chapter map. On iPhone stack the hero, chapter previews and games. Keep the primary button visible without scrolling. Inside a lesson, show Home, progress and read-aloud. Hide the full dashboard until the child returns home. Keep lesson completion, independent answers and last quiz score separate. Never count a guided retry as an independent success.

## 4. Example lesson and quiz

**Chapter 1 • How many more?** Target the difference between two groups with the same unit. Use two aligned rows, distinct shapes and labels so color is optional.

1. **Watch.** “Mia has 7 shells. Leo has 4 shells. How many more does Mia have?” Pair four shells, one pair at a time. Leave the three extras in place. Read aloud on request.
2. **Try together.** “Tap the shells with no partner.” Outline each tapped shell and update the count. Connect the extras to 7 − 4 = 3 and 4 + 3 = 7.
3. **Coach a specific miss.** For 7, ask “Which shells already have a partner?” For 11, ask “Are we counting every shell or just the extras?” For 4, ask “You found the pairs. What is left?” Allow one retry, then model the answer.
4. **Try alone.** Show five kites and eight kites with the shorter row first. Ask “How many fewer kites are in the first row?” Accept 3. Then use six drums versus nine drums without automatic pairing. Offer a hint only in practice.
5. **Transfer later.** After 48–72 hours offer a fresh uncoached comparison with a different answer, context and layout. Example: “Nine bikes are parked outside. Five are inside. How many more are outside?” Answer 4. Record independent progress separately.

**Original ten-question chapter check.** Mix all five goals only after instruction. The difficulty of a check should come from selecting the correct model and operation. Offer read-aloud. Hold coaching, keys and celebrations for submission.

| # | Prompt or scene | Key | What to review if missed |
|---|---|---|---|
| 1 | Three frogs sit on a rock. Two hop on. How many now? | 5 | Joining |
| 2 | Count a picture of four striped balls and three plain balls together. | 7 | Combining |
| 3 | Eight lights are on. Two go out. How many stay on? | 6 | Separating |
| 4 | Pair six toy trains with four train drivers. How many trains have no driver? | 2 | Difference |
| 5 | A box holds nine beads. Six are visible. How many are hidden? | 3 | Missing part |
| 6 | Choose the equation for five ducks joined by four more. Offer 5 + 4, 5 − 4 and 4 + 4. | 5 + 4 | Joining equation |
| 7 | A basket has two apples and six pears. How many pieces of fruit? | 8 | Combining categories |
| 8 | Draw a line through five of nine stars. How many remain? | 4 | Separating visually |
| 9 | Jo has three cards. Ren has eight. How many fewer cards does Jo have? | 5 | Comparison direction |
| 10 | Which number fits □ + 2 = 8? | 6 | Missing first part |

**Generation rules.** Generate each situation from a valid model first. Choose the unfamiliar part and presentation second. For a comparison draw two different positive counts through 10, compute the difference and vary which group is shown first. For joining draw parts with a sum at most 10. For removal choose a starting count and remove at most that count. Use distinct, plausible wrong answers and filter collisions. Never mark commuted equivalents wrong on a sum question. Avoid repeated situations in a set and reserve unseen contexts for delayed checks. A child who has seen every available version gets a labeled review. All generation and scoring run offline.

## 5. Make play feel rewarding

| Moment | Motion that teaches or rewards | Reduced-motion equivalent |
|---|---|---|
| Guided model | Pair objects, move one group into a ten-frame or jump along a number line in sync with counting. Let the child replay a step. | Show paired or grouped objects in successive still frames. |
| Correct practice response | The mascot hops once and a star moves to the child's meter. Praise the actual strategy when it was observed. | Highlight the strategy and update the counter. |
| A hard problem | The mascot points toward the relevant group. Offer “Show me” and another try. | Outline the group and read the hint. |
| Quiz in progress | Fill a neutral ring on answer. Keep correctness private until submission. | Show the answered count. |
| Race | Make the named car accelerate, pass one rival and cross a checkpoint. Change scenery between tracks. | Update rank and highlight the lane without camera motion. |
| Round saved | Unfold a sticker in the chapter scene and show one achievement and one useful next step. | Show the sticker, text and actions immediately. |

Reuse Flutter painting and animation controls, the selected mascot, existing sound settings and local progress. Keep feedback interruptible. Honor mute, system and app reduced-motion settings. No downloads or live AI. Reward finishing and improving, with speed bonuses confined to optional timed play.

### A fair race

Keep three qualifying wins to unlock, ten correct to finish first, and the three-in-a-row comeback. Separate unlocking the game from choosing its difficulty.

- **Cruise** starts with visual results through 5, then through 10. No deadline. Correct answers move the car. Offer counters for a difficult turn.
- **Sprint** offers familiar facts through 10 with an optional timer. Use within-20 strategies only after the child has practiced them. Include a clear switch back to Cruise.
- **Puzzle track** offers missing terms and balanced equations within 20 after chapter 5. Use a preview and opt-in. Keep the old two-digit regrouping generator out of the default Grade 1 path and bonus.
- Offer the next level after two independent sets at 8/10 or better on the matching skill. This is a proposed game setting, not a mastery claim. Never raise difficulty based on speed. Two consecutive misses offer a worked model and an easier return. Bonus stays at the chosen level. Race scores do not update school readiness.

### After question ten

Save the original score, stars and unlock exactly once. If a comeback is available, keep it a separate option. Example for an 8/10 result:

> **You finished the pond trail!**<br>
> 8 out of 10. You found both hidden numbers.<br>
> **Ready to keep going?**<br>
> [Play 5 more]   [Show me the 2 I missed]   [Done for now]

A 10/10 round can offer a new setting at the same level. For fewer than 8 correct, lead with “Let’s solve one together” and offer an easier set. Count timeouts separately. Five more starts fresh practice with two related problems, two familiar skills and one new presentation. No extra quiz win for a short practice set. For racing, also offer a fresh ten-turn race. Keep a visible stop choice, no automatic restart and no lost rewards. After two consecutive rounds offer a stretch break. Returning later restores the next activity.

## 6. Implementation and release checks

- Replace the two-path boolean with stable chapter, goal and item-family IDs. Keep publisher references, dated district pacing and school evidence separate. Migrate existing addition and pond history to legacy IDs. Preserve answered drafts, stars, wins, nicknames and progress. Avoid double credit where goals overlap.
- Add a small chapter registry and reusable lesson steps before authoring at scale. Each goal needs an explanation, an interactive model, a coached problem, independent practice and an unseen check. Build at least three distinct item structures per goal. Include picture, story and symbolic tasks where appropriate. Review generated keys and reading load before publishing.
- Persist the round ID, selected mode, skill, seed, answers and next step. On restart or double tap, never duplicate rewards. Keep school results, quiz submissions, practice attempts and game sessions distinct. Test upgrades and profile deletion with fictional records.
- Validate generation bounds, marks and all offered choices. Test race and bonus at every level, skipped answers, failed saves, backgrounding and a cold restart. Check iPhone at 320 and 390 points, iPad portrait and landscape, large text, VoiceOver, reduced motion, mute and offline use.
- Measure whether a child finds and resumes the right lesson, solves new problems independently after 48–72 hours and improves on comparable school assessments. Track voluntary continuation separately. An extra round, a fast answer or a high star count cannot establish learning.
