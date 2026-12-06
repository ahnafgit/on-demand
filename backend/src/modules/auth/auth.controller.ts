import { Request, Response, NextFunction } from 'express';
import { AuthService } from './auth.service';

export interface AuthRequest extends Request {
  user?: {
    id: string;
    email: string;
    role: string;
  };
}

export function authMiddleware(req: AuthRequest, res: Response, next: NextFunction) {
  const authHeader = req.headers.authorization;
  if (!authHeader || !authHeader.startsWith('Bearer ')) {
    return res.status(401).json({
      success: false,
      message: 'Akses ditolak. Token autentikasi tidak ditemukan.',
    });
  }

  const token = authHeader.split(' ')[1];
  try {
    const decoded = AuthService.verifyToken(token);
    req.user = decoded;
    next();
  } catch (error) {
    return res.status(401).json({
      success: false,
      message: 'Token tidak valid atau telah kedaluwarsa.',
    });
  }
}

export class AuthController {
  public static async register(req: Request, res: Response) {
    try {
      const { name, email, phone, password, role, shopName, address, latitude, longitude } = req.body;
      if (!name || !email || !phone || !password) {
        return res.status(400).json({
          success: false,
          message: 'Nama, email, no_hp, dan password wajib diisi.',
        });
      }

      const result = await AuthService.register({
        name,
        email,
        phone,
        password,
        role,
        shopName,
        address,
        latitude: latitude ? parseFloat(latitude) : undefined,
        longitude: longitude ? parseFloat(longitude) : undefined,
      });

      return res.status(201).json({
        success: true,
        message: 'Registrasi berhasil.',
        data: result,
      });
    } catch (error: any) {
      return res.status(400).json({
        success: false,
        message: error.message || 'Gagal melakukan registrasi.',
      });
    }
  }

  public static async login(req: Request, res: Response) {
    try {
      const { emailOrPhone, password } = req.body;
      if (!emailOrPhone || !password) {
        return res.status(400).json({
          success: false,
          message: 'Email/no_hp dan password wajib diisi.',
        });
      }

      const result = await AuthService.login(emailOrPhone, password);
      return res.status(200).json({
        success: true,
        message: 'Login berhasil.',
        data: result,
      });
    } catch (error: any) {
      return res.status(401).json({
        success: false,
        message: error.message || 'Login gagal.',
      });
    }
  }

  public static async getProfile(req: AuthRequest, res: Response) {
    return res.status(200).json({
      success: true,
      data: req.user,
    });
  }
}
