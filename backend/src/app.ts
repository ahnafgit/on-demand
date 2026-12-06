import express, { Request, Response, NextFunction } from 'express';
import cors from 'cors';
import path from 'path';
import fs from 'fs';
import apiRoutes from './routes/api.routes';

// Middlewares & Static Hosting for Flutter Web
const app = express();

// Middlewares
app.use(cors());
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// 1. Mount API v1 Routes
app.use('/api/v1', apiRoutes);

// 2. Health Check API info
app.get('/api/health', (req: Request, res: Response) => {
  res.status(200).json({
    name: 'On-Demand Jasa Bengkel Berjalan API',
    version: '1.0.0',
    status: 'ACTIVE',
    algorithm: 'Haversine Formula (Great-Circle Distance)',
    endpoints: {
      authRegister: 'POST /api/v1/auth/register',
      authLogin: 'POST /api/v1/auth/login',
      services: 'GET /api/v1/services',
      nearbyMechanics: 'GET /api/v1/mechanics/nearby?lat={user_lat}&lng={user_lng}&radius={max_km}',
      allMechanics: 'GET /api/v1/mechanics',
      createOrder: 'POST /api/v1/orders/request',
      orderDetail: 'GET /api/v1/orders/:id',
    },
  });
});

// 3. Static Hosting untuk Flutter Web App
const webBuildPath = path.resolve(__dirname, '../../mobile_customer/build/web');
if (fs.existsSync(webBuildPath)) {
  console.log(`[Express] Hosting Flutter Web App aktif dari: ${webBuildPath}`);
  app.use(express.static(webBuildPath));

  // Fallback untuk SPA Flutter Web
  app.get('*', (req: Request, res: Response) => {
    if (!req.path.startsWith('/api')) {
      return res.sendFile(path.join(webBuildPath, 'index.html'));
    }
    return res.status(404).json({
      success: false,
      message: `Rute '${req.method} ${req.originalUrl}' tidak ditemukan.`,
    });
  });
} else {
  // Jika build/web belum di-compile
  app.get('/', (req: Request, res: Response) => {
    res.status(200).json({
      name: 'On-Demand Jasa Bengkel Berjalan API',
      version: '1.0.0',
      status: 'ACTIVE',
      algorithm: 'Haversine Formula',
      message: 'Jalankan flutter build web di mobile_customer untuk mengaktifkan Web App.',
    });
  });
}

// Global Error Handler
app.use((err: any, req: Request, res: Response, next: NextFunction) => {
  console.error('Unhandled Server Error:', err);
  res.status(500).json({
    success: false,
    message: 'Terjadi kesalahan internal pada server.',
    error: process.env.NODE_ENV === 'development' ? err.message : undefined,
  });
});

export default app;
