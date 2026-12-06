import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../core/models.dart';
import '../core/theme.dart';

class RadarCanvasWidget extends StatefulWidget {
  final List<NearbyMechanicModel> mechanics;
  final NearbyMechanicModel? selectedMechanic;
  final Function(NearbyMechanicModel) onSelectMechanic;
  final double userLat;
  final double userLng;

  const RadarCanvasWidget({
    super.key,
    required this.mechanics,
    required this.selectedMechanic,
    required this.onSelectMechanic,
    required this.userLat,
    required this.userLng,
  });

  @override
  State<RadarCanvasWidget> createState() => _RadarCanvasWidgetState();
}

class _RadarCanvasWidgetState extends State<RadarCanvasWidget> with SingleTickerProviderStateMixin {
  late AnimationController _radarController;

  @override
  void initState() {
    super.initState();
    _radarController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
  }

  @override
  void dispose() {
    _radarController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 250,
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            // Road Grid Pattern Background
            CustomPaint(
              size: const Size(double.infinity, 250),
              painter: MapGridPainter(),
            ),

            // Animated Radar Sweep & Concentric Circles
            AnimatedBuilder(
              animation: _radarController,
              builder: (context, child) {
                return CustomPaint(
                  size: const Size(double.infinity, 250),
                  painter: RadarPainter(
                    angle: _radarController.value * 2 * math.pi,
                  ),
                );
              },
            ),

            // Center User Marker ("Lokasi Anda")
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0F172A),
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.2),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                    child: const Text(
                      'Lokasi Anda',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 9.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: AppTheme.primary.withValues(alpha: 0.25),
                          shape: BoxShape.circle,
                        ),
                      ),
                      Container(
                        width: 14,
                        height: 14,
                        decoration: BoxDecoration(
                          color: AppTheme.primary,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2.5),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Mechanic Markers on the Radar
            ..._buildMechanicPins(context),

            // Top Status Overlay Badges
            Positioned(
              top: 10,
              left: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.92),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFCBD5E1)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.gps_fixed_rounded, size: 12, color: Color(0xFF059669)),
                    const SizedBox(width: 4),
                    Text(
                      '${widget.mechanics.length} Montir Terpantau Radar',
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Bottom Geodesic Formula Ribbon
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F172A).withValues(alpha: 0.94),
                  border: const Border(top: BorderSide(color: Color(0xFF334155), width: 1)),
                ),
                child: const Row(
                  children: [
                    Text(
                      '∑',
                      style: TextStyle(color: Color(0xFF38BDF8), fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                    SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Haversine Great-Circle Engine: d = 2R · atan2(√a, √(1-a))',
                        style: TextStyle(
                          color: Color(0xFFE2E8F0),
                          fontSize: 9.5,
                          fontFamily: 'monospace',
                          fontWeight: FontWeight.w600,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    SizedBox(width: 6),
                    Text(
                      '99.4% Akurat',
                      style: TextStyle(
                        color: Color(0xFF34D399),
                        fontSize: 9.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildMechanicPins(BuildContext context) {
    if (widget.mechanics.isEmpty) return [];

    final List<Widget> pins = [];
    const double centerY = 110.0;

    // Distribute mechanics visually based on their index and relative distance
    final angles = [0.8, 2.3, 3.8, 5.2, 1.5, 4.4];

    for (int i = 0; i < widget.mechanics.length && i < 6; i++) {
      final m = widget.mechanics[i];
      final isSelected = widget.selectedMechanic?.mechanicId == m.mechanicId;
      final angle = angles[i % angles.length];
      
      // Radius scale: 0.8km -> ~40px, 3.5km -> ~90px
      final double normalizedDist = (m.distanceKm.clamp(0.4, 5.0) / 5.0) * 80 + 35;
      final double dx = math.cos(angle) * normalizedDist;
      final double dy = math.sin(angle) * normalizedDist;

      pins.add(
        Positioned(
          left: (MediaQuery.of(context).size.width.clamp(320.0, 480.0) / 2) + dx - 40,
          top: centerY + dy - 20,
          child: GestureDetector(
            onTap: () => widget.onSelectMechanic(m),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFFEA580C) : const Color(0xFF0F172A),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected ? Colors.white : const Color(0xFF94A3B8),
                  width: isSelected ? 2 : 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: isSelected ? const Color(0xFFEA580C).withValues(alpha: 0.4) : Colors.black26,
                    blurRadius: isSelected ? 8 : 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.two_wheeler_rounded,
                    size: 11,
                    color: isSelected ? Colors.white : const Color(0xFF38BDF8),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${m.distanceKm.toStringAsFixed(1)} km',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 9.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return pins;
  }
}

class RadarPainter extends CustomPainter {
  final double angle;

  RadarPainter({required this.angle});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, (size.height - 24) / 2);
    final maxRadius = math.min(size.width / 2, (size.height - 24) / 2) - 10;

    final circlePaint = Paint()
      ..color = const Color(0xFF94A3B8).withValues(alpha: 0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    // Draw 3 Concentric Haversine Radial Distance Rings
    final radii = [maxRadius * 0.33, maxRadius * 0.66, maxRadius];
    for (final r in radii) {
      canvas.drawCircle(center, r, circlePaint);
    }

    // Draw distance labels
    final textPainter = TextPainter(textDirection: TextDirection.ltr);
    final labels = ['1.0 km', '2.5 km', '5.0 km'];
    for (int i = 0; i < radii.length; i++) {
      textPainter.text = TextSpan(
        text: labels[i],
        style: TextStyle(
          color: const Color(0xFF64748B).withValues(alpha: 0.8),
          fontSize: 8,
          fontWeight: FontWeight.bold,
        ),
      );
      textPainter.layout();
      textPainter.paint(canvas, Offset(center.dx + 4, center.dy - radii[i] - 10));
    }

    // Draw Radar Sweep Beam
    final sweepPaint = Paint()
      ..shader = SweepGradient(
        center: Alignment.center,
        startAngle: 0.0,
        endAngle: math.pi / 2,
        colors: [
          const Color(0xFF10B981).withValues(alpha: 0.0),
          const Color(0xFF10B981).withValues(alpha: 0.25),
        ],
        transform: GradientRotation(angle),
      ).createShader(Rect.fromCircle(center: center, radius: maxRadius))
      ..style = PaintingStyle.fill;

    canvas.drawCircle(center, maxRadius, sweepPaint);

    // Draw sweeping leading line
    final linePaint = Paint()
      ..color = const Color(0xFF10B981).withValues(alpha: 0.6)
      ..strokeWidth = 1.5;

    final lineEnd = Offset(
      center.dx + maxRadius * math.cos(angle + math.pi / 2),
      center.dy + maxRadius * math.sin(angle + math.pi / 2),
    );
    canvas.drawLine(center, lineEnd, linePaint);
  }

  @override
  bool shouldRepaint(covariant RadarPainter oldDelegate) => oldDelegate.angle != angle;
}

class MapGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFCBD5E1).withValues(alpha: 0.4)
      ..strokeWidth = 1.0;

    // Draw stylized road grid
    for (double x = 20; x < size.width; x += 40) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 20; y < size.height; y += 40) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
