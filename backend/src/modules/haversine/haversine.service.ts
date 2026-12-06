/**
 * ============================================================================
 * MODUL ALGORITMA HAVERSINE FORMULA
 * ============================================================================
 * Menghitung jarak lingkaran besar (Great-Circle Distance) antara dua titik
 * koordinat pada permukaan bola bumi (latitude dan longitude).
 * 
 * Formula Matematis:
 *   Δφ = φ2 - φ1   (selisih latitude dalam radian)
 *   Δλ = λ2 - λ1   (selisih longitude dalam radian)
 *   a = sin²(Δφ/2) + cos(φ1) * cos(φ2) * sin²(Δλ/2)
 *   c = 2 * atan2(√a, √(1-a))
 *   d = R * c
 *
 * Di mana:
 *   R = Radius rata-rata bumi (6371 km)
 *   φ = Latitude (derajat ke radian)
 *   λ = Longitude (derajat ke radian)
 */

export interface Coordinate {
  latitude: number;
  longitude: number;
}

export interface NearbyResult<T> {
  item: T;
  distanceKm: number;
  estimatedArrivalMinutes: number;
}

export class HaversineService {
  public static readonly DEFAULT_EARTH_RADIUS_KM = 6371.0;
  public static readonly DEFAULT_CITY_SPEED_KMH = 30.0; // Kecepatan rata-rata motor/mobil di area perkotaan

  /**
   * Mengubah sudut dari derajat ke radian
   */
  public static toRadians(degrees: number): number {
    return (degrees * Math.PI) / 180.0;
  }

  /**
   * Mengubah sudut dari radian ke derajat
   */
  public static toDegrees(radians: number): number {
    return (radians * 180.0) / Math.PI;
  }

  /**
   * Menghitung jarak garis lurus (great-circle distance) dalam satuan Kilometer (km)
   * @param lat1 Latitude titik asal
   * @param lon1 Longitude titik asal
   * @param lat2 Latitude titik tujuan
   * @param lon2 Longitude titik tujuan
   * @param earthRadiusKm Radius bumi (default: 6371 km)
   * @returns Jarak dalam kilometer (presisi desimal)
   */
  public static calculateDistance(
    lat1: number,
    lon1: number,
    lat2: number,
    lon2: number,
    earthRadiusKm: number = this.DEFAULT_EARTH_RADIUS_KM
  ): number {
    // Validasi input koordinat
    if (lat1 < -90 || lat1 > 90 || lat2 < -90 || lat2 > 90) {
      throw new Error(`Latitude harus berada di rentang [-90, 90]. Diberikan: lat1=${lat1}, lat2=${lat2}`);
    }
    if (lon1 < -180 || lon1 > 180 || lon2 < -180 || lon2 > 180) {
      throw new Error(`Longitude harus berada di rentang [-180, 180]. Diberikan: lon1=${lon1}, lon2=${lon2}`);
    }

    // Jika kedua koordinat identik, jarak adalah 0
    if (lat1 === lat2 && lon1 === lon2) {
      return 0.0;
    }

    // 1. Konversi koordinat dari derajat ke radian
    const phi1 = this.toRadians(lat1);
    const phi2 = this.toRadians(lat2);
    const deltaPhi = this.toRadians(lat2 - lat1);
    const deltaLambda = this.toRadians(lon2 - lon1);

    // 2. Hitung nilai parameter a (Haversine dari selisih sudut pusat)
    const sinHalfDeltaPhi = Math.sin(deltaPhi / 2.0);
    const sinHalfDeltaLambda = Math.sin(deltaLambda / 2.0);

    const a =
      sinHalfDeltaPhi * sinHalfDeltaPhi +
      Math.cos(phi1) * Math.cos(phi2) * sinHalfDeltaLambda * sinHalfDeltaLambda;

    // 3. Batasi nilai a agar berada dalam batas numerik [0, 1] untuk mencegah error pembulatan floating point
    const clampedA = Math.min(Math.max(a, 0.0), 1.0);

    // 4. Hitung jarak sudut pusat c (dalam radian)
    const c = 2.0 * Math.atan2(Math.sqrt(clampedA), Math.sqrt(1.0 - clampedA));

    // 5. Kalikan dengan radius bola bumi untuk mendapatkan jarak fisik (km)
    const distanceKm = earthRadiusKm * c;

    // Dibulatkan ke 2 angka desimal untuk keterbacaan (misal 3.45 km)
    return Math.round(distanceKm * 100.0) / 100.0;
  }

  /**
   * Menghitung estimasi waktu tempuh (Estimated Time of Arrival - ETA) dalam satuan Menit
   * @param distanceKm Jarak dalam kilometer
   * @param averageSpeedKmh Kecepatan rata-rata kendaraan (km/jam)
   * @param bufferMinutes Waktu persiapan/buffer penjemputan (default 3 menit)
   */
  public static calculateEstimatedMinutes(
    distanceKm: number,
    averageSpeedKmh: number = this.DEFAULT_CITY_SPEED_KMH,
    bufferMinutes: number = 3
  ): number {
    if (distanceKm <= 0) return 0;
    const travelTimeHours = distanceKm / averageSpeedKmh;
    const travelTimeMinutes = travelTimeHours * 60;
    return Math.ceil(travelTimeMinutes + bufferMinutes);
  }

  /**
   * Filter dan urutkan kandidat mekanik/bengkel berdasarkan radius terdekat (Ascending)
   * @param userCoord Koordinat titik darurat pengguna
   * @param candidates Daftar mekanik dengan properti latitude dan longitude
   * @param maxRadiusKm Radius pencarian maksimal (km)
   * @returns Daftar mekanik dalam radius terurut dari terdekat
   */
  public static findNearby<T extends Coordinate>(
    userCoord: Coordinate,
    candidates: T[],
    maxRadiusKm: number = 10.0
  ): NearbyResult<T>[] {
    const results: NearbyResult<T>[] = [];

    for (const candidate of candidates) {
      const distance = this.calculateDistance(
        userCoord.latitude,
        userCoord.longitude,
        candidate.latitude,
        candidate.longitude
      );

      // Filter berdasarkan radius maksimal
      if (distance <= maxRadiusKm) {
        results.push({
          item: candidate,
          distanceKm: distance,
          estimatedArrivalMinutes: this.calculateEstimatedMinutes(distance),
        });
      }
    }

    // Urutkan (Sorting ASC) berdasarkan jarak terkecil
    results.sort((a, b) => a.distanceKm - b.distanceKm);

    return results;
  }
}
