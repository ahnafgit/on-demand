import http from 'http';
import dotenv from 'dotenv';
import { Server as SocketIOServer } from 'socket.io';
import app from './app';

dotenv.config();

const PORT = process.env.PORT || 5000;
const server = http.createServer(app);

// Inisialisasi Socket.io untuk Komunikasi Realtime (Live Tracking)
export const io = new SocketIOServer(server, {
  cors: {
    origin: '*',
    methods: ['GET', 'POST', 'PATCH'],
  },
});

io.on('connection', (socket) => {
  console.log(`[Socket.io] Klien terhubung: ${socket.id}`);

  // Mekanik mengirim update koordinat GPS secara realtime
  socket.on('mechanic:update_location', (data: { mechanicId: string; latitude: number; longitude: number }) => {
    // Broadcast ke room order terkait atau ke seluruh listener
    socket.broadcast.emit('mechanic:location_changed', data);
  });

  // Pelanggan atau Mekanik bergabung ke room pesanan spesifik
  socket.on('order:join_room', (orderId: string) => {
    socket.join(`order_${orderId}`);
    console.log(`[Socket.io] Klien ${socket.id} bergabung ke room order_${orderId}`);
  });

  // Kirim update status order ke room
  socket.on('order:status_update', (data: { orderId: string; status: string; latitude?: number; longitude?: number }) => {
    io.to(`order_${data.orderId}`).emit('order:status_changed', data);
  });

  socket.on('disconnect', () => {
    console.log(`[Socket.io] Klien terputus: ${socket.id}`);
  });
});

server.listen(PORT, () => {
  console.log('================================================================');
  console.log(`🚀 Server Backend On-Demand Bengkel Berjalan Berhasil Aktif!`);
  console.log(`📍 URL Local: http://localhost:${PORT}`);
  console.log(`📡 Algoritma Haversine Formula Siap Digunakan`);
  console.log(`⚡ WebSocket / Socket.io Aktif`);
  console.log('================================================================');
});
