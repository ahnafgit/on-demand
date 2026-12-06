import { Request, Response } from 'express';
import prisma from '../../prisma/client';
import { HaversineService } from '../haversine/haversine.service';
import { AuthRequest } from '../auth/auth.controller';

export class MechanicsController {
  /**
   * Endpoint Utama: Pencarian Mekanik Terdekat Berdasarkan Algoritma Haversine
   * GET /api/v1/mechanics/nearby?lat=-6.175392&lng=106.827153&radius=10
   */
  public static async getNearby(req: Request, res: Response) {
    try {
      const latStr = req.query.lat as string;
      const lngStr = req.query.lng as string;
      const radiusStr = (req.query.radius as string) || '10.0';

      if (!latStr || !lngStr) {
        return res.status(400).json({
          success: false,
          message: 'Parameter lat (latitude) dan lng (longitude) wajib disertakan.',
        });
      }

      const userLat = parseFloat(latStr);
      const userLng = parseFloat(lngStr);
      const maxRadius = parseFloat(radiusStr);

      if (isNaN(userLat) || isNaN(userLng) || isNaN(maxRadius)) {
        return res.status(400).json({
          success: false,
          message: 'Format koordinat atau radius tidak valid (harus angka floating point).',
        });
      }

      // Ambil daftar seluruh mitra mekanik yang berstatus ONLINE
      const onlineMechanics = await prisma.mechanicProfile.findMany({
        where: {
          status: 'ONLINE',
        },
        include: {
          user: {
            select: {
              name: true,
              phone: true,
              email: true,
            },
          },
        },
      });

      // Format data untuk input algoritma Haversine
      const candidates = onlineMechanics.map((m) => ({
        ...m,
        latitude: m.latitude,
        longitude: m.longitude,
      }));

      // Eksekusi komputasi Haversine Formula (filter radius & sorting ascending)
      const nearbyResults = HaversineService.findNearby(
        { latitude: userLat, longitude: userLng },
        candidates,
        maxRadius
      );

      return res.status(200).json({
        success: true,
        message: `Ditemukan ${nearbyResults.length} mekanik dalam radius ${maxRadius} km.`,
        meta: {
          userCoordinates: { latitude: userLat, longitude: userLng },
          maxRadiusKm: maxRadius,
          totalFound: nearbyResults.length,
          algorithm: 'Haversine Formula (Great-Circle Distance)',
        },
        data: nearbyResults.map((result) => ({
          mechanicId: result.item.id,
          userId: result.item.userId,
          mechanicName: result.item.user.name,
          shopName: result.item.shopName,
          phone: result.item.user.phone,
          address: result.item.address,
          coordinates: {
            latitude: result.item.latitude,
            longitude: result.item.longitude,
          },
          status: result.item.status,
          rating: result.item.rating,
          totalOrders: result.item.totalOrders,
          distanceKm: result.distanceKm,
          estimatedArrivalMinutes: result.estimatedArrivalMinutes,
        })),
      });
    } catch (error: any) {
      return res.status(500).json({
        success: false,
        message: error.message || 'Terjadi kesalahan saat memproses komputasi jarak.',
      });
    }
  }

  /**
   * Mengambil semua daftar mekanik (untuk dashboard admin / inspeksi)
   * GET /api/v1/mechanics
   */
  public static async getAll(req: Request, res: Response) {
    try {
      const mechanics = await prisma.mechanicProfile.findMany({
        include: {
          user: {
            select: {
              name: true,
              phone: true,
              email: true,
            },
          },
        },
      });

      return res.status(200).json({
        success: true,
        data: mechanics,
      });
    } catch (error: any) {
      return res.status(500).json({
        success: false,
        message: error.message,
      });
    }
  }

  /**
   * Update Lokasi Terkini Mekanik
   * PATCH /api/v1/mechanics/location
   */
  public static async updateLocation(req: AuthRequest, res: Response) {
    try {
      const userId = req.user?.id;
      const { latitude, longitude } = req.body;

      if (latitude === undefined || longitude === undefined) {
        return res.status(400).json({
          success: false,
          message: 'Latitude dan longitude wajib diisi.',
        });
      }

      const updated = await prisma.mechanicProfile.update({
        where: { userId },
        data: {
          latitude: parseFloat(latitude),
          longitude: parseFloat(longitude),
        },
      });

      return res.status(200).json({
        success: true,
        message: 'Lokasi mekanik berhasil diperbarui.',
        data: updated,
      });
    } catch (error: any) {
      return res.status(400).json({
        success: false,
        message: error.message || 'Gagal memperbarui lokasi.',
      });
    }
  }

  /**
   * Toggle status Online / Offline mekanik
   * PATCH /api/v1/mechanics/toggle-status
   */
  public static async toggleStatus(req: AuthRequest, res: Response) {
    try {
      const userId = req.user?.id;
      const { status } = req.body; // "ONLINE" atau "OFFLINE"

      if (!status || !['ONLINE', 'OFFLINE', 'BUSY'].includes(status)) {
        return res.status(400).json({
          success: false,
          message: 'Status harus bernilai ONLINE, OFFLINE, atau BUSY.',
        });
      }

      const updated = await prisma.mechanicProfile.update({
        where: { userId },
        data: { status },
      });

      return res.status(200).json({
        success: true,
        message: `Status mekanik diubah menjadi ${status}.`,
        data: updated,
      });
    } catch (error: any) {
      return res.status(400).json({
        success: false,
        message: error.message || 'Gagal mengubah status.',
      });
    }
  }
}
