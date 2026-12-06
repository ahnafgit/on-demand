import { Request, Response } from 'express';
import prisma from '../../prisma/client';
import { AuthRequest } from '../auth/auth.controller';
import { HaversineService } from '../haversine/haversine.service';

export class OrdersController {
  /**
   * Buat Pesanan Darurat Baru
   * POST /api/v1/orders/request
   */
  public static async createOrder(req: AuthRequest, res: Response) {
    try {
      const customerId = req.user?.id;
      if (!customerId) {
        return res.status(401).json({ success: false, message: 'Tidak terotentikasi.' });
      }

      const {
        mechanicId,
        serviceId,
        pickupLat,
        pickupLng,
        pickupAddress,
        vehicleType,
        vehicleBrand,
        vehiclePlate,
        issueDescription,
      } = req.body;

      if (!mechanicId || !serviceId || pickupLat === undefined || pickupLng === undefined || !pickupAddress) {
        return res.status(400).json({
          success: false,
          message: 'Parameter mechanicId, serviceId, pickupLat, pickupLng, dan pickupAddress wajib diisi.',
        });
      }

      const mechanic = await prisma.mechanicProfile.findUnique({
        where: { id: mechanicId },
      });

      if (!mechanic) {
        return res.status(404).json({ success: false, message: 'Data bengkel/mekanik tidak ditemukan.' });
      }

      const service = await prisma.serviceCategory.findUnique({
        where: { id: serviceId },
      });

      if (!service) {
        return res.status(404).json({ success: false, message: 'Kategori layanan tidak ditemukan.' });
      }

      // Hitung jarak Haversine antara lokasi pelanggan dan pangkalan mekanik
      const distanceKm = HaversineService.calculateDistance(
        parseFloat(pickupLat),
        parseFloat(pickupLng),
        mechanic.latitude,
        mechanic.longitude
      );

      // Tarif biaya = Harga dasar layanan + tarif jarak (misal Rp 2.500 per km)
      const DISTANCE_RATE_PER_KM = 2500;
      const distanceCost = Math.round(distanceKm * DISTANCE_RATE_PER_KM);
      const totalCost = service.basePrice + distanceCost;

      const orderNumber = `ORD-${Date.now().toString().slice(-6)}-${Math.floor(Math.random() * 900 + 100)}`;

      const order = await prisma.order.create({
        data: {
          orderNumber,
          customerId,
          mechanicId,
          serviceId,
          pickupLat: parseFloat(pickupLat),
          pickupLng: parseFloat(pickupLng),
          pickupAddress,
          vehicleType: vehicleType || 'MOTOR',
          vehicleBrand: vehicleBrand || null,
          vehiclePlate: vehiclePlate || null,
          issueDescription: issueDescription || null,
          calculatedDistanceKm: distanceKm,
          servicePrice: service.basePrice,
          totalCost: totalCost,
          status: 'PENDING',
        },
        include: {
          customer: { select: { name: true, phone: true } },
          mechanic: { select: { shopName: true, address: true, rating: true, user: { select: { name: true, phone: true } } } },
          service: true,
        },
      });

      return res.status(201).json({
        success: true,
        message: 'Pesanan darurat berhasil dibuat. Menunggu konfirmasi mekanik.',
        data: order,
      });
    } catch (error: any) {
      return res.status(500).json({
        success: false,
        message: error.message || 'Gagal membuat pesanan.',
      });
    }
  }

  /**
   * Detail Pesanan
   * GET /api/v1/orders/:id
   */
  public static async getById(req: Request, res: Response) {
    try {
      const { id } = req.params;
      const order = await prisma.order.findUnique({
        where: { id },
        include: {
          customer: { select: { id: true, name: true, phone: true } },
          mechanic: { select: { id: true, shopName: true, address: true, latitude: true, longitude: true, rating: true, user: { select: { name: true, phone: true } } } },
          service: true,
          review: true,
        },
      });

      if (!order) {
        return res.status(404).json({ success: false, message: 'Pesanan tidak ditemukan.' });
      }

      return res.status(200).json({
        success: true,
        data: order,
      });
    } catch (error: any) {
      return res.status(500).json({ success: false, message: error.message });
    }
  }

  /**
   * Riwayat Pesanan Pengguna / Mekanik
   * GET /api/v1/orders
   */
  public static async getMyOrders(req: AuthRequest, res: Response) {
    try {
      const userId = req.user?.id;
      const role = req.user?.role;

      let whereClause: any = {};
      if (role === 'CUSTOMER') {
        whereClause.customerId = userId;
      } else if (role === 'MECHANIC') {
        const profile = await prisma.mechanicProfile.findUnique({ where: { userId } });
        if (profile) {
          whereClause.mechanicId = profile.id;
        }
      }

      const orders = await prisma.order.findMany({
        where: whereClause,
        orderBy: { createdAt: 'desc' },
        include: {
          service: true,
          mechanic: { select: { shopName: true, rating: true } },
          customer: { select: { name: true, phone: true } },
        },
      });

      return res.status(200).json({
        success: true,
        data: orders,
      });
    } catch (error: any) {
      return res.status(500).json({ success: false, message: error.message });
    }
  }

  /**
   * Mekanik Menerima Pesanan
   * PATCH /api/v1/orders/:id/accept
   */
  public static async acceptOrder(req: AuthRequest, res: Response) {
    try {
      const { id } = req.params;
      const order = await prisma.order.findUnique({ where: { id } });

      if (!order) {
        return res.status(404).json({ success: false, message: 'Pesanan tidak ditemukan.' });
      }

      if (order.status !== 'PENDING') {
        return res.status(400).json({ success: false, message: `Pesanan sudah dalam status ${order.status}.` });
      }

      const updated = await prisma.order.update({
        where: { id },
        data: { status: 'ACCEPTED' },
      });

      // Update status mekanik menjadi BUSY
      if (order.mechanicId) {
        await prisma.mechanicProfile.update({
          where: { id: order.mechanicId },
          data: { status: 'BUSY' },
        });
      }

      return res.status(200).json({
        success: true,
        message: 'Pesanan berhasil diterima.',
        data: updated,
      });
    } catch (error: any) {
      return res.status(500).json({ success: false, message: error.message });
    }
  }

  /**
   * Perbarui Status Pengerjaan (ON_THE_WAY, WORKING, COMPLETED, CANCELLED)
   * PATCH /api/v1/orders/:id/status
   */
  public static async updateStatus(req: AuthRequest, res: Response) {
    try {
      const { id } = req.params;
      const { status, sparepartPrice } = req.body;

      const validStatuses = ['ON_THE_WAY', 'WORKING', 'COMPLETED', 'CANCELLED'];
      if (!validStatuses.includes(status)) {
        return res.status(400).json({ success: false, message: `Status tidak valid. Pilihan: ${validStatuses.join(', ')}` });
      }

      const currentOrder = await prisma.order.findUnique({ where: { id } });
      if (!currentOrder) {
        return res.status(404).json({ success: false, message: 'Pesanan tidak ditemukan.' });
      }

      const updateData: any = { status };

      if (status === 'COMPLETED') {
        const addedSparepart = sparepartPrice ? parseFloat(sparepartPrice) : 0;
        updateData.sparepartPrice = addedSparepart;
        updateData.totalCost = currentOrder.totalCost + addedSparepart;

        // Kembalikan status mekanik menjadi ONLINE dan tambah total order
        if (currentOrder.mechanicId) {
          await prisma.mechanicProfile.update({
            where: { id: currentOrder.mechanicId },
            data: {
              status: 'ONLINE',
              totalOrders: { increment: 1 },
            },
          });
        }
      }

      if (status === 'CANCELLED' && currentOrder.mechanicId) {
        await prisma.mechanicProfile.update({
          where: { id: currentOrder.mechanicId },
          data: { status: 'ONLINE' },
        });
      }

      const updated = await prisma.order.update({
        where: { id },
        data: updateData,
      });

      return res.status(200).json({
        success: true,
        message: `Status pesanan berhasil diubah menjadi ${status}.`,
        data: updated,
      });
    } catch (error: any) {
      return res.status(500).json({ success: false, message: error.message });
    }
  }

  /**
   * Beri Rating & Review
   * POST /api/v1/orders/:id/review
   */
  public static async submitReview(req: AuthRequest, res: Response) {
    try {
      const { id } = req.params;
      const { rating, comment } = req.body;

      if (!rating || rating < 1 || rating > 5) {
        return res.status(400).json({ success: false, message: 'Rating harus berupa angka 1 sampai 5.' });
      }

      const order = await prisma.order.findUnique({ where: { id } });
      if (!order) {
        return res.status(404).json({ success: false, message: 'Pesanan tidak ditemukan.' });
      }

      const review = await prisma.review.create({
        data: {
          orderId: id,
          rating: parseInt(rating),
          comment: comment || null,
        },
      });

      // Perbarui rata-rata rating mekanik
      if (order.mechanicId) {
        const allReviews = await prisma.review.findMany({
          where: { order: { mechanicId: order.mechanicId } },
        });
        const avg = allReviews.reduce((sum, r) => sum + r.rating, 0) / allReviews.length;
        await prisma.mechanicProfile.update({
          where: { id: order.mechanicId },
          data: { rating: Math.round(avg * 10) / 10 },
        });
      }

      return res.status(201).json({
        success: true,
        message: 'Ulasan berhasil disimpan.',
        data: review,
      });
    } catch (error: any) {
      return res.status(500).json({ success: false, message: error.message });
    }
  }
}
