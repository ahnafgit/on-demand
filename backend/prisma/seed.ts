import { PrismaClient } from '@prisma/client';
import bcrypt from 'bcryptjs';

const prisma = new PrismaClient();

async function main() {
  console.log('--- Memulai Seeding Data Bengkel Berjalan ---');

  // 1. Bersihkan data lama jika ada
  await prisma.review.deleteMany();
  await prisma.order.deleteMany();
  await prisma.mechanicProfile.deleteMany();
  await prisma.user.deleteMany();
  await prisma.serviceCategory.deleteMany();

  console.log('✓ Membersihkan database lama selesai.');

  // 2. Buat Kategori Layanan Darurat
  const services = [
    {
      name: 'Tambal Ban & Isi Angin Darurat',
      code: 'TIRE',
      description: 'Penanganan ban bocor tubeless / ban dalam langsung di lokasi Anda.',
      basePrice: 35000,
      iconName: 'tire_repair',
    },
    {
      name: 'Jumper Aki / Servis Kelistrikan',
      code: 'BATTERY',
      description: 'Bantuan aki tekor/soak, jumper aki darurat, dan cek dinamo starter.',
      basePrice: 50000,
      iconName: 'battery_charging_full',
    },
    {
      name: 'Servis Mesin Mogok / Karburator / Injeksi',
      code: 'ENGINE',
      description: 'Diagnosis dan perbaikan mesin motor/mobil mogok mendadak di jalan.',
      basePrice: 75000,
      iconName: 'build',
    },
    {
      name: 'Ganti Oli & Busi Darurat',
      code: 'OIL',
      description: 'Penggantian oli mesin dan busi baru saat macet/kendala pelumasan.',
      basePrice: 45000,
      iconName: 'opacity',
    },
    {
      name: 'Jasa Angkut Derek / Towing Darurat',
      code: 'TOWING',
      description: 'Evakuasi motor atau mobil mogok menuju bengkel rekanan rujukan.',
      basePrice: 150000,
      iconName: 'local_shipping',
    },
  ];

  for (const s of services) {
    await prisma.serviceCategory.create({ data: s });
  }
  console.log(`✓ Berhasil membuat ${services.length} kategori layanan darurat.`);

  // 3. Buat Akun Customer Demo
  const defaultPassword = await bcrypt.hash('password123', 10);

  const customerUser = await prisma.user.create({
    data: {
      name: 'Ahnaf',
      email: 'customer@demo.com',
      phone: '081234567890',
      password: defaultPassword,
      role: 'CUSTOMER',
    },
  });
  console.log(`✓ Akun Pelanggan Demo dibuat: ${customerUser.name} (${customerUser.email})`);

  // 4. Buat Mitra Mekanik & Pangkalan Lokasi Nyata di Pamekasan, Jawa Timur
  const mechanicsData = [
    {
      name: 'Hasan Basri',
      email: 'hasan.montir@demo.com',
      phone: '081299990001',
      shopName: 'Bengkel Berjalan Arek Lancor Pamekasan',
      address: 'Jl. Jokotole No. 15, Barurambat Timur, Kec. Pamekasan',
      latitude: -7.1578,
      longitude: 113.4815,
      rating: 4.9,
      totalOrders: 42,
    },
    {
      name: 'Syaiful Bahri',
      email: 'syaiful.bengkel@demo.com',
      phone: '081299990002',
      shopName: 'Siaga Motor 24 Jam Trunojoyo',
      address: 'Jl. Trunojoyo No. 88, Parteker, Kec. Pamekasan',
      latitude: -7.1630,
      longitude: 113.4800,
      rating: 4.8,
      totalOrders: 35,
    },
    {
      name: 'Achmad Fauzi',
      email: 'fauzi.montir@demo.com',
      phone: '081299990003',
      shopName: 'Montir Keliling Gladak Anyar',
      address: 'Jl. Diponegoro No. 24, Gladak Anyar, Pamekasan',
      latitude: -7.1530,
      longitude: 113.4750,
      rating: 4.7,
      totalOrders: 28,
    },
    {
      name: 'Mohammad Rofi',
      email: 'rofi.pamekasan@demo.com',
      phone: '081299990004',
      shopName: 'Pamekasan Emergency Speed Service',
      address: 'Jl. Pintu Gerbang No. 12, Bugih, Kec. Pamekasan',
      latitude: -7.1480,
      longitude: 113.4720,
      rating: 5.0,
      totalOrders: 51,
    },
    {
      name: 'Fathur Rahman',
      email: 'fathur.tlanakan@demo.com',
      phone: '081299990005',
      shopName: 'Mitra Cepat Tlanakan Motor',
      address: 'Jl. Raya Tlanakan No. 45, Tlanakan, Kabupaten Pamekasan',
      latitude: -7.1850,
      longitude: 113.4750,
      rating: 4.6,
      totalOrders: 19,
    },
    {
      name: 'Zainal Arifin',
      email: 'zainal.larangan@demo.com',
      phone: '081299990006',
      shopName: 'Larangan Roadside Service Pamekasan',
      address: 'Jl. Raya Larangan No. 30, Larangan, Kabupaten Pamekasan',
      latitude: -7.1350,
      longitude: 113.5350,
      rating: 4.9,
      totalOrders: 64,
    },
  ];

  for (const m of mechanicsData) {
    const user = await prisma.user.create({
      data: {
        name: m.name,
        email: m.email,
        phone: m.phone,
        password: defaultPassword,
        role: 'MECHANIC',
        mechanicProfile: {
          create: {
            shopName: m.shopName,
            address: m.address,
            latitude: m.latitude,
            longitude: m.longitude,
            rating: m.rating,
            totalOrders: m.totalOrders,
            status: 'ONLINE',
          },
        },
      },
    });
    console.log(`✓ Mitra Mekanik dibuat: ${m.shopName} (${m.email})`);
  }

  console.log('--- Seeding Selesai Sukses! ---');
}

main()
  .catch((e) => {
    console.error('Error saat seeding database:', e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
