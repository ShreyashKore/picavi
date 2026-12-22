import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oiv/core/widgets/app_image.dart';
import 'package:oiv/core/widgets/shimmer_placeholder.dart';

/// An image that finishes loading when the test says so.
class _ControlledImage extends ImageProvider<_ControlledImage> {
  final Completer<ImageInfo> _info = Completer<ImageInfo>();

  void complete(ui.Image image) =>
      _info.complete(ImageInfo(image: image.clone()));
  void fail() => _info.completeError(StateError('broken'));

  @override
  Future<_ControlledImage> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(
    _ControlledImage key,
    ImageDecoderCallback decode,
  ) => OneFrameImageStreamCompleter(_info.future);
}

void main() {
  late ui.Image pixels;
  final shimmer = find.byType(ShimmerPlaceholder);

  setUpAll(() async => pixels = await createTestImage(width: 4, height: 4));
  tearDown(() => imageCache.clear());

  Future<void> pumpImage(
    WidgetTester tester,
    ImageProvider image, {
    bool gapless = false,
    bool disableAnimations = false,
  }) {
    return tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: disableAnimations),
          child: Center(
            child: SizedBox.square(
              dimension: 100,
              child: AppImage(
                image: image,
                fit: BoxFit.cover,
                gaplessPlayback: gapless,
                shimmerWhileLoading: true,
                errorBuilder: (_, _, _) => const Icon(Icons.broken_image),
              ),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('shimmers while loading, then fades out and stops', (
    tester,
  ) async {
    final image = _ControlledImage();
    await pumpImage(tester, image);
    await tester.pump(const Duration(seconds: 1));
    expect(shimmer, findsOneWidget);
    expect(tester.getSize(shimmer), const Size.square(100));
    expect(tester.hasRunningAnimations, isTrue);

    image.complete(pixels);
    await tester.pumpAndSettle();
    expect(shimmer, findsNothing);
    expect(tester.widget<RawImage>(find.byType(RawImage)).image, isNotNull);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('gives way to the error widget', (tester) async {
    final image = _ControlledImage();
    await pumpImage(tester, image);
    expect(shimmer, findsOneWidget);

    image.fail();
    await tester.pumpAndSettle();
    expect(shimmer, findsNothing);
    expect(find.byIcon(Icons.broken_image), findsOneWidget);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('is static when animations are disabled', (tester) async {
    final image = _ControlledImage();
    await pumpImage(tester, image, disableAnimations: true);
    await tester.pump(const Duration(seconds: 1));
    expect(shimmer, findsOneWidget);
    expect(tester.hasRunningAnimations, isFalse);

    image.complete(pixels);
    await tester.pump();
    await tester.pump();
    expect(shimmer, findsNothing);
  });

  testWidgets('an already loaded image never shows it', (tester) async {
    final image = _ControlledImage()..complete(pixels);
    await pumpImage(tester, image);
    await tester.pumpAndSettle();
    await tester.pumpWidget(const SizedBox());

    await pumpImage(tester, image);
    expect(shimmer, findsNothing);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('a gapless image keeps its picture while the next loads', (
    tester,
  ) async {
    await pumpImage(
      tester,
      _ControlledImage()..complete(pixels),
      gapless: true,
    );
    await tester.pumpAndSettle();

    await pumpImage(tester, _ControlledImage(), gapless: true);
    await tester.pump(const Duration(seconds: 1));
    expect(shimmer, findsNothing);
    expect(tester.widget<RawImage>(find.byType(RawImage)).image, isNotNull);
  });

  testWidgets('without gapless playback a new image shimmers again', (
    tester,
  ) async {
    await pumpImage(tester, _ControlledImage()..complete(pixels));
    await tester.pumpAndSettle();

    final next = _ControlledImage();
    await pumpImage(tester, next);
    expect(shimmer, findsOneWidget);

    next.complete(pixels);
    await tester.pumpAndSettle();
    expect(shimmer, findsNothing);
  });
}
