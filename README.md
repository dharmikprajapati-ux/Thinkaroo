# Thinkaroo

Offline Grade 1 math prototype for iPad and iPhone. With Flutter and Xcode installed, boot an iOS simulator, run `flutter pub get`, then `flutter run` and select that simulator.

Practice offers one guided retry. Quiz allows revisiting and skipping items until submission. Switch modes to keep both sessions open. Try again starts a fresh run in that mode. Restarting restores both modes from local SQLite. History shows the latest 20 submissions with first-try and final scores. All results share one device-local profile. Use fictional data only.

Run `flutter test` and `flutter analyze`. Build with `flutter build ios --simulator --debug`. See [project progress](docs/PROGRESS.md) for remaining work.

Each mode uses three story templates. Try again changes the numbers and shuffles the choices offline. After 40 rounds per mode, repeats are labeled as review.

Finish practice to unlock a one-question subtraction check 48 hours later. Choose Later to defer. Tapping an answer submits it immediately. History marks checks completed after 72 hours late. There are three reserved check contexts.

To preview focused practice on a fresh profile, open Quiz. Pick 6 for the apples, 8 for the bees and 10 for the balloons. Submit to see a worked example and an optional three-question set.

## Family demo

Open Parents and set a six-digit device-local PIN before handing over the device. There is no PIN recovery. Enter fictional school scores, select a topic and assign three questions. New work waits behind unfinished practice. Print six questions and a separate key with the iOS print dialog. Lock and return to practice. The speaker, music and motion controls are on the lesson screen.

## Math Garden

Tap Math Garden on Home or Grow a flower after a chapter quiz. Pick Sunny, Berry or Sky and one of 13 chapters. Work through three untimed problems. Tap See my garden to place the bloom. You can leave and resume between questions. After two days a missed skill can return with a new example. No flower expires. Replanting changes the flower in that chapter's spot.

## Quiz Coach

Open **Parents → Quiz Coach → Practice for my next quiz**. Choose take-away stories or counting nickels, optionally enter a school quiz date and tap **Assign to Today**. The child opens Quiz Coach on Today. Four initial questions lead to three guided examples unless the child answered all four correctly without help. The next four questions open 48 hours after finishing. The school quiz date is a reminder in Parents and does not change the wait.

Parents can record, replace or clear one dated school skill score per plan. Use fictional records for this local prototype. A mixed total cannot identify performance on a specific skill.

## Math Rally

Tap Star Sprint for 10 addition, subtraction or mixed questions. Each has 15 seconds. Earn one star per correct answer and a second for answering correctly within five seconds. Finish to bank stars and review answers.

Earn at least 80% on three quizzes to unlock Race. Untimed regular and chapter quizzes also count. Set a local nickname under Parents → Math Rally. The default Chapters race draws from the allowed Grade 1 chapters. General mixes facts, strategies and stories.

Open **Parents → Math Rally → Race limits & chapters** to choose chapters, starts and active minutes. Saving starts a fresh allowance on this device. The default is five starts or 30 active minutes, whichever runs out first. Starts include abandoned races and rematches. Pauses stop the clock. The last permitted start can finish if time remains. A verified parent PIN renews both limits. There is no automatic daily renewal. Selecting fewer than 13 chapters hides General and warm-ups.

The 0–10 warm-up is limited to three starts per day and unlocks only the first four vehicles. Changing scenery keeps the same math. The optional 15-second deadline carries into the bonus.

Open **Parents → Math Rally → Vehicle access** to grant or lock individual vehicles, unlock all or reset to the starter. Confirm with **Save access**. Parents control new unlocks by default. Turn on **Earn cars by racing** to enable automatic progression. Resetting disables automatic unlocks and preserves paint, parts, limits and scores. Access is per device. The three-quiz entry requirement still applies.

Open **Garage** to preview the vehicles. Small tires and a low wing increase top speed. Mud tires, a high wing and bigger rockets give more thrust during a boost. Check the top and peak speeds as you tune. Each vehicle saves its own settings.

In Chapters or General, fill the lightning bolts to earn a two-second ultimate boost. Quick Spark needs two Easy answers within three seconds each. Star Launch needs one Hard answer within five seconds. A wrong answer or a slow answer on the target level resets the charge. Correct answers at other levels keep it. Three quick correct answers can still trigger the regular boost. When both happen together, the ultimate wins. A burst can pass up to two cars total. The final comeback still requires three correct answers in a row.

First attempts determine rank. Pit stop attempts do not change race points. Race sounds follow global mute. Race scores stay separate from school progress.

Open **Chapter 1 • Pond pals** below the mode selector for three guided lessons and a six-question chapter quiz. Review answers before submission. The chapter saves completed lessons, current quiz answers and past score totals. Select Parents for the latest chapter report. The regular Quiz tab remains a separate short practice quiz.

Open **Topic 1 • Addition** for nine guided lessons and a nine-question quiz. Try **Switch the groups** to see why reversing two addends keeps the same total. The family dashboard tracks this path separately from Pond pals.
