import { HaversineService } from '../haversine.service';

describe('HaversineService Unit Tests', () => {
  // Koordinat benchmark nyata (DKI Jakarta)
  const MONAS = { latitude: -6.175392, longitude: 106.827153 };
  const BUNDARAN_HI = { latitude: -6.195, longitude: 106.823 };
  const GBK_SENAYAN = { latitude: -6.218335, longitude: 106.802216 };
  const BANDUNG_KOTA = { latitude: -6.917464, longitude: 107.619123 };

  describe('calculateDistance', () => {
    test('harus mengembalikan 0.0 jika titik asal dan tujuan identik', () => {
      const distance = HaversineService.calculateDistance(
        MONAS.latitude,
        MONAS.longitude,
        MONAS.latitude,
        MONAS.longitude
      );
      expect(distance).toBe(0.0);
    });

    test('harus menghitung jarak Monas ke Bundaran HI secara akurat (~2.2 km garis lurus)', () => {
      const distance = HaversineService.calculateDistance(
        MONAS.latitude,
        MONAS.longitude,
        BUNDARAN_HI.latitude,
        BUNDARAN_HI.longitude
      );
      // Validasi jarak berada di rentang 2.15 km - 2.30 km
      expect(distance).toBeGreaterThanOrEqual(2.15);
      expect(distance).toBeLessThanOrEqual(2.3);
    });

    test('harus menghitung jarak Monas ke GBK Senayan secara akurat (~5.4 - 5.6 km)', () => {
      const distance = HaversineService.calculateDistance(
        MONAS.latitude,
        MONAS.longitude,
        GBK_SENAYAN.latitude,
        GBK_SENAYAN.longitude
      );
      expect(distance).toBeGreaterThanOrEqual(5.3);
      expect(distance).toBeLessThanOrEqual(5.7);
    });

    test('harus menghitung jarak antar kota (Jakarta ke Bandung) ~115 - 125 km garis lurus', () => {
      const distance = HaversineService.calculateDistance(
        MONAS.latitude,
        MONAS.longitude,
        BANDUNG_KOTA.latitude,
        BANDUNG_KOTA.longitude
      );
      expect(distance).toBeGreaterThanOrEqual(115.0);
      expect(distance).toBeLessThanOrEqual(125.0);
    });

    test('harus melempar error jika nilai latitude tidak valid (< -90 atau > 90)', () => {
      expect(() => {
        HaversineService.calculateDistance(95.0, 106.8, -6.1, 106.8);
      }).toThrow('Latitude harus berada di rentang [-90, 90]');
    });

    test('harus melempar error jika nilai longitude tidak valid (< -180 atau > 180)', () => {
      expect(() => {
        HaversineService.calculateDistance(-6.1, 185.0, -6.2, 106.8);
      }).toThrow('Longitude harus berada di rentang [-180, 180]');
    });
  });

  describe('findNearby', () => {
    const mechanics = [
      { id: 'bengkel-1', name: 'Bengkel Bundaran HI', latitude: -6.195, longitude: 106.823 }, // ~2.2 km
      { id: 'bengkel-2', name: 'Bengkel Senayan', latitude: -6.218335, longitude: 106.802216 }, // ~5.5 km
      { id: 'bengkel-3', name: 'Bengkel Bandung', latitude: -6.917464, longitude: 107.619123 }, // ~120 km (jauh)
    ];

    test('harus memfilter mekanik di luar radius dan mengurutkan dari yang terdekat', () => {
      const maxRadius = 10.0; // km
      const nearby = HaversineService.findNearby(MONAS, mechanics, maxRadius);

      // Bengkel Bandung harus tereliminasi karena > 10 km
      expect(nearby.length).toBe(2);

      // Posisi pertama harus yang terdekat (Bengkel Bundaran HI)
      expect(nearby[0].item.id).toBe('bengkel-1');
      expect(nearby[0].distanceKm).toBeLessThan(nearby[1].distanceKm);

      // Posisi kedua adalah Bengkel Senayan
      expect(nearby[1].item.id).toBe('bengkel-2');
    });

    test('harus mengembalikan array kosong jika tidak ada mekanik dalam radius yang ditentukan', () => {
      const verySmallRadius = 0.5; // 500 meter
      const nearby = HaversineService.findNearby(MONAS, mechanics, verySmallRadius);
      expect(nearby).toEqual([]);
    });
  });

  describe('calculateEstimatedMinutes', () => {
    test('harus menghitung estimasi menit secara proporsional dengan kecepatan rata-rata kota', () => {
      const distance = 5.0; // km
      // Jarak 5 km dengan kecepatan 30 km/jam butuh 10 menit + buffer 3 menit = 13 menit
      const minutes = HaversineService.calculateEstimatedMinutes(distance, 30, 3);
      expect(minutes).toBe(13);
    });
  });
});
