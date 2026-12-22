import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../theme/app_colors.dart';

/// Fills its (bounded) box with a dark tile and a faint slanted highlight
/// sweeping across it, for content that is still loading.
///
/// The highlight only appears after a short lead-in, so quick loads just see
/// the plain tile. Sweeps are timed by the frame clock, which keeps every
/// placeholder on screen in step. With animations disabled it stays plain.
class ShimmerPlaceholder extends StatefulWidget {
  const ShimmerPlaceholder({super.key});

  static const Duration period = Duration(milliseconds: 1400);

  /// How long the tile stays plain before the highlight fades in.
  static const Duration leadIn = Duration(milliseconds: 150);
  static const Duration _rampUp = Duration(milliseconds: 300);

  @override
  State<ShimmerPlaceholder> createState() => _ShimmerPlaceholderState();
}

class _ShimmerPlaceholderState extends State<ShimmerPlaceholder>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_handleTick);
  final _Sweep _sweep = _Sweep();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final disabled = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (disabled) {
      _ticker.stop();
      _sweep.update(phase: 0, strength: 0);
    } else if (!_ticker.isActive) {
      _ticker.start();
    }
  }

  void _handleTick(Duration elapsed) {
    final shown = elapsed - ShimmerPlaceholder.leadIn;
    if (shown <= Duration.zero) {
      return;
    }
    final period = ShimmerPlaceholder.period.inMicroseconds;
    final now = SchedulerBinding.instance.currentFrameTimeStamp.inMicroseconds;
    _sweep.update(
      phase: (now % period) / period,
      strength: math.min(
        1,
        shown.inMicroseconds / ShimmerPlaceholder._rampUp.inMicroseconds,
      ),
    );
  }

  @override
  void dispose() {
    _ticker.dispose();
    _sweep.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: CustomPaint(
          size: Size.infinite,
          painter: _ShimmerPainter(_sweep),
        ),
      ),
    );
  }
}

class _Sweep extends ChangeNotifier {
  double phase = 0;
  double strength = 0;

  void update({required double phase, required double strength}) {
    if (this.phase == phase && this.strength == strength) {
      return;
    }
    this.phase = phase;
    this.strength = strength;
    notifyListeners();
  }
}

class _ShimmerPainter extends CustomPainter {
  _ShimmerPainter(this.sweep) : super(repaint: sweep);

  final _Sweep sweep;

  static const double _highlightOpacity = 0.06;
  static const double _slant = math.pi / 9;
  static final Offset _direction = Offset.fromDirection(_slant);

  final Paint _base = Paint()..color = AppColors.brokenImage;
  final Paint _highlight = Paint();
  Size? _shaderSize;
  double _bandWidth = 0;

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    canvas.drawRect(bounds, _base);
    if (sweep.strength == 0 || size.isEmpty) {
      return;
    }

    // Length of the tile along the sweep's direction.
    final length = size.width * _direction.dx + size.height * _direction.dy;
    if (_shaderSize != size) {
      _shaderSize = size;
      _bandWidth = length * 0.7;
      _highlight.shader = ui.Gradient.linear(
        Offset.zero,
        _direction * _bandWidth,
        [
          Colors.white.withValues(alpha: 0),
          Colors.white.withValues(alpha: _highlightOpacity),
          Colors.white.withValues(alpha: 0),
        ],
        const [0, 0.5, 1],
      );
    }
    // Only the paint's alpha and the canvas offset change between frames, so
    // the gradient is made once per size.
    _highlight.color = Colors.black.withValues(alpha: sweep.strength);

    final progress = Curves.easeInOut.transform(sweep.phase);
    final offset =
        _direction * (-_bandWidth + (length + _bandWidth) * progress);
    canvas
      ..save()
      ..translate(offset.dx, offset.dy)
      ..drawRect(bounds.shift(-offset), _highlight)
      ..restore();
  }

  @override
  bool shouldRepaint(_ShimmerPainter oldDelegate) => oldDelegate.sweep != sweep;
}

/// Shows a [ShimmerPlaceholder] until an [Image]'s first frame, then fades the
/// image in. Pass [ShimmerImageFrame.builder] as the image's `frameBuilder`.
///
/// Images that are ready straight away are shown without either. An image with
/// `gaplessPlayback` keeps its old picture, not the shimmer, while a new
/// provider loads.
class ShimmerImageFrame extends StatefulWidget {
  const ShimmerImageFrame({
    super.key,
    required this.loaded,
    required this.wasSynchronouslyLoaded,
    required this.gapless,
    required this.child,
  });

  final bool loaded;
  final bool wasSynchronouslyLoaded;
  final bool gapless;
  final Widget child;

  static const Duration fadeDuration = Duration(milliseconds: 180);

  /// An [ImageFrameBuilder].
  static Widget builder(
    BuildContext context,
    Widget child,
    int? frame,
    bool wasSynchronouslyLoaded,
  ) {
    // A frame builder is called with the Image's own context.
    final image = context.widget;
    return ShimmerImageFrame(
      loaded: frame != null,
      wasSynchronouslyLoaded: wasSynchronouslyLoaded,
      gapless: image is Image && image.gaplessPlayback,
      child: child,
    );
  }

  @override
  State<ShimmerImageFrame> createState() => _ShimmerImageFrameState();
}

enum _FramePhase { loading, fading, done }

class _ShimmerImageFrameState extends State<ShimmerImageFrame>
    with SingleTickerProviderStateMixin {
  late _FramePhase _phase = widget.loaded
      ? _FramePhase.done
      : _FramePhase.loading;

  /// Created only for images that weren't ready at once.
  AnimationController? _fade;
  bool _animationsDisabled = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _animationsDisabled = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
  }

  @override
  void didUpdateWidget(ShimmerImageFrame oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.loaded) {
      if (_phase != _FramePhase.loading) {
        return;
      }
      if (widget.wasSynchronouslyLoaded || _animationsDisabled) {
        _phase = _FramePhase.done;
      } else {
        _phase = _FramePhase.fading;
        _fadeController.forward(from: 0);
      }
    } else if (!widget.gapless && _phase != _FramePhase.loading) {
      _phase = _FramePhase.loading;
      _fade?.value = 0;
    }
  }

  AnimationController get _fadeController => _fade ??= AnimationController(
    vsync: this,
    duration: ShimmerImageFrame.fadeDuration,
  )..addStatusListener(_handleFadeStatus);

  void _handleFadeStatus(AnimationStatus status) {
    if (status.isCompleted && mounted) {
      setState(() => _phase = _FramePhase.done);
    }
  }

  @override
  void dispose() {
    _fade?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_phase == _FramePhase.done) {
      return widget.child;
    }

    final fade = _fadeController;
    return Stack(
      fit: StackFit.passthrough,
      children: [
        Positioned.fill(
          child: FadeTransition(
            // Stays behind the image for most of the fade, so the background
            // doesn't show through.
            opacity: fade.drive(
              Tween<double>(
                begin: 1,
                end: 0,
              ).chain(CurveTween(curve: Curves.easeInCubic)),
            ),
            child: const ShimmerPlaceholder(),
          ),
        ),
        FadeTransition(
          opacity: fade.drive(CurveTween(curve: Curves.easeOut)),
          alwaysIncludeSemantics: true,
          child: widget.child,
        ),
      ],
    );
  }
}
