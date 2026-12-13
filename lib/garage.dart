enum Vehicle {
  car('Car', '🏎️'),
  suv('SUV', '🚙'),
  sport('Sports Car', '🏁'),
  tank('Tank', '🛡️'),
  rocket('Rocket', '🚀'),
  buggy('Dune Buggy', '🏜️'),
  monster('Monster Truck', '🛞'),
  bee('Bumble Bug', '🐝'),
  comet('Comet Racer', '☄️'),
  stock('Oval Thunder #8', '🏎️'),
  ford('Ford F-150', '🛻'),
  ram('Dodge Ram', '🛻');

  const Vehicle(this.label, this.badge);
  final String label, badge;
}

class Garage {
  static const unlockSeconds = 4;
  // Compare at the same hundredth of a second shown on the finish screen.
  final bestTimes = <String, int>{};
  bool record(String level, int correct, List<Duration> times) {
    if (correct != 10 || times.length != 10) return false;
    final time = raceTime(times);
    if (time >= (bestTimes[level] ?? time + 1)) return false;
    bestTimes[level] = time;
    return true;
  }

  static int raceTime(List<Duration> times) =>
      (times.fold<int>(0, (total, t) => total + t.inMicroseconds) + 9999) ~/
      10000;
  static const raceAllowance = Duration(minutes: 30);
  Duration remaining = raceAllowance;
  int warmDay = 0, warmStarts = 0;
  int day(DateTime now) => now.year * 10000 + now.month * 100 + now.day;
  int warmLeft(DateTime now) =>
      day(now) > warmDay ? 3 : (3 - warmStarts).clamp(0, 3);
  bool startWarm(DateTime now) {
    if (warmLeft(now) == 0) return false;
    if (day(now) > warmDay) {
      warmDay = day(now);
      warmStarts = 0;
    }
    warmStarts++;
    return true;
  }

  int reputation = 0;
  int unlocked = 1;
  Vehicle selected = Vehicle.car;
  Vehicle? promote(List<Duration> times, {bool warm = false}) {
    if (warm && unlocked >= 4) return null;
    if (times.length != 10 ||
        unlocked == Vehicle.values.length ||
        times.reduce((a, b) => a + b) >
            const Duration(seconds: 10 * unlockSeconds)) {
      return null;
    }
    return selected = Vehicle.values[unlocked++];
  }

  List<int> encode() => [unlocked, selected.index];
  void restore(List data) {
    if (data.length != 2 ||
        data[0] is! int ||
        data[1] is! int ||
        data[0] < 1 ||
        data[0] > Vehicle.values.length ||
        data[1] < 0 ||
        data[1] >= data[0]) {
      return;
    }
    unlocked = data[0];
    selected = Vehicle.values[data[1]];
  }
}
