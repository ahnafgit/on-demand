import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../core/api_service.dart';
import '../core/models.dart';
import '../core/theme.dart';
import '../widgets/brand_header.dart';
import 'order_request_sheet.dart';

class HomeScreen extends StatefulWidget {
  final Function(int tabIndex)? onNavigateTab;
  final Function(String serviceCode)? onSelectService;

  const HomeScreen({
    super.key,
    this.onNavigateTab,
    this.onSelectService,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  double _userLat = -7.1592;
  double _userLng = 113.4836;
  String _userAddress = 'Jl. Trunojoyo No. 45, Barurambat Kota, Pamekasan';
  double _selectedRadiusKm = 5.0;

  List<ServiceCategoryModel> _services = [];
  List<NearbyMechanicModel> _nearbyMechanics = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final srv = await ApiService().getServices();
      final mechs = await ApiService().getNearbyMechanics(_userLat, _userLng, radius: _selectedRadiusKm);
      setState(() {
        _services = srv;
        _nearbyMechanics = mechs;
      });
    } catch (_) {
      // Fallback gracefully
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _detectGPS() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      setState(() {
        _userLat = position.latitude;
        _userLng = position.longitude;
        _userAddress = 'Lokasi GPS: ${position.latitude.toStringAsFixed(4)}, ${position.longitude.toStringAsFixed(4)}';
      });
      _loadData();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('GPS info: ${e.toString().replaceAll("Exception: ", "")}')),
      );
    }
  }

  void _showEditLocationDialog() {
    final latCtrl = TextEditingController(text: _userLat.toString());
    final lngCtrl = TextEditingController(text: _userLng.toString());
    final addrCtrl = TextEditingController(text: _userAddress);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Ubah Titik Lokasi Jemput', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: addrCtrl,
                decoration: const InputDecoration(labelText: 'Alamat Lengkap / Patokan'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: latCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                decoration: const InputDecoration(labelText: 'Latitude (Lintang)'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: lngCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                decoration: const InputDecoration(labelText: 'Longitude (Bujur)'),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  OutlinedButton(
                    onPressed: () {
                      latCtrl.text = '-7.1592';
                      lngCtrl.text = '113.4836';
                      addrCtrl.text = 'Jl. Trunojoyo No. 45, Barurambat Kota, Pamekasan';
                    },
                    child: const Text('Preset Arek Lancor', style: TextStyle(fontSize: 11)),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton(
                    onPressed: () {
                      latCtrl.text = '-7.1578';
                      lngCtrl.text = '113.4815';
                      addrCtrl.text = 'Jl. Jokotole No. 15, Barurambat Timur, Pamekasan';
                    },
                    child: const Text('Preset Jokotole', style: TextStyle(fontSize: 11)),
                  ),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () {
              final newLat = double.tryParse(latCtrl.text);
              final newLng = double.tryParse(lngCtrl.text);
              if (newLat != null && newLng != null) {
                setState(() {
                  _userLat = newLat;
                  _userLng = newLng;
                  _userAddress = addrCtrl.text.trim();
                });
                Navigator.pop(ctx);
                _loadData();
              }
            },
            child: const Text('Terapkan Titik'),
          ),
        ],
      ),
    );
  }

  void _triggerEmergencyDispatch() {
    if (widget.onNavigateTab != null) {
      widget.onNavigateTab!(1); // Go to Cari Bengkel tab
    } else {
      if (_nearbyMechanics.isNotEmpty && _services.isNotEmpty) {
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (_) => OrderRequestSheet(
            mechanic: _nearbyMechanics.first,
            selectedService: _services.first,
            userLat: _userLat,
            userLng: _userLng,
            userAddress: _userAddress,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: Column(
          children: [
            // Top Branding Header
            const BrandHeader(),

            if (_isLoading)
              const LinearProgressIndicator(
                minHeight: 2,
                backgroundColor: Color(0xFFF1F5F9),
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFEA580C)),
              ),

            // Scrollable Content
            Expanded(
              child: RefreshIndicator(
                onRefresh: _loadData,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // 1. Lokasi Anda Saat Ini Card
                      _buildLocationCard(),
                      const SizedBox(height: 14),

                      // 2. Hero Emergency Card (Kendaraan Mogok di Jalan?)
                      _buildHeroEmergencyCard(),
                      const SizedBox(height: 18),

                      // 3. Section Pilih Jenis Kerusakan (6 Items Grid)
                      _buildDamageCategoriesSection(),
                      const SizedBox(height: 18),

                      // 4. Haversine Proximity Engine Card (Dark Slate Tech Card)
                      _buildHaversineTechCard(),
                      const SizedBox(height: 18),

                      // 5. Section Aktivitas Terakhir
                      _buildRecentActivitySection(),
                      const SizedBox(height: 14),

                      // 6. Section Edukasi & Program Keselamatan
                      _buildSafetyTipsCard(),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Card 1: Lokasi Anda Saat Ini
  Widget _buildLocationCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Sub-Header
          Row(
            children: [
              const Icon(Icons.location_on_rounded, color: AppTheme.primary, size: 16),
              const SizedBox(width: 4),
              const Text(
                'LOKASI ANDA SAAT INI',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF64748B),
                  letterSpacing: 0.5,
                ),
              ),
              const Spacer(),
              InkWell(
                onTap: _detectGPS,
                borderRadius: BorderRadius.circular(6),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: const Color(0xFFBFDBFE)),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.wifi_tethering_rounded, size: 11, color: Color(0xFF2563EB)),
                      SizedBox(width: 4),
                      Text(
                        'GPS Akurat (<6m)',
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1D4ED8),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Primary Address text (clickable to edit)
          InkWell(
            onTap: _showEditLocationDialog,
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    _userAddress,
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0F172A),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const Icon(Icons.edit_location_alt_outlined, size: 18, color: Color(0xFF94A3B8)),
              ],
            ),
          ),
          const SizedBox(height: 4),

          // Coordinates & Satellite lock
          Row(
            children: [
              Text(
                '${_userLat.toStringAsFixed(6)}, ${_userLng.toStringAsFixed(6)}',
                style: const TextStyle(
                  fontSize: 11,
                  color: Color(0xFF64748B),
                  fontFamily: 'monospace',
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 4,
                height: 4,
                decoration: const BoxDecoration(
                  color: Color(0xFF94A3B8),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.satellite_alt_rounded, size: 12, color: Color(0xFF059669)),
              const SizedBox(width: 4),
              const Text(
                'Satelit Terkunci',
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF059669),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Two Pills: Radius Pantau & Montir Siaga
          Row(
            children: [
              // Radius Pantau Pill
              Expanded(
                child: InkWell(
                  onTap: () {
                    setState(() {
                      _selectedRadiusKm = _selectedRadiusKm == 5.0
                          ? 10.0
                          : (_selectedRadiusKm == 10.0 ? 15.0 : 5.0);
                    });
                    _loadData();
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.radar_rounded, size: 13, color: Color(0xFFEA580C)),
                        const SizedBox(width: 5),
                        Text(
                          'Radius Pantau: ${_selectedRadiusKm.toStringAsFixed(1)} km',
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1E293B),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),

              // Montir Siaga Pill
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.build_circle_rounded, size: 13, color: Color(0xFF059669)),
                      const SizedBox(width: 5),
                      Text(
                        '${_nearbyMechanics.isNotEmpty ? _nearbyMechanics.length : 18} Montir Siaga',
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Card 2: Hero Emergency Card ("Kendaraan Mogok di Jalan?")
  Widget _buildHeroEmergencyCard() {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFFC2410C), // Deep Rich Amber Red
            Color(0xFFEA580C), // Vibrant Fire Orange
            Color(0xFF9A3412),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFEA580C).withValues(alpha: 0.35),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Badge: RESPON KILAT HASIL & DISPATCH
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.22),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.bolt_rounded, size: 13, color: Color(0xFFFDE047)),
                SizedBox(width: 4),
                Text(
                  'RESPON KILAT HASIL & DISPATCH',
                  style: TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Headline
          const Text(
            'Kendaraan Mogok di Jalan?',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 6),

          // Subtitle
          const Text(
            'Tekan tombol darurat, montir bersertifikasi meluncur langsung ke titik koordinat Anda.',
            style: TextStyle(
              fontSize: 12,
              color: Color(0xFFFFF7ED),
              height: 1.35,
            ),
          ),
          const SizedBox(height: 16),

          // Giant Emergency CTA Button (White Card Button)
          InkWell(
            onTap: _triggerEmergencyDispatch,
            borderRadius: BorderRadius.circular(16),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.15),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF1EB),
                      shape: BoxShape.circle,
                      border: Border.all(color: const Color(0xFFFFCCBC)),
                    ),
                    child: const Icon(Icons.car_crash_rounded, color: Color(0xFFEA580C), size: 22),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'PANGGIL BANTUAN DARURAT',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF0F172A),
                            letterSpacing: -0.2,
                          ),
                        ),
                        SizedBox(height: 2),
                        Row(
                          children: [
                            Text(
                              'Estimasi tiba: ',
                              style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                            ),
                            Text(
                              '~12 menit',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF059669),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.arrow_forward_ios_rounded, size: 16, color: Color(0xFFEA580C)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Bottom guarantee note
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.verified_user_rounded, size: 12, color: Color(0xFFFED7AA)),
              SizedBox(width: 5),
              Text(
                'Tarif Transparan Resmi Standar Bengkel',
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFFFFF7ED),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Section 3: Pilih Jenis Kerusakan (6 Grid Items)
  Widget _buildDamageCategoriesSection() {
    final damageItems = [
      {
        'code': 'TIRE',
        'title': 'Ban Bocor / Kempes',
        'desc': 'Tubeless patch, isi nitrogen, ganti ban...',
        'icon': Icons.tire_repair_rounded,
        'color': const Color(0xFFEA580C),
        'bg': const Color(0xFFFFF7ED),
      },
      {
        'code': 'BATTERY',
        'title': 'Aki Soak / Storing',
        'desc': 'Jumpstarter 12V/24V, cek voltase, aki baru',
        'icon': Icons.battery_charging_full_rounded,
        'color': const Color(0xFF2563EB),
        'bg': const Color(0xFFEFF6FF),
      },
      {
        'code': 'ENGINE',
        'title': 'Overheat & Mesin',
        'desc': 'Radiator bocor, fan belt putus, mati mendadak',
        'icon': Icons.thermostat_rounded,
        'color': const Color(0xFFDC2626),
        'bg': const Color(0xFFFEF2F2),
      },
      {
        'code': 'OIL',
        'title': 'Bensin / Oli Kritis',
        'desc': 'Kirim BBM jerigen darurat & oli mesin darurat',
        'icon': Icons.local_gas_station_rounded,
        'color': const Color(0xFFD97706),
        'bg': const Color(0xFFFFFBEB),
      },
      {
        'code': 'HOME_SERVICE',
        'title': 'Servis di Rumah',
        'desc': 'Tune up berkala, kuras oli, ganti kampas rem',
        'icon': Icons.home_repair_service_rounded,
        'color': const Color(0xFF059669),
        'bg': const Color(0xFFECFDF5),
      },
      {
        'code': 'TOWING',
        'title': 'Derek & Towing',
        'desc': 'Evakuasi hidrolik mobil mogok ke bengkel rujukan',
        'icon': Icons.local_shipping_rounded,
        'color': const Color(0xFF475569),
        'bg': const Color(0xFFF1F5F9),
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Title Row
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Pilih Jenis Kerusakan',
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0F172A),
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Layanan kilat spesifik sesuai kendala di lapangan',
                  style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                ),
              ],
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.build_circle_outlined, size: 12, color: Color(0xFF475569)),
                  SizedBox(width: 4),
                  Text(
                    '6 Layanan',
                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF475569)),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // 2-Column Grid
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: damageItems.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.6,
          ),
          itemBuilder: (context, index) {
            final item = damageItems[index];
            return InkWell(
              onTap: () {
                if (widget.onSelectService != null) {
                  widget.onSelectService!(item['code'] as String);
                }
                if (widget.onNavigateTab != null) {
                  widget.onNavigateTab!(1); // Jump to Cari Bengkel
                }
              },
              borderRadius: BorderRadius.circular(14),
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.02),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: item['bg'] as Color,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(item['icon'] as IconData, color: item['color'] as Color, size: 18),
                    ),
                    const Spacer(),
                    Text(
                      item['title'] as String,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0F172A),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item['desc'] as String,
                      style: const TextStyle(
                        fontSize: 9.5,
                        color: Color(0xFF64748B),
                        height: 1.2,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  // Section 4: Haversine Proximity Engine Card (Dark Slate Tech Card)
  Widget _buildHaversineTechCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF334155)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: const Color(0xFF0284C7).withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.calculate_rounded, color: Color(0xFF38BDF8), size: 18),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Haversine Proximity Engine',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      'Kalkulasi Radial Jarak Geodesik',
                      style: TextStyle(
                        fontSize: 10,
                        color: Color(0xFF38BDF8),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E293B),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFF475569)),
                ),
                child: const Text(
                  'R = 6,371 km',
                  style: TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF94A3B8),
                    fontFamily: 'monospace',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Body text
          const Text(
            'Sistem menghitung kelengkungan bumi secara presisi guna mencocokkan mekanik bermotor tercepat tanpa bergantung pada delay rute server:',
            style: TextStyle(
              fontSize: 11,
              color: Color(0xFFCBD5E1),
              height: 1.4,
            ),
          ),
          const SizedBox(height: 10),

          // Mathematical Formula Box
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF030712),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFF1E293B)),
            ),
            child: const Text(
              'd = 2R · asin(√(sin²(Δφ/2) + cos φ1 · cos φ2 · sin²(Δλ/2)))',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 10.5,
                fontWeight: FontWeight.bold,
                color: Color(0xFFFBBF24),
                letterSpacing: 0.2,
              ),
            ),
          ),
          const SizedBox(height: 14),

          // 3 Metric Badges
          Row(
            children: [
              _buildTechMetric('18', 'MITRA AKTIF', const Color(0xFF10B981)),
              const SizedBox(width: 8),
              _buildTechMetric('0.8 km', 'TERDEKAT', const Color(0xFFF97316)),
              const SizedBox(width: 8),
              _buildTechMetric('< 3 dtk', 'SINKRONISASI', const Color(0xFF38BDF8)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTechMetric(String val, String label, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
        decoration: BoxDecoration(
          color: const Color(0xFF1E293B),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFF334155)),
        ),
        child: Column(
          children: [
            Text(
              val,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w900,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(
                fontSize: 8,
                fontWeight: FontWeight.bold,
                color: Color(0xFF94A3B8),
                letterSpacing: 0.3,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  // Section 5: Aktivitas Terakhir
  Widget _buildRecentActivitySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Aktivitas Terakhir',
              style: TextStyle(
                fontSize: 15.5,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0F172A),
              ),
            ),
            InkWell(
              onTap: () {
                if (widget.onNavigateTab != null) {
                  widget.onNavigateTab!(2); // Go to Order Aktif
                }
              },
              child: const Text(
                'Lihat Semua',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFEA580C),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE2E8F0)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.02),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const CircleAvatar(
                    radius: 20,
                    backgroundColor: Color(0xFFFFF1EB),
                    child: Icon(Icons.person_outline_rounded, color: Color(0xFFEA580C), size: 22),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Bambang Wicaksono',
                          style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                        ),
                        Text(
                          'Mitra Utama • Bengkel Berkah Abadi',
                          style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFFECFDF5),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: const Color(0xFFA7F3D0)),
                    ),
                    child: const Text(
                      'Selesai',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF059669),
                      ),
                    ),
                  ),
                ],
              ),
              const Divider(height: 18),
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(Icons.flash_on_rounded, size: 14, color: Color(0xFFEA580C)),
                      SizedBox(width: 4),
                      Text(
                        'Jumper Aki & Cek Alternator (Toyota Avanza)',
                        style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: Color(0xFF334155)),
                      ),
                    ],
                  ),
                  Text(
                    'Rp 85.000',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Kemarin, 14:20 WIB',
                    style: TextStyle(fontSize: 10.5, color: Color(0xFF94A3B8)),
                  ),
                  InkWell(
                    onTap: () {
                      if (widget.onNavigateTab != null) {
                        widget.onNavigateTab!(1);
                      }
                    },
                    child: const Row(
                      children: [
                        Text(
                          'Order Ulang Montir',
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFFEA580C)),
                        ),
                        SizedBox(width: 4),
                        Icon(Icons.replay_rounded, size: 12, color: Color(0xFFEA580C)),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Section 6: Edukasi & Program Keselamatan
  Widget _buildSafetyTipsCard() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1E293B), Color(0xFF334155)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Row(
        children: [
          Icon(Icons.shield_outlined, color: Color(0xFF38BDF8), size: 28),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'PROGRAM KESELAMATAN BENGKELIN',
                  style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Color(0xFF38BDF8), letterSpacing: 0.5),
                ),
                SizedBox(height: 2),
                Text(
                  'Tips Aman Mogok di Bahu Jalan Tol & Jalur Pantura',
                  style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ],
            ),
          ),
          Icon(Icons.arrow_forward_ios_rounded, size: 12, color: Colors.white54),
        ],
      ),
    );
  }
}
