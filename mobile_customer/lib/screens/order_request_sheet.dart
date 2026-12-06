import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../core/api_service.dart';
import '../core/models.dart';
import '../core/theme.dart';
import 'order_detail_screen.dart';

class OrderRequestSheet extends StatefulWidget {
  final NearbyMechanicModel mechanic;
  final ServiceCategoryModel selectedService;
  final double userLat;
  final double userLng;
  final String userAddress;

  const OrderRequestSheet({
    super.key,
    required this.mechanic,
    required this.selectedService,
    required this.userLat,
    required this.userLng,
    required this.userAddress,
  });

  @override
  State<OrderRequestSheet> createState() => _OrderRequestSheetState();
}

class _OrderRequestSheetState extends State<OrderRequestSheet> {
  final _brandController = TextEditingController(text: 'Honda Vario 160');
  final _plateController = TextEditingController(text: 'B 3482 TXZ');
  final _descController = TextEditingController(text: 'Ban belakang bocor tertusuk paku, posisi di bahu jalan.');

  String _vehicleType = 'MOTOR';
  bool _isLoading = false;

  @override
  void dispose() {
    _brandController.dispose();
    _plateController.dispose();
    _descController.dispose();
    super.dispose();
  }

  double get _distanceFee => (widget.mechanic.distanceKm * 2500).roundToDouble();
  double get _totalEstimate => widget.selectedService.basePrice + _distanceFee;

  String _formatRupiah(double amount) {
    return NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0).format(amount);
  }

  Future<void> _submitOrder() async {
    setState(() => _isLoading = true);
    try {
      final order = await ApiService().createOrder(
        mechanicId: widget.mechanic.mechanicId,
        serviceId: widget.selectedService.id,
        pickupLat: widget.userLat,
        pickupLng: widget.userLng,
        pickupAddress: widget.userAddress,
        vehicleType: _vehicleType,
        vehicleBrand: _brandController.text.trim(),
        vehiclePlate: _plateController.text.trim(),
        issueDescription: _descController.text.trim(),
      );

      if (!mounted) return;
      Navigator.pop(context); // Close sheet
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => OrderDetailScreen(orderId: order.id)),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memesan: ${e.toString().replaceAll('Exception: ', '')}')),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(4)),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Konfirmasi Panggilan Montir Darurat',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            // Info Bengkel Terpilih
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: AppTheme.primary.withValues(alpha: 0.12),
                    child: const Icon(Icons.build_circle, color: AppTheme.primary),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.mechanic.shopName,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                        Text(
                          'Montir: ${widget.mechanic.mechanicName} • ⭐ ${widget.mechanic.rating}',
                          style: const TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppTheme.primary.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                '${widget.mechanic.distanceKm} km (Haversine)',
                                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.primary),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'ETA: ~${widget.mechanic.estimatedArrivalMinutes} menit',
                              style: const TextStyle(fontSize: 11, color: Color(0xFF059669), fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Form Input Kendaraan
            const Text('Data Kendaraan & Kerusakan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            const SizedBox(height: 10),

            Row(
              children: [
                Expanded(
                  child: ChoiceChip(
                    label: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [Icon(Icons.two_wheeler, size: 16), SizedBox(width: 6), Text('Motor')],
                    ),
                    selected: _vehicleType == 'MOTOR',
                    onSelected: (val) => setState(() => _vehicleType = 'MOTOR'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ChoiceChip(
                    label: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [Icon(Icons.directions_car, size: 16), SizedBox(width: 6), Text('Mobil')],
                    ),
                    selected: _vehicleType == 'MOBIL',
                    onSelected: (val) => setState(() => _vehicleType = 'MOBIL'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _brandController,
                    decoration: const InputDecoration(labelText: 'Merk / Tipe Kendaraan'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _plateController,
                    decoration: const InputDecoration(labelText: 'Plat Nomor'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            TextField(
              controller: _descController,
              maxLines: 2,
              decoration: const InputDecoration(labelText: 'Deskripsi Kendala & Patokan Lokasi'),
            ),
            const SizedBox(height: 16),

            // Rincian Biaya
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Jasa: ${widget.selectedService.name}', style: const TextStyle(fontSize: 12)),
                      Text(_formatRupiah(widget.selectedService.basePrice), style: const TextStyle(fontSize: 12)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Biaya Jarak (${widget.mechanic.distanceKm} km x Rp 2.500)', style: const TextStyle(fontSize: 12)),
                      Text(_formatRupiah(_distanceFee), style: const TextStyle(fontSize: 12)),
                    ],
                  ),
                  const Divider(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total Estimasi Awal', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                      Text(
                        _formatRupiah(_totalEstimate),
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppTheme.primary),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            ElevatedButton(
              onPressed: _isLoading ? null : _submitOrder,
              child: _isLoading
                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Text('Kirim Panggilan Darurat Sekarang'),
            ),
          ],
        ),
      ),
    );
  }
}
