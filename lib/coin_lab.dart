import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

enum Coin {
  penny(
    1,
    'Look for copper color. Lincoln faces right.',
    'Find the tall columns of the Lincoln Memorial.',
  ),
  nickel(
    5,
    'Jefferson faces left. Look for his long hair.',
    'Look for the dome on Monticello and the words FIVE CENTS.',
  ),
  dime(
    10,
    'Roosevelt has short hair. This is the smallest coin here.',
    'Find a torch between two branches. It says ONE DIME.',
  ),
  quarter(
    25,
    'Washington faces left. Look for the ribbon in his hair.',
    'Find an eagle with wide wings. It says QUARTER DOLLAR.',
  );

  const Coin(this.cents, this.heads, this.tails);
  final int cents;
  final String heads, tails;
  String get label => name[0].toUpperCase() + name.substring(1);
}

const _navy = Color(0xff143953);
const _teal = Color(0xff00695f);

class CoinPhoto extends StatelessWidget {
  const CoinPhoto(this.coin, {super.key, this.back = false, this.size = 50});
  final Coin coin;
  final bool back;
  final double size;
  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: const BoxDecoration(
      shape: BoxShape.circle,
      boxShadow: [
        BoxShadow(
          color: Color(0x330e3445),
          offset: Offset(0, 4),
          blurRadius: 6,
        ),
      ],
    ),
    child: ClipOval(
      child: Transform.scale(
        scale: coin == Coin.nickel || coin == Coin.quarter ? 1.045 : 1.01,
        child: Image.asset(
          'assets/coins/${coin.name}-${back ? 'back' : 'front'}.jpg',
          fit: BoxFit.cover,
          excludeFromSemantics: true,
        ),
      ),
    ),
  );
}

class _Credit extends StatelessWidget {
  const _Credit({this.quarter = false});
  final bool quarter;
  @override
  Widget build(BuildContext context) => Text(
    quarter ? 'Photo by AKS.9955 · CC BY-SA 4.0' : 'United States Mint image.',
    textAlign: TextAlign.center,
    style: const TextStyle(fontSize: 12, color: Color(0xff425968)),
  );
}

class CoinExplorer extends StatefulWidget {
  const CoinExplorer({
    super.key,
    required this.still,
    this.testCoin,
    this.speak,
  });
  final Coin? testCoin;
  final bool still;
  final ValueChanged<String>? speak;
  @override
  State<CoinExplorer> createState() => _CoinExplorerState();
}

class _CoinExplorerState extends State<CoinExplorer> {
  Coin selected = Coin.nickel;
  int flips = 0;
  List<Coin>? hunt;
  Coin? guess;

  void startHunt() {
    setState(() {
      hunt = Coin.values.toList()..shuffle();
      guess = null;
    });
  }

  Widget findCoin(List<Coin> choices) {
    final found = guess == selected;
    final message = found
        ? 'You found the ${selected.name}! It’s worth ${selected.cents}¢.'
        : guess == null
        ? 'Find the ${selected.name}'
        : 'That’s a ${guess!.name}. Find the ${selected.name}. ${selected.heads}';
    return Column(
      children: [
        Semantics(
          liveRegion: true,
          child: Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w800,
              color: _navy,
            ),
          ),
        ),
        if (widget.speak != null)
          IconButton(
            tooltip: 'Read aloud',
            onPressed: () => widget.speak!(message),
            icon: const Icon(Icons.volume_up_rounded),
          ),
        for (int r = 0; r < 2; r++)
          Row(
            children: [
              for (final c in choices.skip(r * 2).take(2))
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(5),
                    child: Semantics(
                      label: c.heads,
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.all(10),
                          backgroundColor: c == guess
                              ? found
                                    ? const Color(0xffa0eacd)
                                    : const Color(0xffffe6bf)
                              : Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        onPressed: found
                            ? null
                            : () => setState(() => guess = c),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: SizedBox.square(
                            dimension: 144,
                            child: Center(
                              child: CoinPhoto(
                                c,
                                size: [113.0, 124.0, 106.0, 143.0][c.index],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        const _Credit(),
        const _Credit(quarter: true),
        TextButton(
          onPressed: () => setState(() {
            hunt = null;
            flips = 0;
          }),
          child: const Text('Back to the coins'),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (hunt case final choices?) return findCoin(choices);
    final learn = widget.testCoin == null;
    final coin = widget.testCoin ?? selected;
    final back = flips.isOdd;
    final clue = back ? coin.tails : coin.heads;
    final value = '${coin.label}  ·  ${coin.cents}¢';
    void flip() => setState(() => flips++);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (learn) ...[
          const Text(
            'Pick a coin to explore',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: _navy,
              fontSize: 17,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              for (final c in Coin.values)
                Expanded(
                  child: Semantics(
                    selected: c == coin,
                    button: true,
                    child: GestureDetector(
                      onTap: () => setState(() {
                        selected = c;
                        flips = 0;
                      }),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        decoration: BoxDecoration(
                          color: c == coin
                              ? const Color(0xffffecad)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            width: 2,
                            color: c == coin
                                ? const Color(0xffb9740b)
                                : Colors.transparent,
                          ),
                        ),
                        child: Column(
                          children: [
                            CoinPhoto(
                              c,
                              size: [41.0, 46.0, 38.0, 53.0][c.index],
                            ),
                            const SizedBox(height: 5),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                c.label,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: _navy,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.w900,
              color: _navy,
            ),
          ),
        ],
        const SizedBox(height: 10),
        Semantics(
          button: true,
          label: '${back ? "Tails" : "Heads"}. $clue Tap to flip.',
          child: GestureDetector(
            onTap: flip,
            child: TweenAnimationBuilder<double>(
              key: ValueKey(coin),
              duration: Duration(milliseconds: widget.still ? 0 : 410),
              tween: Tween(begin: 0, end: flips.toDouble()),
              curve: Curves.easeInOut,
              builder: (_, v, child) => Transform(
                alignment: Alignment.center,
                transform: Matrix4.diagonal3Values(
                  math.cos(math.pi * v).abs(),
                  1,
                  1,
                ),
                child: CoinPhoto(
                  coin,
                  back: v.round().isOdd,
                  size: MediaQuery.sizeOf(context).shortestSide >= 600
                      ? 212
                      : 134,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: TextButton.icon(
                onPressed: flip,
                icon: const Icon(Icons.flip_rounded),
                label: Text(back ? 'See heads' : 'See tails'),
              ),
            ),
            if (learn && widget.speak != null)
              IconButton(
                tooltip: 'Read coin facts',
                onPressed: () => widget.speak!(
                  'A ${coin.name} is worth ${coin.cents} ${coin.cents == 1 ? "cent" : "cents"}. $clue',
                ),
                icon: const Icon(Icons.volume_up_rounded, color: _teal),
              ),
          ],
        ),
        if (learn)
          Semantics(
            liveRegion: true,
            child: Text(
              clue,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 17,
                color: _navy,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        const SizedBox(height: 6),
        if (!learn) const _Credit(),
        if (learn) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: OutlinedButton.icon(
                  onPressed: startHunt,
                  icon: const Icon(Icons.search_rounded),
                  label: Text('Find the ${coin.name}'),
                ),
              ),
              IconButton(
                tooltip: "Coin designs and photo credits",
                onPressed: () => showDialog<void>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('About these coins'),
                    content: const SingleChildScrollView(
                      child: SelectableText(
                        'These classic designs are enlarged for study. Newer coins can look different.\n\nPenny, nickel and dime photos from the United States Mint.\n\nUnited States Quarter by AKS.9955\nhttps://commons.wikimedia.org/wiki/File:United_States_Quarter.jpg\n\nCropped and resized. Shared under the same license.\nhttps://creativecommons.org/licenses/by-sa/4.0/',
                      ),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: const Text('Done'),
                      ),
                    ],
                  ),
                ),
                icon: const Icon(Icons.info_outline_rounded),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const _Credit(),
          const _Credit(quarter: true),
          const Text(
            'Newer coins may look different.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: _navy),
          ),
        ],
      ],
    );
  }
}

class NickelCounter extends StatefulWidget {
  const NickelCounter(this.count, {super.key, required this.worked});
  final int count;
  final bool worked;
  @override
  State<NickelCounter> createState() => _NickelCounterState();
}

class _NickelCounterState extends State<NickelCounter> {
  int counted = 0;
  @override
  Widget build(BuildContext context) => Column(
    children: [
      if (widget.worked)
        const Text(
          'Tap each nickel to add 5¢',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: _navy,
          ),
        ),
      const SizedBox(height: 12),
      Wrap(
        alignment: WrapAlignment.center,
        spacing: 6,
        runSpacing: 10,
        children: [
          for (int i = 0; i < widget.count; i++)
            if (!widget.worked)
              const CoinPhoto(Coin.nickel, size: 68)
            else
              OutlinedButton(
                onPressed: i == counted
                    ? () => setState(() => counted++)
                    : null,
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.all(6),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  backgroundColor: i < counted
                      ? const Color(0xffa8efdb)
                      : Colors.white,
                  side: BorderSide(
                    width: 2,
                    color: i == counted ? _teal : Colors.transparent,
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CoinPhoto(Coin.nickel, size: 52),
                    const SizedBox(height: 4),
                    Text(
                      i < counted
                          ? '${5 * (i + 1)}¢'
                          : i == counted
                          ? '+5¢'
                          : '•',
                      style: const TextStyle(
                        color: _navy,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
        ],
      ),
      const SizedBox(height: 10),
      if (widget.worked)
        Semantics(
          liveRegion: true,
          child: TextButton.icon(
            onPressed: () => setState(() => counted = 0),
            icon: const Icon(Icons.refresh),
            label: Text('${5 * counted}¢ so far  ·  Start over'),
          ),
        ),
      const _Credit(),
    ],
  );
}
