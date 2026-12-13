part of 'race.dart';

// Change the numbers while keeping the operation, unknown and track range.
RaceQuestion _related(
  Race race,
  RaceQuestion source, {
  int? seed,
  Set<String> exclude = const {},
}) {
  final random = Random(seed);
  final avoid = {...race.items.map((q) => q.worked), ...exclude};
  if (source is ChapterTurn) {
    return chapterTurn(
      source.card.model.unit,
      source.card.model.goal,
      source.seconds,
      random,
      {source.card.ask, ...exclude},
    );
  }
  if (source is SchoolFact) return drawFact(source.kind, random, avoid);
  final candidates = <(int, int)>[];
  final minPart = 1;
  final maxWhole = race.challenge || race.twenty ? 20 : 10;
  for (int whole = minPart * 2; whole <= maxWhole; whole++) {
    if (race.twenty && whole <= 10) continue;
    for (int part = minPart; part <= whole - minPart; part++) {
      if (race.twenty && (part > 10 || whole - part > 10)) continue;
      final start = source.add ? whole - part : whole;
      final missing = switch (source.task) {
        RaceTask.result => source.add ? whole : whole - part,
        RaceTask.balance => part + (source.add ? 1 : -1),
        RaceTask.missingStart => start,
        RaceTask.missingChange => part,
      };
      if (missing == source.answer) continue;
      candidates.add((start, part));
    }
  }
  candidates.shuffle(random);
  RaceQuestion? best;
  int cost = 1000;
  for (final (a, b) in candidates) {
    final distance = (a - source.start).abs() + (b - source.change).abs();
    if (distance >= cost) continue;
    if (!race.challenge &&
        !race.twenty &&
        (source.add ? source.result : source.start) > 5 &&
        (source.add ? a + b : a) <= 5) {
      continue;
    }
    final q = RaceQuestion(
      a,
      b,
      source.add,
      source.task,
      random,
      limit: maxWhole,
    );
    if (avoid.contains(q.worked)) continue;
    best = q;
    cost = distance;
    if (cost == 1) break;
  }
  if (best == null && exclude.isNotEmpty) {
    return _related(race, source, seed: seed);
  }
  return best!;
}

String _explain(RaceQuestion q) {
  if (q is ChapterTurn) return q.card.reason;
  if (q is SchoolFact && q.teaching != null) return q.teaching!;
  final a = q.start, b = q.change, n = q.result;
  if (q.task == RaceTask.balance) {
    return q.add
        ? 'One less on the left of the plus sign needs one more on the right.'
        : 'Start one lower and take away one less. The answer stays the same.';
  }
  if (q.task == RaceTask.missingChange) {
    return q.add
        ? 'Subtract the part you know. $n − $a = $b.'
        : 'Find the difference. $a − $n = $b.';
  }
  if (q.task == RaceTask.missingStart) {
    return q.add
        ? 'Take away the part you know. $n − $b = $a.'
        : 'Put back what was taken away. $n + $b = $a.';
  }
  if (a > 20 || b > 20 || n > 20) {
    final tens = b ~/ 10 * 10, ones = b % 10;
    return 'First $a ${q.sign} $tens = ${q.add ? a + tens : a - tens}. Then ${q.add ? 'add' : 'take away'} $ones.';
  }
  if (q.add) {
    if (a < 10 && n > 10) {
      return 'Move ${10 - a} gold dots to fill the first ten. 10 + ${n - 10} = $n.';
    }
    return 'Count on from $a. Add the $b gold dots to get $n.';
  }
  if (a > 10 && n < 10) {
    return 'Take away ${a - 10} to reach 10. Then take away ${10 - n} more.';
  }
  return 'Start with $a dots. Cross out $b. Count the $n left.';
}

class _Frames extends StatelessWidget {
  const _Frames(this.q, this.still);
  final RaceQuestion q;
  final bool still;

  @override
  Widget build(BuildContext context) {
    final whole = q.add ? q.result : q.start;
    final kept = q.add ? q.start : q.result;
    final frames = whole > 10 ? 2 : 1;
    Offset slot(int i) => Offset(
      8 + 24.0 * (i % 5) + 144 * (i ~/ 10),
      8 + 24.0 * ((i % 10) ~/ 5),
    );
    return ExcludeSemantics(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: SizedBox(
          width: frames == 2 ? 280 : 136,
          height: 64,
          child: TweenAnimationBuilder<double>(
            key: ObjectKey(q),
            tween: Tween(begin: 0, end: 1),
            duration: still
                ? Duration.zero
                : const Duration(milliseconds: 1600),
            builder: (_, t, child) {
              final progress = Curves.easeInOutCubic.transform(
                ((t - .20) / .70).clamp(0.0, 1.0),
              );
              final crossed = q.add ? 0 : (progress * q.change).round();
              final moving = q.add && frames == 2 ? 10 - kept : 0;
              return Stack(
                children: [
                  for (int i = 0; i < frames; i++)
                    Positioned(
                      left: 144.0 * i,
                      top: 0,
                      child: Container(
                        width: 136,
                        height: 64,
                        decoration: BoxDecoration(
                          color: const Color(0xff233e60),
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  for (int i = 0; i < frames * 10; i++)
                    Positioned(
                      left: slot(i).dx,
                      top: slot(i).dy,
                      child: const Icon(
                        Icons.circle_outlined,
                        color: Colors.white24,
                        size: 20,
                      ),
                    ),
                  for (int i = 0; i < whole; i++)
                    Positioned(
                      left: slot(i).dx,
                      top: slot(i).dy,
                      child: Transform.translate(
                        // Fill the first ten with the last dots in the second group.
                        offset: i >= kept && i < kept + moving
                            ? (slot(whole + i - kept) - slot(i)) *
                                      (1 - progress) +
                                  Offset(0, -8 * sin(pi * progress))
                            : Offset.zero,
                        child: Icon(
                          i >= whole - crossed ? Icons.cancel : Icons.circle,
                          size: 20,
                          color: i >= whole - crossed || q.add && i >= kept
                              ? const Color(0xffffce62)
                              : const Color(0xff61eed0),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
