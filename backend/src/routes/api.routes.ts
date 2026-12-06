import { Router } from 'express';
import { AuthController, authMiddleware } from '../modules/auth/auth.controller';
import { MechanicsController } from '../modules/mechanics/mechanics.controller';
import { ServicesController } from '../modules/services/services.controller';
import { OrdersController } from '../modules/orders/orders.controller';

const router = Router();

// ==========================================
// 1. MODUL AUTENTIKASI
// ==========================================
router.post('/auth/register', AuthController.register);
router.post('/auth/login', AuthController.login);
router.get('/auth/profile', authMiddleware, AuthController.getProfile);

// ==========================================
// 2. MODUL KATALOG LAYANAN DARURAT
// ==========================================
router.get('/services', ServicesController.getAll);

// ==========================================
// 3. MODUL MEKANIK & ALGORITMA HAVERSINE
// ==========================================
// Endpoint Utama: Pencarian terdekat via Haversine
router.get('/mechanics/nearby', MechanicsController.getNearby);
// List semua mekanik
router.get('/mechanics', MechanicsController.getAll);
// Update lokasi live & status online mekanik (Wajib Auth)
router.patch('/mechanics/location', authMiddleware, MechanicsController.updateLocation);
router.patch('/mechanics/toggle-status', authMiddleware, MechanicsController.toggleStatus);

// ==========================================
// 4. MODUL TRANSAKSI ORDER DARURAT
// ==========================================
// Buat pesanan baru
router.post('/orders/request', authMiddleware, OrdersController.createOrder);
// Ambil riwayat pesanan
router.get('/orders', authMiddleware, OrdersController.getMyOrders);
// Detail pesanan
router.get('/orders/:id', OrdersController.getById);
// Konfirmasi penerimaan pesanan oleh mekanik
router.patch('/orders/:id/accept', authMiddleware, OrdersController.acceptOrder);
// Update progres status pengerjaan (ON_THE_WAY, WORKING, COMPLETED)
router.patch('/orders/:id/status', authMiddleware, OrdersController.updateStatus);
// Kirim rating dan ulasan setelah perbaikan selesai
router.post('/orders/:id/review', authMiddleware, OrdersController.submitReview);

export default router;
