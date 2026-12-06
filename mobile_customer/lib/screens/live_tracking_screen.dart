import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../widgets/brand_header.dart';

class LiveTrackingScreen extends StatefulWidget {
  final String? initialOrderId;
  final Function(int tabIndex)? onNavigateTab;

  const LiveTrackingScreen({
    super.key,
    this.initialOrderId,
    this.onNavigateTab,
  });

  @override
  State<LiveTrackingScreen> createState() => _LiveTrackingScreenState();
}

class _LiveTrackingScreenState extends State<LiveTrackingScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _progressAnim;

  String _status = 'ON_THE_WAY'; // ACCEPTED, ON_THE_WAY, WORKING, COMPLETED
  final double _remainingKm = 1.1;
  final int _etaMinutes = 7;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();
    _progressAnim = Tween<double>(begin: 0.15, end: 0.85).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _callMechanic() async {
    final uri = Uri.parse('tel:081234567890');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Menghubungi Montir: 0812-3456-7890')),
      );
    }
  }

  void _shareGPS() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('📍 Titik GPS disalin: -7.159200, 113.483600 (Jl. Trunojoyo No. 45, Pamekasan)'),
        backgroundColor: Color(0xFF0284C7),
      ),
    );
  }

  void _confirmCancelOrder() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Batalkan Panggilan Montir?', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        content: const Text(
          'Montir Budi Santoso sedang dalam perjalanan menuju lokasi Anda (~7 menit lagi). Yakin ingin membatalkan?',
          style: TextStyle(fontSize: 13),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Tidak, Lanjutkan')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              Navigator.pop(ctx);
              setState(() {
                _status = 'CANCELLED';
              });
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Panggilan montir telah dibatalkan.')),
              );
            },
            child: const Text('Ya, Batalkan'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar
            const BrandHeader(),

            // Content Area
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_status == 'CANCELLED')
                      Container(
                        padding: const EdgeInsets.all(12),
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: Colors.red.shade50,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.red.shade200),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.cancel_rounded, color: Colors.red, size: 20),
                            SizedBox(width: 8),
                            Text(
                              'Pesanan ini telah dibatalkan oleh Anda.',
                              style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 12),
                            ),
                          ],
                        ),
                      ),

                    // 1. Live Route Simulation Map Container
                    _buildLiveRouteMap(),
                    const SizedBox(height: 14),

                    // 2. Status Panggilan Stepper
                    _buildStatusStepper(),
                    const SizedBox(height: 14),

                    // 3. Mechanic Profile Card
                    _buildMechanicCard(),
                    const SizedBox(height: 14),

                    // 4. Detail Gangguan Mesin Card
                    _buildOrderDetailCard(),
                    const SizedBox(height: 14),

                    // 5. Footer Actions: Help & Cancel
                    _buildFooterActions(),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 1. Live Simulated Route Map
  Widget _buildLiveRouteMap() {
    return Container(
      height: 200,
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFFE2E8F0),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFCBD5E1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            // Road Painter with animated path
            AnimatedBuilder(
              animation: _animController,
              builder: (context, child) {
                return CustomPaint(
                  size: const Size(double.infinity, 200),
                  painter: RouteMapPainter(progress: _progressAnim.value),
                );
              },
            ),

            // Top-Left Floating Badge: Montir: Budi
            Positioned(
              top: 12,
              left: 14,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F172A),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.two_wheeler_rounded, size: 12, color: Color(0xFF38BDF8)),
                    SizedBox(width: 4),
                    Text(
                      'Montir: Budi',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Bottom-Right Floating Badge: Customer Destination
            Positioned(
              bottom: 12,
              right: 14,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFEA580C),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.pin_drop_rounded, size: 12, color: Colors.white),
                    SizedBox(width: 4),
                    Text(
                      'Jl. Trunojoyo, Pamekasan (Mobil Anda)',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Center Dynamic Live ETA Pill
            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F172A).withValues(alpha: 0.95),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: const Color(0xFF38BDF8), width: 1.5),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF0284C7).withValues(alpha: 0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.navigation_rounded, color: Color(0xFF38BDF8), size: 14),
                    const SizedBox(width: 6),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              'Montir tiba ~$_etaMinutes Menit',
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                              decoration: BoxDecoration(
                                color: const Color(0xFF10B981),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Text(
                                'LIVE',
                                style: TextStyle(
                                  fontSize: 8,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                        Text(
                          '$_remainingKm km tersisa • Sesuai Haversine Radial',
                          style: const TextStyle(
                            fontSize: 9,
                            color: Color(0xFF94A3B8),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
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

  // 2. Status Panggilan Stepper
  Widget _buildStatusStepper() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Status Panggilan',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0F172A),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text(
                  'RESPON OTOMATIS',
                  style: TextStyle(fontSize: 8.5, fontWeight: FontWeight.bold, color: Color(0xFF2563EB)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Stepper Horizontal
          Row(
            children: [
              _buildStepItem('Diterima', isCompleted: true, isActive: false),
              _buildStepDivider(isCompleted: true),
              _buildStepItem('Menuju Lokasi', isCompleted: false, isActive: true),
              _buildStepDivider(isCompleted: false),
              _buildStepItem('Perbaikan', isCompleted: false, isActive: false),
              _buildStepDivider(isCompleted: false),
              _buildStepItem('Selesai', isCompleted: false, isActive: false),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStepItem(String title, {required bool isCompleted, required bool isActive}) {
    return Expanded(
      child: Column(
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: isCompleted
                  ? const Color(0xFF10B981)
                  : (isActive ? const Color(0xFFEA580C) : const Color(0xFFE2E8F0)),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isCompleted ? Icons.check : (isActive ? Icons.directions_bike_rounded : Icons.circle),
              size: isCompleted ? 14 : (isActive ? 13 : 8),
              color: isCompleted || isActive ? Colors.white : const Color(0xFF94A3B8),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            title,
            style: TextStyle(
              fontSize: 9.5,
              fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
              color: isActive ? const Color(0xFFEA580C) : (isCompleted ? const Color(0xFF0F172A) : const Color(0xFF94A3B8)),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildStepDivider({required bool isCompleted}) {
    return Container(
      width: 20,
      height: 2,
      margin: const EdgeInsets.only(bottom: 18),
      color: isCompleted ? const Color(0xFF10B981) : const Color(0xFFE2E8F0),
    );
  }

  // 3. Mechanic Profile Card
  Widget _buildMechanicCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Stack(
                children: [
                  const CircleAvatar(
                    radius: 24,
                    backgroundColor: Color(0xFFFFF1EB),
                    child: Icon(Icons.engineering_rounded, color: Color(0xFFEA580C), size: 28),
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: const Color(0xFF10B981),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Text(
                          'Budi Santoso',
                          style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEFF6FF),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text(
                            'MITRA RESMI',
                            style: TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: Color(0xFF2563EB)),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    const Row(
                      children: [
                        Icon(Icons.star_rounded, size: 14, color: Color(0xFFF59E0B)),
                        SizedBox(width: 3),
                        Text(
                          '4.9 ',
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                        ),
                        Text(
                          '(342 order selesai)',
                          style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    const Row(
                      children: [
                        Icon(Icons.two_wheeler_rounded, size: 13, color: Color(0xFF64748B)),
                        SizedBox(width: 4),
                        Text(
                          'Honda Vario 160 • F 4821 AA',
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF334155)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Skill Badges
          const Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              _EquipmentBadge('Jumpstarter 12V/24V', Icons.flash_on_rounded),
              _EquipmentBadge('Multimeter Digital', Icons.speed_rounded),
              _EquipmentBadge('Tool Kit Lengkap', Icons.handyman_rounded),
            ],
          ),
          const SizedBox(height: 12),

          // Action Buttons: Telepon & Share GPS
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFEA580C),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: _callMechanic,
                  icon: const Icon(Icons.phone_in_talk_rounded, size: 16),
                  label: const Text('Telepon', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFEFF6FF),
                    foregroundColor: const Color(0xFF0284C7),
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                      side: const BorderSide(color: Color(0xFFBAE6FD)),
                    ),
                  ),
                  onPressed: _shareGPS,
                  icon: const Icon(Icons.share_location_rounded, size: 16, color: Color(0xFF0284C7)),
                  label: const Text('Share GPS', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // 4. Detail Gangguan Mesin Card
  Widget _buildOrderDetailCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Detail Gangguan Mesin',
                style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
              ),
              Text(
                'BKL-20261019-092',
                style: TextStyle(fontSize: 10, fontFamily: 'monospace', fontWeight: FontWeight.bold, color: Color(0xFF64748B)),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Problem info
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF2F2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.battery_alert_rounded, color: Color(0xFFDC2626), size: 20),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Aki Mobil Mati Total (Jumpstart)',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Toyota Avanza 2021 Putih • B 1904 KRF',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF475569)),
                    ),
                    SizedBox(height: 3),
                    Text(
                      '"Mobil mogok depan ruko Jl. Trunojoyo dekat Arek Lancor, lampu indikator mati sama sekali."',
                      style: TextStyle(fontSize: 10.5, fontStyle: FontStyle.italic, color: Color(0xFF64748B)),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: 18),

          // Cost & Guarantee
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Estimasi Jasa Panggilan', style: TextStyle(fontSize: 10, color: Color(0xFF64748B))),
                  SizedBox(height: 2),
                  Text('Rp 45.000', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: Color(0xFF0F172A))),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFECFDF5),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFFA7F3D0)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.verified_rounded, size: 12, color: Color(0xFF059669)),
                    SizedBox(width: 4),
                    Text(
                      'GARANSI 7 HARI',
                      style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold, color: Color(0xFF059669)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // 5. Footer Actions: Help & Cancel
  Widget _buildFooterActions() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        TextButton.icon(
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Menghubungkan ke Pusat Bantuan Darurat 24/7')),
            );
          },
          icon: const Icon(Icons.headset_mic_rounded, size: 14, color: Color(0xFF64748B)),
          label: const Text('Pusat Bantuan 24/7', style: TextStyle(fontSize: 11, color: Color(0xFF64748B))),
        ),
        TextButton(
          onPressed: _confirmCancelOrder,
          child: const Text('Batalkan Panggilan', style: TextStyle(fontSize: 11, color: Colors.red, fontWeight: FontWeight.w600)),
        ),
      ],
    );
  }
}

class _EquipmentBadge extends StatelessWidget {
  final String label;
  final IconData icon;

  const _EquipmentBadge(this.label, this.icon);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 10, color: const Color(0xFF475569)),
          const SizedBox(width: 4),
          Text(label, style: const TextStyle(fontSize: 9.5, color: Color(0xFF475569))),
        ],
      ),
    );
  }
}

class RouteMapPainter extends CustomPainter {
  final double progress;

  RouteMapPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    // Road Background Grid
    final gridPaint = Paint()
      ..color = const Color(0xFFCBD5E1).withValues(alpha: 0.5)
      ..strokeWidth = 1.0;

    for (double x = 0; x < size.width; x += 35) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = 0; y < size.height; y += 35) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // Curved Road
    final roadPath = Path();
    roadPath.moveTo(40, 40);
    roadPath.cubicTo(size.width * 0.4, 50, size.width * 0.3, 150, size.width - 50, 160);

    // Thick road outline
    final roadOutline = Paint()
      ..color = Colors.white
      ..strokeWidth = 10.0
      ..style = PaintingStyle.stroke;
    canvas.drawPath(roadPath, roadOutline);

    // Active Orange/Blue Route Line
    final activePaint = Paint()
      ..color = const Color(0xFFEA580C)
      ..strokeWidth = 4.0
      ..style = PaintingStyle.stroke;
    canvas.drawPath(roadPath, activePaint);

    // Moving Mechanic Marker along the road
    final double mx = 40 + (size.width - 90) * progress;
    final double my = 40 + 120 * progress;

    final bikePaint = Paint()..color = const Color(0xFF0F172A);
    canvas.drawCircle(Offset(mx, my), 8, bikePaint);
    final bikeCore = Paint()..color = const Color(0xFF38BDF8);
    canvas.drawCircle(Offset(mx, my), 5, bikeCore);
  }

  @override
  bool shouldRepaint(covariant RouteMapPainter oldDelegate) => oldDelegate.progress != progress;
}
