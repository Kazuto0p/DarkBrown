import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class OpeningScreen extends StatefulWidget {
  const OpeningScreen({super.key, required this.onFinished});
  final VoidCallback onFinished;

  @override
  State<OpeningScreen> createState() => _OpeningScreenState();
}

class _OpeningScreenState extends State<OpeningScreen> with SingleTickerProviderStateMixin {
  late final AnimationController play;
  ui.Image? wetPaint;
  bool finished = false;

  @override
  void initState() {
    super.initState();
    play = AnimationController(vsync: this, duration: const Duration(milliseconds: 3600))
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) _finish();
      })
      ..forward();
    _loadPaint();
  }

  Future<void> _loadPaint() async {
    final data = await rootBundle.load('assets/img/splash-paint.webp');
    final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
    final frame = await codec.getNextFrame();
    if (!mounted) {
      frame.image.dispose();
      return;
    }
    setState(() => wetPaint = frame.image);
  }

  @override
  void dispose() {
    play.dispose();
    wetPaint?.dispose();
    super.dispose();
  }

  void _finish() {
    if (finished) return;
    finished = true;
    widget.onFinished();
  }

  void _skip() {
    play.value = 1;
    _finish();
  }

  double _at(double ms, double start, double duration, [Curve curve = Curves.linear]) {
    return curve.transform(((ms - start) / duration).clamp(0.0, 1.0));
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final logoWidth = [size.width * 0.56, size.height * 0.30, 300.0].reduce((a, b) => a < b ? a : b);
    final logoHeight = logoWidth * 638 / 1164;
    return GestureDetector(
      onTap: _skip,
      child: Scaffold(
        backgroundColor: const Color(0xFFF5E3D6),
        body: AnimatedBuilder(
          animation: play,
          builder: (context, _) {
            final ms = play.value * 3600;
            final lightIn = _at(ms, 0, 1300, Curves.easeOut);
            final sun = _at(ms, 0, 3600, const Cubic(0.2, 0.6, 0.3, 1));
            final ghost = _at(ms, 100, 600, Curves.easeOut);
            final brush1 = _at(ms, 400, 550, const Cubic(0.5, 0.05, 0.25, 1));
            final brush2 = _at(ms, 720, 950, const Cubic(0.5, 0.05, 0.25, 1));
            final wet = _at(ms, 0, 3200);
            final settle = _at(ms, 1550, 1000, const Cubic(0.66, 0.0, 0.16, 1));
            final dry = _at(ms, 1750, 750, Curves.easeInOut);
            final tag = _at(ms, 2850, 600, Curves.easeOut);
            final foot = _at(ms, 500, 600, Curves.easeOut);
            return Stack(
              fit: StackFit.expand,
              children: [
                Image.asset('assets/img/splash-wall.webp', fit: BoxFit.cover),
                Opacity(
                  opacity: lightIn,
                  child: Transform.translate(
                    offset: Offset(ui.lerpDouble(-size.width * 0.08, size.width * 0.05, sun)!, 0),
                    child: Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.skewX(ui.lerpDouble(0.0524, -0.0349, sun)!),
                      child: Image.asset('assets/img/splash-light.webp', fit: BoxFit.cover),
                    ),
                  ),
                ),
                Center(
                  child: Transform.translate(
                    offset: Offset(0, -size.height * 0.05),
                    child: SizedBox(
                      width: logoWidth,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: logoWidth,
                            height: logoHeight,
                            child: CustomPaint(
                              painter: _LogoPainter(
                                paintImage: wetPaint,
                                ghost: ghost,
                                brush1: brush1,
                                brush2: brush2,
                                wet: wet,
                                settle: settle,
                                dry: dry,
                                ms: ms,
                              ),
                            ),
                          ),
                          Opacity(
                            opacity: tag,
                            child: SvgPicture.asset('assets/img/tagline.svg', width: logoWidth),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 48 + MediaQuery.paddingOf(context).bottom,
                  child: Opacity(
                    opacity: foot,
                    child: Column(
                      children: [
                        SizedBox(
                          width: 92,
                          height: 2,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(2),
                            child: Stack(
                              children: [
                                const ColoredBox(color: Color(0x2B8A553B), child: SizedBox.expand()),
                                FractionallySizedBox(
                                  widthFactor: 0.06 + play.value * 0.94,
                                  child: const ColoredBox(color: AppColors.brown, child: SizedBox.expand()),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        const Text('Checking KYC status', style: TextStyle(fontSize: 12, color: Color(0xFF7A5C4C))),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _LogoPainter extends CustomPainter {
  _LogoPainter({
    required this.paintImage,
    required this.ghost,
    required this.brush1,
    required this.brush2,
    required this.wet,
    required this.settle,
    required this.dry,
    required this.ms,
  });

  final ui.Image? paintImage;
  final double ghost;
  final double brush1;
  final double brush2;
  final double wet;
  final double settle;
  final double dry;
  final double ms;

  static final mark = svgPath(
    'M293 301H336V619H293ZM280 377.3A121 121 0 0 0 280 618.7V576.5A79 79 0 0 1 280 419.5ZM348 377.3A121 121 0 0 1 348 618.7V576.5A79 79 0 0 0 348 419.5Z',
  );
  static final stroke1 = svgPath('M314.5 292V628');
  static final stroke2a = svgPath('M296 397.4A101 101 0 1 0 296 598.6');
  static final stroke2b = svgPath('M332 397.4A101 101 0 1 1 332 598.6');
  static final letters = <(int, Path)>[
    (0, svgPath('M608 378H652V618H608ZM665 377.8A120.5 120.5 0 0 1 665 618.2V576.5A79 79 0 0 0 665 419.5Z')),
    (1, svgPath('M775 618L850 378H896L972 618H928L873 441L818 618Z')),
    (2, svgPath('M992 378H1073A70 70 0 0 1 1110 512L1143 618H1099L1068 520H1033V618H992ZM1033 420V479H1073A29.5 29.5 0 0 0 1073 420Z')),
    (3, svgPath('M1169 378H1213V618H1169ZM1276 378H1320L1252 497L1318 618H1274L1212 498Z')),
    (2, svgPath('M168 686H250A71 71 0 0 1 300 806A71 71 0 0 1 250 928H168ZM210 730V786H248A28 28 0 0 0 248 730ZM210 828V885H248A28.5 28.5 0 0 0 248 828Z')),
    (3, svgPath('M347 686H428A71 71 0 0 1 465 820L499 928H455L424 830H389V928H347ZM389 730V788H428A29 29 0 0 0 428 730Z')),
    (4, svgPath('M619 686.3A121 121 0 0 0 619 927.7V885.5A79 79 0 0 1 619 728.5ZM629 686.3A121 121 0 0 1 629 927.7V885.5A79 79 0 0 0 629 728.5Z')),
    (5, svgPath('M728 686H774L828 860L884 686H930L986 860L1040 686H1084L1008 928H962L907 762L850 928H804Z')),
    (6, svgPath('M1101 928V686H1145L1278 866V686H1320V928H1278L1143 746V928Z')),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 1164;
    final sy = size.height / 638;
    canvas.save();
    canvas.scale(sx, sy);
    canvas.translate(-162, -295);

    final scale = ui.lerpDouble(2.3, 1, settle)!;
    final dx = ui.lerpDouble(21.8, 0, settle)!;
    final dy = ui.lerpDouble(-444, 0, settle)!;
    canvas.save();
    canvas.translate(dx, dy);
    canvas.scale(scale, scale);

    canvas.drawPath(mark, Paint()..color = const Color(0x178A553B).withValues(alpha: 0.09 * ghost));

    canvas.saveLayer(const Rect.fromLTWH(150, 280, 330, 360), Paint());
    canvas.clipPath(mark);
    final stroke = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 64
      ..strokeCap = StrokeCap.butt
      ..strokeJoin = StrokeJoin.round;
    _dash(canvas, stroke1, brush1, stroke);
    _dash(canvas, stroke2a, brush2, stroke);
    _dash(canvas, stroke2b, brush2, stroke);
    canvas.saveLayer(const Rect.fromLTWH(150, 280, 330, 360), Paint()..blendMode = BlendMode.srcIn);
    canvas.drawRect(const Rect.fromLTWH(150, 280, 330, 360), Paint()..color = const Color(0xFFC9431F));
    if (paintImage != null) {
      final slideX = ui.lerpDouble(-225, -20, wet)!;
      final slideY = ui.lerpDouble(16, -12, wet)!;
      canvas.drawImageRect(
        paintImage!,
        Rect.fromLTWH(0, 0, paintImage!.width.toDouble(), paintImage!.height.toDouble()),
        Rect.fromLTWH(150 + slideX, 250 + slideY, 580, 410),
        Paint(),
      );
    }
    canvas.restore();
    canvas.restore();

    if (dry > 0) {
      canvas.drawPath(mark, Paint()..color = AppColors.vm.withValues(alpha: dry));
    }
    canvas.restore();

    for (final letter in letters) {
      final t = Curves.easeOutCubic.transform(((ms - (2160 + letter.$1 * 55)) / 800).clamp(0.0, 1.0));
      if (t <= 0) continue;
      canvas.save();
      canvas.clipRect(Rect.fromLTWH(letter.$2.getBounds().left - 4, letter.$2.getBounds().top < 650 ? 366 : 674, letter.$2.getBounds().width + 8, 264));
      canvas.translate(0, ui.lerpDouble(275, 0, t)!);
      canvas.drawPath(letter.$2, Paint()..color = AppColors.brown);
      canvas.restore();
    }
    canvas.restore();
  }

  void _dash(Canvas canvas, Path path, double progress, Paint paint) {
    if (progress <= 0) return;
    for (final metric in path.computeMetrics()) {
      canvas.drawPath(metric.extractPath(0, metric.length * progress), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _LogoPainter oldDelegate) =>
      oldDelegate.paintImage != paintImage ||
      oldDelegate.ghost != ghost ||
      oldDelegate.brush1 != brush1 ||
      oldDelegate.brush2 != brush2 ||
      oldDelegate.wet != wet ||
      oldDelegate.settle != settle ||
      oldDelegate.dry != dry ||
      oldDelegate.ms != ms;
}

Path svgPath(String data) {
  final path = Path()..fillType = PathFillType.evenOdd;
  final tokens = RegExp(r'([MmHhVvLlAaZzCc])|(-?\d*\.?\d+(?:e[-+]?\d+)?)').allMatches(data);
  final parts = tokens.map((m) => m.group(0)!).toList();
  var i = 0;
  var cx = 0.0, cy = 0.0, startX = 0.0, startY = 0.0;
  String cmd = 'M';
  double next() => double.parse(parts[i++]);
  bool isCmd(String s) => s.length == 1 && RegExp(r'[A-Za-z]').hasMatch(s);

  while (i < parts.length) {
    if (isCmd(parts[i])) cmd = parts[i++];
    switch (cmd) {
      case 'M':
        cx = next();
        cy = next();
        startX = cx;
        startY = cy;
        path.moveTo(cx, cy);
        cmd = 'L';
        break;
      case 'L':
        cx = next();
        cy = next();
        path.lineTo(cx, cy);
        break;
      case 'H':
        cx = next();
        path.lineTo(cx, cy);
        break;
      case 'V':
        cy = next();
        path.lineTo(cx, cy);
        break;
      case 'A':
        final rx = next();
        final ry = next();
        final rot = next();
        final large = next() != 0;
        final sweep = next() != 0;
        cx = next();
        cy = next();
        path.arcToPoint(
          Offset(cx, cy),
          radius: Radius.elliptical(rx, ry),
          rotation: rot,
          largeArc: large,
          clockwise: sweep,
        );
        break;
      case 'C':
        final x1 = next(), y1 = next(), x2 = next(), y2 = next();
        cx = next();
        cy = next();
        path.cubicTo(x1, y1, x2, y2, cx, cy);
        break;
      case 'Z':
      case 'z':
        path.close();
        cx = startX;
        cy = startY;
        break;
      default:
        i++;
    }
  }
  return path;
}
