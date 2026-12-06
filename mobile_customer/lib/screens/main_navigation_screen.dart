import 'package:flutter/material.dart';
import 'home_screen.dart';
import 'nearby_radar_screen.dart';
import 'live_tracking_screen.dart';
import 'mechanic_mode_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  final int initialTab;

  const MainNavigationScreen({super.key, this.initialTab = 1}); // Default to Cari Bengkel / Radar Presisi

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  late int _currentIndex;
  String? _selectedServiceCode;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialTab;
  }

  void _onTabSelected(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> screens = [
      HomeScreen(
        onNavigateTab: _onTabSelected,
        onSelectService: (code) {
          setState(() {
            _selectedServiceCode = code;
          });
        },
      ),
      NearbyRadarScreen(
        onNavigateTab: _onTabSelected,
        initialServiceCode: _selectedServiceCode,
      ),
      LiveTrackingScreen(
        onNavigateTab: _onTabSelected,
      ),
      MechanicModeScreen(
        onNavigateTab: _onTabSelected,
      ),
    ];

    // Responsive container: On desktop web, present like sleek modern mobile device mockup
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      body: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 440),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFF334155), width: 4),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.5),
                blurRadius: 36,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Scaffold(
              backgroundColor: const Color(0xFFF8FAFC),
              body: Column(
                children: [
                  // Phone Status Bar: 09:41 + Wifi + Battery matching mockup
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                    color: Colors.white,
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '09:41',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.signal_cellular_4_bar_rounded, size: 13, color: Color(0xFF0F172A)),
                            SizedBox(width: 4),
                            Icon(Icons.wifi_rounded, size: 13, color: Color(0xFF0F172A)),
                            SizedBox(width: 4),
                            Icon(Icons.battery_full_rounded, size: 15, color: Color(0xFF0F172A)),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Screen Content
                  Expanded(
                    child: IndexedStack(
                      index: _currentIndex,
                      children: screens,
                    ),
                  ),
                ],
              ),
              bottomNavigationBar: _buildBottomNav(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: const Border(top: BorderSide(color: Color(0xFFE2E8F0), width: 1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(0, Icons.home_outlined, 'Beranda'),
              _buildNavItem(1, Icons.near_me_outlined, 'Cari Bengkel'),
              _buildNavItem(2, Icons.manage_search_rounded, 'Order Aktif', hasDot: true),
              _buildNavItem(3, Icons.person_outline_rounded, 'Mode Montir'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label, {bool hasDot = false}) {
    final isSelected = _currentIndex == index;
    final color = isSelected ? const Color(0xFFC2410C) : const Color(0xFF94A3B8);

    return InkWell(
      onTap: () => _onTabSelected(index),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: isSelected
              ? Border.all(color: const Color(0xFFC2410C).withValues(alpha: 0.3), width: 1)
              : null,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(icon, color: color, size: 20),
                if (hasDot)
                  Positioned(
                    right: -3,
                    top: -2,
                    child: Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: Color(0xFFC2410C),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 9.5,
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
