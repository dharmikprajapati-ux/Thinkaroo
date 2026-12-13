import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:thinkaroo/family.dart';
import 'package:thinkaroo/main.dart';
import 'package:thinkaroo/progress.dart';

void main() {
  testWidgets('Music level persists independently of mute', (t) async {
    final db = ProgressStore(':memory:');
    addTearDown(db.close);
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    final levels = <int>[];
    messenger.setMockMethodCallHandler(device, (call) async {
      if (call.method == 'music') levels.add(call.arguments as int);
      return null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(device, null));
    await t.pumpWidget(Thinkaroo(store: db, initial: db.load()));
    expect(levels, isEmpty);
    await t.tap(find.byTooltip('Sound & motion'));
    await t.pumpAndSettle();
    await t.tap(find.text('Soft music'));
    await t.pumpAndSettle();
    expect(levels.last, 35);
    await t.tap(find.byType(Slider));
    await t.pumpAndSettle();
    final changed = levels.last;
    expect(changed, greaterThan(35));
    expect(db.load().musicLevel, changed);
    await t.tap(find.text('Mute all sounds'));
    await t.pumpAndSettle();
    expect(levels.last, 0);
    expect(find.byType(Slider), findsNothing);
    await t.tap(find.text('Mute all sounds'));
    await t.pumpAndSettle();
    expect(levels.last, changed);
    await t.tap(find.text('Soft music'));
    await t.pumpAndSettle();
    expect(levels.last, 0);
    expect(db.load().music, isFalse);
  });
}
