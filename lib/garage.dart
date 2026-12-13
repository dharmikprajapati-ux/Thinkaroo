enum Vehicle {
  car('Car', '🏎️'),
  suv('SUV', '🚙'),
  sport('Sports Car', '🏁'),
  tank('Tank', '🛡️'),
  rocket('Rocket', '🚀');

  const Vehicle(this.label, this.badge);
  final String label, badge;
}

class Garage {
  int unlocked = 1;
  Vehicle selected = Vehicle.car;
  Vehicle? promote(List<Duration> times) {
    if (times.length != 10 ||
        unlocked == Vehicle.values.length ||
        times.reduce((a, b) => a + b) > const Duration(seconds: 50)) {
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
