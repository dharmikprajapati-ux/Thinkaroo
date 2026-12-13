import 'package:material_ui/material_ui.dart';

class ProgressRing extends StatelessWidget {
  const ProgressRing(
    this.done,
    this.total, {
    super.key,
    this.unit = 'questions answered',
    this.dark = false,
    this.color = const Color(0xff007569),
  });
  final int done, total;
  final String unit;
  final bool dark;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final fraction = done / total;
    final accent = dark ? const Color(0xff61eed0) : color;
    return Semantics(
      label: '$done of $total $unit',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: SizedBox.square(
          dimension: 38,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned.fill(
                child: CircularProgressIndicator(
                  value: fraction,
                  strokeWidth: 4,
                  strokeCap: StrokeCap.round,
                  color: accent,
                  backgroundColor: dark
                      ? Colors.white24
                      : const Color(0xffdceaf1),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(3),
                child: FittedBox(
                  child: Text(
                    '${(fraction * 100).round()}%',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                      color: accent,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
