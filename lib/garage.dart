enum Vehicle {
  car('Car', '🏎️', Power.sprint),
  suv('SUV', '🚙', Power.trail),
  sport('Sports Car', '🏁', Power.flash),
  tank('Tank', '🛡️', Power.steel),
  rocket('Rocket', '🚀', Power.orbit),
  buggy('Dune Buggy', '🏜️', Power.drift),
  monster('Monster Truck', '🛞', Power.stomp),
  bee('Bumble Bug', '🐝', Power.buzz),
  comet('Comet Racer', '☄️', Power.meteor),
  stock('Oval Thunder #8', '🏎️', Power.oval),
  ford('Ford F-150', '🛻', Power.torque),
  ram('Dodge Ram', '🛻', Power.stampede),
  shark('Reef Racer', '🦈', Power.wave),
  rescue('Firefly Rescue', '🚒', Power.blaze),
  sundae('Sundae Express', '🍦', Power.swirl),
  dragon('Ember Dash', '🐉', Power.fire),
  saucer('Moon Skipper', '🛸', Power.warp),
  tractor('Tractor', '🚜', Power.harvest),
  bulldozer('Bulldozer', '🚧', Power.dig),
  police('Police Car', '🚓', Power.patrol),
  ambulance('Ambulance', '🚑', Power.medic);

  const Vehicle(this.label, this.badge, this.power);
  final Power power;
  final String label, badge;

  // Keep enum indices stable for older profiles.
  static const ladder = [
    car,
    suv,
    tank,
    sundae,
    buggy,
    bee,
    rescue,
    ford,
    ram,
    monster,
    sport,
    stock,
    shark,
    comet,
    dragon,
    saucer,
    rocket,
    tractor,
    bulldozer,
    police,
    ambulance,
  ];
  int get limit => 110 + 5 * ladder.indexOf(this);
  int drive(int base, {int adjustment = 0}) {
    final range = limit + adjustment - 10;
    return base <= 10
        ? base
        : 10 + ((base - 10) * range / 100).round().clamp(0, range);
  }

  bool get wheels =>
      this != bulldozer && this != tank && this != saucer && this != rocket;
}

// Timings apply independently to each matching first try in a General race.
enum Power {
  sprint('Quick Spark', 'Easy', 2, 3, 54),
  trail('Trail Blaze', 'Medium', 2, 6, 58),
  flash('Redline', 'Hard', 1, 6, 60),
  steel('Steel Surge', 'Hard', 1, 7, 52),
  orbit('Star Launch', 'Hard', 1, 5, 75),
  drift('Sand Storm', 'Medium', 1, 5, 55),
  stomp('Mega Stomp', 'Medium', 2, 5, 68),
  buzz('Buzz Rush', 'Easy', 3, 4, 62),
  meteor('Meteor Dash', 'Hard', 2, 6, 72),
  oval('Victory Lap', 'Easy', 3, 3, 70),
  torque('Power Pull', 'Medium', 1, 6, 50),
  stampede('Stampede', 'Hard', 2, 7, 66),
  wave('Tidal Wave', 'Medium', 1, 4, 61),
  blaze('Rescue Rush', 'Easy', 1, 3, 48),
  swirl('Sugar Swirl', 'Easy', 2, 4, 50),
  fire('Dragon Fire', 'Medium', 3, 6, 73),
  warp('Warp Drive', 'Hard', 3, 7, 74),
  harvest('Harvest Hop', 'Easy', 2, 3, 58),
  dig('Earth Mover', 'Medium', 2, 5, 67),
  patrol('Patrol Dash', 'Hard', 1, 5, 72),
  medic('Helping Hands', 'Easy', 3, 4, 64);

  const Power(this.name, this.level, this.count, this.seconds, this.mph);
  final String name, level;
  final int count, seconds, mph;
  String get goal => '$count $level • $seconds s${count == 1 ? "" : " each"}';
}

class Kit {
  int paint = 0, tires = 0, jets = 0, aero = 0;

  // Arcade trade-off: lower drag on the straight or more grip during a burst.
  int drag(Vehicle v) =>
      (v.wheels ? const [0, 7, -3, -6][tires] + const [0, 6, -4][aero] : 0) -
      jets * 2;
  int thrust(Vehicle v) =>
      (v.wheels ? const [0, -4, 6, 10][tires] + const [0, -3, 8][aero] : 0) +
      jets * 5;
  int speed(Vehicle v, int base) => v.drive(base, adjustment: drag(v));
  int ultimate(Vehicle v) => v.power.mph + thrust(v);

  List<int> encode() => [paint, tires, jets, aero];
  void restore(Object? data) {
    if (data is! List ||
        (data.length != 3 && data.length != 4) ||
        data.any((n) => n is! int || n < 0)) {
      return;
    }
    if (data[0] < 6) paint = data[0];
    if (data[1] < 4) tires = data[1];
    if (data[2] < 4) jets = data[2];
    if (data.length == 4 && data[3] < 3) aero = data[3];
  }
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
  int minutes = 30, games = 5, starts = 0;
  Set<int> chapters = {for (int i = 1; i <= 13; i++) i};
  bool get allChapters => chapters.length == 13;
  int get gamesLeft => games - starts;
  bool takeStart() {
    if (gamesLeft <= 0 || remaining <= Duration.zero) return false;
    starts++;
    return true;
  }

  void renew() {
    remaining = Duration(minutes: minutes);
    starts = 0;
  }

  Map<String, Object> get limits => {
    'minutes': minutes,
    'games': games,
    'starts': starts,
    'chapters': chapters.toList(),
  };
  void readLimits(Object? value) {
    if (value is! Map) return;
    if (value['minutes'] case final int m) minutes = m.clamp(1, 120);
    if (value['games'] case final int n) games = n.clamp(1, 50);
    if (value['starts'] case final int n) starts = n.clamp(0, games);
    if (value['chapters'] case final List ids) {
      final valid = ids
          .whereType<int>()
          .where((i) => i >= 1 && i <= 13)
          .toSet();
      if (valid.isNotEmpty) chapters = valid;
    }
  }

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
  bool earnVehicles = false;
  final availableCars = <Vehicle>{Vehicle.car};
  int get unlocked => availableCars.length;
  Vehicle? get nextCar =>
      order.where((v) => !availableCars.contains(v)).firstOrNull;
  void setAccess(Iterable<Vehicle> vehicles, {required bool earn}) {
    final allowed = {Vehicle.car, ...vehicles};
    availableCars
      ..clear()
      ..addAll(allowed);
    earnVehicles = earn;
    if (!allowed.contains(selected)) selected = Vehicle.car;
  }

  String unlockHint(bool warm) {
    if (nextCar == null) return 'All vehicles unlocked!';
    if (!earnVehicles) return 'A grown-up can unlock cars in Parents.';
    if (warm && (unlocked >= 4 || order.indexOf(nextCar!) >= 4)) {
      return 'Play Chapters or General to unlock more vehicles.';
    }
    return 'Solve 10 • Average ${unlockSeconds}s or less to unlock ${nextCar!.label}';
  }

  int legacy = 0;
  List<Vehicle> order = Vehicle.ladder;
  final kits = {for (final v in Vehicle.values) v: Kit()};
  Kit get kit => kits[selected]!;
  Vehicle selected = Vehicle.car;
  Vehicle? promote(List<Duration> times, {bool warm = false}) {
    final next = nextCar;
    if (!earnVehicles || next == null) return null;
    if (warm && (unlocked >= 4 || order.indexOf(next) >= 4)) return null;
    if (times.length != 10 ||
        unlocked == Vehicle.values.length ||
        times.reduce((a, b) => a + b) >
            const Duration(seconds: 10 * unlockSeconds)) {
      return null;
    }
    availableCars.add(next);
    return selected = next;
  }

  Map encode() => {
    'cars': [for (final v in availableCars) v.name],
    'selected': selected.name,
    'legacy': legacy,
    'earn': earnVehicles,
  };
  void readAccess(Map data) {
    final cars = data['cars'];
    if (cars is! List) return;
    if (data['legacy'] case final int n) {
      restoreOrder(n.clamp(0, Vehicle.values.length));
    }
    selected =
        Vehicle.values.where((v) => v.name == data['selected']).firstOrNull ??
        Vehicle.car;
    setAccess(
      Vehicle.values.where((v) => cars.contains(v.name)),
      earn: data['earn'] == true,
    );
  }

  void restoreOrder(int n) {
    legacy = n;
    final earned = Vehicle.values.take(n);
    order = [...earned, ...Vehicle.ladder.where((v) => !earned.contains(v))];
  }

  void restore(List data) {
    if ((data.length != 2 && data.length != 3) ||
        data[0] is! int ||
        data[1] is! int ||
        data[0] < 1 ||
        data[0] > Vehicle.values.length ||
        data[1] < 0 ||
        data[1] >= data[0]) {
      return;
    }
    final unlocked = data[0] as int;
    legacy = data.length == 2
        ? unlocked
        : data[2] is int
        ? (data[2] as int).clamp(0, unlocked)
        : 0;
    restoreOrder(legacy);
    setAccess(order.take(unlocked), earn: false);
    selected = order[data[1]];
  }
}
