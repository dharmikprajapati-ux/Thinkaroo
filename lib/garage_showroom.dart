part of 'race.dart';

class GarageShowroom extends StatefulWidget {
  const GarageShowroom({
    super.key,
    required this.garage,
    required this.muted,
    required this.preview,
  });
  final Garage garage;
  final bool muted;
  final ValueChanged<String> preview;
  @override
  State<GarageShowroom> createState() => _GarageShowroomState();
}

class _GarageShowroomState extends State<GarageShowroom> {
  late int index = cars.indexOf(widget.garage.selected);
  late final cars = widget.garage.order;
  Widget art(Vehicle v, double width) {
    final k = widget.garage.kits[v]!;
    return garageArt(v, paints[k.paint], width, k.tires, k.jets, k.aero);
  }

  Widget options(
    String label,
    List<String> labels,
    int selected,
    ValueChanged<int> change,
  ) => Wrap(
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: 5,
    children: [
      Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
      for (final (i, name) in labels.indexed)
        ChoiceChip(
          label: Text(name),
          selected: i == selected,
          showCheckmark: false,
          onSelected: (_) => setState(() => change(i)),
        ),
    ],
  );
  late final pages = PageController(initialPage: index);
  @override
  void dispose() {
    pages.dispose();
    super.dispose();
  }

  void show(int i) {
    if (i < 0 || i >= cars.length) return;
    pages.jumpToPage(i);
  }

  @override
  Widget build(BuildContext context) {
    final car = cars[index];
    final kit = widget.garage.kits[car]!;
    final power = car.power;
    final top = car.limit + kit.drag(car);
    final burst = kit.ultimate(car);
    final open = index < widget.garage.unlocked;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              children: [
                Text(
                  'My garage',
                  style: Theme.of(context).textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w900),
                ),
                Text(
                  '${widget.garage.unlocked} of ${cars.length} unlocked • Swipe to explore',
                ),
                const SizedBox(height: 12),
                DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    gradient: const RadialGradient(
                      radius: .76,
                      center: Alignment(0, -.24),
                      colors: [
                        Color(0xff315a84),
                        Color(0xff10213f),
                        Color(0xff081730),
                      ],
                    ),
                  ),
                  child: Column(
                    children: [
                      const SizedBox(height: 14),
                      Text(
                        '${car.badge}  ${car.label}',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                      ),
                      Row(
                        children: [
                          IconButton(
                            tooltip: 'Previous vehicle',
                            onPressed: () => show((index - 1) % cars.length),
                            icon: const Icon(
                              Icons.chevron_left,
                              color: Colors.white,
                            ),
                          ),
                          Expanded(
                            child: SizedBox(
                              height: 164,
                              child: PageView.builder(
                                controller: pages,
                                itemCount: cars.length,
                                onPageChanged: (i) {
                                  if (!widget.muted) widget.preview('stop');
                                  setState(() => index = i);
                                },
                                itemBuilder: (_, i) =>
                                    Center(child: art(cars[i], 206)),
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: 'Next vehicle',
                            onPressed: () => show((index + 1) % cars.length),
                            icon: const Icon(
                              Icons.chevron_right,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        'Level ${index + 1} • $top mph • ${open ? "Ready to race" : "Locked"}',
                        style: const TextStyle(
                          color: Color(0xffffdc70),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        width: double.infinity,
                        color: const Color(0x45198ac8),
                        child: Column(
                          children: [
                            Text(
                              '⚡ ${power.name}  +$burst mph',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Color(0xff66ffdf),
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            Text(
                              'Chapters or General • ${power.goal}',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
                Wrap(
                  children: [
                    for (final (i, c) in paints.indexed)
                      IconButton(
                        tooltip: [
                          'Mint car',
                          'Gold car',
                          'Lilac car',
                          'Coral car',
                          'Blue car',
                          'Pink car',
                        ][i],
                        onPressed: () {
                          setState(() => kit.paint = i);
                        },
                        icon: Icon(
                          kit.paint == i ? Icons.check_circle : Icons.circle,
                          color: c,
                          size: 36,
                        ),
                      ),
                  ],
                ),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    OutlinedButton.icon(
                      onPressed: widget.muted
                          ? null
                          : () => widget.preview(car.name),
                      icon: Icon(
                        widget.muted ? Icons.volume_off : Icons.volume_up,
                      ),
                      label: Text(widget.muted ? 'Sound off' : 'Hear engine'),
                    ),
                    if (open)
                      FilledButton.icon(
                        onPressed: () => Navigator.pop(context, car),
                        icon: const Icon(Icons.sports_score),
                        label: const Text('Drive this one'),
                      ),
                  ],
                ),
                if (car.wheels)
                  options(
                    'Tires',
                    const ['Stock', 'Small', 'Big', 'Mud'],
                    kit.tires,
                    (i) => kit.tires = i,
                  ),
                if (car.wheels)
                  options(
                    'Wing',
                    const ['Off', 'Low', 'High'],
                    kit.aero,
                    (i) => kit.aero = i,
                  ),
                options(
                  'Rockets',
                  const ['Off', 'Mini', 'Twin', 'Mega'],
                  kit.jets,
                  (i) => kit.jets = i,
                ),
                const SizedBox(height: 8),
                Text(
                  '🏁 Top $top mph    ⚡ Peak ${top + burst} mph',
                  style: const TextStyle(fontWeight: FontWeight.w900),
                  textAlign: TextAlign.center,
                ),
                Text(
                  car.wheels
                      ? 'Small tires and a low wing go faster. Mud tires, a high wing and big rockets give a bigger boost.'
                      : 'Bigger rockets give more boost but slow you down between boosts.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                const Text(
                  'Hit the goal on your first tries. A miss resets the charge. Other levels keep your charge.',
                  textAlign: TextAlign.center,
                ),
                Text(
                  'Solve all 10 in ${10 * Garage.unlockSeconds} seconds to unlock the next vehicle. Retries count. Use Chapters or General from level 5.',
                  textAlign: TextAlign.center,
                ),
                const Divider(height: 24),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final (i, v) in cars.indexed)
                      Semantics(
                        button: true,
                        selected: i == index,
                        label:
                            '${v.label}${i >= widget.garage.unlocked ? ", locked" : ""}',
                        child: InkWell(
                          onTap: () => show(i),
                          child: Container(
                            width: 78,
                            height: 66,
                            decoration: BoxDecoration(
                              color: const Color(0xff17345a),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: i == index
                                    ? const Color(0xffffb323)
                                    : Colors.transparent,
                                width: 3,
                              ),
                            ),
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                art(v, 68),
                                if (i >= widget.garage.unlocked)
                                  const Positioned(
                                    right: 2,
                                    top: 1,
                                    child: Icon(
                                      Icons.lock,
                                      size: 13,
                                      color: Colors.white,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
