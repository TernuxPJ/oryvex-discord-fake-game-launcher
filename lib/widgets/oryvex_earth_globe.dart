import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/oryvex_theme.dart';

/// Animated pulsing telemetry beacon matching OryvexVPN's `.ox-dot-live`.
class OryvexPulseDot extends StatefulWidget {
  const OryvexPulseDot({
    super.key,
    this.color = OryvexColors.success,
    this.size = 8,
    this.active = true,
  });

  final Color color;
  final double size;
  final bool active;

  @override
  State<OryvexPulseDot> createState() => _OryvexPulseDotState();
}

class _OryvexPulseDotState extends State<OryvexPulseDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2100),
    );
    if (widget.active) _ctrl.repeat();
  }

  @override
  void didUpdateWidget(covariant OryvexPulseDot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && !_ctrl.isAnimating) {
      _ctrl.repeat();
    } else if (!widget.active && _ctrl.isAnimating) {
      _ctrl.stop();
      _ctrl.value = 0;
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final outer = widget.size * 2.4;
    return SizedBox(
      width: outer,
      height: outer,
      child: Center(
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (widget.active)
              AnimatedBuilder(
                animation: _ctrl,
                builder: (_, __) {
                  final t = Curves.easeOutCubic.transform(_ctrl.value);
                  final scale = 1.0 + (t * 1.45);
                  final alpha = (1.0 - t) * 0.65;
                  return Transform.scale(
                    scale: scale,
                    child: Container(
                      width: widget.size,
                      height: widget.size,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: widget.color.withValues(alpha: alpha),
                      ),
                    ),
                  );
                },
              ),
            Container(
              width: widget.size,
              height: widget.size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: widget.color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Subtle architectural dot-matrix background matching OryvexVPN's hero.
class OryvexDotGridBackground extends StatelessWidget {
  const OryvexDotGridBackground({
    super.key,
    required this.child,
    this.dotColor = OryvexColors.blueBright,
  });

  final Widget child;
  final Color dotColor;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _DotGridPainter(dotColor: dotColor),
      child: child,
    );
  }
}

class _DotGridPainter extends CustomPainter {
  const _DotGridPainter({required this.dotColor});

  final Color dotColor;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = dotColor.withValues(alpha: 0.11)
      ..style = PaintingStyle.fill;
    const step = 26.0;
    for (double y = 12; y < size.height; y += step) {
      for (double x = 12; x < size.width; x += step) {
        canvas.drawCircle(Offset(x, y), 1.05, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DotGridPainter oldDelegate) =>
      oldDelegate.dotColor != dotColor;
}

/// Framed 3D Earth Telemetry Card matching OryvexVPN's `.ox-globe-frame`.
class OryvexGlobeFrame extends StatelessWidget {
  const OryvexGlobeFrame({
    super.key,
    required this.isActive,
    required this.statusLabel,
    this.globeSize = 230,
  });

  final bool isActive;
  final String statusLabel;
  final double globeSize;

  @override
  Widget build(BuildContext context) {
    final accent = isActive ? OryvexColors.success : OryvexColors.bluePrimary;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        color: OryvexColors.bgSurface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isActive
              ? OryvexColors.success.withValues(alpha: 0.45)
              : OryvexColors.borderStrong,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.45),
            blurRadius: 34,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Top Telemetry Header Bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
            decoration: const BoxDecoration(
              color: OryvexColors.bgElevated,
              border: Border(
                bottom: BorderSide(color: OryvexColors.borderMuted, width: 1),
              ),
            ),
            child: Row(
              children: [
                OryvexPulseDot(color: accent, size: 7.5, active: true),
                const SizedBox(width: 6),
                Text(
                  'Oryvex Presence Mesh',
                  style: OryvexTheme.sans(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: OryvexColors.textPrimary,
                  ),
                ),
                const Spacer(),
                Text(
                  statusLabel,
                  style: OryvexTheme.mono(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: isActive
                        ? OryvexColors.success
                        : OryvexColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          // 3D Interactive Earth Canvas
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
            child: Center(
              child: OryvexEarthGlobe(
                size: globeSize,
                isActive: isActive,
              ),
            ),
          ),
          // Bottom Capability Strip
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            decoration: const BoxDecoration(
              color: OryvexColors.bgElevated,
              border: Border(
                top: BorderSide(color: OryvexColors.borderMuted, width: 1),
              ),
            ),
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 6,
              runSpacing: 6,
              children: const [
                _MiniCapabilityChip(label: 'Win32 Native'),
                _MiniCapabilityChip(label: 'Zero .NET'),
                _MiniCapabilityChip(label: 'Zero Overhead'),
                _MiniCapabilityChip(label: 'Discord RPC'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniCapabilityChip extends StatelessWidget {
  const _MiniCapabilityChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: OryvexColors.bgSurface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: OryvexColors.borderMuted),
      ),
      child: Text(
        label,
        style: OryvexTheme.mono(
          fontSize: 10.5,
          fontWeight: FontWeight.w500,
          color: OryvexColors.textSecondary,
        ),
      ),
    );
  }
}

/// Interactive 3D Rotating Earth Globe (drag-to-spin + 60fps auto rotation).
class OryvexEarthGlobe extends StatefulWidget {
  const OryvexEarthGlobe({
    super.key,
    this.size = 240,
    this.isActive = false,
  });

  final double size;
  final bool isActive;

  @override
  State<OryvexEarthGlobe> createState() => _OryvexEarthGlobeState();
}

class _OryvexEarthGlobeState extends State<OryvexEarthGlobe>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ticker;
  double _rotLon = 0.35;
  double _rotLat = 0.24;
  double _velLon = 0.0045;
  bool _dragging = false;

  @override
  void initState() {
    super.initState();
    _ticker = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 60),
    )
      ..addListener(_onTick)
      ..repeat();
  }

  void _onTick() {
    if (!_dragging) {
      final baseSpeed = widget.isActive ? 0.0068 : 0.0038;
      _velLon += (baseSpeed - _velLon) * 0.04;
      _rotLon += _velLon;
    }
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _ticker.removeListener(_onTick);
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: _dragging
          ? SystemMouseCursors.grabbing
          : SystemMouseCursors.grab,
      child: GestureDetector(
        onPanStart: (_) => setState(() => _dragging = true),
        onPanUpdate: (details) {
          setState(() {
            _rotLon += details.delta.dx * 0.0085;
            _rotLat = (_rotLat + details.delta.dy * 0.0065).clamp(-0.95, 0.95);
            _velLon = details.delta.dx * 0.006;
          });
        },
        onPanEnd: (_) => setState(() => _dragging = false),
        child: SizedBox(
          width: widget.size,
          height: widget.size,
          child: CustomPaint(
            painter: _EarthGlobePainter(
              rotLon: _rotLon,
              rotLat: _rotLat,
              pulsePhase: (_ticker.value * 24) % 1.0,
              accent: widget.isActive
                  ? OryvexColors.success
                  : OryvexColors.bluePrimary,
              glow: widget.isActive
                  ? const Color(0xFF34D399)
                  : OryvexColors.cyanAccent,
            ),
          ),
        ),
      ),
    );
  }
}

class _Pt3 {
  const _Pt3(this.x, this.y, this.z);
  final double x;
  final double y;
  final double z;
}

class _EarthGlobePainter extends CustomPainter {
  const _EarthGlobePainter({
    required this.rotLon,
    required this.rotLat,
    required this.pulsePhase,
    required this.accent,
    required this.glow,
  });

  final double rotLon;
  final double rotLat;
  final double pulsePhase;
  final Color accent;
  final Color glow;

  // Simplified world continent polygons (lat, lon in degrees)
  static const List<List<List<double>>> _continents = [
    // North America
    [
      [60, -140], [66, -125], [60, -95], [52, -78], [45, -62],
      [30, -82], [20, -90], [16, -98], [28, -112], [44, -124], [55, -135],
    ],
    // South America
    [
      [10, -75], [8, -60], [-5, -36], [-22, -42], [-42, -62],
      [-54, -70], [-36, -73], [-14, -77], [2, -79],
    ],
    // Europe
    [
      [37, -9], [44, -2], [54, 4], [62, 10], [68, 26], [62, 42],
      [50, 40], [42, 28], [38, 16], [42, 4],
    ],
    // Africa
    [
      [34, -8], [32, 12], [30, 32], [12, 48], [-10, 40],
      [-34, 20], [-28, 14], [4, 6], [14, -16],
    ],
    // Asia
    [
      [66, 42], [70, 95], [64, 150], [44, 142], [24, 120],
      [10, 104], [18, 82], [24, 62], [36, 46], [50, 42],
    ],
    // Australia
    [
      [-14, 128], [-16, 144], [-34, 150], [-38, 140], [-32, 116], [-20, 118],
    ],
  ];

  // Global presence edge beacons (lat, lon)
  static const List<List<double>> _nodes = [
    [38.9, -77.0], // US East
    [37.7, -122.4], // US West
    [50.1, 8.6], // Frankfurt
    [51.5, -0.1], // London
    [35.7, 139.7], // Tokyo
    [1.3, 103.8], // Singapore
    [25.2, 55.3], // Dubai
    [-23.5, -46.6], // Sao Paulo
    [-33.8, 151.2], // Sydney
  ];

  static const List<List<int>> _arcs = [
    [0, 2],
    [2, 6],
    [6, 5],
    [5, 4],
    [0, 1],
    [3, 7],
    [5, 8],
  ];

  _Pt3 _project(double latDeg, double lonDeg, double r) {
    final lat = latDeg * math.pi / 180.0;
    final lon = lonDeg * math.pi / 180.0 + rotLon;
    final cosLat = math.cos(lat);
    final x0 = r * cosLat * math.sin(lon);
    final y0 = -r * math.sin(lat);
    final z0 = r * cosLat * math.cos(lon);

    final cosT = math.cos(rotLat);
    final sinT = math.sin(rotLat);
    final y1 = y0 * cosT - z0 * sinT;
    final z1 = y0 * sinT + z0 * cosT;
    return _Pt3(x0, y1, z1);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = math.min(cx, cy) * 0.88;
    final center = Offset(cx, cy);

    // Outer ambient halo
    final haloPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          accent.withValues(alpha: 0.22),
          accent.withValues(alpha: 0.04),
          Colors.transparent,
        ],
        stops: const [0.55, 0.82, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: r * 1.16));
    canvas.drawCircle(center, r * 1.16, haloPaint);

    // Sphere body
    final spherePaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.35, -0.35),
        radius: 1.05,
        colors: [
          const Color(0xFF132038),
          const Color(0xFF070C16),
          const Color(0xFF04060A),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: r));
    canvas.drawCircle(center, r, spherePaint);

    // Clip interior to globe sphere
    canvas.save();
    canvas.clipPath(Path()..addOval(Rect.fromCircle(center: center, radius: r)));

    // Latitude & Longitude wireframe grid
    final gridPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8
      ..color = glow.withValues(alpha: 0.14);

    for (int lat = -60; lat <= 60; lat += 30) {
      final path = Path();
      bool started = false;
      for (int lon = -180; lon <= 180; lon += 10) {
        final p = _project(lat.toDouble(), lon.toDouble(), r);
        if (p.z >= 0) {
          if (!started) {
            path.moveTo(cx + p.x, cy + p.y);
            started = true;
          } else {
            path.lineTo(cx + p.x, cy + p.y);
          }
        } else {
          started = false;
        }
      }
      canvas.drawPath(path, gridPaint);
    }

    for (int lon = 0; lon < 360; lon += 30) {
      final path = Path();
      bool started = false;
      for (int lat = -80; lat <= 80; lat += 10) {
        final p = _project(lat.toDouble(), lon.toDouble(), r);
        if (p.z >= 0) {
          if (!started) {
            path.moveTo(cx + p.x, cy + p.y);
            started = true;
          } else {
            path.lineTo(cx + p.x, cy + p.y);
          }
        } else {
          started = false;
        }
      }
      canvas.drawPath(path, gridPaint);
    }

    // Continents
    final landFill = Paint()
      ..style = PaintingStyle.fill
      ..color = accent.withValues(alpha: 0.24);
    final landStroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1
      ..color = glow.withValues(alpha: 0.55);

    for (final poly in _continents) {
      final projected = poly.map((ll) => _project(ll[0], ll[1], r)).toList();
      final avgZ = projected.fold<double>(0, (s, p) => s + p.z) / projected.length;
      if (avgZ < -r * 0.15) continue;
      final path = Path();
      for (int i = 0; i < projected.length; i++) {
        final pt = projected[i];
        if (i == 0) {
          path.moveTo(cx + pt.x, cy + pt.y);
        } else {
          path.lineTo(cx + pt.x, cy + pt.y);
        }
      }
      path.close();
      canvas.drawPath(path, landFill);
      canvas.drawPath(path, landStroke);
    }

    // Curved orbital arcs between visible nodes
    final arcPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3
      ..color = glow.withValues(alpha: 0.52);

    for (final pair in _arcs) {
      final a = _nodes[pair[0]];
      final b = _nodes[pair[1]];
      final pa = _project(a[0], a[1], r);
      final pb = _project(b[0], b[1], r);
      if (pa.z < 0 && pb.z < 0) continue;
      final midLat = (a[0] + b[0]) / 2;
      final midLon = (a[1] + b[1]) / 2;
      final pm = _project(midLat, midLon, r * 1.18);
      final path = Path()
        ..moveTo(cx + pa.x, cy + pa.y)
        ..quadraticBezierTo(cx + pm.x, cy + pm.y, cx + pb.x, cy + pb.y);
      canvas.drawPath(path, arcPaint);
    }

    // Pulsing edge beacons
    for (int i = 0; i < _nodes.length; i++) {
      final n = _nodes[i];
      final p = _project(n[0], n[1], r);
      if (p.z < 0) continue;
      final pos = Offset(cx + p.x, cy + p.y);
      final phase = (pulsePhase + i * 0.13) % 1.0;
      canvas.drawCircle(
        pos,
        2.5 + phase * 8.5,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.1
          ..color = glow.withValues(alpha: (1.0 - phase) * 0.7),
      );
      canvas.drawCircle(pos, 2.8, Paint()..color = glow);
      canvas.drawCircle(pos, 1.3, Paint()..color = Colors.white);
    }

    canvas.restore();

    // Crisp obsidian rim border
    canvas.drawCircle(
      center,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = glow.withValues(alpha: 0.38),
    );
  }

  @override
  bool shouldRepaint(covariant _EarthGlobePainter oldDelegate) =>
      oldDelegate.rotLon != rotLon ||
      oldDelegate.rotLat != rotLat ||
      oldDelegate.pulsePhase != pulsePhase ||
      oldDelegate.accent != accent;
}
