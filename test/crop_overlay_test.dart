import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oiv/editor/domain/entities/edit_operation.dart';
import 'package:oiv/editor/presentation/widgets/crop_overlay.dart';

void main() {
  // A 400×200 image drawn 1:1 at (50, 50) in an 500×300 canvas.
  const imageRect = Rect.fromLTWH(50, 50, 400, 200);
  const crop = NormalizedRect(0.25, 0.25, 0.75, 0.75); // (150,100)-(350,200).

  Future<List<NormalizedRect>> pumpOverlay(
    WidgetTester tester, {
    double? aspect,
  }) async {
    final changes = <NormalizedRect>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: SizedBox(
            width: 500,
            height: 300,
            child: StatefulBuilder(
              builder: (context, setState) => CropOverlay(
                imageRect: imageRect,
                rect: changes.isEmpty ? crop : changes.last,
                imageSize: const Size(400, 200),
                aspect: aspect,
                onChanged: (rect) => setState(() => changes.add(rect)),
                child: const ColoredBox(color: Colors.grey),
              ),
            ),
          ),
        ),
      ),
    );
    return changes;
  }

  Offset canvas(WidgetTester tester, Offset local) =>
      tester.getTopLeft(find.byType(CropOverlay)) + local;

  testWidgets('edge handles resize one side', (tester) async {
    final changes = await pumpOverlay(tester);

    // Just outside the right edge, halfway down.
    await tester.dragFrom(
      canvas(tester, const Offset(355, 150)),
      const Offset(40, 0),
    );
    await tester.pump();

    expect(changes.last.right, closeTo(0.85, 1e-9));
    expect(changes.last.left, crop.left);
    expect(changes.last.top, crop.top);
    expect(changes.last.bottom, crop.bottom);
  });

  testWidgets('edge handles keep a fixed shape', (tester) async {
    final changes = await pumpOverlay(tester, aspect: 2);

    await tester.dragFrom(
      canvas(tester, const Offset(250, 97)),
      const Offset(0, -20),
    );
    await tester.pump();

    final rect = changes.last;
    expect(rect.bottom, crop.bottom);
    expect(rect.width * 400 / (rect.height * 200), closeTo(2, 1e-9));
  });

  testWidgets('dragging outside the crop draws a new one', (tester) async {
    final changes = await pumpOverlay(tester);

    await tester.dragFrom(
      canvas(tester, const Offset(60, 60)),
      const Offset(60, 40),
    );
    await tester.pump();

    final rect = changes.last;
    expect(rect.left, closeTo(10 / 400, 1e-9));
    expect(rect.top, closeTo(10 / 200, 1e-9));
    expect(rect.right, closeTo(70 / 400, 1e-9));
    expect(rect.bottom, closeTo(50 / 200, 1e-9));
  });

  testWidgets('handles show resize cursors', (tester) async {
    await pumpOverlay(tester);
    final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(gesture.removePointer);

    Future<MouseCursor> cursorAt(Offset local) async {
      await gesture.moveTo(canvas(tester, local));
      await tester.pump();
      return RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1)!;
    }

    final corner = await cursorAt(const Offset(148, 98));
    final edge = await cursorAt(const Offset(250, 98));
    final inside = await cursorAt(const Offset(250, 150));
    final shaded = await cursorAt(const Offset(80, 150));

    expect(corner, isNot(SystemMouseCursors.basic));
    expect(edge, isNot(SystemMouseCursors.basic));
    expect({corner, edge, inside, shaded}, hasLength(4));
    expect(shaded, SystemMouseCursors.precise);
  });
}
