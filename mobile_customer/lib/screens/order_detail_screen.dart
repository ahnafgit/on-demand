import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/api_service.dart';
import '../core/models.dart';
import '../core/theme.dart';

class OrderDetailScreen extends StatefulWidget {
  final String orderId;

  const OrderDetailScreen({super.key, required this.orderId});

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  OrderModel? _order;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchDetail();
  }

  Future<void> _fetchDetail() async {
    setState(() => _isLoading = true);
    try {
      final data = await ApiService().getOrderById(widget.orderId);
      setState(() {
        _order = data;
        _errorMessage = null;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString().replaceAll('Exception: ', '');
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String _formatRupiah(double amount) {
    return NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0).format(amount);
  }

  void _callMechanic(String? phone) async {
    if (phone == null || phone.isEmpty) return;
    final cleanPhone = phone.replaceAll(RegExp(r'\D'), '');
    final uri = Uri.parse('tel:$cleanPhone');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  void _openWhatsApp(String? phone) async {
    if (phone == null || phone.isEmpty) return;
    String clean = phone.replaceAll(RegExp(r'\D'), '');
    if (clean.startsWith('0')) {
      clean = '62${clean.substring(1)}';
    }
    final uri = Uri.parse('https://wa.me/$clean?text=Halo%20Montir,%20saya%20pemesan%20bengkel%20darurat');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  void _showReviewDialog() {
    int selectedRating = 5;
    final commentController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Beri Nilai & Ulasan Montir'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Bagaimana kualitas pelayanan dan ketepatan waktu mekanik?'),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (index) {
                  final starIndex = index + 1;
                  return IconButton(
                    icon: Icon(
                      starIndex <= selectedRating ? Icons.star : Icons.star_border,
                      color: Colors.amber,
                      size: 32,
                    ),
                    onPressed: () => setDialogState(() => selectedRating = starIndex),
                  );
                }),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: commentController,
                maxLines: 2,
                decoration: const InputDecoration(labelText: 'Tulis komentar ulasan Anda (opsional)'),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Nanti Saja')),
            ElevatedButton(
              onPressed: () async {
                final scaffold = ScaffoldMessenger.of(context);
                final nav = Navigator.of(ctx);
                try {
                  await ApiService().submitReview(widget.orderId, selectedRating, commentController.text.trim());
                  nav.pop();
                  scaffold.showSnackBar(
                    const SnackBar(content: Text('Terima kasih! Ulasan berhasil dikirim.')),
                  );
                  _fetchDetail();
                } catch (e) {
                  scaffold.showSnackBar(SnackBar(content: Text('Error: $e')));
                }
              },
              child: const Text('Kirim Ulasan'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusTimeline(String status) {
    final steps = [
      {'status': 'PENDING', 'label': 'Menunggu', 'icon': Icons.hourglass_top},
      {'status': 'ACCEPTED', 'label': 'Diterima', 'icon': Icons.check_circle_outline},
      {'status': 'ON_THE_WAY', 'label': 'OTW', 'icon': Icons.directions_bike},
      {'status': 'WORKING', 'label': 'Dikerjakan', 'icon': Icons.build},
      {'status': 'COMPLETED', 'label': 'Selesai', 'icon': Icons.verified},
    ];

    int currentIndex = steps.indexWhere((s) => s['status'] == status);
    if (currentIndex == -1) currentIndex = 0;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10, offset: const Offset(0, 2))],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(steps.length, (index) {
          final isPastOrCurrent = index <= currentIndex;
          final isCurrent = index == currentIndex;

          return Column(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: isCurrent
                      ? AppTheme.primary
                      : isPastOrCurrent
                          ? const Color(0xFF10B981)
                          : const Color(0xFFE2E8F0),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  steps[index]['icon'] as IconData,
                  size: 20,
                  color: isPastOrCurrent ? Colors.white : const Color(0xFF94A3B8),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                steps[index]['label'] as String,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                  color: isCurrent ? AppTheme.primary : const Color(0xFF475569),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Status Servis Darurat'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Perbarui Status',
            onPressed: _fetchDetail,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? Center(child: Text(_errorMessage!))
              : _order == null
                  ? const Center(child: Text('Data pesanan tidak ditemukan.'))
                  : SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Status Banner
                          _buildStatusTimeline(_order!.status),
                          const SizedBox(height: 16),

                          // Mechanic Card
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      CircleAvatar(
                                        radius: 24,
                                        backgroundColor: AppTheme.primary.withValues(alpha: 0.12),
                                        child: const Icon(Icons.engineering, color: AppTheme.primary, size: 28),
                                      ),
                                      const SizedBox(width: 14),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              _order!.mechanicShopName ?? 'Mitra Montir',
                                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                            ),
                                            Text(
                                              'Mekanik: ${_order!.mechanicName ?? '-'}',
                                              style: const TextStyle(color: Colors.grey, fontSize: 13),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              'Jarak Hitung: ${_order!.calculatedDistanceKm} km',
                                              style: const TextStyle(color: AppTheme.primary, fontWeight: FontWeight.bold, fontSize: 12),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  const Divider(height: 24),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: OutlinedButton.icon(
                                          onPressed: () => _callMechanic(_order!.mechanicPhone),
                                          icon: const Icon(Icons.phone, size: 18),
                                          label: const Text('Telepon'),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: ElevatedButton.icon(
                                          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF25D366)),
                                          onPressed: () => _openWhatsApp(_order!.mechanicPhone),
                                          icon: const Icon(Icons.chat, size: 18),
                                          label: const Text('WhatsApp'),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),

                          // Detail Titik Penjemputan
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Lokasi Penjemputan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                  const SizedBox(height: 8),
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Icon(Icons.location_on, color: Colors.red, size: 20),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          _order!.pickupAddress,
                                          style: const TextStyle(fontSize: 13, height: 1.3),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      const Icon(Icons.two_wheeler, size: 18, color: Colors.grey),
                                      const SizedBox(width: 8),
                                      Text('${_order!.vehicleType} • ${_order!.vehicleBrand ?? '-'} (${_order!.vehiclePlate ?? '-'})'),
                                    ],
                                  ),
                                  if (_order!.issueDescription != null) ...[
                                    const SizedBox(height: 8),
                                    Text('Keluhan: "${_order!.issueDescription}"', style: const TextStyle(fontSize: 12, fontStyle: FontStyle.italic, color: Colors.grey)),
                                  ],
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),

                          // Rincian Pembayaran
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Rincian Biaya & Invoice', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                  const SizedBox(height: 10),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text('Jasa Penanganan: ${_order!.serviceName ?? 'Layanan'}', style: const TextStyle(fontSize: 13)),
                                      Text(_formatRupiah(_order!.servicePrice), style: const TextStyle(fontSize: 13)),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      const Text('Tambahan Sparepart', style: TextStyle(fontSize: 13)),
                                      Text(_formatRupiah(_order!.sparepartPrice), style: const TextStyle(fontSize: 13)),
                                    ],
                                  ),
                                  const Divider(height: 20),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      const Text('Total Pembayaran', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                                      Text(
                                        _formatRupiah(_order!.totalCost),
                                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17, color: AppTheme.primary),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),

                          if (_order!.status == 'COMPLETED')
                            ElevatedButton.icon(
                              onPressed: _showReviewDialog,
                              icon: const Icon(Icons.star_rate_rounded),
                              label: const Text('Beri Ulasan & Nilai Performa Montir'),
                            ),
                        ],
                      ),
                    ),
    );
  }
}
