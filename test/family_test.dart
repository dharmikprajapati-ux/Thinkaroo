import "package:flutter/widgets.dart" show EditableText;
import 'package:flutter_test/flutter_test.dart';
import 'package:thinkaroo/learning.dart';
import 'package:thinkaroo/progress.dart';
import 'package:thinkaroo/main.dart';
import 'package:thinkaroo/family.dart';
import 'package:flutter/services.dart';

void main() {
  late ProgressStore db;
  setUp(() {
    db = ProgressStore(':memory:');
  });
  tearDown(() => db.close());
  test('Confirmed comparisons and correction invalidation', () {
    final a = SchoolMark(
      day: DateTime(2025, 1, 1),
      topic: Topic.add,
      earned: 6,
      total: 10,
    );
    db.changeMark(a);
    final old = db.school().first;
    final b = SchoolMark(
      day: DateTime(2025, 1, 3),
      topic: Topic.add,
      earned: 4,
      total: 5,
      prior: old.id,
    );
    db.changeMark(b);
    expect(db.school().first.changeFrom(old), closeTo(20, .01));
    for (final topic in [Topic.subtract, Topic.mixed]) {
      expect(
        () => db.changeMark(
          SchoolMark(
            day: b.day,
            topic: topic,
            earned: 1,
            total: 2,
            prior: old.id,
          ),
        ),
        throwsArgumentError,
      );
    }
    expect(
      () => db.changeMark(
        SchoolMark(
          day: b.day,
          topic: Topic.add,
          retake: true,
          earned: 1,
          total: 2,
          prior: old.id,
        ),
      ),
      throwsArgumentError,
    );
    expect(
      () => db.changeMark(
        SchoolMark(day: b.day, topic: Topic.add, earned: 3, total: 2),
      ),
      throwsArgumentError,
    );
    db.changeMark(old);
    expect(db.school().first.prior, isNull);
    db.changeMark(old, delete: true);
    expect(db.school().length, 1);
    db.clearLearner();
    expect(db.school(), isEmpty);
  });
  test('Assignments survive restart without losing work', () {
    final p = db.load();
    p.sessions[Mode.practice]!.answer(0, 8);
    p.queued = Session.withItems(
      Mode.practice,
      Topic.add.paper(3).take(3).toList(),
      assignment: Topic.add,
    );
    db.save(p);
    final loaded = db.load();
    expect(loaded.startAssignment, throwsStateError);
    loaded.sessions[Mode.practice]!
      ..answer(0, 5)
      ..answer(1, 6)
      ..answer(2, 2)
      ..submit();
    db.save(loaded);
    loaded.startAssignment();
    db.save(loaded);
    expect(db.load().sessions[Mode.practice]!.assignment, Topic.add);
    expect(db.load().queued, isNull);
    expect(db.recent().length, 1);
  });
  test('Papers have six unique questions and matched keys', () {
    for (final topic in Topic.values) {
      for (var i = 0; i < 40; i++) {
        final items = topic.paper(i);
        expect(items.length, 6);
        expect(items.map((s) => s.worked).toSet().length, 6);
        expect(
          items.where((s) => s.join).length,
          topic == Topic.mixed
              ? 3
              : topic == Topic.add
              ? 6
              : 0,
        );
        for (final s in items) {
          expect(s.answer, s.join ? s.start + s.change : s.start - s.change);
        }
      }
    }
  });
  testWidgets('Parent gate, add result, assign and return to practice', (
    t,
  ) async {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(device, (MethodCall call) async {
      if (call.method == 'hasPin') return true;
      if (call.method == 'unlock') return call.arguments == '123456';
      return null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(device, null));
    await t.pumpWidget(Thinkaroo(store: db, initial: db.load()));
    Future<void> tap(String label) async {
      await t.ensureVisible(find.text(label));
      await t.pumpAndSettle();
      await t.tap(find.text(label));
      await t.pumpAndSettle();
    }

    await tap('Let’s play');
    await tap('Parents');
    await t.enterText(find.byType(EditableText).first, '111111');
    await tap('Unlock');
    expect(find.text('Family dashboard'), findsNothing);
    await t.enterText(find.byType(EditableText).first, '123456');
    await tap('Unlock');
    await tap('Add school result');
    await t.enterText(find.byType(EditableText).first, '6');
    await t.enterText(find.byType(EditableText).last, '10');
    await tap('Save result');
    expect(db.school().first.earned, 6);
    await tap('Assign topic');
    await t.tap(find.byTooltip('Lock and return'));
    await t.pumpAndSettle();
    expect(find.textContaining('My assignment'), findsOneWidget);
  });
}
