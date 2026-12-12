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

Tap Race, then Start race. The middle car is yours. Answer 10 addition or subtraction facts within 10, with 15 seconds per fact. Each correct answer passes one car. A perfect run wins directly. Otherwise choose Go for the boost to attempt three consecutive correct answers. A miss or timeout keeps your original place. Pause whenever needed. Leaving the race discards the run. Race scores never affect recommendations.
