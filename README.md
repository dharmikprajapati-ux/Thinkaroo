# Thinkaroo

Offline Grade 1 math prototype for iPad and iPhone. With Flutter and Xcode installed, boot an iOS simulator, run `flutter pub get`, then `flutter run` and select that simulator.

Practice offers one guided retry. Quiz allows revisiting and skipping items until submission. Switch modes to keep both sessions open. Try again starts a fresh run in that mode. Restarting restores both modes from local SQLite. History shows the latest 20 submissions with first-try and final scores. All results share one device-local profile. Use fictional data only.

Run `flutter test` and `flutter analyze`. Build with `flutter build ios --simulator --debug`. See [project progress](docs/PROGRESS.md) for remaining work.

Each mode uses three story templates. Try again changes the numbers and shuffles the choices offline. After 40 rounds per mode, repeats are labeled as review.

Finish practice to unlock a one-question subtraction check 48 hours later. Choose Later to defer. Tapping an answer submits it immediately. History marks checks completed after 72 hours late. There are three reserved check contexts.

To preview focused practice on a fresh profile, open Quiz. Pick 6 for the apples, 8 for the bees and 10 for the balloons. Submit to see a worked example and an optional three-question set.

## Family demo

Open Parents and set a six-digit device-local PIN before handing over the device. There is no PIN recovery. Enter fictional school scores, select a topic and assign three questions. New work waits behind unfinished practice. Print six questions and a separate key with the iOS print dialog. Lock and return to practice. The speaker, music and motion controls are on the lesson screen.

## Math Rally

Tap Star Sprint for 10 addition, subtraction or mixed questions. Each has 15 seconds. Earn one star per correct answer and a second for answering correctly within five seconds. Finish to bank stars and review answers.

Earn at least 80% on three quizzes to unlock Race. Untimed regular and chapter quizzes also count. Set a local nickname under Parents → Math Rally. Once unlocked, tap Race, then Start race. The middle car is yours. Cruise starts within 5 and stays within 10 with no deadline. Choose the 15-second timer or the two-digit challenge separately. Both settings carry into the bonus.

The animated speedometer adds 10 mph for a correct answer within 3 seconds, 7 mph within 6 seconds and 4 mph after that. Incorrect answers and timeouts add nothing. Race sounds follow global mute. The race speaker button silences just the effects for this visit. Each correct answer passes one car. A perfect run wins directly. Otherwise choose Go for the boost to attempt three consecutive correct answers. A miss or timeout keeps your original place. Pause whenever needed. Leaving the race discards the run. Race scores never affect recommendations.

Open **Chapter 1 • Pond pals** below the mode selector for three guided lessons and a six-question chapter quiz. Review answers before submission. The chapter saves completed lessons, current quiz answers and past score totals. Select Parents for the latest chapter report. The regular Quiz tab remains a separate short practice quiz.

Open **Topic 1 • Addition** for nine guided lessons and a nine-question quiz. Try **Switch the groups** to see why reversing two addends keeps the same total. The family dashboard tracks this path separately from Pond pals.
