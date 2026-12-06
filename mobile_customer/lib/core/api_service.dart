import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'constants.dart';
import 'models.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  String _baseUrl = AppConstants.defaultBaseUrl;
  String? _token;
  UserModel? _currentUser;

  String get baseUrl => _baseUrl;
  UserModel? get currentUser => _currentUser;
  bool get isAuthenticated => _token != null;

  void setBaseUrl(String url) {
    _baseUrl = url;
  }

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('auth_token');
    final userJson = prefs.getString('user_data');
    if (userJson != null) {
      try {
        _currentUser = UserModel.fromJson(jsonDecode(userJson));
      } catch (_) {}
    }
    final customUrl = prefs.getString('custom_base_url');
    if (customUrl != null && customUrl.isNotEmpty) {
      _baseUrl = customUrl;
    }
  }

  Map<String, String> _headers({bool withAuth = true}) {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (withAuth && _token != null) {
      headers['Authorization'] = 'Bearer $_token';
    }
    return headers;
  }

  Future<UserModel> login(String emailOrPhone, String password) async {
    final res = await http.post(
      Uri.parse('$_baseUrl/auth/login'),
      headers: _headers(withAuth: false),
      body: jsonEncode({'emailOrPhone': emailOrPhone, 'password': password}),
    );

    final data = jsonDecode(res.body);
    if (res.statusCode == 200 && data['success'] == true) {
      _token = data['data']['token'];
      _currentUser = UserModel.fromJson(data['data']['user']);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token', _token!);
      await prefs.setString('user_data', jsonEncode(data['data']['user']));

      return _currentUser!;
    } else {
      throw Exception(data['message'] ?? 'Login gagal.');
    }
  }

  Future<UserModel> register(String name, String email, String phone, String password) async {
    final res = await http.post(
      Uri.parse('$_baseUrl/auth/register'),
      headers: _headers(withAuth: false),
      body: jsonEncode({
        'name': name,
        'email': email,
        'phone': phone,
        'password': password,
        'role': 'CUSTOMER',
      }),
    );

    final data = jsonDecode(res.body);
    if (res.statusCode == 201 && data['success'] == true) {
      _token = data['data']['token'];
      _currentUser = UserModel.fromJson(data['data']['user']);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token', _token!);
      await prefs.setString('user_data', jsonEncode(data['data']['user']));

      return _currentUser!;
    } else {
      throw Exception(data['message'] ?? 'Registrasi gagal.');
    }
  }

  Future<void> logout() async {
    _token = null;
    _currentUser = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    await prefs.remove('user_data');
  }

  Future<List<ServiceCategoryModel>> getServices() async {
    final res = await http.get(
      Uri.parse('$_baseUrl/services'),
      headers: _headers(withAuth: false),
    );

    final data = jsonDecode(res.body);
    if (res.statusCode == 200 && data['success'] == true) {
      final list = data['data'] as List;
      return list.map((e) => ServiceCategoryModel.fromJson(e)).toList();
    } else {
      throw Exception(data['message'] ?? 'Gagal mengambil kategori layanan.');
    }
  }

  Future<List<NearbyMechanicModel>> getNearbyMechanics(double lat, double lng, {double radius = 15.0}) async {
    final uri = Uri.parse('$_baseUrl/mechanics/nearby?lat=$lat&lng=$lng&radius=$radius');
    final res = await http.get(uri, headers: _headers(withAuth: false));

    final data = jsonDecode(res.body);
    if (res.statusCode == 200 && data['success'] == true) {
      final list = data['data'] as List;
      return list.map((e) => NearbyMechanicModel.fromJson(e)).toList();
    } else {
      throw Exception(data['message'] ?? 'Gagal mengambil rekomendasi mekanik terdekat.');
    }
  }

  Future<OrderModel> createOrder({
    required String mechanicId,
    required String serviceId,
    required double pickupLat,
    required double pickupLng,
    required String pickupAddress,
    required String vehicleType,
    String? vehicleBrand,
    String? vehiclePlate,
    String? issueDescription,
  }) async {
    final res = await http.post(
      Uri.parse('$_baseUrl/orders/request'),
      headers: _headers(withAuth: true),
      body: jsonEncode({
        'mechanicId': mechanicId,
        'serviceId': serviceId,
        'pickupLat': pickupLat,
        'pickupLng': pickupLng,
        'pickupAddress': pickupAddress,
        'vehicleType': vehicleType,
        'vehicleBrand': vehicleBrand,
        'vehiclePlate': vehiclePlate,
        'issueDescription': issueDescription,
      }),
    );

    final data = jsonDecode(res.body);
    if (res.statusCode == 201 && data['success'] == true) {
      return OrderModel.fromJson(data['data']);
    } else {
      throw Exception(data['message'] ?? 'Gagal membuat pesanan darurat.');
    }
  }

  Future<OrderModel> getOrderById(String orderId) async {
    final res = await http.get(
      Uri.parse('$_baseUrl/orders/$orderId'),
      headers: _headers(withAuth: false),
    );

    final data = jsonDecode(res.body);
    if (res.statusCode == 200 && data['success'] == true) {
      return OrderModel.fromJson(data['data']);
    } else {
      throw Exception(data['message'] ?? 'Gagal mengambil detail pesanan.');
    }
  }

  Future<List<OrderModel>> getMyOrders() async {
    final res = await http.get(
      Uri.parse('$_baseUrl/orders'),
      headers: _headers(withAuth: true),
    );

    final data = jsonDecode(res.body);
    if (res.statusCode == 200 && data['success'] == true) {
      final list = data['data'] as List;
      return list.map((e) => OrderModel.fromJson(e)).toList();
    } else {
      throw Exception(data['message'] ?? 'Gagal mengambil riwayat pesanan.');
    }
  }

  Future<void> submitReview(String orderId, int rating, String? comment) async {
    final res = await http.post(
      Uri.parse('$_baseUrl/orders/$orderId/review'),
      headers: _headers(withAuth: true),
      body: jsonEncode({'rating': rating, 'comment': comment}),
    );

    final data = jsonDecode(res.body);
    if (res.statusCode != 201 || data['success'] != true) {
      throw Exception(data['message'] ?? 'Gagal mengirim ulasan.');
    }
  }
}
