import bcrypt from 'bcryptjs';
import jwt from 'jsonwebtoken';
import prisma from '../../prisma/client';

export class AuthService {
  private static readonly JWT_SECRET = process.env.JWT_SECRET || 'supersecret_jwt_key_bengkel_berjalan_2026';
  private static readonly JWT_EXPIRES = '7d';

  public static async register(data: {
    name: string;
    email: string;
    phone: string;
    password: string;
    role?: string;
    shopName?: string;
    address?: string;
    latitude?: number;
    longitude?: number;
  }) {
    const existing = await prisma.user.findFirst({
      where: {
        OR: [{ email: data.email }, { phone: data.phone }],
      },
    });

    if (existing) {
      throw new Error('Email atau nomor HP sudah terdaftar.');
    }

    const hashedPassword = await bcrypt.hash(data.password, 10);
    const role = data.role?.toUpperCase() || 'CUSTOMER';

    const user = await prisma.user.create({
      data: {
        name: data.name,
        email: data.email,
        phone: data.phone,
        password: hashedPassword,
        role: role,
        ...(role === 'MECHANIC'
          ? {
              mechanicProfile: {
                create: {
                  shopName: data.shopName || `Bengkel ${data.name}`,
                  address: data.address || 'Alamat Belum Diatur',
                  latitude: data.latitude || -6.2,
                  longitude: data.longitude || 106.81,
                  status: 'ONLINE',
                },
              },
            }
          : {}),
      },
      include: {
        mechanicProfile: true,
      },
    });

    const token = this.generateToken(user.id, user.email, user.role);

    return {
      user: {
        id: user.id,
        name: user.name,
        email: user.email,
        phone: user.phone,
        role: user.role,
        mechanicProfile: user.mechanicProfile,
      },
      token,
    };
  }

  public static async login(emailOrPhone: string, plainPass: string) {
    const user = await prisma.user.findFirst({
      where: {
        OR: [{ email: emailOrPhone }, { phone: emailOrPhone }],
      },
      include: {
        mechanicProfile: true,
      },
    });

    if (!user) {
      throw new Error('Akun tidak ditemukan. Periksa kembali email/nomor HP Anda.');
    }

    const isMatch = await bcrypt.compare(plainPass, user.password);
    if (!isMatch) {
      throw new Error('Password yang dimasukkan salah.');
    }

    const token = this.generateToken(user.id, user.email, user.role);

    return {
      user: {
        id: user.id,
        name: user.name,
        email: user.email,
        phone: user.phone,
        role: user.role,
        mechanicProfile: user.mechanicProfile,
      },
      token,
    };
  }

  public static generateToken(id: string, email: string, role: string): string {
    return jwt.sign({ id, email, role }, this.JWT_SECRET, {
      expiresIn: this.JWT_EXPIRES,
    });
  }

  public static verifyToken(token: string): { id: string; email: string; role: string } {
    return jwt.verify(token, this.JWT_SECRET) as { id: string; email: string; role: string };
  }
}
