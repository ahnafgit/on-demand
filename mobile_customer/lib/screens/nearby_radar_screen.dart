import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../core/api_service.dart';
import '../core/models.dart';
import 'order_request_sheet.dart';

class NearbyRadarScreen extends StatefulWidget {
  final Function(int tabIndex)? onNavigateTab;
  final String? initialServiceCode;

  const NearbyRadarScreen({
    super.key,
    this.onNavigateTab,
    this.initialServiceCode,
  });

  @override
  State<NearbyRadarScreen> createState() => _NearbyRadarScreenState();
}

class _NearbyRadarScreenState extends State<NearbyRadarScreen> {
  final double _userLat = -7.1592;
  final double _userLng = 113.4836;
  final String _userAddress = 'Jl. Trunojoyo No. 45, Barurambat Kota, Pamekasan';

  bool _isMapView = true; // Toggle [Peta | Daftar]
  String _selectedFilter = 'DISTANCE'; // DISTANCE, RATING, 24HOURS, VEHICLE
  int _selectedWorkshopIndex = 0;

  List<NearbyMechanicModel> _mechanics = [];
  List<ServiceCategoryModel> _services = [];
  ServiceCategoryModel? _activeService;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    setState(() => _isLoading = true);
    try {
      final srvList = await ApiService().getServices();
      final mechList = await ApiService().getNearbyMechanics(_userLat, _userLng, radius: 15.0);

      setState(() {
        _services = srvList;
        if (srvList.isNotEmpty) {
          _activeService = srvList.first;
        }
        _mechanics = mechList;
      });
    } catch (_) {
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String _formatRupiah(double amount) {
    return NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0).format(amount);
  }

  void _openOrderSheet(NearbyMechanicModel? mech, String fallbackName) {
    final mechanicModel = mech ??
        NearbyMechanicModel(
          mechanicId: 'm1',
          userId: 'u1',
          mechanicName: 'Hasan Basri',
          shopName: fallbackName,
          phone: '081299990001',
          address: 'Jl. Jokotole No. 15, Barurambat Timur, Pamekasan',
          latitude: -7.1578,
          longitude: 113.4815,
          status: 'ONLINE',
          rating: 4.9,
          totalOrders: 128,
          distanceKm: 0.8,
          estimatedArrivalMinutes: 8,
        );

    final srv = _activeService ??
        (_services.isNotEmpty
            ? _services.first
            : ServiceCategoryModel(
                id: 'default',
                name: 'Bantuan Darurat Montir',
                code: 'EMERGENCY',
                description: 'Penanganan cepat di lokasi',
                basePrice: 25000,
              ));

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => OrderRequestSheet(
        mechanic: mechanicModel,
        selectedService: srv,
        userLat: _userLat,
        userLng: _userLng,
        userAddress: _userAddress,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final workshops = [
      {
        'rank': '#1 PRIORITAS',
        'status': 'Online',
        'name': 'Bengkel Berjalan Arek Lancor Pamekasan',
        'rating': 4.9,
        'reviews': 128,
        'fee': 25000.0,
        'dist': 0.8,
        'eta': '8-10 Menit',
        'tags': ['Ban Bocor', 'Jumper Aki', 'Overheat'],
        'hasBtnText': 'Pilih Bengkel',
      },
      {
        'rank': '#2 REKOMENDASI',
        'status': 'Online',
        'name': 'Siaga Motor 24 Jam Trunojoyo',
        'rating': 4.8,
        'reviews': 94,
        'fee': 30000.0,
        'dist': 1.4,
        'eta': '12-15 Menit',
        'tags': ['Aki & Dinamo', 'Kelistrikan'],
        'hasBtnText': 'Pilih',
      },
      {
        'rank': '#3 SIAGA 24 JAM',
        'status': 'Buka 24 Jam',
        'name': 'Montir Keliling Gladak Anyar',
        'rating': 4.7,
        'reviews': 210,
        'fee': 35000.0,
        'dist': 2.7,
        'eta': '18-20 Menit',
        'tags': ['Ganti Aki / Ban', 'Mesin Mobil'],
        'hasBtnText': 'Pilih',
      },
      {
        'rank': '#4 BENGKEL PANGGIL',
        'status': 'Siaga',
        'name': 'Pamekasan Emergency Speed Service',
        'rating': 5.0,
        'reviews': 76,
        'fee': 45000.0,
        'dist': 3.5,
        'eta': '25 Menit',
        'tags': ['Derek & Towing', 'Servis Besar'],
        'hasBtnText': 'Pilih',
      },
    ];

    final currentSelected = workshops[_selectedWorkshopIndex];
    final selectedMechModel = _mechanics.isNotEmpty && _selectedWorkshopIndex < _mechanics.length
        ? _mechanics[_selectedWorkshopIndex]
        : null;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: Stack(
          children: [
            // Scrollable Content
            RefreshIndicator(
              onRefresh: _fetchData,
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_isLoading)
                      const LinearProgressIndicator(
                        minHeight: 2,
                        backgroundColor: Color(0xFFF1F5F9),
                        valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFC2410C)),
                      ),

                    // Top App Bar matching mockup: Logo mark + Bengkelin + MONTIR DARURAT + RADAR AKTIF + Avatar
                    _buildTopHeader(),
                    const SizedBox(height: 12),

                    // Section Title: Radar Presisi Haversine + [Peta | Daftar] Toggle
                    _buildSectionHeader(),
                    const SizedBox(height: 10),

                    // Map View Container
                    if (_isMapView) ...[
                      _buildMapContainer(),
                      const SizedBox(height: 10),
                    ],

                    // Haversine Great-Circle Engine Formula Ribbon
                    _buildFormulaRibbon(),
                    const SizedBox(height: 10),

                    // Filter Chips Row
                    _buildFilterChipsRow(),
                    const SizedBox(height: 12),

                    // Workshop Cards List
                    ...List.generate(workshops.length, (index) {
                      final item = workshops[index];
                      final isSelected = _selectedWorkshopIndex == index;
                      return _buildWorkshopCard(item, index, isSelected);
                    }),

                    const SizedBox(height: 110), // Padding for floating sticky card
                  ],
                ),
              ),
            ),

            // Floating Sticky Bottom Action Bar
            Positioned(
              left: 14,
              right: 14,
              bottom: 12,
              child: _buildFloatingStickyCard(currentSelected, selectedMechModel),
            ),
          ],
        ),
      ),
    );
  }

  // 1. Top Header: Bengkelin Logo + Badges + Profile
  Widget _buildTopHeader() {
    return Row(
      children: [
        // Brand Logo & Subhead
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF1EB),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFFFCCBC)),
              ),
              child: const Icon(Icons.car_repair_rounded, color: Color(0xFFC2410C), size: 18),
            ),
            const SizedBox(width: 8),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Bengkelin',
                  style: TextStyle(
                    fontSize: 16.5,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFFC2410C),
                    letterSpacing: -0.3,
                    height: 1.1,
                  ),
                ),
                Text(
                  'MONTIR DARURAT',
                  style: TextStyle(
                    fontSize: 8,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF78350F),
                    letterSpacing: 0.4,
                  ),
                ),
              ],
            ),
          ],
        ),
        const Spacer(),

        // Pill: RADAR AKTIF
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xFFE2E8F0),
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.circle, color: Color(0xFF10B981), size: 7),
              SizedBox(width: 5),
              Text(
                'RADAR AKTIF',
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1E293B),
                  letterSpacing: 0.3,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),

        // User Avatar
        const CircleAvatar(
          radius: 15,
          backgroundColor: Color(0xFF1E293B),
          child: Icon(Icons.person, color: Colors.white, size: 18),
        ),
      ],
    );
  }

  // 2. Section Header: Title + [Peta | Daftar] Toggle
  Widget _buildSectionHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFC2410C), width: 1.5),
              ),
              child: const Icon(Icons.explore_rounded, color: Color(0xFFC2410C), size: 14),
            ),
            const SizedBox(width: 6),
            const Text(
              'Radar Presisi Haversine',
              style: TextStyle(
                fontSize: 16.5,
                fontWeight: FontWeight.w900,
                color: Color(0xFF0F172A),
              ),
            ),
          ],
        ),
        // Toggle [Peta | Daftar]
        Container(
          padding: const EdgeInsets.all(2.5),
          decoration: BoxDecoration(
            color: const Color(0xFFE2E8F0),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              GestureDetector(
                onTap: () => setState(() => _isMapView = true),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _isMapView ? const Color(0xFFC2410C) : Colors.transparent,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    'Peta',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.bold,
                      color: _isMapView ? Colors.white : const Color(0xFF64748B),
                    ),
                  ),
                ),
              ),
              GestureDetector(
                onTap: () => setState(() => _isMapView = false),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: !_isMapView ? const Color(0xFFC2410C) : Colors.transparent,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    'Daftar',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.bold,
                      color: !_isMapView ? Colors.white : const Color(0xFF64748B),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // 3. Map View Container with realistic city map, radius rings, pins & zoom controls
  Widget _buildMapContainer() {
    return Container(
      height: 195,
      decoration: BoxDecoration(
        color: const Color(0xFFE5E9EC),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFCBD5E1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            // City Map Painter
            CustomPaint(
              size: const Size(double.infinity, 195),
              painter: CityRoadMapPainter(),
            ),

            // Top-Left Pill: Radius Kalkulasi 5.0 KM
            Positioned(
              top: 8,
              left: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.95),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFCBD5E1)),
                ),
                child: const Text(
                  'Radius Kalkulasi 5.0 KM',
                  style: TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E293B),
                  ),
                ),
              ),
            ),

            // Top-Right Pill: Haversine GPS ±3m
            Positioned(
              top: 8,
              right: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
                decoration: BoxDecoration(
                  color: const Color(0xFF065F46),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.check_rounded, size: 10, color: Colors.white),
                    SizedBox(width: 3),
                    Text(
                      'Haversine GPS ±3m',
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Center User Location Pin: Lokasi Anda
            Positioned(
              left: 80,
              top: 75,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0F172A),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text(
                      'Lokasi Anda',
                      style: TextStyle(color: Colors.white, fontSize: 8.5, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: const Color(0xFF2563EB),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                      boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4)],
                    ),
                  ),
                ],
              ),
            ),

            // Pin #1: Berkah Jaya (0.8 km)
            Positioned(
              left: 85,
              top: 38,
              child: GestureDetector(
                onTap: () => setState(() => _selectedWorkshopIndex = 0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFFC2410C),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('#1', style: TextStyle(color: Colors.white, fontSize: 8.5, fontWeight: FontWeight.w900)),
                          SizedBox(width: 2),
                          Icon(Icons.build_rounded, color: Colors.white, size: 8),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: const Color(0xFFCBD5E1)),
                      ),
                      child: const Text(
                        'Arek Lancor (0.8 km)',
                        style: TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Pin #2: QuickFix 1.4 km
            Positioned(
              left: 170,
              top: 42,
              child: GestureDetector(
                onTap: () => setState(() => _selectedWorkshopIndex = 1),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0F172A),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('#2', style: TextStyle(color: Colors.white, fontSize: 8.5, fontWeight: FontWeight.w900)),
                          SizedBox(width: 2),
                          Icon(Icons.flash_on_rounded, color: Color(0xFF38BDF8), size: 8),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: const Color(0xFFCBD5E1)),
                      ),
                      child: const Text(
                        '1.4 km',
                        style: TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Pin #3: Mandiri 2.7 km
            Positioned(
              left: 135,
              top: 120,
              child: GestureDetector(
                onTap: () => setState(() => _selectedWorkshopIndex = 2),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0F172A),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('#3', style: TextStyle(color: Colors.white, fontSize: 8.5, fontWeight: FontWeight.w900)),
                          SizedBox(width: 2),
                          Icon(Icons.schedule_rounded, color: Colors.white, size: 8),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: const Color(0xFFCBD5E1)),
                      ),
                      child: const Text(
                        '2.7 km',
                        style: TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Right-side Zoom Controls [+] [-]
            Positioned(
              right: 8,
              bottom: 24,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFFCBD5E1)),
                  boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
                ),
                child: const Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                      child: Text('+', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF334155))),
                    ),
                    Divider(height: 1, color: Color(0xFFE2E8F0)),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                      child: Text('−', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF334155))),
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

  // 4. Formula Ribbon matching mockup
  Widget _buildFormulaRibbon() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5FD),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE0E7FF)),
      ),
      child: const Row(
        children: [
          CircleAvatar(
            radius: 11,
            backgroundColor: Color(0xFFE0E7FF),
            child: Text(
              '∑',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: Color(0xFF4338CA)),
            ),
          ),
          SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Haversine Great-Circle Engine',
                  style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
                ),
                Text(
                  'd = 2R · atan2(√a, √(1-a))',
                  style: TextStyle(fontSize: 9, fontFamily: 'monospace', color: Color(0xFF475569)),
                ),
              ],
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              color: Color(0xFF047857),
              borderRadius: BorderRadius.all(Radius.circular(6)),
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 7, vertical: 3),
              child: Text(
                '99.4% Akurat',
                style: TextStyle(fontSize: 9, fontWeight: FontWeight.w900, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 5. Filter Chips Row
  Widget _buildFilterChipsRow() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _buildChip(
            '⇅ Jarak Terdekat (Haversine)',
            isSelected: _selectedFilter == 'DISTANCE',
            onTap: () => setState(() => _selectedFilter = 'DISTANCE'),
          ),
          const SizedBox(width: 6),
          _buildChip(
            '☆ Rating Tertinggi',
            isSelected: _selectedFilter == 'RATING',
            onTap: () => setState(() => _selectedFilter = 'RATING'),
          ),
          const SizedBox(width: 6),
          _buildChip(
            '⚯ Buka 24 Jam',
            isSelected: _selectedFilter == '24HOURS',
            onTap: () => setState(() => _selectedFilter = '24HOURS'),
          ),
          const SizedBox(width: 6),
          _buildChip(
            '🚗 Mobil & Motor',
            isSelected: _selectedFilter == 'VEHICLE',
            onTap: () => setState(() => _selectedFilter = 'VEHICLE'),
          ),
        ],
      ),
    );
  }

  Widget _buildChip(String title, {required bool isSelected, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5.5),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFC2410C) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? const Color(0xFFC2410C) : const Color(0xFFCBD5E1),
          ),
        ),
        child: Text(
          title,
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            color: isSelected ? Colors.white : const Color(0xFF334155),
          ),
        ),
      ),
    );
  }

  // 6. Workshop Cards matching mockup
  Widget _buildWorkshopCard(Map<String, dynamic> item, int index, bool isSelected) {
    return GestureDetector(
      onTap: () => setState(() => _selectedWorkshopIndex = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? const Color(0xFFC2410C) : const Color(0xFFE2E8F0),
            width: isSelected ? 2 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: isSelected ? const Color(0xFFC2410C).withValues(alpha: 0.1) : Colors.black.withValues(alpha: 0.02),
              blurRadius: isSelected ? 8 : 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Row: Thumbnail + Details + Price
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Thumbnail
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFCBD5E1)),
                  ),
                  child: Icon(
                    index == 0 ? Icons.garage_rounded : (index == 1 ? Icons.two_wheeler_rounded : Icons.build_circle_rounded),
                    color: const Color(0xFFC2410C),
                    size: 24,
                  ),
                ),
                const SizedBox(width: 10),

                // Name & Rating
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF1EB),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              item['rank'] as String,
                              style: const TextStyle(fontSize: 8, fontWeight: FontWeight.w900, color: Color(0xFFC2410C)),
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(Icons.circle, size: 5, color: Color(0xFF10B981)),
                          const SizedBox(width: 3),
                          Text(
                            item['status'] as String,
                            style: const TextStyle(fontSize: 8.5, fontWeight: FontWeight.bold, color: Color(0xFF059669)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        item['name'] as String,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0F172A),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          const Icon(Icons.star_rounded, size: 13, color: Color(0xFFF59E0B)),
                          const SizedBox(width: 2),
                          Text(
                            '${item['rating']} ',
                            style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                          ),
                          Text(
                            '(${item['reviews']} ulasan)',
                            style: const TextStyle(fontSize: 10, color: Color(0xFF64748B)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Price
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      _formatRupiah(item['fee'] as double),
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFFC2410C),
                      ),
                    ),
                    const Text(
                      'Biaya panggil',
                      style: TextStyle(fontSize: 9.5, color: Color(0xFF64748B)),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Middle Distance Ribbon
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.navigation_rounded, size: 10, color: Color(0xFFC2410C)),
                      const SizedBox(width: 4),
                      Text(
                        '${item['dist']} km • Radial Haversine',
                        style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      const Icon(Icons.timer_outlined, size: 10, color: Color(0xFF059669)),
                      const SizedBox(width: 3),
                      Text(
                        item['eta'] as String,
                        style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF059669)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),

            // Tags & Action Button Row
            Row(
              children: [
                Expanded(
                  child: Wrap(
                    spacing: 4,
                    runSpacing: 4,
                    children: (item['tags'] as List<String>).map((t) {
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          t,
                          style: const TextStyle(fontSize: 8.5, color: Color(0xFF475569)),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    setState(() => _selectedWorkshopIndex = index);
                    final mech = _mechanics.isNotEmpty && index < _mechanics.length ? _mechanics[index] : null;
                    _openOrderSheet(mech, item['name'] as String);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(
                      color: isSelected ? const Color(0xFFC2410C) : Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isSelected ? const Color(0xFFC2410C) : const Color(0xFFCBD5E1),
                      ),
                    ),
                    child: Text(
                      item['hasBtnText'] as String,
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.bold,
                        color: isSelected ? Colors.white : const Color(0xFF0284C7),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // 7. Floating Sticky Bottom Bar matching mockup
  Widget _buildFloatingStickyCard(Map<String, dynamic> current, NearbyMechanicModel? mech) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.check_circle_outline_rounded, color: Color(0xFF38BDF8), size: 16),
                  const SizedBox(width: 6),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Bengkel Terpilih:',
                        style: TextStyle(fontSize: 9.5, color: Color(0xFF94A3B8)),
                      ),
                      Text(
                        current['name'] as String,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text(
                    'TOTAL PANGGIL',
                    style: TextStyle(fontSize: 8.5, fontWeight: FontWeight.bold, color: Color(0xFF94A3B8), letterSpacing: 0.3),
                  ),
                  Text(
                    _formatRupiah(current['fee'] as double),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFC2410C),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                elevation: 0,
              ),
              onPressed: () => _openOrderSheet(mech, current['name'] as String),
              icon: const Icon(Icons.handyman_rounded, size: 15),
              label: const Text(
                'Panggil Montir Sekarang',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w900),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class CityRoadMapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Water bodies (River / Lake)
    final waterPaint = Paint()..color = const Color(0xFFDCEEFB);
    final waterPath = Path();
    waterPath.moveTo(0, size.height * 0.3);
    waterPath.quadraticBezierTo(size.width * 0.3, size.height * 0.15, size.width * 0.6, size.height * 0.25);
    waterPath.quadraticBezierTo(size.width * 0.8, size.height * 0.35, size.width, size.height * 0.2);
    waterPath.lineTo(size.width, 0);
    waterPath.lineTo(0, 0);
    waterPath.close();
    canvas.drawPath(waterPath, waterPaint);

    // Green Parks
    final parkPaint = Paint()..color = const Color(0xFFDCFCE7);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(size.width * 0.15, size.height * 0.65, 70, 45), const Radius.circular(8)),
      parkPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(size.width * 0.65, size.height * 0.45, 80, 50), const Radius.circular(10)),
      parkPaint,
    );

    // Secondary streets (white)
    final streetPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 3.0
      ..style = PaintingStyle.stroke;

    for (double x = 30; x < size.width; x += 45) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), streetPaint);
    }
    for (double y = 25; y < size.height; y += 40) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), streetPaint);
    }

    // Main Highways (Orange / Yellow with white border)
    final highwayOutline = Paint()
      ..color = const Color(0xFFCBD5E1)
      ..strokeWidth = 6.0
      ..style = PaintingStyle.stroke;
    final highwayPaint = Paint()
      ..color = const Color(0xFFFED7AA)
      ..strokeWidth = 4.0
      ..style = PaintingStyle.stroke;

    final highwayPath = Path();
    highwayPath.moveTo(0, size.height * 0.8);
    highwayPath.cubicTo(size.width * 0.35, size.height * 0.7, size.width * 0.6, size.height * 0.9, size.width, size.height * 0.6);
    canvas.drawPath(highwayPath, highwayOutline);
    canvas.drawPath(highwayPath, highwayPaint);

    // Concentric Dashed Geodesic Radius Circles (Orange Haversine Rings)
    final center = Offset(size.width * 0.35, size.height * 0.5);
    final ringPaint = Paint()
      ..color = const Color(0xFFC2410C).withValues(alpha: 0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    // Draw rings
    canvas.drawCircle(center, 45, ringPaint);
    canvas.drawCircle(center, 85, ringPaint);

    // Draw Landmark labels
    final tp = TextPainter(textDirection: ui.TextDirection.ltr);
    void drawText(String text, double x, double y, {double fontSize = 8.5, Color color = const Color(0xFF64748B), bool bold = false}) {
      tp.text = TextSpan(
        text: text,
        style: TextStyle(
          fontSize: fontSize,
          color: color,
          fontWeight: bold ? FontWeight.w900 : FontWeight.w600,
        ),
      );
      tp.layout();
      tp.paint(canvas, Offset(x, y));
    }

    drawText('Pamekasan Kota', 25, 25, fontSize: 10, bold: true, color: const Color(0xFF334155));
    drawText('Arek Lancor', size.width * 0.35, size.height * 0.52, fontSize: 12, bold: true, color: const Color(0xFF0F172A));
    drawText('Masjid Asy-Syuhada', size.width * 0.33, 26);
    drawText('Jl. Trunojoyo', 45, size.height * 0.63);
    drawText('RSUD Smart Pamekasan', 35, size.height * 0.82);
    drawText('Jl. Jokotole', size.width * 0.68, size.height * 0.45);
    drawText('Gladak Anyar', size.width * 0.68, size.height * 0.72);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
