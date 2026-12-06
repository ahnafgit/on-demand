import { Request, Response } from 'express';
import prisma from '../../prisma/client';

export class ServicesController {
  public static async getAll(req: Request, res: Response) {
    try {
      const services = await prisma.serviceCategory.findMany({
        orderBy: { basePrice: 'asc' },
      });

      return res.status(200).json({
        success: true,
        data: services,
      });
    } catch (error: any) {
      return res.status(500).json({
        success: false,
        message: error.message || 'Gagal mengambil katalog layanan.',
      });
    }
  }
}
